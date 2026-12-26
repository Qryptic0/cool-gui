# Cool GUI — API Reference (`v3.14`)

Quick reference for `library.lua` and optional `addons/`. *(AI agents: read the shorter [`AI_CHEATSHEET.md`](AI_CHEATSHEET.md) instead to save tokens!)*

## Loading

```lua
-- Latest main (cache-busted)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()

-- Pinned v3.14 release (never breaks when main updates)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.14/library.lua"))()
```

---

## `CoolGUI` Module

- `CoolGUI.Version` — Library version, e.g. `"v3.14"`.
- `CoolGUI.Themes` — Table of the 5 dark theme presets.
- `CoolGUI.ThemeNames` — `{ "obsidian", "void", "carbon", "midnight", "slate" }`, in the order the Settings dropdown shows them.
- `CoolGUI.new(opts?) -> UI`

**Your own theme:** add a preset before `CoolGUI.new`. Any color you leave out comes from `obsidian` (see [Theme Colors](#theme-colors)).

```lua
CoolGUI.Themes.ocean = { GroupBg = Color3.fromRGB(18, 32, 40), Accent = Color3.fromRGB(0, 170, 170) }
table.insert(CoolGUI.ThemeNames, "ocean") -- also list it in the Settings tab
```

### `CoolGUI.new(opts)` Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `string` | `"Cool GUI"` | Header title & floating pill text |
| `subtitle` | `string` | `"Template"` | Header subtitle prefix |
| `version` | `string` | Library version | Version badge in header |
| `glyph` | `string` | `"C"` | Left-side brand glyph character |
| `guiName` | `string` | `configFolder`, else `"CoolGUI"` | `ScreenGui.Name`, and the hub's identity: starting a hub closes the one with the same name, and hubs with other names stay open beside it |
| `configFolder` | `string` | `guiName`, else `"CoolGUI"` | Folder name for JSON configs & `_meta.json` |
| `configVersion` | `number` | `1` | Schema version stored as `_version` |
| `perPlace` | `boolean` | `false` | Appends `/<game.PlaceId>` to `configFolder` |
| `autoSave` | `boolean` | `false` | Debounced `1.5s` save on flagged control changes |
| `onMigrate` | `function(data, oldVer) -> table` | `nil` | Runs on config load when `_version ~= configVersion` |
| `theme` | `string` | `"obsidian"` | `obsidian` \| `void` \| `carbon` \| `midnight` \| `slate` |
| `scale` | `number` | `1` | Global `UIScale` (`0.75`–`1.35`) |
| `toggleKey` | `Enum.KeyCode` \| `false` | `RightShift` | Show/hide hotkey (`false` = no hotkey) |
| `width`, `height` | `number` | `684`, `512` | Initial window size (shrinks to fit a small screen, grows back on a bigger one) |
| `minWidth`, `minHeight` | `number` | `540`, `360` | Minimum resize size |
| `status` | `string` | `"Ready"` | Initial sidebar footer pill text |
| `mount` | `string` | `"auto"` | `"auto"` (`gethui` → `CoreGui` → `PlayerGui`), `"gethui"`, `"coregui"`, or `"playergui"` |
| `search` | `boolean` | `true` | Search bar in the header covering every tab. `Ctrl+K` opens it, and so does `/` while the pointer is over the window (elsewhere `/` opens the chat) |
| `floatingToggle` | `boolean` | `true` | Draggable reopen pill while hidden |
| `saveWindow` | `boolean` | `true` | Persists window rect, pill pos, scale & theme in `_meta.json` |
| `keyList` | `boolean` | `false` | Starts with the key list shown over the game; the user's own choice in Settings replaces it |
| `tips` | `boolean` | `true` | A short "Good to Know" toast on the first start. It returns on the next two starts unless "Got it" is clicked |
| `toggleKeys` | `boolean` | `true` | Right-clicking a toggle gives it a key |
| `favorites` | `boolean` | `true` | A star next to each title pins the row to a Favorites tab |
| `saveLog` | `boolean` | `true` | Keeps the activity log in `_log.txt` in the config folder, so it survives a server hop |
| `notifyErrors` | `boolean` | `true` | Shows rate-limited danger toasts when callbacks throw |
| `debug` | `boolean` | `false` | Adds a full traceback to the console warning when a callback throws |

---

## `UI` Methods & Properties

### Properties
- `UI.Version` — Library version, e.g. `"v3.14"`
- `UI.ScreenGui` — Mounted `ScreenGui` instance
- `UI.Root` — The window's outer `Frame`
- `UI.Theme` — Live color table (see [Theme Colors](#theme-colors)); updated in place by `setTheme`
- `UI.MountTarget` — `"gethui"`, `"CoreGui"`, `"PlayerGui"`, or `"Fallback"`
- `UI.Capabilities` — `{ files, writefile, readfile, listfiles, delfile, clipboard, http, gethui, protect, touch }`

### Lifecycle & Safety
- `UI:isAlive() -> boolean`
- `UI:track(connection) -> connection` — Auto-disconnects on unload, or at once when the hub is already closed
- `UI:loop(interval, fn) -> { stop(), running() }` — Safe `task.spawn` loop; stops on unload or if `fn(dt)` returns `false`
- `UI:onUnload(fn)` — Runs cleanup callback on Close, re-execute, or `UI:destroy()`; at once when the hub is already closed
- `UI:safeCall(label, fn, ...) -> ok, res`

### Window, Modals & Feedback
- `UI:setVisible(show)` / `UI:toggle()`
- `UI:setTheme(name) -> boolean` / `UI:getTheme() -> string` — returns `false` and changes nothing if the theme doesn't exist
- `UI:setScale(scale) -> number` / `UI:getScale() -> number`
- `UI:setToggleKey(keyCode | false)` / `UI:getToggleKey() -> keyCode?`
- `UI:setStatus(text, tone?)` — `tone`: `"default"` \| `"success"` \| `"warning"` \| `"danger"`
- `UI:setKeyList(bool)` / `UI:isKeyListShown() -> boolean` — A small box over the game with every key in use and whether its toggle is on. It can be dragged, stays when the window is hidden, and has a switch in the settings preset
- `UI:resetWindow()` — Back to the starting size, centered, and resets the positions of the floating pill and the key list
- `UI:notify(title, message?, kind?, duration?, opts?)` — `kind`: `"info"` \| `"success"` \| `"warning"` \| `"danger"`; `duration`: seconds, `3.5` by default, `math.huge` stays until clicked, also when newer toasts need room; `opts`: `{ actionText, onAction, log }`; every toast is also added to the activity log unless `log = false`
- `UI:log(text, kind?)` / `UI:clearLog()` — Adds a line to the activity log without a toast *(the last 100 are kept; repeats are counted)*
- `UI:confirm(title, message, onConfirm, opts?)` — `opts`: `{ confirmText, cancelText, style }` *(one dialog at a time: a new one replaces the open one)*
- `UI:prompt(title, placeholder, onSubmit, opts?)` — `opts`: `{ message, defaultText, confirmText, cancelText, style }`
- `UI:createMiniHud(items, opts?) -> { frame, set(id, val, color?), setMany(map), setVisible(bool) }` — `items`: `{ { id, label, value?, color? }, ... }`; `opts`: `{ position = UDim2, visible = true }`; drag it anywhere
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
- `UI:snapshotConfig() -> restore()` — Remembers every flagged setting; the function it returns puts them back *(the Load, Reset, and Import buttons use it for their Undo)*
- `UI:exportConfig() -> ok, jsonOrErr` *(auto-copies if clipboard exists)*
- `UI:importConfig(jsonStr) -> ok, msgOrErr` — Runs each callback in a thread of its own, so one that waits or loops doesn't hold up the rest
- `UI:setAutoSave(enabled) -> boolean`
- `UI:setAutoLoad(enabled, profileName?) -> ok, err?`
- `UI:applyAutoLoad() -> ok, profileOrNil` *(call once at end of script)*

---

## Navigation & Groups

- `local cat = UI:addCategory(title)`
  - `cat.setExpanded(bool)`
- `UI:addHomeTab(opts?) -> tab` — A ready-made first page: the player's avatar and name, the game, FPS, ping, and time in this server. `opts`: `{ title?, icon?, discord?, news?, newsTitle? }`; `discord` adds a Copy Invite button, `news` (a string or a list) adds a What's New card. Call it before the other tabs to start on it
- `local tab = UI:addTab(name, cat?, opts?)` — `opts`: `{ icon }`
- `tab:setIcon(icon)` — `nil` removes it
- **Icons:** a name from the list below *(also in `CoolGUI.Icons`)*, a Roblox image (`"rbxassetid://..."` or the number), or a single character. Home and Favorites show theirs once one of your tabs has an icon.
  `bag`, `bell`, `bolt`, `box`, `chart`, `clock`, `code`, `coin`, `dumbbell`, `eye`, `flag`, `folder`, `gear`, `gift`, `globe`, `grid`, `heart`, `home`, `info`, `key`, `list`, `lock`, `map`, `pin`, `play`, `search`, `server`, `shield`, `sliders`, `star`, `sword`, `swords`, `target`, `trophy`, `user`, `users`
  - `tab:select()`
  - `tab:setBadge(text, style?)` — `style`: `"default"` \| `"accent"` \| `"success"` \| `"warning"` \| `"danger"` (`""` as text hides it)
  - `tab:addGroup(title?, defaultExpanded?) -> group`
  - `tab:addConfigGroup(title?, defaultExpanded?) -> group` *(drop-in Profile / Save / Load / Two-click Del / Confirmed Reset / Export / Import / Auto-Load card)*
  - `tab:addSettingsPreset(opts?) -> { interfaceGroup, configGroup, logGroup, themeDropdown, scaleSlider, toggleKeybind }` — `opts`: `{ title?, configTitle?, toastPreview?, configs?, log?, onTheme? }`; adds a collapsed Activity card too unless `log = false`
  - `tab:registerSearchItem(spec)` — same as `UI:registerSearchItem`, with this tab filled in
  - `tab.frame` / `group.frame` — the real instances, for adding your own next to the built-in rows

---

## Optional Add-ons (`addons/`)

Loaded separately so `library.lua` stays lean:
- **`addons/webhook.lua`** — `Webhook.new(url, { minInterval, username }):send(title, desc, fields, { kind, waitForId, footer }) -> ok, idOrErr` / `:edit(msgId, ...)` / `:setUrl(url)` *(a `?thread_id=` in the URL is kept; after a rate limit both return `false, "Rate limited."` until Discord allows the next message, at most a minute)*
- **`addons/serverhop.lua`** — `ServerHop.hop({ maxPlayers, sort, excludeCurrent, placeId, autoExecUrl })` / `ServerHop.rejoin({ autoExecUrl })`
- **`addons/anti_afk.lua`** — `AntiAFK.enable(UI)` (auto-tracks via `UI:track`)

---

## Group Controls

All flagged controls accept an optional `flag` string to auto-enroll in Save / Load / Reset / Auto-Save. `set(...)` only updates the control; `UI:setFlag(flag, v)` also runs the callback.

| Method | Returns |
| --- | --- |
| `group:setExpanded(bool)` | — |
| `group:setVisible(bool)` | — *(hides or shows the whole card)* |
| `group:addToggle(title, desc?, default, onChanged?, flag?, opts?)` | `{ row, get(), set(v), setAndApply(v), getKey(), setKey(kc) }` — `opts`: `{ key }`, a starting key *(users change it by right-clicking the toggle)* |
| `group:addButton(title, desc?, btnText, onClick?, style?)` | `TextButton, UIStroke, setStyle(s)` |
| `group:addButtonRow(title, desc?, buttons)` | `{ TextButton... }` — each spec: `{ text, style?, width?, callback?, onCreated? }` |
| `group:addDropdown(title, desc?, options, defaultIdx?, onChanged?, flag?)` | `{ button, get(), set(idx), setOptions(list, idx?) }` *(8+ items auto-filter + `↑`/`↓`/`Enter`)* |
| `group:addMultiDropdown(title, desc?, options, defaultSel?, onChanged?, flag?)` | `{ button, get() }` |
| `group:addSlider(title, desc?, min, max, default, onChanged?, opts?)` | `{ get(), set(v) }` — `opts`: `{ step, suffix, flag, onRelease, typeMin, typeMax, typeStep }` *(double-click to type, right-click to reset; `onRelease(v)` runs once when the drag ends; the `type...` options let typing, `set`, and configs go past the ends of the slider, or in finer steps)* |
| `group:addNumberBox(title, desc?, min?, max?, default, onChanged?, opts?)` | `{ get(), set(v), box }` — `opts`: `{ step, flag }`; `min` / `max` can be `nil` |
| `group:addColorPicker(title, desc?, defaultColor3, onChanged?, flag?)` | `{ button, get(), set(color3) }` *(saves `#RRGGBB`)* |
| `group:addInput(title, desc?, placeholder?, defaultText?, onSubmit?, flag?)` | `{ box, get(), set(text) }` |
| `group:addKeybind(title, desc?, defaultKeyCode?, onChanged?, onPressed?, flag?, opts?)` | `{ button, get(), set(kc) }` — `opts`: `{ mode = "hold", onRelease = fn, isToggleKey, combo }` *(set `isToggleKey = true` on a row that changes `UI:setToggleKey`, so it doesn't warn about itself)* |
| `group:addPlayerDropdown(title, desc?, opts?, onChanged?, flag?)` | same as `addDropdown` — `opts`: `{ excludeSelf, includeNone, displayFormat }`, `displayFormat`: `"both"` \| `"name"` \| `"display"`; `onChanged(player?, option, idx)` also runs when the chosen player leaves |
| `group:addProgressBar(title, desc?, defaultPct?, opts?)` | `{ set(pct, label?), get(), frame }` — `opts`: `{ normalized, color }` |
| `group:addStatGrid(items, cols?)` | `{ frame, set(id, val, color?), setMany(map) }` — `cols`: `1`–`3` |
| `group:addCopyRow(title, desc?, valueOrFn, btnText?)` | `TextButton` |
| `group:addBanner(text, kind?)` | `TextLabel` — `kind`: `"info"` \| `"success"` \| `"warning"` \| `"danger"` |
| `group:addLabel(text, color?)` | `TextLabel` |
| `group:addLog(opts?)` | `{ frame, add(text, kind?), clear() }` — the activity log with Copy and Clear; `opts`: `{ title, height }` |
| `group:addRow(title, desc?, width?, height?)` | `{ row, content }` — a row with an empty `content` frame on the right (`144` × `30` by default) for your own parts; the row grows with `height` |

### Toggle Keys & Favorites

Both work without any code, and are remembered per user in `_meta.json`, not in config profiles.

- **Toggle keys:** right-click a toggle and press a key, or the middle or a side mouse button. `Escape` or `Backspace` clears it. While the window is hidden, a short toast says what the key did. A key set with `opts.key` or `setKey` is not saved; the user's own choice wins at the next start.
- **Favorites:** the star next to a title pins the row. The Favorites tab appears with the first pin. It shows the real row while it is open and gives it back afterwards, so `row.Parent` changes meanwhile.
- `UI:setRowPinned(control, bool) -> boolean` — pins a row from code; `false` if it can't be pinned (labels, banners, stat grids, logs)
- Rows are remembered by tab, group, and title, so renaming one forgets its key and pin.

### Key Combos

Hold `Ctrl`, `Shift`, or `Alt` and press another key when a control asks for one. Left and right count as the same key. In code:

```lua
group:addToggle("Fly", "", false, setFly, "fly", { key = UI:combo("Ctrl", Enum.KeyCode.F) }) -- "Ctrl", "Shift" or "Alt"
```

- `Ctrl+F` goes before `F` in the same hub. `F` still works while `Ctrl` is held if nothing uses the combo.
- A hold key is let go when either of the two keys is.
- Callbacks get a table with `Name` (`"Ctrl+F"`), `Modifier`, and `Key` instead of an `Enum.KeyCode`. That's why keybind rows without `onPressed` or `onRelease` take single keys only; `{ combo = true }` or `{ combo = false }` in their `opts` decides it yourself.

### Mouse Buttons as Keys

Every place that takes a key also takes the middle button (`Mouse 3`), back (`Mouse 4`), and forward (`Mouse 5`). Users press the button when asked for a key. In code, use `UI.MouseKeys.Middle`, `UI.MouseKeys.Back`, and `UI.MouseKeys.Forward` like an `Enum.KeyCode`:

```lua
group:addToggle("Fly", "", false, setFly, "fly", { key = UI.MouseKeys.Back })
```

- The side buttons need an executor with `iskeydown`. Without it, forward never fires, and back only if Roblox reports it.
- Callbacks get an `Enum.KeyCode`, except for forward: Roblox has no key code for it, so that one is a table with the same `Name` and `Value` fields. Compare keys with `==` or by `.Name`.
- The left and right buttons can't be used, because they work the window and the game.

### Settings Under Their Toggle

```lua
local fly = g:addToggle("Fly", nil, false, setFly, "fly")
local speed = g:addSlider("Fly Speed", nil, 10, 300, 60, setFlySpeed, { flag = "flySpeed" })
UI:foldUnder(fly, speed) -- only shows while Fly is on
```

- `UI:foldUnder(toggle, control, ...) -> boolean`: takes anything an `add...` function returned. Add the rows right below the toggle, because they keep their place.
- It works next to `setVisible`: a row you hid stays hidden. Hiding the toggle hides what is under it.
- Search finds folded rows and opens them. A pinned row always shows in Favorites.
- Leave rows out that someone has to set *before* switching the toggle on.

### Turning Rows Off or Hiding Them

Every control that returns a table also has `setEnabled(bool)`, `isEnabled()`, and `setVisible(bool)` (`addStatGrid` has only `setVisible`). For controls that return a button or label, use the `UI` functions. They accept anything an `add...` function returned.

```lua
local health = g:addSlider("Escape Health", "Leaves the fight below this.", 0, 100, 30, nil, { suffix = "%" })
health.setEnabled(false)
g:addToggle("Auto Farm", nil, false, function(on) health.setEnabled(on) end)

local btn = g:addButton("Teleport", nil, "Go", teleport)
UI:setRowEnabled(btn, false)
UI:setRowVisible(btn, false)
```

- `UI:setRowEnabled(control, bool) -> boolean` / `UI:setRowVisible(control, bool) -> boolean` — `false` if there is no such row, or if it has nothing to turn off (labels, banners, stat grids)
- A disabled row is dimmed and ignores clicks and its key. Code, `UI:setFlag`, and configs can still change its value.
- A hidden row also leaves the search results, but a hidden keybind keeps working.
- For `addButtonRow`, the whole row is turned off or hidden, not one button.

---

## Building Your Own Parts

For hubs that add custom frames but want them to look, search, and re-theme like the rest.

| Method | What it does |
| --- | --- |
| `UI:registerSearchItem(spec)` | Makes your own row findable in the header search. `spec`: `{ title, desc?, group?, obj?, tab?, tabName?, page?, expand?, passive? }`. Picking the result opens `tab` (from `UI:addTab`), calls `expand()`, and scrolls to `obj`; `passive = true` ranks it below real controls |
| `UI:openDropdown(anchorBtn, options, isSelected(i, opt), onSelect(i, opt), minWidth?, multi?)` | Opens the shared dropdown list under a button (calling it again for the same button closes it) |
| `UI:closeDropdown()` | Closes it |
| `UI:makePillButton(parent, size, pos, text, style?, onClick?) -> button, stroke, setStyle(s)` | Same button the rows use |
| `UI:makeDropdownPill(parent, size, pos, text, onClick?) -> button` | Same, with the `⌃⌄` arrows |
| `UI:bindSurface(obj, prop, colorName, alphaName?, fadeTime?)` | Keeps a color on the current theme, e.g. `UI:bindSurface(frame, "BackgroundColor3", "GroupBg")` |
| `UI:onThemeChange(fn, owner?)` | Runs `fn()` after every theme switch; forgotten once the `owner` instance is destroyed |
| `UI:addStroke(obj, color?, thickness?, transparency?) -> UIStroke` | `color`: `"Border"` or `"BorderSoft"` follows the theme, a `Color3` stays fixed |
| `UI:addCorner(obj, radius?) -> UICorner` | — |
| `UI:addPad(obj, top?, right?, bottom?, left?) -> UIPadding` | — |
| `UI:tween(obj, props, seconds?) -> Tween` | The library's standard easing |

Text needs no binding: any label using `UI.Theme.TextPrimary`, `TextSecondary`, or `TextMuted` is recolored for you, and other colors are left alone.

### Theme Colors

`ShellBg` `PanelBg` `GroupBg` `RowHover` `PillBg` `InputBg` `ScrollBar` · `Border` `BorderSoft` `Divider` · `TextPrimary` `TextSecondary` `TextMuted` · `ToggleOn` `ToggleOff` `KnobColor` · `Accent` `AccentFill` `AccentBorder` · `SuccessTintBg` `SuccessTintBorder` `SuccessText` · `WarningTintBg` `WarningTintBorder` `WarningText` · `Danger` `DangerTintBg` `DangerTintBorder` `DangerText`

Transparency: `ShellAlpha` `BorderAlpha` `BorderSoftAlpha` `DividerAlpha`
