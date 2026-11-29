# 003 — Desktop Window Embedding

## Summary

Desktop apps are `Window` nodes parented under `DesktopWindow`. They are rendered as embedded subwindows, not native operating-system windows:

- `DesktopWindow` keeps `gui_embed_subwindows = true`.
- The project keeps `display/window/subwindows/embed_subwindows = false`, so `DesktopWindow` itself remains a native window.
- App windows added as children of `DesktopWindow` embed inside it.

This makes Godot draw each app's `theme_override_styles/embedded_border` and `embedded_unfocused_border`. It also avoids the black transparent window that appears when native Linux windows use `transparent = true` without per-pixel transparency enabled.

## Files

| File | Responsibility |
| --- | --- |
| `Scenes/Mechanism/Desktop/Desktopwindow.tscn` | `DesktopWindow` root; enables `gui_embed_subwindows` while staying native |
| `Mechanism/Desktop/game_window.gd` | Base `GameWindow`; duplicates border styleboxes per window before the open animation |
| `Mechanism/Desktop/Programs/file_explorer.tscn` | App window with `transparent`, `transparent_bg`, and embedded border overrides |
| `Mechanism/Desktop/Programs/txt_reader.tscn` | App window using the shared `window_stylebox.tres` |
| `Mechanism/Desktop/Programs/audio_player.tscn` | App window using the shared `window_stylebox.tres` |
| `Mechanism/Desktop/Programs/ctf_exe.tscn` | App window using a local stylebox subresource |
| `Mechanism/Desktop/Programs/ErrorPopup.tscn` | Error dialog window using the shared stylebox |
| `Mechanism/Desktop/Sokoban/sokoban_exe.tscn` | App window using the shared stylebox and the open animation |
| `project.godot` | Keeps project-level subwindow embedding disabled and does not enable per-pixel transparency |

## Embedding model

There are two independent `Window`/`Viewport` levels:

| Level | Setting | Result |
| --- | --- | --- |
| Project root viewport | `display/window/subwindows/embed_subwindows = false` | `DesktopWindow` becomes a native OS window |
| `DesktopWindow` viewport | `gui_embed_subwindows = true` | Child `Window` nodes render inside `DesktopWindow` |

The app windows use the second level. `Window.get_embedder()` walks up the viewport chain, finds `DesktopWindow`, and registers the app as a subwindow of that viewport.

Apps are parented through the desktop icon flow:

- `Mechanism/Desktop/Icons/Components/desktop_icon_base.gd` calls `main_window.add_child(program)`.
- `Mechanism/Desktop/Icons/sokoban_icon.gd` attaches the failure popup to the desktop window.
- `Mechanism/Desktop/Programs/file_explorer.gd` attaches the audio player to its parent, which is `DesktopWindow`.

Any app added to `get_tree().root` instead of `DesktopWindow` stays native and loses the embedded frame.

## Why native windows showed a black frame

Native and embedded windows use different background paths:

1. `embedded_border` and `embedded_unfocused_border` are only drawn by `Viewport::_sub_window_update()` for embedded windows. Native OS windows never draw them.
2. A native window with `transparent = true` and `transparent_bg = true` needs an alpha-capable OS surface. On Linux, that requires `display/window/per_pixel_transparency/allowed = true` and, on X11, a compositor. Wayland also needs a renderer/queue that supports composite alpha.
3. The project does not enable per-pixel transparency. Godot therefore keeps the surface opaque and transparent pixels render black, exactly where the border stylebox was expected.
4. The result is a native window with a black frame instead of the theme stylebox.

The `window/per_pixel_transparency/allowed` setting is not needed for embedded app windows. Embedded windows are composited by Godot inside `DesktopWindow`.

Do not re-enable per-pixel transparency to fix the frame. It only turns the black area transparent; it still does not draw `embedded_border`, so the app would show through to the desktop instead of showing its frame.

## Rules for app windows

1. Parent every desktop app under `DesktopWindow`, not under the root viewport.
2. Keep `transparent = true` on app `Window` scenes. Godot requires it for the embedded border background to be visible behind the content.
3. Keep `borderless = false` on windows that should use the embedded frame. Godot skips the embedded border for borderless windows.
4. Keep custom top bars and their `title_height = 0` / placeholder close icons. Godot still draws the embedded title and close icon unless they are neutralized.
5. Do not animate a shared stylebox resource directly. Duplicate it per window first.

## Shared stylebox isolation

`txt_reader`, `audio_player`, `sokoban_exe`, and `ErrorPopup` all reference `res://Themes/window_stylebox.tres`. `GameWindow._play_open_animation()` fades `embedded_border.modulate_color:a`.

If every window tweens the same resource, opening one app fades the frame of every other app using that resource. `GameWindow._setup_shared()` therefore duplicates `embedded_border` and `embedded_unfocused_border` and installs them as per-window theme overrides before any animation runs.

The existing size tween in the open animation triggers `_sub_window_update()`, so the faded border is redrawn while the window grows.

## Behavior changes for embedded apps

Embedded app windows ignore native-only flags and properties:

- `always_on_top`
- `unresizable`
- `sharp_corners`
- `extend_to_title`
- `nonclient_area`

Window dragging still works because `Window.start_drag()` routes to the embedder when the window is not native. `Viewport._window_start_drag()` owns the drag loop.

`DesktopWindow._keep_apps_inside_plz()` already clamps app positions inside the desktop, so embedding matches the existing movement rules.

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| App appears as a separate OS window | App was added to the root viewport, or `DesktopWindow.gui_embed_subwindows` is off | Parent the app under `DesktopWindow` and keep the property enabled |
| Black window frame instead of the stylebox | Native window with `transparent_bg` and per-pixel transparency disabled | Embed the window, or render the stylebox as a `Panel` inside a native borderless window and enable per-pixel transparency |
| No border at all | Window is `borderless = true` | Disable `borderless` or draw a custom background `Panel` |
| Opening one app fades other frames | Shared stylebox resource animated directly | Duplicate the stylebox per window in `_setup_shared()` |
| App cannot leave the desktop | Embedded subwindows are composited inside `DesktopWindow` | Expected behavior; native windows are required to leave it |

## Testing

- Run the game from the monitor and open the desktop. App windows must render inside `DesktopWindow`, not as separate OS windows.
- Open each app: file explorer, text reader, audio player, CTF, Sokoban, error popup, photo editor.
- Check focused and unfocused borders by clicking between two apps.
- Drag an app by its top bar.
- Open Sokoban with the open animation enabled and confirm other windows' frames do not fade.
- Confirm `DesktopWindow.is_embedding_subwindows()` returns `true` and the app's `is_embedded()` returns `true`.
- Godot 4.7.2 headless editor parse and game run complete without script errors.

## Related

- [001 — Flag System](001-flag-system.md)
- [002 — Icon Visibility](002-icon-visibility.md)
