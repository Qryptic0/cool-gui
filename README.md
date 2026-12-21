# Cool GUI (`v3.1`)

Minimal, flagship **Dark Glass** Roblox UI library & starter template extracted from [`spts-testing`](https://github.com/Qryptic0/spts-testing) and hardened for future scripts.

## Quick Run (Demo)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/cool_gui.lua"))()
```

## Load in a New Script

```lua
-- Pinned v3.1 release (recommended for finished scripts)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.1/library.lua"))()

-- Or always-latest main (cache-busted)
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()
```

## Repo Layout

| File | Purpose |
| --- | --- |
| **`library.lua`** | Pure reusable UI library (`return CoolGUI`) |
| **`example.lua`** | Compact `Main / World / Misc` starter hub using `addSettingsPreset()` |
| **`cool_gui.lua`** | Thin cache-busted wrapper forwarding to `example.lua` |
| **`addons/webhook.lua`** | Optional Discord webhook helper (`:send` / `:edit` + rate limit) |
| **`addons/serverhop.lua`** | Optional low-pop / random server hop & rejoin helper |
| **`addons/anti_afk.lua`** | Optional Anti-AFK helper integrated with `UI:track` |
| **[`docs/AI_CHEATSHEET.md`](docs/AI_CHEATSHEET.md)** | Ultra-compact ~40-line reference for AI prompts (**saves ~90% tokens!**) |
| **[`docs/API.md`](docs/API.md)** | Full API & options reference |
| **[`docs/PROMPT_GUIDE.md`](docs/PROMPT_GUIDE.md)** | Copy-paste prompt templates for starting/updating scripts |
| **[`CHANGELOG.md`](CHANGELOG.md)** | Version history (`v1.0` → `v3.1`) |
| **`.github/workflows/check.yml`** | Real **`luau-compile`** CI check on all `*.lua` & `addons/*.lua` |

## Highlights

- **5 calibrated dark/black themes** shifting the **entire GUI live**: `obsidian`, `void`, `carbon`, `midnight`, `slate`
- **Desktop & mobile craft** — smooth `RenderStepped` drag, bottom-right resize grip, global `UI:setScale`, live viewport clamping, floating reopen pill (position saved), touch-sized rows, top-edge glass specular highlight, delayed fade tooltips, and right-click reset
- **Power controls** — toggles, buttons, button rows, searchable dropdowns (`↑`/`↓`/`Enter`/`Esc`), multi-select, sliders, `- / +` number box, HSV+hex color picker, text inputs, conflict-checked keybinds (toggle or hold), live player dropdown, progress bars, stat grids, copy rows, callout banners, tab badges, toast notifications (dedup + action buttons), confirm & prompt modals, and optional mini HUD
- **One-line Settings tab** — `tabMisc:addSettingsPreset()` builds Theme, UI Scale, Toggle Key, Window Actions, and Configs automatically
- **Config Manager v2** — JSON profiles, schema versioning + migration hook, optional debounced `autoSave`, `perPlace` scoping, clipboard `Export / Import`, `UI:getFlag` / `UI:setFlag`, two-click `Del`, confirmed `Reset`, safe Auto-Load validation, and duplicate-flag warnings
- **Safe mounting & lifecycle** — `gethui → CoreGui → PlayerGui` (+ `protect_gui`), unified `Escape` router, `xpcall` callback error guard, `UI.Capabilities`, `UI:track`, `UI:loop`, `UI:onUnload`, and clean teardown on re-execute

## Prompting Tip

Point AI agents at **[`docs/AI_CHEATSHEET.md`](docs/AI_CHEATSHEET.md)** (instead of `library.lua`) to cut token usage drastically. See **[`docs/PROMPT_GUIDE.md`](docs/PROMPT_GUIDE.md)** for full templates.

> Use my **Cool GUI v3.1** library (`https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.1/library.lua`). Read **only** `docs/AI_CHEATSHEET.md`, use a unique `configFolder`, organize under `Main / World / Misc`, use `tabMisc:addSettingsPreset()`, wrap loops in `UI:loop()`, and end with `UI:applyAutoLoad()`.
