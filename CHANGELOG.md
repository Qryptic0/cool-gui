# Changelog

All notable changes to **Cool GUI** are documented here.

## v3.14 (Fixes)
Scripts written for v3.13 keep working as they are.

**Fixed**
- **Loading a config** no longer stops halfway when a callback waits, or loops for as long as its toggle is on. The rest of the settings and the script used to wait for it forever.
- The side mouse buttons no longer switch things while you use another program, such as "back" in a browser.
- A toast that stays until it is clicked is no longer pushed away by newer ones.
- A loop that keeps failing reports the same error every 30 seconds, not many times a second.
- `addPlayerDropdown` with a flag: a saved player who is not in the server no longer turns into whoever has that place in the list.
- Auto-save no longer replaces a profile name while you type it.
- "Auto-Load on Run" saves the profile first when it was never saved, instead of only saying that it can't.
- Loading a config no longer shows a "Keybind Updated" message or changes the status line.
- A row that is removed while it waits for a key no longer takes the next key you press.
- `UI:track` and `UI:onUnload` clean up at once when the hub was closed while the script was still starting.
- `addons/serverhop.lua` always asks Roblox for a new server list. Before, every hop used the first list until Roblox was closed. It also skips servers it already tried, and the script it starts after a hop is the newest one.

**Faster**
- Connections that are over are forgotten, so a script that tracks something for every player or respawn no longer keeps growing.

**Clearer**
- New descriptions for the Configs and Window Actions rows.

## v3.13 (Settings Under Their Toggle & Key Combos)
Scripts written for v3.12 keep working as they are, and get key combos without a change.

**Added**
- **Settings under their toggle:** `UI:foldUnder(toggle, control, ...)` shows those rows only while the toggle is on, a bit to the right of it. A search result that is folded away opens by itself, and a pinned row always shows in Favorites. Toggles can be folded under toggles.
- **Key combos:** `Ctrl`, `Shift`, or `Alt` with any key or mouse button, wherever a toggle or keybind row takes a key. Hold the first key and press the second. Pressing and letting go of `Ctrl` alone still picks `Ctrl`.
- `Ctrl+F` goes before `F` in the same hub, so one press never does both. `F` still works while `Ctrl` is held if nothing uses the combo.
- `UI:combo("Ctrl", Enum.KeyCode.F)` for scripts that want to start with one.

A keybind row that only tells the script which key was picked (no `onPressed` or `onRelease`) still takes single keys only, because scripts expect a real key code there. `{ combo = true }` allows combos.

## v3.12 (Typing Past the Slider)
Scripts written for v3.11 keep working as they are.

**Added**
- `typeMin`, `typeMax`, and `typeStep` options for `addSlider`: double-clicking the number can then go further than the slider itself, or in finer steps. The value is saved like any other.

## v3.11 (Mouse Buttons as Keys)
Scripts written for v3.10 keep working as they are, and get this without a change.

**Added**
- **Mouse buttons as keys:** the middle button (`Mouse 3`) and the side buttons (`Mouse 4` is back, `Mouse 5` is forward) work wherever a key does: on toggles, keybind rows, hold keys, and the key that hides the window. They are saved like any other key.
- `UI.MouseKeys` with `Middle`, `Back`, and `Forward`, for scripts that want to start with one of them.

Roblox has no forward button, so the side buttons are read with the executor's `iskeydown`. Without that function, only the buttons Roblox reports itself can be used.

## v3.10 (Tab Icons, Key List, Home Page & Undo)
Scripts written for v3.9 keep working as they are.

**Added**
- **Tab icons:** `UI:addTab("Combat", cat, { icon = "sword" })` with 36 built-in line icons that follow the theme. An image id or a single character works too. `tab:setIcon()` changes it later.
- **Key list:** a small box over the game that shows every key in use and whether its toggle is on. It is off until the user turns it on in Settings, or the script passes `keyList = true`.
- **Home page:** `UI:addHomeTab({ discord = "...", news = { ... } })` shows the player, the game, FPS, ping, time in the server, an invite button, and what's new.
- **Undo** on the toast after Load, Reset, and Import. `UI:snapshotConfig()` gives scripts the same.
- **First-start tips:** one toast about hiding the window, searching, pinning, and toggle keys. `tips = false` turns it off.

**Fixed**
- Tabs always sit under their own category. They used to land under the last one when a script made all its categories first.

## v3.9 (Toggle Keys, Favorites & Activity Log)
Scripts written for v3.8 keep working as they are, and get all three without a change.

**Added**
- **A key on any toggle:** right-click it and press a key. A badge shows the key, `Escape` clears it, and it is remembered. Scripts can set a starting key with `{ key = Enum.KeyCode.F }`, and read or change it with `getKey()` / `setKey()`.
- **Favorites:** a star next to each title pins the row to a Favorites tab at the top of the sidebar. The tab shows the real row, not a copy. `UI:setRowPinned(control, bool)` does it from code.
- **Activity log:** every toast, and anything added with `UI:log(text, kind?)`, with the time it happened. It is in the settings preset (`log = false` leaves it out) or anywhere with `group:addLog()`. The last 100 lines are saved, so they are still there after a server hop.
- `toggleKeys`, `favorites`, and `saveLog` options to turn each one off, and `{ log = false }` to keep a toast out of the log.

## v3.8 (Hubs Side by Side, Disabled & Hidden Rows, Custom Rows)
Scripts written for v3.7 keep working as they are: no function was renamed or removed.

**Fixed**
- Starting one Cool GUI hub no longer closes every other one. Only a hub with the same `guiName` is replaced. Without a `guiName`, the `configFolder` is the name, so two scripts that set neither still replace each other.
- Open hubs stay out of each other's way: a click brings a window to the front, `Ctrl+K` and `/` search the window under the pointer (or the front one), and new windows, reopen pills, and toasts don't cover each other.

**Added**
- `setEnabled(bool)`, `isEnabled()`, and `setVisible(bool)` on the controls, plus `UI:setRowEnabled(control, bool)` and `UI:setRowVisible(control, bool)` for buttons and labels, and `group:setVisible(bool)`. Hidden rows leave the search results too.
- `group:addRow(title, desc?, width?, height?)`: the usual title and description, with an empty frame on the right for your own parts.

**Changed**
- `ScreenGui.Name` follows `configFolder` when a script sets no `guiName` (it was always `"CoolGUI"`).
- `getgenv()._CoolGUI_Teardown`, an undocumented internal, is gone. Use `UI:destroy()`.

## v3.7 (Full Audit: Fixes, Speed & Polish)
Scripts written for v3.6.1 keep working as they are: no function was renamed or removed.

**Fixed**
- `UI:setTheme()` now recolors all text. Titles, descriptions, headers, placeholders, header icons, and tab badges used to stay in the previous theme's colors. Custom text colors are still left alone.
- Picking a new key for a keybind no longer triggers that key as well (rebinding **Toggle UI Key** used to hide the window). Clicking anywhere else cancels, and a `hold` keybind is released when you alt-tab away.
- `autoSave` no longer loses a change made right before closing, and `UI:getFlag()` returns `false` for a toggle that is off (it returned `nil`).
- `addPlayerDropdown` no longer picks the wrong player when someone leaves while the list is open, and tells the script when the chosen player is gone.
- `step = 2.5` shows `2.5` instead of `3`, and `0.1` steps no longer give `0.30000000000000004`.
- Dropdowns, color picker, dialogs, toasts, reopen pill, and mini HUD follow the UI Scale and stay on screen.
- The `/` shortcut opens the search in games with a chat too, as long as the pointer is over the window. It always opened the chat instead.
- Keys are shown the way they are printed on the player's own keyboard. On a Danish one, for example, the search hint reads `-`.
- Clicking maximize quickly no longer leaves the window at an odd size. The window shrinks to fit a small screen and grows back.
- On touch screens a second finger no longer makes the window or a slider jump.
- The Theme, UI Scale, and Toggle Key rows follow `UI:setTheme` / `setScale` / `setToggleKey`, and Reset goes back to the script's own theme.
- Running a second hub fully closes the first one, `UI:confirm` and `UI:prompt` can't stack, the `/` shortcut never types itself into the search box, and `debug = true` prints a real traceback.
- Borders use each theme's own strength, and info banners no longer get a solid white border.
- Controls that a script destroys are let go of: they leave the search results, their keybinds stop, and their memory is freed.
- `addons/webhook.lua`: `:edit` keeps `?thread_id=...`, and after a rate limit both calls hold off until Discord allows the next message (at most a minute).

**Faster** *(large test hub of about 4,000 instances; times from a live Roblox client, counts from the offline tests)*

| | v3.6.1 | v3.7 |
| --- | --- | --- |
| Opening a 200-option dropdown | 13 ms | 1 ms |
| Opening it again | 16 ms | 0.2 ms |
| Repeating a search | 9 ms | 0.6 ms |
| Input listeners that are always on | 136 | 2 |
| New instances per search | 3,108 every time | 478 once, then 0 |
| New instances to open a 200-option dropdown | 1,000 every time | 60 once, then 0 |
| Slider callbacks while holding it still for 1 second | 61 | 1 |
| Tweens per theme switch | 749 | 256 |

**Look**
- Soft drop shadow, crisper chevrons and close icon, quieter version badge, clearer selected tab, more air between sidebar categories, and hover + pressed states on every button.
- Small muted text and accent buttons are now easy to read in every theme (at least 4.5:1 contrast).

**Added**
- Search results are ranked, and `↑` / `↓` / `Enter` work on them.
- `toggleKey = false` for no hotkey, `CoolGUI.Version` / `UI.Version`, toasts with `duration = math.huge`, `category.setExpanded(v)`, and custom themes that can change any color.
- `dropdown.setOptions` updates a list that is open, and empty lists say so.
- For custom frames: `UI:addStroke(obj, "Border")` follows the theme, `UI:onThemeChange(fn, owner)` cleans up after itself, `UI:registerSearchItem` accepts the tab from `UI:addTab`, and `UI:tween` returns the tween.

**Worth knowing when you update**
- Slider callbacks run when the value changes, not on every frame of a drag.
- Popups, toasts, the pill, and the HUD now sit in `UI.ScreenGui.PopupLayer`. This only matters if a script looks them up by hand.

**Project**
- CI now runs the library: `tests/run.sh` starts the example and uses every control, configs, themes, search, and the window outside Roblox. It would have caught the v3.6 crash. `tests/check_docs.sh` keeps versions and the API reference in step.
- Every doc is on v3.7 again, and `docs/API.md` covers the options and helpers that were missing.

## v3.6.1
- Fixed v3.6 crashing on start: the search bar used `makePillButton` before it was defined.

## v3.6 (Header Search Bar & Universal Cross-Tab Search Results)
- Moved the search bar into the empty top header bar (compact pill with vector magnifying-glass icon, `/` / `Ctrl+K` shortcut hint, and dynamic width) so dragging and double-clicking to maximize continue working effortlessly across the title, middle gap, and margins — plus **+42px more room** inside `ContentArea`.
- Added universal cross-tab search results overlay (`SearchResults`): multi-word AND matching & ranking across every tab and group, clickable `Tab • Group` result rows that clear search, switch tabs, auto-expand collapsed groups, scroll right to the control, and flash a brief accent highlight pulse.
- Exposed `UI:registerSearchItem(spec)` and `tab:registerSearchItem(spec)` so bridged hubs (like SPTS Utility) share the exact same native header search & jump list.
- Updated `example.lua` badge from `v3.1` → `v3.6` and `docs/AI_CHEATSHEET.md` tag references to `v3.6`.

## v3.5 (Full Code & Live Roblox Audit Fixes)
- Fixed `UI:saveConfig()` silently overwriting the user's clipboard on every save / auto-save (split `encodeConfig()` from `UI:exportConfig()`).
- Fixed `UI:setAutoLoad(true, missingProfile)` leaving `autoLoad = true` in `_meta.json` even when validation returned `false`.
- Closed the floating HSV color picker (`closeColorPicker`) on tab switch, scroll, hide, maximize, scale, drag/resize, confirm, and window reset; wrapped `cpState.onChange` in `safeCall`, cleared `cpDragMode` on close, and reverted invalid hex text on blur.
- Fixed flipped-up dropdowns (`openUp`) staying detached when search filtering shrinks their height, and fixed keyboard `↑`/`↓` auto-scroll index after filtering.
- Fixed slider inline editing rejecting values with the slider suffix (e.g. `85%`), aligned `addSettingsPreset` `UI Scale` max to `135%`, guarded `addPlayerDropdown` deferred refresh after unload, checked keybind conflicts on right-click reset, and pruned old `recentToasts` keys.
- Fixed `addons/webhook.lua` locking out retries for `minInterval` when URL is empty or the HTTP request fails.

## v3.4 (Center-Anchored Fullscreen Scaling & Slider Overhaul)
- Switched `Root.AnchorPoint` to `(0.5, 0.5)` and pinned maximized ("full screen") `Root.Position` to `UDim2.fromScale(0.5, 0.5)` so the UI stays mathematically dead-center at every scale (`75%–135%`), on viewport resize, and during open/maximize animations (with legacy top-left `_meta.json` migration via `anchor = "center"`).
- Updated `placeWindowAt`, `resizeWindowAt` (keeping top-left pinned while dragging the bottom-right grip), `clampToViewport`, `toggleMaximize`, `UI:setScale`, and `UI:resetWindow` to cancel overlapping tweens and apply `UI:setScale` cleanly in sync.
- Overhauled `addSlider` with a single `24px`-tall transparent hit area covering the full track + knob, `RenderStepped` mouse tracking via `GuiService:GetGuiInset()` (auto-releasing if mouse button is released outside the window), preview-only drag tinting, and commit-once `onRelease` firing only when the value actually changed.

## v3.3 (UI Scale & Fullscreen/Maximize Fix)
- Fixed `UI Scale` slider jumping/oscillating while dragging by adding `sOpts.onRelease` and applying `UI:setScale` once on release / Enter / right-click reset (eliminates feedback loop and per-frame disk writes).
- Fixed maximize ("full screen"), restore, resize, startup clamping, and `UI:resetWindow()` math when `uiScale ~= 1` so the window always stays accurately sized (~88% of viewport) and dead-center at any scale.
- Preserved window center when changing `UI Scale` and auto-recomputed maximized layout on viewport resize (e.g. `F11`).

## v3.1 (Wave 5 — Presets, Add-ons, Real Luau CI & Token Efficiency)
- Added one-line `tab:addSettingsPreset(opts)` (Theme, UI Scale, Toggle Key, optional Toast Preview, Window Actions, and Configs). Shrunk `example.lua` to `84` lines.
- Added ultra-compact **`docs/AI_CHEATSHEET.md`** (~40 lines) so AI agents spend ~90% fewer tokens than reading `library.lua`.
- Added optional standalone add-ons kept out of core `library.lua`: `addons/webhook.lua`, `addons/serverhop.lua`, and `addons/anti_afk.lua`.
- Upgraded `.github/workflows/check.yml` to run the real **`luau-compile`** parser across all `*.lua` and `addons/*.lua` files.
- Published pinned git tag & GitHub release `v3.1`.

## v3.0 (Wave 4 — Flagship Starter Pack)
- Added `docs/API.md` (token-friendly full API reference).
- Added `docs/PROMPT_GUIDE.md` (copy-paste prompts for new scripts & updates).
- Added `CHANGELOG.md` and `.github/workflows/check.yml` automated Lua static check on push/PR.
- Published pinned git tag & GitHub release `v3.0`.

## v2.5 (Wave 3 — Power Controls & Config v2)
- Added `addColorPicker` (floating HSV + hex overlay), `addNumberBox` (`- / +` stepper), `addProgressBar`, `addCopyRow`, `addBanner`, and live-synced `addPlayerDropdown`.
- Added `tab:setBadge(text, style)`, `UI:prompt(...)`, `UI:createMiniHud(...)`, and keybind conflict detection + Hold mode.
- Upgraded Config system to v2: schema versioning + `onMigrate`, debounced `autoSave`, `perPlace` scoping, clipboard `Export / Import`, and `UI:getFlag` / `UI:getFlags` / `UI:setFlag`.
- Added `ColorPanel` and `PromptCard` to the unified `Escape` priority stack.

## v2.4 (Wave 2 — Visual Perfection)
- Calibrated border, divider, muted-text, scrollbar, and semantic tint colors individually for each dark theme (`obsidian`, `void`, `carbon`, `midnight`, `slate`).
- Added 1px top-edge specular glass highlight, header hairline divider, concentric `RADIUS` / `FONT` design tokens, and subtle `0.45` scrollbars.
- Added `0.32s` delayed fade-in tooltips, keyboard navigation (`↑`/`↓`/`Enter`/`Esc`) and auto-scroll/empty states in dropdowns, toast deduplication + action buttons, and clickable `Clear search`.
- Added global `UI:setScale(0.75–1.35)` (saved in `_meta.json`), live `ViewportSize` re-clamping, touch-only hit-target bumps, and right-click reset on sliders & keybinds.

## v2.3 (Wave 1 — Core Foundation & Refactor)
- Refactored `library.lua` from `3,028` → `1,706` lines using `bindSurface`, `makeInputBox`, `makeChevron`, and `makeArmable`.
- Added safe mounting (`gethui` → `CoreGui` → `PlayerGui` + `protect_gui`), unified `Escape`/input router, `UI.Capabilities`, and lifecycle helpers (`UI:isAlive`, `UI:track`, `UI:loop`, `UI:onUnload`, `UI:safeCall`).
- Protected callbacks with `xpcall` and rate-limited error toasts.

## v2.2
- Added raw GitHub `?t=` cache-busting, saved floating pill position, `UI:confirm` modal, auto-search inside dropdowns with 8+ items, `addStatGrid`, live toast theme updates, and `Esc` search clear.

## v2.1
- Removed the sidebar left accent bar and replaced accent-color presets with 5 full-GUI dark/black themes (`obsidian`, `void`, `carbon`, `midnight`, `slate`).

## v2.0
- Split repo into `library.lua`, `example.lua`, and backwards-compatible `cool_gui.lua` wrapper.
- Added floating draggable reopen pill, built-in search bar, saved window pos/size, hover tooltips, two-click config delete, safe Auto-Load validation, and duplicate-flag warnings.

## v1.2
- Added built-in JSON Config Manager (`tab:addConfigGroup()`), `UI:toggle()`, `Backspace` keybind clear, and naming cleanups (`World -> Map`).

## v1.1
- Added `CoolGUI.new` API, glass toast notifications, bottom-right resize grip, `addKeybind`, `addButtonRow`, dynamic `dropdown:setOptions`, and status tones.

## v1.0
- Initial minimal Obsidian Dark Glass template extracted from `spts-testing`.
