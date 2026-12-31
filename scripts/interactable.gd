extends StaticBody3D
class_name HorrorInteractable

@export var interaction_text := "Inspect"
@export_multiline var message := "There is something strange here."
@export var one_shot := true
var used := false

func interact(_player: Node) -> void:
	if one_shot and used:
		return
	used = true
	var root := get_tree().current_scene
	if root and root.has_method("show_message"):
		root.show_message(message)
