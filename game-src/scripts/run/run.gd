extends Control
## Manages the state and progression of a game run.

enum RunState {
    REST,
    DEFENSE,
    GAME_OVER
}

const MAX_HEALTH: int = 100
const ESCAPE_DAMAGE: int = 5

var current_state: RunState = RunState.REST
var current_wave: int = 1
var elapsed_time: float = 0.0
var player_health: int = MAX_HEALTH
var enemies_spawned: int = 0
var enemies_per_wave: int = 5