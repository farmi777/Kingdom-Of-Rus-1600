extends CharacterBody2D

signal boss_hp_changed(hp: int, max_hp: int)
signal boss_defeated

@export var max_hp: int = 180
@export var move_speed: float = 180.0
@export var lunge_speed: float = 700.0

var hp: int
var gravity: float = 1480.0
var is_lunging: bool = false
var is_stunned: bool = false
var phase_two: bool = false
var player: Node2D
var walk_anim: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	hp = max_hp
	sprite.texture = PixelArt.get_boss_texture()
	player = get_tree().get_first_node_in_group("player")
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	emit_signal("boss_hp_changed", hp, max_hp)
	_start_ai_loop()

func _physics_process(delta: float) -> void:
	walk_anim += delta * 7.0
	if not is_on_floor():
		velocity.y += gravity * delta

	if is_stunned:
		velocity.x = move_toward(velocity.x, 0, 500.0 * delta)
		move_and_slide()
		return

	if player and not is_lunging:
		var dir := signf(player.global_position.x - global_position.x)
		velocity.x = dir * move_speed
		sprite.flip_h = dir < 0.0
		sprite.position.y = absf(sin(walk_anim)) * -4.0

	move_and_slide()

func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_stunned:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(20, self)

func _start_ai_loop() -> void:
	while hp > 0:
		var delay := 1.35 if phase_two else 2.1
		await get_tree().create_timer(delay).timeout
		if not is_instance_valid(self) or hp <= 0:
			return
		if player and not is_stunned:
			is_lunging = true
			var dir := signf(player.global_position.x - global_position.x)
			sprite.flip_h = dir < 0.0
			if phase_two and is_on_floor():
				velocity.y = -450.0
			velocity.x = dir * lunge_speed
			await get_tree().create_timer(0.36).timeout
			if is_instance_valid(self):
				is_lunging = false

func stun() -> void:
	is_stunned = true
	is_lunging = false
	sprite.modulate = Color(1.3, 1.1, 0.3, 1)
	await get_tree().create_timer(1.25).timeout
	if is_instance_valid(self):
		is_stunned = false
		sprite.modulate = Color(1.25, 0.75, 0.75, 1) if phase_two else Color.WHITE

func take_damage(amount: int) -> void:
	hp -= amount
	emit_signal("boss_hp_changed", maxi(0, hp), max_hp)

	if hp <= max_hp / 2 and not phase_two:
		phase_two = true
		move_speed = 245.0
		lunge_speed = 840.0

	sprite.modulate = Color(2.0, 2.0, 2.0, 1)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(self):
		sprite.modulate = Color(1.25, 0.75, 0.75, 1) if phase_two else Color.WHITE

	if hp <= 0:
		emit_signal("boss_defeated")
		queue_free()
