class_name FluidController
extends Node
## Owns per-instance state and coordinates interruptible transitions.

signal state_changed(state: FluidState)
signal transition_finished

@export var initial_state: FluidState

var _current: FluidState
var _transition: Tween

func _ready() -> void:
	_initialize()

func snapshot() -> FluidState:
	_initialize()
	return _current.duplicate() as FluidState

## Apply a whole configuration. A new request starts from the current blend.
func transition_to(target: FluidState, seconds: float = 1.2) -> void:
	if target == null or not is_inside_tree():
		return
	_initialize()
	if _transition:
		_transition.kill()
		_transition = null
	var destination := target.duplicate() as FluidState
	if seconds <= 0.0:
		_commit(destination)
		transition_finished.emit()
		return
	var start := _current
	_transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition.tween_method(
		func(weight: float) -> void: _commit(FluidState.blend(start, destination, weight)),
		0.0, 1.0, seconds
	)
	_transition.finished.connect(func() -> void:
		_transition = null
		transition_finished.emit()
	)

func _initialize() -> void:
	if _current == null:
		_current = initial_state.duplicate() as FluidState if initial_state else FluidState.new()

func _commit(state: FluidState) -> void:
	_current = state
	# Signal listeners receive an independent snapshot of the controller's state.
	state_changed.emit(state.duplicate() as FluidState)
