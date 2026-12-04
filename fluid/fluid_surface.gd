class_name FluidSurface
extends ColorRect
## Converts state into shader uniforms and integrates motion without phase jumps.

@export var controller: FluidController
## Optional data maps sampled in surface space. Detail uses grayscale, warp uses RG.
@export var detail_map: Texture2D
@export var distortion_map: Texture2D

var _shader: ShaderMaterial
var _state: FluidState
var _drift := Vector2.ZERO
var _rotation := 0.0
var _phase := 0.0

func _ready() -> void:
	_shader = material.duplicate() as ShaderMaterial
	material = _shader
	_shader.set_shader_parameter("has_detail", detail_map != null)
	_shader.set_shader_parameter("has_warp", distortion_map != null)
	if detail_map:
		_shader.set_shader_parameter("detail_map", detail_map)
	if distortion_map:
		_shader.set_shader_parameter("warp_map", distortion_map)
	if controller:
		controller.state_changed.connect(apply_state)
		apply_state(controller.snapshot())
	else:
		apply_state(FluidState.new())

func apply_state(state: FluidState) -> void:
	_state = state
	_shader.set_shader_parameter("deep_color", state.deep_color)
	_shader.set_shader_parameter("body_color", state.body_color)
	_shader.set_shader_parameter("crest_color", state.crest_color)
	_shader.set_shader_parameter("turbulence", state.turbulence)
	_shader.set_shader_parameter("distortion", state.distortion)
	_shader.set_shader_parameter("luminosity", state.luminosity)

func _process(delta: float) -> void:
	var mobility := lerpf(1.0, 0.16, clampf(_state.viscosity, 0.0, 1.0))
	_drift = (_drift + _state.flow * mobility * delta).posmod(32.0)
	_rotation = fposmod(_rotation + _state.swirl * mobility * delta, TAU)
	_phase = fposmod(_phase + mobility * delta, TAU)
	_shader.set_shader_parameter("drift", _drift)
	_shader.set_shader_parameter("rotation", _rotation)
	_shader.set_shader_parameter("phase", _phase)
