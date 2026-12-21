# Cool GUI — API Reference (`v3.1`)

Quick reference for `library.lua` and optional `addons/`. *(AI agents: read the shorter [`AI_CHEATSHEET.md`](AI_CHEATSHEET.md) instead to save tokens!)*

## Loading

```lua
-- Latest main (cache-busted)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()

-- Pinned v3.1 release (never breaks when main updates)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.1/library.lua"))()
```

---

## `CoolGUI` Module

- `CoolGUI.Themes` — Table of the 5 dark theme presets.
- `CoolGUI.ThemeNames` — `{ "obsidian", "void", "carbon", "midnight", "slate" }`.
- `CoolGUI.new(opts?) -> UI`

### `CoolGUI.new(opts)` Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `string` | `"Cool GUI"` | Header title & floating pill text |
| `subtitle` | `string` | `"Template"` | Header subtitle prefix |
| `version` | `string` | `"v3.0"` | Version badge in header |
| `glyph` | `string` | `"C"` | Left-side brand glyph character |
| `guiName` | `string` | `"CoolGUI"` | `ScreenGui.Name` |
| `configFolder` | `string` | `guiName` | Folder name for JSON configs & `_meta.json` |
| `configVersion` | `number` | `1` | Schema version stored as `_version` |
| `perPlace` | `boolean` | `false` | Appends `/<game.PlaceId>` to `configFolder` |
| `autoSave` | `boolean` | `false` | Debounced `1.5s` save on flagged control changes |
| `onMigrate` | `function(data, oldVer) -> table` | `nil` | Runs on config load when `_version ~= configVersion` |
| `theme` | `string` | `"obsidian"` | `obsidian` \| `void` \| `carbon` \| `midnight` \| `slate` |
| `scale` | `number` | `1` | Global `UIScale` (`0.75`–`1.35`) |
| `toggleKey` | `Enum.KeyCode?` | `RightShift` | Show/hide hotkey (`nil` disables hotkey) |
| `width`, `height` | `number` | `684`, `512` | Initial window size (clamped to viewport) |
| `minWidth`, `minHeight` | `number` | `540`, `360` | Minimum resize size |
| `status` | `string` | `"Ready"` | Initial sidebar footer pill text |
| `mount` | `string` | `"auto"` | `"auto"` (`gethui` → `CoreGui` → `PlayerGui`), `"gethui"`, `"coregui"`, or `"playergui"` |
| `search` | `boolean` | `true` | Built-in search bar at top of content area |
| `floatingToggle` | `boolean` | `true` | Draggable reopen pill while hidden |
| `saveWindow` | `boolean` | `true` | Persists window rect, pill pos, scale & theme in `_meta.json` |
| `notifyErrors` | `boolean` | `true` | Shows rate-limited danger toasts when callbacks throw |

---

## `UI` Methods & Properties

### Properties
- `UI.ScreenGui` — Mounted `ScreenGui` instance
- `UI.Theme` — Live color token table (mutated in-place on `setTheme`)
- `UI.MountTarget` — `"gethui"`, `"CoreGui"`, `"PlayerGui"`, or `"Fallback"`
- `UI.Capabilities` — `{ files, writefile, readfile, listfiles, delfile, clipboard, http, gethui, protect, touch }`

### Lifecycle & Safety
- `UI:isAlive() -> boolean`
- `UI:track(connection) -> connection` — Auto-disconnects on unload
- `UI:loop(interval, fn) -> { stop(), running() }` — Safe `task.spawn` loop; stops on unload or if `fn(dt)` returns `false`
- `UI:onUnload(fn)` — Runs cleanup callback on Close, re-execute, or `UI:destroy()`
- `UI:safeCall(label, fn, ...) -> ok, res`

### Window, Modals & Feedback
- `UI:setVisible(show)` / `UI:toggle()`
- `UI:setTheme(name) -> boolean` / `UI:getTheme() -> string`
- `UI:setScale(scale) -> number` / `UI:getScale() -> number`
- `UI:setToggleKey(keyCode)` / `UI:getToggleKey() -> keyCode?`
- `UI:setStatus(text, tone?)` — `tone`: `"default"` \| `"success"` \| `"warning"` \| `"danger"`
- `UI:resetWindow()` — Re-centers window and resets floating pill position
- `UI:notify(title, message?, kind?, duration?, opts?)` — `kind`: `"info"` \| `"success"` \| `"warning"` \| `"danger"`; `opts`: `{ actionText, onAction }`
- `UI:confirm(title, message, onConfirm, opts?)` — `opts`: `{ confirmText, cancelText, style }`
- `UI:prompt(title, placeholder, onSubmit, opts?)` — `opts`: `{ message, defaultText, confirmText, cancelText, style }`
- `UI:createMiniHud(items, opts?) -> { frame, set(id, val, color?), setMany(map), setVisible(bool) }`
- `UI:destroy()`

### Config v2
- `UI:registerFlag(flag, getter, setter, defaultVal)`
- `UI:getFlag(flag) -> any` / `UI:getFlags() -> table` / `UI:setFlag(flag, val) -> boolean`
- `UI:getConfigFolder() -> string`
- `UI:listConfigs() -> { string }`
- `UI:saveConfig(name?) -> ok, profileOrErr`
- `UI:loadConfig(name?) -> ok, profileOrErr`
- `UI:deleteConfig(name?) -> ok, profileOrErr`
- `UI:resetConfig()`
- `UI:exportConfig() -> ok, jsonOrErr` *(auto-copies if clipboard exists)*
- `UI:importConfig(jsonStr) -> ok, msgOrErr`
- `UI:setAutoSave(enabled) -> boolean`
- `UI:setAutoLoad(enabled, profileName?) -> ok, err?`
- `UI:applyAutoLoad() -> ok, profileOrNil` *(call once at end of script)*

---

## Navigation & Groups

- `local cat = UI:addCategory(title)`
- `local tab = UI:addTab(name, cat?)`
  - `tab:select()`
  - `tab:setBadge(text, style?)` — `style`: `"default"` \| `"accent"` \| `"success"` \| `"warning"` \| `"danger"` (`""` hides)
  - `tab:addGroup(title?, defaultExpanded?) -> group`
  - `tab:addConfigGroup(title?, defaultExpanded?) -> group` *(drop-in Profile / Save / Load / Two-click Del / Confirmed Reset / Export / Import / Auto-Load card)*
  - `tab:addSettingsPreset(opts?) -> { interfaceGroup, configGroup, themeDropdown, scaleSlider, toggleKeybind }` — `opts`: `{ title?, configTitle?, toastPreview?, configs?, onTheme? }`

---

## Optional Add-ons (`addons/`)

Loaded separately so `library.lua` stays lean:
- **`addons/webhook.lua`** — `Webhook.new(url, { minInterval, username }):send(title, desc, fields, { kind, waitForId, footer })` / `:edit(msgId, ...)` / `:setUrl(url)`
- **`addons/serverhop.lua`** — `ServerHop.hop({ maxPlayers, sort, excludeCurrent, placeId, autoExecUrl })` / `ServerHop.rejoin({ autoExecUrl })`
- **`addons/anti_afk.lua`** — `AntiAFK.enable(UI)` (auto-tracks via `UI:track`)

---

## Group Controls

All flagged controls accept an optional `flag` string to auto-enroll in Save / Load / Reset / Auto-Save.

| Method | Returns |
| --- | --- |
| `group:setExpanded(bool)` | — |
| `group:addToggle(title, desc?, default, onChanged?, flag?)` | `{ row, get(), set(v), setAndApply(v) }` |
| `group:addButton(title, desc?, btnText, onClick?, style?)` | `TextButton, UIStroke, setStyle(s)` |
| `group:addButtonRow(title, desc?, buttons)` | `{ TextButton... }` — each spec: `{ text, style?, width?, callback?, onCreated? }` |
| `group:addDropdown(title, desc?, options, defaultIdx?, onChanged?, flag?)` | `{ button, get(), set(idx), setOptions(list, idx?) }` *(8+ items auto-filter + `↑`/`↓`/`Enter`)* |
| `group:addMultiDropdown(title, desc?, options, defaultSel?, onChanged?, flag?)` | `{ button, get() }` |
| `group:addSlider(title, desc?, min, max, default, onChanged?, opts?)` | `{ get(), set(v) }` — `opts`: `{ step, suffix, flag }` *(double-click to type, right-click to reset)* |
| `group:addNumberBox(title, desc?, min, max, default, onChanged?, opts?)` | `{ get(), set(v), box }` — `opts`: `{ step, flag }` |
| `group:addColorPicker(title, desc?, defaultColor3, onChanged?, flag?)` | `{ button, get(), set(color3) }` *(saves `#RRGGBB`)* |
| `group:addInput(title, desc?, placeholder?, defaultText?, onSubmit?, flag?)` | `{ box, get(), set(text) }` |
| `group:addKeybind(title, desc?, defaultKeyCode?, onChanged?, onPressed?, flag?, opts?)` | `{ button, get(), set(kc) }` — `opts`: `{ mode = "hold", onRelease = fn }` |
| `group:addPlayerDropdown(title, desc?, opts?, onChanged?, flag?)` | same as `addDropdown` — `opts`: `{ excludeSelf, includeNone, displayFormat }` |
| `group:addProgressBar(title, desc?, defaultPct?, opts?)` | `{ set(pct, label?), get(), frame }` — `opts`: `{ normalized, color }` |
| `group:addStatGrid(items, cols?)` | `{ frame, set(id, val, color?), setMany(map) }` — `cols`: `1`–`3` |
| `group:addCopyRow(title, desc?, valueOrFn, btnText?)` | `TextButton` |
| `group:addBanner(text, kind?)` | `TextLabel` — `kind`: `"info"` \| `"success"` \| `"warning"` \| `"danger"` |
| `group:addLabel(text, color?)` | `TextLabel` |
