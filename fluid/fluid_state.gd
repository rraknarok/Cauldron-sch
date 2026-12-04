class_name FluidState
extends Resource
## Visual parameters in linear control units. Presets are treated as read-only.

@export var deep_color := Color("#071a24")
@export var body_color := Color("#137e73")
@export var crest_color := Color("#baffb9")
## Flow in surface radii per second.
@export var flow := Vector2(0.1, -0.07)
## Signed angular rate. A negative value reverses rotation.
@export_range(-3.0, 3.0) var swirl := 0.8
@export_range(0.0, 1.0) var turbulence := 0.45
@export_range(0.0, 1.0) var viscosity := 0.35
@export_range(0.0, 1.0) var distortion := 0.42
@export_range(0.0, 2.0) var luminosity := 1.0

static func blend(from: FluidState, to: FluidState, weight: float) -> FluidState:
	var state := FluidState.new()
	state.deep_color = from.deep_color.lerp(to.deep_color, weight)
	state.body_color = from.body_color.lerp(to.body_color, weight)
	state.crest_color = from.crest_color.lerp(to.crest_color, weight)
	state.flow = from.flow.lerp(to.flow, weight)
	state.swirl = lerpf(from.swirl, to.swirl, weight)
	state.turbulence = lerpf(from.turbulence, to.turbulence, weight)
	state.viscosity = lerpf(from.viscosity, to.viscosity, weight)
	state.distortion = lerpf(from.distortion, to.distortion, weight)
	state.luminosity = lerpf(from.luminosity, to.luminosity, weight)
	return state
