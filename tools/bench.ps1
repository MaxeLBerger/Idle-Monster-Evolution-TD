# Leistungsmessung mit Grenzwerten (scripts/dev/bench.gd), rund 40 s (ASCII-only).
# Fenster auf dem zweiten Bildschirm und ohne Fokus. Nur auf ruhigem Rechner aussagekraeftig.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/bench.ps1 [-Size 1600x900] [-Out bench.json] [-Mobil] [-Kampagne] [-Helden]
# -Mobil: Mobile-Renderer und Grafikstufe des Handys (auf dem PC gemessen, ersetzt kein Geraet).
# Exit: 0 gruen, 1 Grenzwert verletzt, 2 Zeitlimit, 3 kein Ergebnis, 4 kein Godot-Platz frei.
param([string]$Size = '1600x900', [string]$Out = '', [switch]$Mobil, [switch]$Kampagne, [switch]$Helden)
. (Join-Path $PSScriptRoot 'godot.ps1')
Add-Type -AssemblyName System.Windows.Forms

$screen = [System.Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1
$position = if ($screen) { '{0},{1}' -f ($screen.Bounds.X + 40), ($screen.Bounds.Y + 60) } else { '40,60' }
# Die Konsolen-Exe oeffnet ein eigenes Konsolenfenster, deshalb die Fenster-Exe.
$exe = $script:Godot -replace '\.console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath $exe)) { Write-Host 'FEHLER: Godot nicht gefunden (GODOT setzen)'; exit 3 }
if (-not $Out) { $Out = Join-Path $env:TEMP "quelltal-bench-$PID.json" }
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out) -replace '\\', '/'
if (-not (Enter-GodotTurn)) { exit 4 }
$cfg = Join-Path $script:Root 'override.cfg'
$code = 3
try {
  if (-not (Test-Path (Join-Path $script:Root '.godot\global_script_class_cache.cfg'))) {
    $null = Invoke-GodotRun ('--headless --path "' + $script:Root + '" --import') 300
  }
  $load = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
  if ($load -gt 40) { Write-Host "Hinweis: Rechnerlast $([int]$load) %, die Bildzeiten sind dann nicht belastbar." }
  [IO.File]::WriteAllText($cfg, "[display]`nwindow/size/no_focus=true`n")
  $engine = if ($Mobil) { ' --rendering-method mobile' } else { '' }
  $flags = if ($Mobil) { ' --bench-mobil' } else { '' }
  if ($Helden) { $flags += ' --bench-helden' }
  if ($Kampagne) { $flags += ' --bench-kampagne' }
  $r = Invoke-GodotRun ('--path "' + $script:Root + '"' + $engine + ' --position ' + $position + ' --resolution ' + $Size + ' -- --bench "' + $Out + '"' + $flags) 210 $exe
  $r.lines | Where-Object { $_ -cmatch '^(BENCH |SUMMARY |FEHLER|  ok |  FEHL |ERROR|WARNING|SCRIPT ERROR)' } | ForEach-Object { Write-Host $_ }
  $code = $r.code
  if ($code -ne 2 -and -not ($r.lines -cmatch 'SUMMARY suite=bench')) { Write-Host 'FEHLER: Lauf ohne Ergebnis.'; $code = 3 }
  elseif (@($r.lines | Where-Object { $_ -cmatch 'SCRIPT ERROR|Parse Error' }).Count -gt 0) { $code = 3 }
} finally {
  Remove-Item -LiteralPath $cfg -Force -ErrorAction SilentlyContinue
  Exit-GodotTurn
}
exit $code
