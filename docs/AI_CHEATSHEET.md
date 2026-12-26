# Cool GUI v3.14 — AI Cheatsheet (Read This Only)

Load:
```lua
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.14/library.lua"))()
local UI = CoolGUI.new({ title="Name", subtitle="Hub", version="v1.0", glyph="N", theme="obsidian", configFolder="GameName", perPlace=false, autoSave=false, toggleKey=Enum.KeyCode.RightShift }) -- toggleKey=false: no hotkey; configFolder (or guiName) must be unique per script: a hub with the same name gets replaced, others stay open
```
Themes: `obsidian | void | carbon | midnight | slate`
Styles/kinds: `default | accent | success | warning | danger` (toasts use `info` instead of `accent`)

Nav:
```lua
UI:addHomeTab({ discord = "https://discord.gg/...", news = { "..." } }) -- optional first page: avatar, FPS, ping, server time
local tab = UI:addTab("General", UI:addCategory("Main"), { icon = "sliders" }) -- repeat for World / Misc
tab:setBadge("ON", "success") -- "" clears
local g = tab:addGroup("Section", true) -- false = collapsed
tab:addSettingsPreset({ toastPreview=false, configs=true, onTheme=fn }) -- Theme + Scale + Keybind + Window Actions + Configs
tab:addConfigGroup("Configs", true) -- standalone Config v2 card
```

Controls (optional last `flag` string enables Save/Load/Reset/AutoSave; `set` never runs the callback, `UI:setFlag` does):
- `g:addToggle(title, desc, default, fn(on), flag, { key=KeyCode })` -> `{ get, set, setAndApply, getKey, setKey, row }` *(users can right-click any toggle to give it a key, so don't add a separate keybind row for toggles; the middle and side mouse buttons work as keys too, in code `UI.MouseKeys.Middle/Back/Forward`, and so do combos: `UI:combo("Ctrl", KeyCode)`)*
- `g:addButton(title, desc, text, fn(), style)` -> `btn, stroke, setStyle`
- `g:addButtonRow(title, desc, { { text, style, width?, callback, onCreated? } })`
- `g:addDropdown(title, desc, opts, idx, fn(opt,i), flag)` -> `{ get, set, setOptions, button }` *(8+ items auto-filter)*
- `g:addMultiDropdown(title, desc, opts, defaultSel, fn(list), flag)` -> `{ get, button }`
- `g:addSlider(title, desc, min, max, def, fn(v), { step=1, suffix="", flag, onRelease=fn(v), typeMin, typeMax, typeStep=1 })` -> `{ get, set }` *(double-clicking the number lets users type; `typeMin`/`typeMax` allow values past the slider's ends)*
- `g:addNumberBox(title, desc, min, max, def, fn(v), { step=1, flag })` -> `{ get, set, box }`
- `g:addColorPicker(title, desc, Color3, fn(col), flag)` -> `{ get, set, button }` *(`#RRGGBB`)*
- `g:addInput(title, desc, placeholder, def, fn(txt,enter), flag)` -> `{ get, set, box }`
- `g:addKeybind(title, desc, KeyCode, fn(kc), onPress, flag, { mode="hold", onRelease })` -> `{ get, set, button }`
- `g:addPlayerDropdown(title, desc, { excludeSelf, includeNone, displayFormat }, fn(plr,opt,i), flag)` *(`plr` is `nil` for None)*
- `g:addProgressBar(title, desc, pct, { normalized, color })` -> `{ set(pct,label?), get, frame }`
- `g:addStatGrid({ { id, label, value, color? } }, cols)` -> `{ set(id,val,col?), setMany(map), frame }`
- `g:addCopyRow(title, desc, strOrFn, btnText)`
- `g:addBanner(text, kind)` / `g:addLabel(text, color)`
- `g:addLog({ height=200 })` *(activity log; `addSettingsPreset` already adds one)*
- `g:addRow(title, desc, width=144, height=30)` -> `{ content, row }` *(custom row: parent your own parts to `content`)*
- Grey out / hide: `ctl.setEnabled(b)`, `ctl.setVisible(b)`, `ctl.isEnabled()` on every returned table; for buttons and labels `UI:setRowEnabled(btn, b)` / `UI:setRowVisible(btn, b)`; whole card `g:setVisible(b)`
- Settings of a toggle: `UI:foldUnder(toggle, slider, dropdown, ...)` shows them only while it is on. Add them right below it; leave out what must be set before switching on

UI helpers:
- Lifecycle: `UI:loop(sec, fn(dt))` (auto-stops; return `false` to stop), `UI:track(conn)`, `UI:onUnload(fn)`, `UI:isAlive()`, `UI:safeCall(label, fn, ...)`, `UI.Capabilities`, `UI.MountTarget`
- Feedback: `UI:notify(title, msg, kind, dur, { actionText, onAction })` *(`dur=math.huge` stays until clicked)*, `UI:confirm(title, msg, onYes, { confirmText, cancelText, style })`, `UI:prompt(title, placeholder, fn(txt), { message, defaultText, confirmText, style })`, `UI:setStatus(txt, tone)`, `UI:log(txt, kind)` *(activity log line without a toast; toasts are logged by themselves)*
- Tab icons: `bag`, `bell`, `bolt`, `box`, `chart`, `clock`, `code`, `coin`, `dumbbell`, `eye`, `flag`, `folder`, `gear`, `gift`, `globe`, `grid`, `heart`, `home`, `info`, `key`, `list`, `lock`, `map`, `pin`, `play`, `search`, `server`, `shield`, `sliders`, `star`, `sword`, `swords`, `target`, `trophy`, `user`, `users` *(only these names, a `"rbxassetid://..."`, or one character)*
- Window: `UI:setKeyList(b)`, `UI:setVisible(b)`, `UI:toggle()`, `UI:setTheme(name)`, `UI:setScale(n)`, `UI:resetWindow()`, `UI:createMiniHud({ { id, label, value, color? } }, opts)`, `UI:destroy()`
- Custom frames: parent to `g.frame`; colors from `UI.Theme` (`GroupBg`, `PillBg`, `TextPrimary`, `TextSecondary`, `Accent`...); `UI:bindSurface(obj, prop, "GroupBg")` follows theme switches (text does by itself); `UI:makePillButton(parent, size, pos, text, style, fn)`; `tab:registerSearchItem({ title, desc, group, obj })`
- Config: `UI:getFlag(f)`, `UI:getFlags()`, `UI:setFlag(f,v)`, `UI:registerFlag(f,get,set,def)`, `UI:saveConfig(n)`, `UI:loadConfig(n)`, `UI:exportConfig()`, `UI:importConfig(json)`, `UI:snapshotConfig()` *(returns an undo function)*, `UI:applyAutoLoad()` *(call last!)*

Optional add-ons (separate `loadstring` URLs under `.../refs/tags/v3.14/addons/`):
- `webhook.lua`: `Webhook.new(url, { minInterval=5 }):send(title, desc, fields, { kind, waitForId })` / `:edit(msgId, ...)`
- `serverhop.lua`: `ServerHop.hop({ maxPlayers=4, sort="smallest", autoExecUrl=url })` / `ServerHop.rejoin({ autoExecUrl=url })`
- `anti_afk.lua`: `AntiAFK.enable(UI)`
