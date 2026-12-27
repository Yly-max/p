extends Node
func _ready() -> void:
	_start.call_deferred()

func _start() -> void:
	await get_tree().process_frame
	var holder := Node.new()
	holder.name = "DummyCurrentScene"
	get_tree().root.add_child(holder)
	get_tree().current_scene = holder
	var runner = load("res://tests/ProductionFlowVerify.gd").new()
	get_tree().root.add_child(runner)
	queue_free()
