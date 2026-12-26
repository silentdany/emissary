<# : Double-click me. Batch above, PowerShell below, in one file.
@echo off
chcp 65001 >nul
title Emissary
set "EMISSARY_SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ([IO.File]::ReadAllText($env:EMISSARY_SELF, [Text.Encoding]::UTF8))" & (if not defined EMISSARY_TEST pause) & exit /b
#>

# For the player (Windows 11). One double-click:
#   1. copies what the add-ons saved into one file on the desktop;
#   2. puts the latest version of the add-ons in the game;
#   3. replaces itself by its latest version.
# It sends nothing anywhere. EMISSARY_* variables are for the automatic test.

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$repo    = if ($env:EMISSARY_REPO) { $env:EMISSARY_REPO } else { 'https://github.com/silentdany/emissary.git' }
$branch  = if ($env:EMISSARY_BRANCH) { $env:EMISSARY_BRANCH } else { 'ccr-9cbc7493-066no4' }
$app     = if ($env:EMISSARY_APP) { $env:EMISSARY_APP } else { Join-Path $env:LOCALAPPDATA 'Emissary' }
$desktop = if ($env:EMISSARY_DESKTOP) { $env:EMISSARY_DESKTOP } else { [Environment]::GetFolderPath('Desktop') }
$source  = Join-Path $app 'source'
$memory  = Join-Path $app 'game.txt'
$sister  = Join-Path (Split-Path $app -Parent) 'Sicarius\game.txt' # the script of Sicarius knows the game already
$addons  = [ordered]@{ 'Emissary' = 'Emissary'; 'EmissaryProbe' = 'tests\EmissaryProbe' }

function Say($text, $color = 'Gray') { Write-Host "  $text" -ForegroundColor $color }

# The folder that holds Interface and WTF, from that folder or one inside it.
function GameOf($path) {
  $path = "$path".Trim().Trim('"')
  while ($path) {
    if (Test-Path -LiteralPath (Join-Path $path 'Interface\AddOns') -PathType Container) { return $path }
    $path = Split-Path $path -Parent
  }
}

function FindGame {
  foreach ($file in $memory, $sister) {
    if (-not (Test-Path -LiteralPath $file)) { continue }
    $known = GameOf ([IO.File]::ReadAllText($file))
    if ($known) { return $known }
  }
  $roots = @()
  if ($env:EMISSARY_GAMES) { $roots += $env:EMISSARY_GAMES }
  else {
    foreach ($key in 'HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft', 'HKLM:\SOFTWARE\Blizzard Entertainment\World of Warcraft') {
      $entry = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
      if ($entry -and $entry.InstallPath) { $roots += Split-Path $entry.InstallPath.TrimEnd('\') -Parent }
    }
    foreach ($drive in Get-PSDrive -PSProvider FileSystem) {
      foreach ($place in '', 'Program Files (x86)\', 'Program Files\', 'Games\', 'Jeux\', 'Battle.net\') {
        $roots += "$($drive.Root)$($place)World of Warcraft"
      }
    }
  }
  # Several games share the root (_retail_, _classic_...): ours has our add-ons, or those of Sicarius.
  $flavors = $roots | Select-Object -Unique | Where-Object { $_ -and (Test-Path -LiteralPath $_) } |
    ForEach-Object { Get-ChildItem -LiteralPath $_ -Directory -Filter '_*_' }
  foreach ($name in 'EmissaryProbe', 'Emissary', 'SicariusProbe', 'Sicarius') {
    foreach ($flavor in $flavors) {
      if (Test-Path -LiteralPath (Join-Path $flavor.FullName "Interface\AddOns\$name")) { return $flavor.FullName }
    }
  }
  if ($env:EMISSARY_TEST) { return $null }
  Say "Je ne trouve pas le jeu. Colle ici le chemin du dossier AddOns de Forever, puis Entrée." Yellow
  return GameOf (Read-Host '  Chemin')
}

function Collect($game) {
  $wtf = Join-Path $game 'WTF\Account'
  $files = @()
  if (Test-Path -LiteralPath $wtf) {
    $files = @(Get-ChildItem -LiteralPath $wtf -Recurse -File -Filter 'Emissary*.lua' |
      Where-Object { $_.Directory.Name -eq 'SavedVariables' -and $_.BaseName -in 'Emissary', 'EmissaryProbe' } | Sort-Object FullName)
  }
  if ($files.Count -eq 0) {
    Say "Rien à récupérer : joue d'abord un peu avec les add-ons, puis quitte le jeu." Yellow
    return $null
  }
  # The name of the account folder stays on this computer.
  $accounts = @{}
  $text = New-Object Text.StringBuilder
  foreach ($file in $files) {
    $parts = $file.FullName.Substring($wtf.Length).TrimStart('\').Split('\')
    if (-not $accounts.ContainsKey($parts[0])) { $accounts[$parts[0]] = "account$($accounts.Count + 1)" }
    $parts[0] = $accounts[$parts[0]]
    [void]$text.Append("--@@ $($parts -join '/')`n").Append([IO.File]::ReadAllText($file.FullName, [Text.Encoding]::UTF8)).Append("`n")
    Say ("{0}  ({1:dd/MM HH:mm})" -f $file.Name, $file.LastWriteTime)
  }
  $out = Join-Path $desktop 'Emissary-rapport.txt'
  [IO.File]::WriteAllText($out, $text.ToString())
  return $out
}

function Git {
  & git.exe @args
  if ($LASTEXITCODE -ne 0) { throw "git : échec de « $($args -join ' ') »" }
}

function Download {
  if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) {
    throw "Git n'est pas installé. Tape ceci dans un terminal, puis relance-moi : winget install Git.Git"
  }
  if (-not (Test-Path -LiteralPath (Join-Path $source '.git'))) {
    Say 'Premier téléchargement : GitHub peut te demander de te connecter dans le navigateur.'
    Git clone -q --depth 1 --branch $branch $repo $source
  }
  Git -C $source fetch -q --depth 1 origin $branch
  Git -C $source reset -q --hard FETCH_HEAD
}

function Install($game) {
  foreach ($name in $addons.Keys) {
    $from = Join-Path $source $addons[$name]
    $to = Join-Path $game "Interface\AddOns\$name"
    if (-not (Test-Path -LiteralPath (Join-Path $from "$name.toc"))) { throw "$name manque dans le téléchargement" }
    if (Test-Path -LiteralPath $to) {
      $linked = (Get-Item -LiteralPath $to -Force).Attributes -band [IO.FileAttributes]::ReparsePoint
      if ($linked -or (Test-Path -LiteralPath (Join-Path $to '.git'))) {
        Say "$name : dossier de développement, je n'y touche pas." Yellow
        continue
      }
      Remove-Item -LiteralPath $to -Recurse -Force
    }
    Copy-Item -LiteralPath $from -Destination $to -Recurse
    $version = (Select-String -LiteralPath (Join-Path $to "$name.toc") -Pattern '^## Version:\s*(\S+)').Matches[0].Groups[1].Value
    Say "$name $version installé" Green
  }
}

function RenewMyself {
  $new = Join-Path $source 'tools\Emissary.cmd'
  if (-not (Test-Path -LiteralPath $new) -or $new -eq $env:EMISSARY_SELF) { return }
  if ((Get-FileHash -LiteralPath $new).Hash -ne (Get-FileHash -LiteralPath $env:EMISSARY_SELF).Hash) {
    Copy-Item -LiteralPath $new -Destination $env:EMISSARY_SELF -Force
  }
}

try {
  Write-Host "`n  EMISSARY`n" -ForegroundColor Red
  $game = FindGame
  if (-not $game) { throw 'Dossier du jeu introuvable.' }
  New-Item -ItemType Directory -Force -Path $app | Out-Null
  [IO.File]::WriteAllText($memory, $game)
  Say $game
  $running = Get-Process -Name 'Wow*' -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike 'WowUp*' }

  Write-Host "`n  1. Tes données" -ForegroundColor White
  if ($running) { Say 'Le jeu est ouvert : il n''écrit ses fichiers qu''en quittant ou avec /reload.' Yellow }
  $report = Collect $game

  Write-Host "`n  2. Les add-ons" -ForegroundColor White
  Download
  Install $game
  if ($running) { Say 'Quitte et relance le jeu pour charger la nouvelle version.' Yellow }
  RenewMyself

  if ($report) {
    Write-Host "`n  C'est prêt. Glisse Emissary-rapport.txt (sur ton Bureau) dans la conversation.`n" -ForegroundColor Green
    if (-not $env:EMISSARY_TEST) { Start-Process explorer.exe "/select,`"$report`"" }
  } else { Write-Host "`n  C'est prêt. Bon jeu !`n" -ForegroundColor Green }
  exit 0
} catch {
  Write-Host "`n  Ça n'a pas marché : $($_.Exception.Message)" -ForegroundColor Red
  Write-Host "  Envoie une capture de cette fenêtre dans la conversation.`n"
  exit 1
}
