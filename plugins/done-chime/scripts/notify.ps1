# done-chime: show a Windows toast + play a sound when Claude finishes a turn.
#
# The toast is fired BEFORE the (blocking) sound on purpose: a process that exits
# immediately after ToastNotifier.Show() can drop the still-being-delivered toast.
# Playing the ~1-2s chime afterwards keeps this process alive long enough for the
# notification platform to pick the toast up. This script is pure ASCII so file
# encoding never matters; the localized text is read from assets/messages.json.
#
# The notification text follows the system UI language (English / Simplified
# Chinese / Traditional Chinese), or a manual override written to
# %LOCALAPPDATA%\done-chime\lang (one of: en, zh-CN, zh-TW, auto).
#
# Note: Windows suppresses the toast BANNER while a full-screen app is in the
# foreground ("auto do-not-disturb"); the toast still lands in the notification
# centre, and the sound (direct WAV playback) always plays regardless.

param([switch]$Force)

$ErrorActionPreference = 'SilentlyContinue'
$stateDir = Join-Path $env:LOCALAPPDATA 'done-chime'
$muteFlag = Join-Path $stateDir 'muted.flag'

# Muted? Skip both toast and sound, unless this is an explicit preview (-Force).
if (-not $Force -and (Test-Path $muteFlag)) { return }

# ---- Pick locale: manual override file first, otherwise the system UI language ----
$lang = ''
$langFile = Join-Path $stateDir 'lang'
if (Test-Path $langFile) {
    try { $lang = (Get-Content $langFile -Raw -ErrorAction Stop).Trim() } catch {}
}
if (-not $lang -or $lang -eq 'auto') {
    $ui = ''
    try { $ui = (Get-UICulture).Name } catch {}
    if (-not $ui) { $ui = [System.Globalization.CultureInfo]::CurrentUICulture.Name }
    if ($ui -match '^zh') {
        if ($ui -match 'Hant|-TW|-HK|-MO') { $lang = 'zh-TW' } else { $lang = 'zh-CN' }
    } else {
        $lang = 'en'
    }
}
# Normalize common manual spellings to the canonical keys used in messages.json.
switch -Regex ($lang) {
    '^(cn|zh-Hans|zh-CN)$'       { $lang = 'zh-CN'; break }
    '^(tw|hk|mo|zh-Hant|zh-TW)$' { $lang = 'zh-TW'; break }
    '^en'                        { $lang = 'en';    break }
    default                      { $lang = 'en' }
}

# ---- Resolve title/body from messages.json for the chosen locale ----
$title = 'Claude Code'
$body  = 'Task finished, come take a look'
$msgFile = Join-Path $PSScriptRoot '..\assets\messages.json'
if (Test-Path $msgFile) {
    try {
        $m = Get-Content $msgFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $node = $m.$lang
        if (-not $node) { $node = $m.'en' }
        if ($node) {
            if ($node.title) { $title = [string]$node.title }
            if ($node.body)  { $body  = [string]$node.body }
        }
    } catch {}
}

# ---- Toast FIRST ----
$AppId = 'Claude.Code'
$key   = "HKCU:\Software\Classes\AppUserModelId\$AppId"
if (-not (Test-Path $key)) {
    New-Item $key -Force | Out-Null
    New-ItemProperty $key -Name DisplayName -Value 'Claude Code' -Force | Out-Null
}

try {
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    $tt    = [Windows.UI.Notifications.ToastTemplateType]::ToastText02
    $xml   = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent($tt)
    $texts = $xml.GetElementsByTagName('text')
    $texts.Item(0).AppendChild($xml.CreateTextNode($title)) | Out-Null
    $texts.Item(1).AppendChild($xml.CreateTextNode($body))  | Out-Null
    $toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId).Show($toast)
} catch {}

# ---- Sound AFTER (its blocking playback keeps the process alive for delivery) ----
$override = Join-Path $stateDir 'sound.wav'
$bundled  = Join-Path $PSScriptRoot '..\assets\done.wav'
$wav = if (Test-Path $override) { $override } else { $bundled }
if (Test-Path $wav) {
    try { (New-Object Media.SoundPlayer $wav).PlaySync() } catch {}
}
