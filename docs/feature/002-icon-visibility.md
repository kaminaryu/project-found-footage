# 002 — Icon Visibility

## Summary

Desktop icons can be hidden until gameplay progress is reached. Visibility is controlled by two optional conditions on `DesktopIconBase`:

- A flag condition: `display_when_flag_raised`
- A CTF progress condition: `min_ctf_flags_solved`

Both conditions can be used together. The icon appears only when every configured condition is satisfied.

## Files

| File | Responsibility |
| --- | --- |
| `Mechanism/Desktop/Icons/Components/desktop_icon_base.gd` | Visibility fields, refresh logic, per-icon conditions |
| `Autoload/ctf_progress.gd` | Owns the CTF stage counter and emits `stage_changed` |
| `Mechanism/Desktop/Programs/ctf_exe.gd` | Updates CTF progress through `CtfProgress` |
| `Autoload/game_master.gd` | Resets CTF progress on a new game |
| `project.godot` | Registers `CtfProgress` before `GameMaster` |

## Fields

```gdscript
@export_group("Visibility")
## Only display the icon after the given flag is raised
@export var display_when_flag_raised: String = GameFlags.NONE_ID

## Minimum number of accepted CTF flags required before this icon appears.
## 0 means there is no CTF requirement.
@export_range(0, 20, 1) var min_ctf_flags_solved: int = 0
```

### `display_when_flag_raised`

| Value | Behavior |
| --- | --- |
| `"none"` or empty | No flag requirement |
| Known flag | Visible only while that flag is raised |
| Unknown flag | Hidden and a one-time warning is printed |

The value is selected from a generated dropdown in the inspector. It stores the flag ID string, not an enum number.

### `min_ctf_flags_solved`

This is a 0-based count of accepted CTF flags.

| Value | Behavior |
| --- | --- |
| `0` | No CTF requirement |
| `1` | Visible after the first CTF flag is accepted |
| `2` | Visible after the second CTF flag is accepted |
| `N` | Visible when `CtfProgress.get_stage() >= N` |

The counter is stored as `ctf_flag_index` in `user://save.json`. A missing value means `0`.

## Combination rule

```text
visible = flag_condition_ok AND ctf_stage_condition_ok
```

Examples:

- Flag set, CTF requirement `0`: only the flag matters.
- Flag `"none"`, CTF requirement `3`: only CTF progress matters.
- Flag set, CTF requirement `2`: both must pass.
- Unknown flag: the icon is hidden regardless of CTF progress.

## Refresh points

`DesktopIconBase` recalculates visibility when:

- The icon enters the tree (`_ready`).
- `FlagHandler.flag_raised` fires.
- `FlagHandler.flags_cleared` fires.
- `CtfProgress.stage_changed` fires.

In the editor, visibility checks are skipped so the icon remains editable. The fields still show their dropdowns and numeric controls.

## CtfProgress

`CtfProgress` is an autoload that owns the CTF counter.

```gdscript
signal stage_changed(stage: int)

func get_stage() -> int
func set_stage(stage: int) -> void
func reset() -> void
```

Behavior:

- Loads `ctf_flag_index` from `user://save.json` on startup.
- `set_stage()` clamps to `>= 0`.
- `set_stage()` saves with read-modify-write, preserving the other save keys.
- `set_stage()` emits `stage_changed` only when the value changes.
- `reset()` sets the stage to `0`.

`ctf_exe.gd` is the only writer:

- It reads the starting stage from `CtfProgress.get_stage()`.
- It clamps the stage to the number of entries in `ctf_flags.json`.
- It calls `CtfProgress.set_stage()` after accepting a flag.

The old `call_group("desktop_icon", "refresh_visibility")` calls were removed from `ctf_exe.gd`. New icons update through `CtfProgress.stage_changed`.

## New game

`GameMaster.start_new_game()`:

- Clears the rest of `save.json`.
- Calls `CtfProgress.reset()`.
- Calls `FlagHandler.start_new_game()`.

This makes stage-gated icons hide when a new game starts.

## Configuring a text file icon

Open the icon in the inspector:

- `file_path`: the text file to open.
- `display_when_flag_raised`: leave at `none` if the icon is purely CTF-stage gated.
- `min_ctf_flags_solved`: set the required number of accepted CTF flags.

Example: `min_ctf_flags_solved = 2` means the icon appears after two CTF flags have been accepted, and stays hidden before that.

## Legacy note

`Mechanism/DesktopOld/desktop_icon.gd` is the legacy desktop icon system. It still reads `ctf_flag_index` directly and no longer receives refreshes from `ctf_exe.gd`. It is scheduled for removal.

## Testing

- `min_ctf_flags_solved = 0`: icon behaves as before.
- Stage requirement higher than current progress: icon is hidden.
- Reaching the required stage while the desktop is open: icon appears immediately.
- Reopening the desktop: visibility is restored from `save.json`.
- New game: CTF stage returns to `0` and stage-gated icons hide.
- Flag condition and stage condition both set: both must pass.
- Unknown flag: icon hides and warns once.
- Godot 4.7.2 headless editor parse and game run complete without script errors.

## Related

- [001 — Flag System](001-flag-system.md)
