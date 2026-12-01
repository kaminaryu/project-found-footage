class_name GameFlags
extends RefCounted

const NONE_ID := "none"

enum Id {
	NONE,
	INTRO_COMPLETED,
	SCRAP_COLLECTED,
	FIXED_PHONE,
	PHONE_OPENED,
	WORKBENCH_OPENED,
	MONITOR_OPENED,
	RERUN_THE_GAME,
	UPLOADED_DATA_TO_PC,
	EXTRACTED_MEMCARD,
	CTF_COMPLETED,
	SOKOBAN_COMPLETED,
	DESKTOP_JUMPSCARE_OVER,
	PLACED_FLOPPY,
	PLACED_PHONE,
	PLACED_CAMERA,
	CLEANED_FLOPPY,
	PHONE_COVER_OPEN,
}


static func to_id(flag: Id) -> String:
	if flag == Id.NONE:
		return NONE_ID

	for key in Id.keys():
		if Id[key] == flag:
			return String(key).to_lower()

	return NONE_ID


static func from_id(id: String) -> Id:
	if id.is_empty() or id == NONE_ID:
		return Id.NONE

	for key in Id.keys():
		if String(key).to_lower() == id:
			return Id[key]

	return Id.NONE


static func editor_hint() -> String:
	var ids := PackedStringArray()
	ids.append(NONE_ID)

	for key in Id.keys():
		if key == "NONE":
			continue
		ids.append(String(key).to_lower())

	return ",".join(ids)


static func apply_editor_hint(property: Dictionary, names: Array) -> void:
	if String(property.name) in names:
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = editor_hint()
