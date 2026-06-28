---
name: done-chime
description: Control the done-chime plugin — preview the chime, mute/unmute, change the sound, set the notification language, or check status. Use when the user types /done-chime [test|on|off|set <wav>|lang <auto|en|cn|tw>|status|uninstall].
---

# done-chime control panel

The done-chime plugin plays a sound and pops a "Claude Code" Windows toast every
time Claude finishes a turn. All runtime state lives in a user-writable directory,
independent of where the plugin itself is installed:

- **Mute switch:** `%LOCALAPPDATA%\done-chime\muted.flag` (file present = muted)
- **Custom sound:** `%LOCALAPPDATA%\done-chime\sound.wav` (present = used instead of the bundled chime)
- **Language override:** `%LOCALAPPDATA%\done-chime\lang` (contains `en` / `zh-CN` / `zh-TW`; absent = auto-detect from the system UI language)

Run the action that matches whatever the user passed after `/done-chime` (all via
PowerShell). **Always reply in the user's own language.**

## no args / `status`
Report current state: muted or not, which sound is in use, and the active language.
```powershell
$d="$env:LOCALAPPDATA\done-chime"
$muted = Test-Path "$d\muted.flag"
$snd   = if(Test-Path "$d\sound.wav"){"custom: $d\sound.wav"}else{"bundled chime"}
$lang  = if(Test-Path "$d\lang"){(Get-Content "$d\lang" -Raw).Trim()}else{"auto (system language)"}
"Muted: $muted`nSound: $snd`nLanguage: $lang"
```

## `test`
Preview the current sound and pop one toast (ignores the mute setting). This is
self-contained so it works regardless of where the plugin is installed:
```powershell
$d="$env:LOCALAPPDATA\done-chime"
$w = if(Test-Path "$d\sound.wav"){"$d\sound.wav"}else{'C:\Windows\Media\chimes.wav'}
$AppId='Claude.Code'; $k="HKCU:\Software\Classes\AppUserModelId\$AppId"
if(-not(Test-Path $k)){New-Item $k -Force|Out-Null; New-ItemProperty $k -Name DisplayName -Value 'Claude Code' -Force|Out-Null}
try{
  [Windows.UI.Notifications.ToastNotificationManager,Windows.UI.Notifications,ContentType=WindowsRuntime]|Out-Null
  $x=[Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
  $t=$x.GetElementsByTagName('text'); $t.Item(0).AppendChild($x.CreateTextNode('Claude Code'))|Out-Null; $t.Item(1).AppendChild($x.CreateTextNode('done-chime preview'))|Out-Null
  [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId).Show([Windows.UI.Notifications.ToastNotification]::new($x))
}catch{}
(New-Object Media.SoundPlayer $w).PlaySync()
```

## `off`
Mute temporarily (both sound and toast stop) without uninstalling the plugin:
```powershell
$d="$env:LOCALAPPDATA\done-chime"; New-Item $d -ItemType Directory -Force|Out-Null
New-Item "$d\muted.flag" -ItemType File -Force|Out-Null
```
Tell the user it is muted and that `/done-chime on` restores it.

## `on`
Restore notifications:
```powershell
Remove-Item "$env:LOCALAPPDATA\done-chime\muted.flag" -Force -ErrorAction SilentlyContinue
```

## `set <name>`
Switch the chime to a `.wav` under `C:\Windows\Media\`, e.g. `/done-chime set notify.wav`.
Confirm the source exists before copying:
```powershell
$src="C:\Windows\Media\NAME_PLACEHOLDER"; $d="$env:LOCALAPPDATA\done-chime"
if(Test-Path $src){New-Item $d -ItemType Directory -Force|Out-Null; Copy-Item $src "$d\sound.wav" -Force; "Switched to NAME_PLACEHOLDER"}else{"Not found: $src"}
```
Replace `NAME_PLACEHOLDER` with the filename the user gave. Pleasant options:
`notify.wav`, `chimes.wav`, `Windows Notify System Generic.wav`, `ding.wav`, `Alarm05.wav`.

## `lang <auto|en|cn|tw>`
Force the toast language, or `auto` to follow the system UI language:
```powershell
$d="$env:LOCALAPPDATA\done-chime"; New-Item $d -ItemType Directory -Force|Out-Null
switch ('ARG_PLACEHOLDER') {
  'auto' { Remove-Item "$d\lang" -Force -ErrorAction SilentlyContinue; 'Following system language' }
  'en'   { Set-Content "$d\lang" 'en'    -NoNewline -Encoding ascii; 'English' }
  'cn'   { Set-Content "$d\lang" 'zh-CN' -NoNewline -Encoding ascii; 'Simplified Chinese' }
  'tw'   { Set-Content "$d\lang" 'zh-TW' -NoNewline -Encoding ascii; 'Traditional Chinese' }
  default { "Unknown language. Use: auto | en | cn | tw" }
}
```
Replace `ARG_PLACEHOLDER` with the user's argument. The change applies on the next turn.

## `uninstall`
Clean up the signing registry key and runtime state (the plugin itself is still
removed with `/plugin uninstall done-chime@done-chime`):
```powershell
Remove-Item "HKCU:\Software\Classes\AppUserModelId\Claude.Code" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\done-chime" -Recurse -Force -ErrorAction SilentlyContinue
```
