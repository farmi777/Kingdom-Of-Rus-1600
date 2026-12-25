gdscript
extends CharacterBody2D

signal stats_changed(hp: int, max_hp: int, zvon: int, souls: int)
signal toggle_lore(show: bool)
signal player_died

@export var speed: float = 350.0
@export var jump_velocity: float = -570.0
@export var dash_speed: float = 900.0
@export var attack_damage: int = 14
@export var max_hp: int = 100

var hp: int
var zvon: int = 0
var souls: int = 40
var gravity: float = 1480.0
var is_dashing: bool = false
var can_dash: bool = true
var is_parrying: bool = false
var is_invulnerable: bool = false
var is_attacking: bool = false
var has_double_jump: bool = false
var jumps_left: int = 1
var facing_direction: int = 1
var near_lore: bool = false
var lore_opened: bool = false
var anim_time: float = 0.0
var combo_step: int = 0
var combo_reset_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var parry_shield: ColorRect = $ParryShield
@onready var attack_area: Area2D = $AttackArea
@onready var slash_sprite: Sprite2D = $AttackArea/SlashSprite
@onready var hit_sparks: CPUParticles2D = $HitSparks
@onready var dash_timer: Timer = $DashTimer
@onready var cam: Camera2D = $Camera2D

func _ready() -> void:
	hp = max_hp
	sprite.texture = PixelArt.get_player_texture()
	slash_sprite.texture = PixelArt.get_slash_texture()
	attack_area.monitoring = false
	dash_timer.timeout.connect(_on_dash_finished)
	_notify_stats()

func _notify_stats() -> void:
	emit_signal("stats_changed", hp, max_hp, zvon, souls)

func _physics_process(delta: float) -> void:
	anim_time += delta * 10.0
	if combo_reset_timer > 0.0:
		combo_reset_timer -= delta
		if combo_reset_timer <= 0.0:
			combo_step = 0

	if Input.is_action_just_pressed("interact") and near_lore:
		lore_opened = !lore_opened
		emit_signal("toggle_lore", lore_opened)

	if Input.is_action_just_pressed("heal") and zvon >= 35 and hp < max_hp:
		zvon -= 35
		hp = min(max_hp, hp + 35)
		_notify_stats()
		SoundFX.play_parry_bell(self)
		sprite.modulate = Color(1.4, 1.2, 0.4, 1)
		await get_tree().create_timer(0.18).timeout
		if is_instance_valid(self):
			sprite.modulate = Color.WHITE

	if Input.is_action_just_pressed("parry") and not is_parrying and not is_dashing:
		start_parry()

	if not is_on_floor() and not is_dashing:
		velocity.y += gravity * delta

	if is_on_floor():
		can_dash = true
		jumps_left = 2 if has_double_jump else 1

	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = jump_velocity
		jumps_left -= 1
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.5

	if Input.is_action_just_pressed("dash") and can_dash and not is_dashing:
		start_dash()

	if not is_dashing:
		var direction := Input.get_axis("move_left", "move_right")
		if direction != 0:
			velocity.x = direction * speed
			facing_direction = int(sign(direction))
			sprite.flip_h = facing_direction < 0
			attack_area.position.x = facing_direction * 46
			slash_sprite.flip_h = facing_direction < 0
			sprite.position.y = sin(anim_time * 1.6) * 2.5
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			sprite.position.y = sin(anim_time * 0.4) * 1.2

	if Input.is_action_just_pressed("attack") and not is_attacking:
		perform_attack()

	move_and_slide()
	_check_lore_proximity()

func _check_lore_proximity() -> void:
	var stone := get_tree().get_first_node_in_group("lore")
	if stone:
		near_lore = global_position.distance_to(stone.global_position) < 90.0
		if not near_lore and lore_opened:
			lore_opened = false
			emit_signal("toggle_lore", false)

func start_dash() -> void:
	is_dashing = true
	can_dash = false
	is_invulnerable = true
	velocity.y = 0
	velocity.x = facing_direction * dash_speed
	SoundFX.play_swing(self)
	sprite.modulate = Color(0.4, 0.7, 1.0, 0.65)
	dash_timer.start()

func _on_dash_finished() -> void:
	is_dashing = false
	is_invulnerable = false
	sprite.modulate = Color.WHITE

func start_parry() -> void:
	is_parrying = true
	parry_shield.visible = true
	await get_tree().create_timer(0.28).timeout
	if is_instance_valid(self):
		is_parrying = false
		parry_shield.visible = false

func perform_attack() -> void:
	is_attacking = true
	combo_step = (combo_step % 3) + 1
	combo_reset_timer = 0.85

	var dmg := attack_damage + (8 if combo_step == 3 else 0)
	slash_sprite.scale = Vector2(1.3, 1.3) if combo_step == 3 else Vector2(1.0, 1.0)
	slash_sprite.flip_v = (combo_step == 2)

	SoundFX.play_swing(self)
	attack_area.monitoring = true
	slash_sprite.visible = true
	await get_tree().create_timer(0.11).timeout

	var hit := false
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("enemies") and body.has_method("take_damage"):
			body.take_damage(dmg)
			hit = true
			zvon = min(100, zvon + 15)
			souls += 5
			_notify_stats()
			velocity.x = -facing_direction * (220 if combo_step == 3 else 150)

	if hit:
		SoundFX.play_hit(self)
		hit_sparks.position.x = facing_direction * 46
		hit_sparks.restart()
		shake_camera(7.0 if combo_step == 3 else 4.0)
		_hit_stop(0.035)

	attack_area.monitoring = false
	slash_sprite.visible = false
	await get_tree().create_timer(0.08).timeout
	is_attacking = false

func _hit_stop(duration: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func take_damage(amount: int, attacker: Node2D = null) -> void:
	if is_parrying:
		zvon = min(100, zvon + 35)
		_notify_stats()
		SoundFX.play_parry_bell(self)
		hit_sparks.position.x = facing_direction * 35
		hit_sparks.restart()
		shake_camera(11.0)
		_hit_stop(0.07)
		if attacker and attacker.has_method("stun"):
			attacker.stun()
		return

	if is_invulnerable:
		return

	hp -= amount
	is_invulnerable = true
	_notify_stats()
	SoundFX.play_hit(self)
	shake_camera(12.0)
	sprite.modulate = Color(1.8, 0.3, 0.3, 1)
	await get_tree().create_timer(0.65).timeout
	if is_instance_valid(self):
		sprite.modulate = Color.WHITE
		is_invulnerable = false
	if hp <= 0:
		emit_signal("player_died")

func shake_camera(intensity: float) -> void:
	var orig := Vector2(0, -110)
	for i in range(4):
		if not is_instance_valid(cam):
			return
		cam.offset = orig + Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		await get_tree().create_timer(0.025).timeout
	if is_instance_valid(cam):
		cam.offset = orig

func upgrade_damage() -> bool:
	if souls >= 30:
		souls -= 30
		attack_damage += 5
		_notify_stats()
		return true
	return false

func upgrade_hp() -> bool:
	if souls >= 30:
		souls -= 30
		max_hp += 25
		hp = max_hp
		_notify_stats()
		return true
	return false

func unlock_double_jump() -> bool:
	if souls >= 50 and not has_double_jump:
		souls -= 50
		has_double_jump = true
		_notify_stats()
		return true
	return false
