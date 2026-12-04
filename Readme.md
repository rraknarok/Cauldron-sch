# Cauldron

Cauldron is an experimental Godot 4 project. The current milestone is a reusable 2.5D vessel with a continuously animated liquid surface.

## Run the project

Import `project.godot` in Godot 4 and press **F5**, or run `godot --path .` from the repository root. Select **Verdigris**, **Ember**, or **Nightshade** to blend between palettes and motion settings. The project uses the Compatibility renderer.

For automated import and launch checks, run these commands from the repository root:

```sh
godot --headless --path . --editor --import
godot --headless --path . --quit-after 15
```

Headless mode checks scene loading and script execution. Run with a display to check shader compilation and visual output.

## Components and data flow

| Component | Responsibility |
| --- | --- |
| `fluid/fluid_state.gd` | Defines the exported properties and their interpolation. Presets in `fluid/presets/` are reusable configuration resources. |
| `fluid/fluid_controller.gd` | Owns the current state per instance. Copies incoming presets, blends toward them, and emits `state_changed` with a snapshot. |
| `fluid/fluid_surface.gd` and `fluid/fluid.gdshader` | Translate state into shader uniforms. The surface integrates rotation and drift so a velocity change does not reset the animation phase. The shader produces the warped bands, color variation, and elliptical edge lighting. This is a visual model, with no fluid physics or collision. |
| `cauldron/cauldron.tscn` | Composes the controller, vessel, and surface. The vessel has its own shader and can be replaced independently. |
| `main.tscn` and `demo/` | Provide the demonstration stage and route button presses through the controller API. |

Each cauldron gets its own state and shader material. A transition interpolates all state properties together. A request made during a transition starts at the intermediate state already on screen.

## Customize the surface

Edit an existing preset in the Inspector or create a new `FluidState` resource. Assign it to the cauldron's `FluidController.initial_state` to change the starting configuration. The three colors control shadows, the main liquid, and bright veins. `flow` moves the pattern in surface radii per second, the sign of `swirl` sets rotational direction, and `viscosity` reduces motion. `turbulence` changes fine variation, `distortion` warps the pattern, and `luminosity` controls vein brightness.

Set the surface's optional `detail_map` and `distortion_map` in the Inspector. Both accept image textures or generated `Texture2D` resources such as `NoiseTexture2D`. Detail samples the red channel and distortion samples red and green, with 0.5 as the neutral value in each channel. Use tileable maps because the sampling coordinates repeat.

Place fluid-specific textures and shaders under `fluid/`, and vessel textures, normals, and masks under `cauldron/`. Add animations, audio, and visual effects beside the scene or component that uses them. New surface shading inputs belong on the renderer or its material. The controller only needs to change when the interface gains a new fluid state property.

## Connect a future interaction

Instance `cauldron/cauldron.tscn` and use an exported, typed `FluidController` reference on the interaction node. Assign the instance's controller in the Inspector. Call `transition_to(preset, seconds)` after it enters the scene tree. Use `snapshot()` to make relative changes without mutating a shared preset:

```gdscript
@export var fluid: FluidController

func on_stirred() -> void:
    var target := fluid.snapshot()
    target.swirl = -1.4
    target.turbulence = 0.8
    target.luminosity = 1.25
    fluid.transition_to(target, 0.9)
```

Pass zero seconds to apply immediately. Listen to `state_changed` to update dependent effects, or `transition_finished` for completion of the active transition. Treat emitted state snapshots as read-only.
