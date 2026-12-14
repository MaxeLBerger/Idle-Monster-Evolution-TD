# Pflicht-Check vor jedem Commit: Import, Unit-Tests, Autotest.
# Exit: 0 gruen, 1 rot, 2 Zeitlimit, 3 Start-/Skriptfehler, 4 kein Godot-Platz frei.
. (Join-Path $PSScriptRoot 'godot.ps1')

if (-not (Test-Path -LiteralPath $script:Godot)) { Write-Host "FEHLER: Godot nicht gefunden (Umgebungsvariable GODOT setzen)"; exit 3 }
if (-not (Enter-GodotTurn)) { exit 4 }

$exit = 0; $passed = 0; $failed = 0
$start = Get-Date
try {
  $base = '--headless --path "' + $script:Root + '"'
  $steps = @(
    @{ name = 'import'; args = '--import'; timeout = 300 },
    @{ name = 'unit'; args = '--script res://tests/run_tests.gd'; timeout = 300 },
    @{ name = 'autotest'; args = '--fixed-fps 60 -- --autotest'; timeout = 180 }
  )
  foreach ($s in $steps) {
    Write-Host "== $($s.name)"
    $r = Invoke-GodotRun "$base $($s.args)" $s.timeout
    $errors = @($r.lines | Where-Object { $_ -cmatch 'SCRIPT ERROR|Parse Error' })
    if ($s.name -ne 'import') { $r.lines | Where-Object { $_ -cmatch '^(  FEHL |SUMMARY )' } | ForEach-Object { Write-Host $_ } }
    $sum = $r.lines | Where-Object { $_ -cmatch 'SUMMARY .*passed=(\d+) failed=(\d+)' } | Select-Object -Last 1
    if ($sum -and $sum -cmatch 'passed=(\d+) failed=(\d+)') { $passed += [int]$Matches[1]; $failed += [int]$Matches[2] }
    if ($errors.Count -gt 0) { $errors | Select-Object -First 10 | ForEach-Object { Write-Host "  $_" }; $exit = 3 }
    elseif ($r.code -eq 2) { Write-Host "FEHLER: Zeitlimit ($($s.name))"; $exit = 2 }
    elseif ($r.code -ne 0) { $r.lines | Select-Object -Last 15 | ForEach-Object { Write-Host "  $_" }; $exit = 1 }
    elseif ($s.name -ne 'import' -and -not $sum) { Write-Host "FEHLER: kein Ergebnis ($($s.name))"; $exit = 3 }
    if ($exit -ne 0) { break }
  }
} finally {
  Exit-GodotTurn
}
$seconds = [int]((Get-Date) - $start).TotalSeconds
Write-Host "SUMMARY suite=test.ps1 passed=$passed failed=$failed duration_s=$seconds exit=$exit"
exit $exit
