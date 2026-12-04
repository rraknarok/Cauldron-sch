extends Node2D
## Wires the demonstration controls to the cauldron's public interface.

@export var presets: Array[FluidState]
@onready var controller: FluidController = $Cauldron/FluidController
@onready var buttons: HBoxContainer = $Controls/Presets

func _ready() -> void:
	var group := ButtonGroup.new()
	for preset in presets:
		var button := Button.new()
		button.name = preset.resource_name
		button.text = preset.resource_name
		button.custom_minimum_size.y = 42
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(func() -> void: controller.transition_to(preset))
		buttons.add_child(button, true)
		if buttons.get_child_count() == 1:
			button.set_pressed_no_signal(true)
