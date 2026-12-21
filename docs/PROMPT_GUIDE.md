# Cool GUI — Prompt Guide

Copy-paste prompts built for starting and growing Roblox scripts on top of **Cool GUI (`v3.0`)**.

---

## 1. Start a brand-new script

> Build a Roblox script for `[GAME NAME]` using my **Cool GUI v3.0** library:
> - Load `https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.0/library.lua` via `loadstring`.
> - Reference `docs/API.md` and `example.lua` in `Qryptic0/cool-gui` for the exact API.
> - Set a unique `configFolder = "[GameName]"`, `theme = "obsidian"`, and organize tabs under `Main`, `World`, and `Misc`.
> - Add a `flag` to every setting that should save, put `tabMisc:addConfigGroup("Configs", true)` under `Misc -> Settings`, and call `UI:applyAutoLoad()` at the bottom.
> - Always use `UI:loop(interval, fn)`, `UI:track(conn)`, and `UI:onUnload(fn)` so unloading cleans everything up.
> - Always give me a quick `loadstring` when you push changes.

---

## 2. Add a new feature or tab to an existing script

> Add a new tab called **`[TAB NAME]`** under **`[Main | World | Misc]`** using the existing Cool GUI `UI` object:
> - Use `addGroup`, add a `flag` to each control, and use `UI:notify(...)` for important feedback.
> - Wrap any background polling in `UI:loop(...)` and disconnect any extra events with `UI:track(...)`.
> - Confirm risky actions with `UI:confirm(...)`.

---

## 3. Add a live dashboard / farm status readout

> Add an **Overview** group at the top of `Main -> General` with `addStatGrid(..., 2)` and `addProgressBar(...)` showing `[STATS]`, and update it inside a `UI:loop(0.5, function() ... end)`. Also add an optional Mini HUD toggle using `UI:createMiniHud(...)` so I can monitor stats while the window is hidden.

---

## 4. Keep an older script safe from updates

> Pin the Cool GUI `loadstring` URL in this script to the tagged release:
> `https://raw.githubusercontent.com/Qryptic0/cool-gui/refs/tags/v3.0/library.lua`
> so future updates on `main` never break this script.

---

## 5. Customize the look quickly

> Change the default `theme` to `[obsidian | void | carbon | midnight | slate]` and set `title = "[NAME]"`, `subtitle = "[SHORT LABEL]"`, `glyph = "[LETTER]"`.
