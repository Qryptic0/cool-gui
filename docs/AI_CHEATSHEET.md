# Cool GUI v3.6 — AI Cheatsheet (Read This Only)

Load:
```lua
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.6.1/library.lua"))()
local UI = CoolGUI.new({ title="Name", subtitle="Hub", version="v1.0", glyph="N", theme="obsidian", configFolder="GameName", perPlace=false, autoSave=false, toggleKey=Enum.KeyCode.RightShift })
```
Themes: `obsidian | void | carbon | midnight | slate`
Styles/kinds: `default | accent | success | warning | danger` (toasts use `info` instead of `accent`)

Nav:
```lua
local tab = UI:addTab("General", UI:addCategory("Main")) -- repeat for World / Misc
tab:setBadge("ON", "success") -- "" clears
local g = tab:addGroup("Section", true) -- false = collapsed
tab:addSettingsPreset({ toastPreview=false, configs=true, onTheme=fn }) -- Theme + Scale + Keybind + Window Actions + Configs
tab:addConfigGroup("Configs", true) -- standalone Config v2 card
```

Controls (optional last `flag` string enables Save/Load/Reset/AutoSave):
- `g:addToggle(title, desc, default, fn(on), flag)` -> `{ get, set, setAndApply, row }`
- `g:addButton(title, desc, text, fn(), style)` -> `btn, stroke, setStyle`
- `g:addButtonRow(title, desc, { { text, style, width?, callback, onCreated? } })`
- `g:addDropdown(title, desc, opts, idx, fn(opt,i), flag)` -> `{ get, set, setOptions, button }` *(8+ items auto-filter)*
- `g:addMultiDropdown(title, desc, opts, defaultSel, fn(list), flag)` -> `{ get, button }`
- `g:addSlider(title, desc, min, max, def, fn(v), { step=1, suffix="", flag })` -> `{ get, set }`
- `g:addNumberBox(title, desc, min, max, def, fn(v), { step=1, flag })` -> `{ get, set, box }`
- `g:addColorPicker(title, desc, Color3, fn(col), flag)` -> `{ get, set, button }` *(`#RRGGBB`)*
- `g:addInput(title, desc, placeholder, def, fn(txt,enter), flag)` -> `{ get, set, box }`
- `g:addKeybind(title, desc, KeyCode, fn(kc), onPress, flag, { mode="hold", onRelease })` -> `{ get, set, button }`
- `g:addPlayerDropdown(title, desc, { excludeSelf, includeNone, displayFormat }, fn(plr,opt,i), flag)`
- `g:addProgressBar(title, desc, pct, { normalized, color })` -> `{ set(pct,label?), get, frame }`
- `g:addStatGrid({ { id, label, value, color? } }, cols)` -> `{ set(id,val,col?), setMany(map), frame }`
- `g:addCopyRow(title, desc, strOrFn, btnText)`
- `g:addBanner(text, kind)` / `g:addLabel(text, color)`

UI helpers:
- Lifecycle: `UI:loop(sec, fn(dt))` (auto-stops; return `false` to stop), `UI:track(conn)`, `UI:onUnload(fn)`, `UI:isAlive()`, `UI:safeCall(label, fn, ...)`, `UI.Capabilities`, `UI.MountTarget`
- Feedback: `UI:notify(title, msg, kind, dur, { actionText, onAction })`, `UI:confirm(title, msg, onYes, { confirmText, cancelText, style })`, `UI:prompt(title, placeholder, fn(txt), { message, defaultText, confirmText, style })`, `UI:setStatus(txt, tone)`
- Window: `UI:setVisible(b)`, `UI:toggle()`, `UI:setTheme(name)`, `UI:setScale(n)`, `UI:resetWindow()`, `UI:createMiniHud({ { id, label, value, color? } }, opts)`, `UI:destroy()`
- Config: `UI:getFlag(f)`, `UI:getFlags()`, `UI:setFlag(f,v)`, `UI:registerFlag(f,get,set,def)`, `UI:saveConfig(n)`, `UI:loadConfig(n)`, `UI:exportConfig()`, `UI:importConfig(json)`, `UI:applyAutoLoad()` *(call last!)*

Optional add-ons (separate `loadstring` URLs under `.../refs/tags/v3.6/addons/`):
- `webhook.lua`: `Webhook.new(url, { minInterval=5 }):send(title, desc, fields, { kind, waitForId })` / `:edit(msgId, ...)`
- `serverhop.lua`: `ServerHop.hop({ maxPlayers=4, sort="smallest", autoExecUrl=url })` / `ServerHop.rejoin({ autoExecUrl=url })`
- `anti_afk.lua`: `AntiAFK.enable(UI)`
