extends CanvasLayer

@onready var player_hp_bar: ProgressBar = $TopBar/StatsBox/PlayerHPBar
@onready var zvon_bar: ProgressBar = $TopBar/StatsBox/ZvonBar
@onready var souls_label: Label = $TopBar/SoulsLabel
@onready var forge_btn: Button = $TopBar/ForgeBtn
@onready var pause_btn: Button = $TopBar/PauseBtn

@onready var boss_hp_bar: ProgressBar = $BossHPBar
@onready var boss_title: Label = $BossTitle
@onready var lore_box: PanelContainer = $LoreBox
@onready var banner: Label = $BannerLabel

@onready var forge_panel: PanelContainer = $ForgePanel
@onready var dmg_up_btn: Button = $ForgePanel/VBox/DmgUpBtn
@onready var hp_up_btn: Button = $ForgePanel/VBox/HpUpBtn
@onready var double_jump_btn: Button = $ForgePanel/VBox/DoubleJumpBtn
@onready var close_forge_btn: Button = $ForgePanel/VBox/CloseForgeBtn

@onready var main_menu: ColorRect = $MainMenu
@onready var play_btn: Button = $MainMenu/CenterBox/PlayBtn
@onready var controls_btn: Button = $MainMenu/CenterBox/ControlsBtn
@onready var quit_btn: Button = $MainMenu/CenterBox/QuitBtn
@onready var controls_info: Label = $MainMenu/CenterBox/ControlsInfo

@onready var pause_menu: ColorRect = $PauseMenu
@onready var resume_btn: Button = $PauseMenu/Box/ResumeBtn
@onready var restart_btn: Button = $PauseMenu/Box/RestartBtn
@onready var to_menu_btn: Button = $PauseMenu/Box/ToMenuBtn

@onready var death_menu: ColorRect = $DeathMenu
@onready var death_restart_btn: Button = $DeathMenu/Box/DeathRestartBtn

var player: Node = null

func _ready() -> void:
	get_tree().paused = true
	main_menu.visible = true

	player = get_tree().get_first_node_in_group("player")
	var boss := get_tree().get_first_node_in_group("enemies")

	if player:
		player.stats_changed.connect(_on_player_stats_changed)
		player.toggle_lore.connect(_on_toggle_lore)
		player.player_died.connect(_on_player_died)
	if boss:
		boss.boss_hp_changed.connect(_on_boss_hp_changed)
		boss.boss_defeated.connect(_on_boss_defeated)

	play_btn.pressed.connect(_on_play_pressed)
	controls_btn.pressed.connect(func(): controls_info.visible = !controls_info.visible)
	quit_btn.pressed.connect(func(): get_tree().quit())

	forge_btn.pressed.connect(_open_forge)
	pause_btn.pressed.connect(_toggle_pause)
	resume_btn.pressed.connect(_toggle_pause)
	restart_btn.pressed.connect(_restart_game)
	to_menu_btn.pressed.connect(_restart_game)
	death_restart_btn.pressed.connect(_restart_game)

	dmg_up_btn.pressed.connect(_on_dmg_upgrade)
	hp_up_btn.pressed.connect(_on_hp_upgrade)
	double_jump_btn.pressed.connect(_on_double_jump_unlock)
	close_forge_btn.pressed.connect(_close_forge)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not main_menu.visible and not death_menu.visible:
		if forge_panel.visible:
			_close_forge()
		else:
			_toggle_pause()

func _on_play_pressed() -> void:
	main_menu.visible = false
	get_tree().paused = false
	banner.visible = true
	await get_tree().create_timer(2.8).timeout
	if is_instance_valid(banner):
		banner.visible = false

func _toggle_pause() -> void:
	if forge_panel.visible or death_menu.visible:
		return
	var next_state := !get_tree().paused
	get_tree().paused = next_state
	pause_menu.visible = next_state

func _restart_game() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().reload_current_scene()

func _open_forge() -> void:
	if main_menu.visible or pause_menu.visible or death_menu.visible:
		return
	forge_panel.visible = true
	get_tree().paused = true

func _close_forge() -> void:
	forge_panel.visible = false
	get_tree().paused = false

func _on_dmg_upgrade() -> void:
	if player and player.upgrade_damage():
		dmg_up_btn.text = "Сабля заточена! (+5 урона) — 30 осколков"

func _on_hp_upgrade() -> void:
	if player and player.upgrade_hp():
		hp_up_btn.text = "Кафтан укреплен! (+25 HP) — 30 осколков"

func _on_double_jump_unlock() -> void:
	if player and player.unlock_double_jump():
		double_jump_btn.text = "Теневой шаг изучен!"
		double_jump_btn.disabled = true

func _on_player_stats_changed(hp: int, max_hp: int, zvon: int, souls: int) -> void:
	player_hp_bar.max_value = max_hp
	player_hp_bar.value = hp
	zvon_bar.value = zvon
	souls_label.text = "Осколки: %d  |  [H] Лечение (%d/35)  |  [ПКМ/K] Парирование" % [souls, zvon]

func _on_boss_hp_changed(hp: int, max_hp: int) -> void:
	boss_hp_bar.max_value = max_hp
	boss_hp_bar.value = hp

func _on_boss_defeated() -> void:
	boss_hp_bar.visible = false
	boss_title.visible = false
	if player:
		player.souls += 60
		player._notify_stats()
	banner.text = "ВОЕВОДА БУЛАТ УПОКОЕН (+60 ОСКОЛКОВ)\nОткрой Ковку сверху или нажми Esc -> Начать заново"
	banner.visible = true

func _on_player_died() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = true
	death_menu.visible = true
