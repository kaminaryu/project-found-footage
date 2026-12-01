class_name TodoData
extends Resource
## Ordered objectives shown by the player's to-do list.

@export var title: String = "OBJECTIVES"
@export var tasks: Array[TodoTask] = []

##True if this flag is a step of the current objective that still needs doing
func needs(flag: GameFlags.Id) -> bool:
	for task in tasks:
		var unfinished := _unfinished_steps(task)
		if not unfinished.is_empty():
			return flag in unfinished #Ther first unfinished objective is the one with the HUD
	return false #Every objective done

func _unfinished_steps(task: TodoTask) -> Array[GameFlags.Id]:
	var ids: Array[String] = []
	
	if task.subtasks.is_empty():
		ids.append(task.flag) 
	for subtask in task.subtasks:
		ids.append(subtask.flag)
	
	var unfinished: Array[GameFlags.Id] = []
	for id in ids:
		var flag := GameFlags.from_id(id)
		if not FlagHandler.is_flag_raised(flag):
			unfinished.append(flag)
	return unfinished
