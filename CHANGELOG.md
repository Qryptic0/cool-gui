# Changelog

All notable changes to **Cool GUI** are documented here.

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
