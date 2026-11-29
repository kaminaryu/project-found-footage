extends MeshInstance3D

@export var pile: MeshInstance3D


func _ready() -> void :
	if (FlagHandler.is_flag_raised(GameFlags.Id.SCRAP_COLLECTED)) :
		pile.hide()


func run(_player: Node) -> void :
	$SfxPlayer.play();
	if (FlagHandler.is_flag_raised(GameFlags.Id.SCRAP_COLLECTED)) :
		GameMaster.show_hint("Box is empty.")
		return

	GameMaster.collect_scrap()
	pile.hide()
