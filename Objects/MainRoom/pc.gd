extends MeshInstance3D


func run(_player: Node) -> void :
	if (FlagHandler.is_flag_raised(GameFlags.Id.UPLOADED_DATA_TO_PC)) :
		GameMaster.show_hint("Data had already been uploaded.")
		$Rejected.play()
		return

	var has_floppy := FlagHandler.is_flag_raised(GameFlags.Id.SCRAP_COLLECTED)
	var has_memcard := FlagHandler.is_flag_raised(GameFlags.Id.EXTRACTED_MEMCARD)

	if (not has_floppy and not has_memcard) :
		GameMaster.show_hint("Need the floppy disk and the memory card.")
		$Rejected.play()
		return

	if (not has_floppy) :
		GameMaster.show_hint("Find the floppy disk in the scraps.")
		$Rejected.play()
		return

	if (not has_memcard) :
		GameMaster.show_hint("Extract the memory card from the camera first.")
		$Rejected.play()
		return

	$DataInserted.play()
	FlagHandler.raise_flag(GameFlags.Id.UPLOADED_DATA_TO_PC)
	GameMaster.show_hint("Uploaded data from both storage devices.")
