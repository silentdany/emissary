# Runs tools/Emissary.cmd against a fake game folder (.github/workflows/windows.yml).
$ErrorActionPreference = 'Stop'
function Check($what, $ok) {
  if (-not $ok) { throw "FAILED: $what" }
  Write-Host "ok  $what"
}

$repo = (Get-Location).Path
$box = Join-Path $env:RUNNER_TEMP "it's a (test) box"
$forever = "$box\World of Warcraft\_forever_"
$other = "$box\World of Warcraft\_retail_"
$account = "$forever\WTF\Account\12345678#1"
foreach ($dir in "$forever\Interface\AddOns\EmissaryProbe", "$forever\Interface\AddOns\Emissary", "$forever\Interface\AddOns\Other",
  "$other\Interface\AddOns", "$account\SavedVariables", "$account\Realm\Test-One\SavedVariables", "$box\desk") {
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
}
Set-Content "$forever\Interface\AddOns\Emissary\Old.lua" 'old'
Set-Content "$forever\Interface\AddOns\Other\Keep.lua" 'keep'
$accent = "EmissaryProbeDB = { name = `"W$([char]0xFC)rth`" }`n"
[IO.File]::WriteAllText("$account\SavedVariables\EmissaryProbe.lua", $accent)
[IO.File]::WriteAllText("$account\SavedVariables\Emissary.lua", "EmissaryDB = {}`n")
[IO.File]::WriteAllText("$account\SavedVariables\Other.lua", "SECRET`n")
[IO.File]::WriteAllText("$account\Realm\Test-One\SavedVariables\Emissary.lua", "EmissaryCharDB = {}`n")

# Not the version of the repository: it must replace itself.
Copy-Item "$repo\tools\Emissary.cmd" "$box\Emissary.cmd"
Add-Content "$box\Emissary.cmd" '# older'

$env:EMISSARY_TEST = '1'
$env:EMISSARY_REPO = $repo
$env:EMISSARY_BRANCH = (git rev-parse --abbrev-ref HEAD)
$env:EMISSARY_APP = "$box\app"
$env:EMISSARY_DESKTOP = "$box\desk"
$env:EMISSARY_GAMES = "$box\World of Warcraft"

foreach ($round in 1, 2) {
  Write-Host "--- round $round"
  Remove-Item "$box\desk\*"
  $said = (& cmd.exe /c "`"$box\Emissary.cmd`"") -join "`n"
  Write-Host $said
  Check 'says it is ready' ($said.Contains('Glisse Emissary-rapport.txt'))
  $report = [IO.File]::ReadAllText("$box\desk\Emissary-rapport.txt", [Text.Encoding]::UTF8)
  Check 'the three files are there' (([regex]::Matches($report, '(?m)^--@@ ')).Count -eq 3)
  Check 'accents survive' ($report.Contains($accent))
  Check 'nothing of the other add-ons, nor the account' (-not $report.Contains('SECRET') -and -not $report.Contains('12345678'))
  Check 'the old version is gone' (-not (Test-Path "$forever\Interface\AddOns\Emissary\Old.lua"))
  Check 'both add-ons are in' ((Test-Path "$forever\Interface\AddOns\Emissary\Emissary.toc") -and (Test-Path "$forever\Interface\AddOns\EmissaryProbe\EmissaryProbe.toc"))
  Check 'other add-ons and other games are left alone' ((Test-Path "$forever\Interface\AddOns\Other\Keep.lua") -and -not (Test-Path "$other\Interface\AddOns\Emissary"))
  Check 'saved data is left alone' ((Get-Content -Raw "$account\SavedVariables\Emissary.lua") -eq "EmissaryDB = {}`n")
  Check 'it renewed itself' ((Get-FileHash "$box\Emissary.cmd").Hash -eq (Get-FileHash "$box\app\source\tools\Emissary.cmd").Hash)
}

# The first time: Emissary is not in the game yet, but the script of Sicarius knows where it is.
Remove-Item "$box\app\game.txt"
Remove-Item -Recurse "$forever\Interface\AddOns\Emissary", "$forever\Interface\AddOns\EmissaryProbe"
New-Item -ItemType Directory -Force -Path "$box\Sicarius" | Out-Null
Set-Content "$box\Sicarius\game.txt" $forever
$env:EMISSARY_GAMES = "$box\nowhere"
$said = (& cmd.exe /c "`"$box\Emissary.cmd`"") -join "`n"
Check 'finds the game through Sicarius' ((Test-Path "$forever\Interface\AddOns\Emissary\Emissary.toc") -and (Test-Path "$forever\Interface\AddOns\EmissaryProbe\EmissaryProbe.toc"))
Remove-Item -Recurse "$box\Sicarius"

# No game: a clear message, nothing broken.
Remove-Item "$box\app\game.txt"
$env:EMISSARY_GAMES = "$box\nowhere"
$said = (& cmd.exe /c "`"$box\Emissary.cmd`"") -join "`n"
Check 'says that the game is missing' ($said.Contains('Dossier du jeu introuvable') -and -not $said.Contains('Glisse'))
exit 0
