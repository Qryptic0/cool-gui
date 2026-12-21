# Cool GUI (`v3.0`)

Minimal, flagship **Dark Glass** Roblox UI library & starter template extracted from [`spts-testing`](https://github.com/Qryptic0/spts-testing) and hardened for future scripts.

## Quick Run (Demo)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/cool_gui.lua"))()
```

## Load in a New Script

```lua
-- Pinned v3.0 release (recommended for finished scripts)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.0/library.lua"))()

-- Or always-latest main (cache-busted)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()
```

## Repo Layout

| File | Purpose |
| --- | --- |
| **`library.lua`** | Pure reusable UI library (`return CoolGUI`) |
| **`example.lua`** | Clean `Main / World / Misc` starter hub showing every widget |
| **`cool_gui.lua`** | Thin cache-busted wrapper forwarding to `example.lua` |
| **[`docs/API.md`](docs/API.md)** | Full token-friendly API & options reference |
| **[`docs/PROMPT_GUIDE.md`](docs/PROMPT_GUIDE.md)** | Copy-paste prompt templates for starting/updating scripts |
| **[`CHANGELOG.md`](CHANGELOG.md)** | Version history (`v1.0` → `v3.0`) |
| **`.github/workflows/check.yml`** | Automated static check on every push/PR |

## Highlights

- **5 calibrated dark/black themes** shifting the **entire GUI live**: `obsidian`, `void`, `carbon`, `midnight`, `slate`
- **Desktop & mobile craft** — smooth `RenderStepped` drag, bottom-right resize grip, global `UI:setScale`, live viewport clamping, floating reopen pill (position saved), touch-sized rows, top-edge glass specular highlight, delayed fade tooltips, and right-click reset
- **Power controls** — toggles, buttons, button rows, searchable dropdowns (`↑`/`↓`/`Enter`/`Esc`), multi-select, sliders, `- / +` number box, HSV+hex color picker, text inputs, conflict-checked keybinds (toggle or hold), live player dropdown, progress bars, stat grids, copy rows, callout banners, tab badges, toast notifications (dedup + action buttons), confirm & prompt modals, and optional mini HUD
- **Config Manager v2** — JSON profiles, schema versioning + migration hook, optional debounced `autoSave`, `perPlace` scoping, clipboard `Export / Import`, `UI:getFlag` / `UI:setFlag`, two-click `Del`, confirmed `Reset`, safe Auto-Load validation, and duplicate-flag warnings
- **Safe mounting & lifecycle** — `gethui → CoreGui → PlayerGui` (+ `protect_gui`), unified `Escape` router, `xpcall` callback error guard, `UI.Capabilities`, `UI:track`, `UI:loop`, `UI:onUnload`, and clean teardown on re-execute

## Prompting Tip

See **[`docs/PROMPT_GUIDE.md`](docs/PROMPT_GUIDE.md)** for ready-to-paste prompts. Quick version:

> Use my **Cool GUI v3.0** library (`https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.0/library.lua`). Read `docs/API.md` for the API, use a unique `configFolder`, organize tabs under `Main / World / Misc`, use `UI:loop`/`UI:track`/`UI:onUnload`, add `tabMisc:addConfigGroup("Configs", true)`, and end with `UI:applyAutoLoad()`.
