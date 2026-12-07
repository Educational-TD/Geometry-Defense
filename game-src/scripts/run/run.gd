extends Control
## Manages the state and progression of a game run.

enum RunState {
	REST,
	DEFENSE,
	GAME_OVER
}

const MAX_HEALTH: int = 100
const ESCAPE_DAMAGE: int = 5
const BASE_ENEMIES: int = 5
const ENEMIES_PER_LEVEL: int = 1
const SPEED_INCREASE: float = 0.05

const SCORE_PER_WAVE: int = 100

const MONTH_NAMES: Array[String] = [
	"Jan", "Feb", "Mar", "Apr",
	"May", "Jun", "Jul", "Aug",
	"Sep", "Oct", "Nov", "Dec"
]

var current_state: RunState = RunState.REST
var current_wave: int = 1
var elapsed_time: float = 0.0
var player_health: int = MAX_HEALTH
var enemies_spawned: int = 0
var enemies_per_wave: int = BASE_ENEMIES
var run_completion_date: String = ""
var advance_tween: Tween

@onready var wave_label: RichTextLabel = $Right/RightInfo/WaveCount/CountText
@onready var time_label: RichTextLabel = $Right/RightInfo/RunTime/RunTime
@onready var life_bar: ProgressBar = $Right/RightInfo/LifeBar
@onready var advance_button: TextureButton = $Right/RightInfo/AdvanceButton
@onready var spawn_timer: Timer = $Map/EnemySpawnTimer
@onready var enemy_path: Path2D = $Map/Path


## Initializes the run in the rest stage.
func _ready() -> void:
	spawn_timer.stop()
	life_bar.max_value = MAX_HEALTH
	life_bar.value = player_health
	wave_label.text = "[color=black][font_size=20]%d[/font_size][/color]" % current_wave
	time_label.text = "[color=black][font_size=20]00:00[/font_size][/color]"

	advance_button.pressed.connect(_start_defense)

	var original_spawn = Callable(enemy_path, "spawn_enemy")
	if spawn_timer.timeout.is_connected(original_spawn):
		spawn_timer.timeout.disconnect(original_spawn)

	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	_set_advance_available(true)

## Updates the run timer and checks for wave completion.
func _process(delta: float) -> void:
	if current_state == RunState.GAME_OVER:
		return

	elapsed_time += delta
	_update_timer()

	if current_state == RunState.DEFENSE:
		if enemies_spawned >= enemies_per_wave:
			if enemy_path.get_child_count() == 0:
				_finish_wave()

## Displays elapsed time in MM:SS format.
func _update_timer() -> void:
	var total_seconds: int = int(elapsed_time)
	var minutes: int = floori(total_seconds / 60.0)
	var seconds: int = total_seconds % 60

	time_label.text = "[color=black][font_size=20]%02d:%02d[/font_size][/color]" % [minutes, seconds]  

## Updates the availability and animation of the Advance button.
func _set_advance_available(available: bool) -> void:
	if advance_tween != null and advance_tween.is_valid():
		advance_tween.kill()

	advance_button.disabled = not available
	advance_button.offset_transform_position = Vector2.ZERO

	if available:
		advance_button.modulate.a = 1.0
		advance_tween = create_tween().set_loops()
		advance_tween.set_trans(Tween.TRANS_SINE)
		advance_tween.set_ease(Tween.EASE_IN_OUT)
		advance_tween.tween_property(
			advance_button,
			"offset_transform_position",
			Vector2(5, 0), 0.6
		)
		advance_tween.tween_property(
			advance_button,
			"offset_transform_position",
			Vector2(-5, 0), 0.6
		)
	else:
		advance_button.modulate.a = 0.35

## Starts the defense stage from the rest stage.
func _start_defense() -> void:
	if current_state != RunState.REST:
		return

	current_state = RunState.DEFENSE
	enemies_spawned = 0
	_set_advance_available(false)
	spawn_timer.start()

## Spawns enemies until the wave limit is reached.
func _on_spawn_timer_timeout() -> void:
	if current_state != RunState.DEFENSE:
		spawn_timer.stop()
		return

	if enemies_spawned >= enemies_per_wave:
		spawn_timer.stop()
		return

	var previous_count: int = enemy_path.get_child_count()
	var initial_sides: int = 3 + floori((current_wave - 1) / 2.0)
	enemy_path.call("spawn_enemy", initial_sides)

	if enemy_path.get_child_count() <= previous_count:
		return

	var enemy: PathFollow2D = enemy_path.get_child(enemy_path.get_child_count() - 1)
	enemy.tree_exiting.connect(_on_enemy_removed.bind(enemy))

	var speed_multiplier: float = 1.0 + \
		(current_wave - 1) * SPEED_INCREASE

	enemy.set("velocity", float(enemy.get("velocity")) * speed_multiplier)

	enemies_spawned += 1

	if enemies_spawned >= enemies_per_wave:
		spawn_timer.stop()

## Completes the current wave and returns to rest.
func _finish_wave() -> void:
	spawn_timer.stop()

	current_state = RunState.REST
	current_wave += 1
	enemies_spawned = 0

	enemies_per_wave = BASE_ENEMIES + \
		(current_wave - 1) * ENEMIES_PER_LEVEL

	wave_label.text = "[color=black][font_size=20]%d[/font_size][/color]" % current_wave

	_set_advance_available(true)

## Reduces player health when an enemy reaches the end of the path.
func _on_enemy_removed(enemy: PathFollow2D) -> void:
	if current_state != RunState.DEFENSE:
		return

	if not enemy.is_queued_for_deletion():
		return

	if enemy.progress_ratio >= 1.0:
		player_health = maxi(0, player_health - ESCAPE_DAMAGE)
		life_bar.value = player_health

		if player_health == 0:
			_game_over()

## Ends the run when player health reaches zero.
func _game_over() -> void:
	if current_state == RunState.GAME_OVER:
		return

	current_state = RunState.GAME_OVER
	spawn_timer.stop()
	_set_advance_available(false)
	$Map.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)

	run_completion_date = _get_current_date()
	_save_run()

	_show_game_over.call_deferred()

## Displays the final run results and disables gameplay input.
func _show_game_over() -> void:
	var total_seconds: int = int(elapsed_time)
	var hours: int = floori(total_seconds / 3600.0)
	var minutes: int = floori(total_seconds / 60.0) % 60
	var seconds: int = total_seconds % 60

	var duration: String = "%02d:%02d:%02d" % [
		hours, minutes, seconds
	]

	var final_score: int = current_wave * SCORE_PER_WAVE
	var results: VBoxContainer = $GameOverMenu/PanelContainer/VBoxContainer

	results.get_node("WaveReached").text = "Wave Reached: %d" % current_wave
	results.get_node("FinalScore").text = "Final Score: %d" % final_score
	results.get_node("Playtime").text = "Playtime: %s" % duration

	$QuestionMenu.hide()
	$QuestionMenu.process_mode = Node.PROCESS_MODE_DISABLED
	$Bottom.process_mode = Node.PROCESS_MODE_DISABLED

	$PauseMenu.hide()
	$PauseMenu.process_mode = Node.PROCESS_MODE_DISABLED
	$PauseButton.disabled = true

	$MenuDarken.show()
	$GameOverMenu.show()

	get_tree().paused = true
	results.get_node("ExitRun").grab_focus()

## Returns the local date in scoreboard format.
func _get_current_date() -> String:
	var date: Dictionary = Time.get_date_dict_from_system()

	return "%s %02d, %04d" % [
		MONTH_NAMES[int(date["month"]) - 1],
		int(date["day"]),
		int(date["year"])
	]
	
## Saves the completed run to the scoreboard.
func _save_run() -> void:
	var total_seconds: int = int(elapsed_time)
	var hours: int = floori(total_seconds / 3600.0)
	var minutes: int = floori(total_seconds / 60.0) % 60
	var seconds: int = total_seconds % 60

	var duration: String = "%02d:%02d:%02d" % [
		hours, minutes, seconds
	]
	var final_score: int = current_wave * SCORE_PER_WAVE

	var new_score: SavedScores.Score = SavedScores.Score.new(
		final_score,
		current_wave,
		duration,
		run_completion_date
	)

	SavedScores.save_new_score(new_score)