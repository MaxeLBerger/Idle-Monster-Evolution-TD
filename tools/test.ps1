# Pflicht-Check vor jedem Commit: Import, Unit-Tests, Autotest.
# -Export haengt den Export-Rauchtest an: Paket fuer Windows und Android bauen, von innen pruefen,
#         Autotest im Paket (braucht weder Export-Vorlagen noch Android SDK).
# -Bench  haengt die Leistungsmessung an (tools/bench.ps1, Fenster, rund 1 min, nur auf ruhigem Rechner).
# Exit: 0 gruen, 1 rot, 2 Zeitlimit, 3 Start-/Skriptfehler, 4 kein Godot-Platz frei.
param([switch]$Export, [switch]$Bench)
. (Join-Path $PSScriptRoot 'godot.ps1')

if (-not (Test-Path -LiteralPath $script:Godot)) { Write-Host "FEHLER: Godot nicht gefunden (Umgebungsvariable GODOT setzen)"; exit 3 }
$script:Godot = (Resolve-Path -LiteralPath $script:Godot).ProviderPath
if (-not (Enter-GodotTurn)) { exit 4 }

$script:Exit = 0; $script:Passed = 0; $script:Failed = 0; $script:Warnings = 0
$start = Get-Date

# Ein Schritt: laufen lassen, Ergebnis werten. $Strict: auch "ERROR:"-Zeilen sind Fehler.
function Invoke-Step([string]$Name, [string]$ArgLine, [int]$TimeoutS, [bool]$NeedsSummary = $true, [string]$WorkDir = '', [bool]$Strict = $false) {
  if ($script:Exit -ne 0) { return }
  Write-Host "== $Name"
  $r = Invoke-GodotRun $ArgLine $TimeoutS $script:Godot $WorkDir
  $pattern = if ($Strict) { 'SCRIPT ERROR|Parse Error|ERROR:' } else { 'SCRIPT ERROR|Parse Error' }
  $errors = @($r.lines | Where-Object { $_ -cmatch $pattern -and $_ -cnotmatch '^  (ok|FEHL) ' })
  if ($NeedsSummary) { $r.lines | Where-Object { $_ -cmatch '^(  FEHL |SUMMARY )' } | ForEach-Object { Write-Host $_ } }
  # Fehler, Warnungen und Lecks immer zeigen und zaehlen (Ziel: keine), auch wenn der Schritt gruen ist.
  $noise = @($r.lines | Where-Object { $_ -cmatch '^(ERROR|WARNING):|[Ll]eaked' })
  $script:Warnings += $noise.Count
  $noise | Select-Object -First 5 | ForEach-Object { Write-Host "  Hinweis: $_" }
  $sum = $r.lines | Where-Object { $_ -cmatch 'SUMMARY .*passed=(\d+) failed=(\d+)' } | Select-Object -Last 1
  if ($sum -and $sum -cmatch 'passed=(\d+) failed=(\d+)') { $script:Passed += [int]$Matches[1]; $script:Failed += [int]$Matches[2] }
  if ($errors.Count -gt 0) { $errors | Select-Object -First 10 | ForEach-Object { Write-Host "  $_" }; $script:Exit = 3 }
  elseif ($r.code -eq 2) { Write-Host "FEHLER: Zeitlimit ($Name)"; $script:Exit = 2 }
  elseif ($r.code -ne 0) { $r.lines | Select-Object -Last 15 | ForEach-Object { Write-Host "  $_" }; $script:Exit = 1 }
  elseif ($NeedsSummary -and -not $sum) { Write-Host "FEHLER: kein Ergebnis ($Name)"; $script:Exit = 3 }
}

function Invoke-ExportSmoke {
  $out = Join-Path $script:Root 'export'
  $null = New-Item -ItemType Directory -Force $out
  # Godot soll fertige Pakete und Programme nicht wieder einlesen.
  [IO.File]::WriteAllText((Join-Path $out '.gdignore'), '')
  $empty = Join-Path $env:TEMP "quelltal-pack-$PID"
  $null = New-Item -ItemType Directory -Force $empty
  try {
    foreach ($preset in @(@{ name = 'Windows Desktop'; id = 'windows' }, @{ name = 'Android'; id = 'android' })) {
      $pack = Join-Path $out "smoke-$($preset.id).pck"
      Remove-Item -LiteralPath $pack -Force -ErrorAction SilentlyContinue  # ein altes Paket darf nie bestehen
      Invoke-Step "export $($preset.id)" ('--headless --path "' + $script:Root + '" --export-pack "' + $preset.name + '" "' + $pack + '"') 300 $false '' $true
      if ($script:Exit -ne 0) { return }
      if (-not (Test-Path -LiteralPath $pack)) { Write-Host "FEHLER: kein Paket ($($preset.id))"; $script:Exit = 3; return }
      # Aus einem leeren Ordner, damit res:// sicher aus dem Paket kommt.
      $base = '--headless --main-pack "' + $pack + '"'
      Invoke-Step "probe $($preset.id)" "$base --script res://scripts/platform/export_probe.gd" 120 $true $empty $true
      Invoke-Step "autotest $($preset.id)" "$base --fixed-fps 60 -- --autotest" 180 $true $empty $true
    }
  } finally {
    Remove-Item -LiteralPath $empty -Recurse -Force -ErrorAction SilentlyContinue
  }
}

try {
  $base = '--headless --path "' + $script:Root + '"'
  Invoke-Step 'import' "$base --import" 300 $false
  Invoke-Step 'unit' "$base --script res://tests/run_tests.gd" 300
  Invoke-Step 'ambient motion' "$base --fixed-fps 60 --script res://tests/ambient_motion.gd" 120
  Invoke-Step 'autotest' "$base --fixed-fps 60 -- --autotest" 180
  if ($Export -and $script:Exit -eq 0) { Invoke-ExportSmoke }
} finally {
  Exit-GodotTurn
}
if ($Bench -and $script:Exit -eq 0) {
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'bench.ps1')
  $script:Exit = $LASTEXITCODE
}
$seconds = [int]((Get-Date) - $start).TotalSeconds
Write-Host "SUMMARY suite=test.ps1 passed=$($script:Passed) failed=$($script:Failed) warnings=$($script:Warnings) duration_s=$seconds exit=$($script:Exit)"
exit $script:Exit
