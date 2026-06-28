# 🔔 done-chime

**Play a sound and pop a desktop notification every time Claude Code finishes a turn — so you can walk away and still know the moment it's done.**

![platform](https://img.shields.io/badge/platform-Windows-0078D6)
![license](https://img.shields.io/badge/license-MIT-green)
![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-8A2BE2)

**Languages:** **English** · [简体中文](./README.zh-CN.md) · [繁體中文](./README.zh-TW.md)

<!-- TODO before publishing: add a short demo GIF here, e.g. ![demo](docs/demo.gif) -->

---

## Why

You hand a long task to Claude Code, switch to another window, and lose track of when it finishes. **done-chime** hooks Claude's **Stop** event: the instant Claude hands control back, it plays a chime and shows a Windows toast signed *"Claude Code"*. No more babysitting the terminal — go do something else and let the sound call you back.

- 🔊 **Always-audible chime** — direct WAV playback, so it cuts through even full-screen apps and games.
- 🪟 **Native Windows toast** — a real notification signed *Claude Code*, landing in the Action Center.
- 🌐 **Auto-localized text** — the notification follows your system language: English, 简体中文, or 繁體中文.
- 🎛️ **One control command** — `/done-chime` to preview, mute, swap the sound, or change language.
- 🪶 **Zero dependencies** — pure PowerShell + built-in Windows APIs. No Node modules, no external players.

## Requirements

- **Windows** (10 / 11) with **Windows PowerShell 5.1** (`powershell.exe`, ships with Windows).
- **Claude Code** with plugin support.

> Windows only — the toast and sound use Windows-native APIs (WinRT toasts, `System.Media.SoundPlayer`).

## Install

```text
/plugin marketplace add YOUR_GITHUB_USERNAME/done-chime
/plugin install done-chime@done-chime
```

Then restart Claude Code (or start a new session). The **Stop** hook activates automatically — finish any turn and you'll hear the chime and see the toast.

> Prefer a menu? Run `/plugin`, open the **Marketplaces** tab, add `YOUR_GITHUB_USERNAME/done-chime`, then install **done-chime** from the **Discover** tab.

## Usage — the `/done-chime` command

| Command | What it does |
| --- | --- |
| `/done-chime` or `/done-chime status` | Show current state (muted? which sound? which language?) |
| `/done-chime test` | Preview the chime + a toast right now (ignores mute) |
| `/done-chime off` | Mute temporarily (sound **and** toast) without uninstalling |
| `/done-chime on` | Restore notifications |
| `/done-chime set <name.wav>` | Use a different sound from `C:\Windows\Media\` (e.g. `notify.wav`) |
| `/done-chime lang <auto\|en\|cn\|tw>` | Force the notification language, or `auto` to follow the system |
| `/done-chime uninstall` | Remove the signing registry key + runtime state (then `/plugin uninstall done-chime@done-chime`) |

## How it works

- The plugin registers a **Stop hook** (`hooks/hooks.json`) that runs `scripts/notify.ps1` whenever Claude finishes a turn.
- `notify.ps1` fires the toast **first**, then plays the (blocking) chime. That ordering is deliberate: a process that exits immediately after `ToastNotifier.Show()` can drop the still-being-delivered toast, so the ~1–2 s of audio keeps the process alive long enough for Windows to render it.
- The notification text is read from `assets/messages.json`, picking `en` / `zh-CN` / `zh-TW` based on your system UI language (override with `/done-chime lang`).
- The toast is signed *Claude Code* via an AppUserModelId registered at `HKCU\Software\Classes\AppUserModelId\Claude.Code`.

### Runtime state

State that changes at runtime lives in `%LOCALAPPDATA%\done-chime\` (a user-writable folder, so the plugin install location stays read-only-safe):

| File | Meaning |
| --- | --- |
| `muted.flag` | Present ⇒ muted |
| `sound.wav` | Present ⇒ used instead of the bundled chime |
| `lang` | `en` / `zh-CN` / `zh-TW` ⇒ forces that language (absent ⇒ auto) |

## Good to know

- **Full-screen do-not-disturb:** Windows auto-suppresses the toast *banner* while a full-screen app/game is foreground (the toast still lands in the Action Center). The **sound always plays** regardless, because it's direct WAV playback, not a notification. To get the banner through too, add Claude Code to the **Focus assist / priority** list.
- **Use `powershell.exe`, not `pwsh`:** the WinRT toast projection used here targets Windows PowerShell 5.1.

## Uninstall

```text
/plugin uninstall done-chime@done-chime
```

Optionally clean up the signing key and runtime state first with `/done-chime uninstall`.

## License

[MIT](./LICENSE)
