# Store-Bilder aus dem Spiel (ASCII-only). Fenster auf dem zweiten Bildschirm, ohne Fokus, ohne Ton.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/store/bilder.ps1 [-Out <Ordner>] [-Nur 01_kampf,04_lager]
# Ohne -Out nach docs/store/bilder.
param([string]$Out = '', [string]$Nur = '')
. (Join-Path $PSScriptRoot '..\godot.ps1')
Add-Type -AssemblyName System.Windows.Forms

$screen = [System.Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1
$position = if ($screen) { '{0},{1}' -f ($screen.Bounds.X + 40), ($screen.Bounds.Y + 60) } else { '40,60' }
$exe = $script:Godot -replace '\.console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath $exe)) { Write-Host 'FEHLER: Godot nicht gefunden (GODOT setzen)'; exit 3 }
if (-not $Out) { $Out = Join-Path $script:Root 'docs\store\bilder' }
$null = New-Item -ItemType Directory -Force $Out
$Out = (Resolve-Path -LiteralPath $Out).ProviderPath -replace '\\', '/'
if (-not (Enter-GodotTurn)) { exit 4 }
$cfg = Join-Path $script:Root 'override.cfg'
try {
  $imp = Invoke-GodotRun ('--headless --path "' + $script:Root + '" --import') 300
  $imp.lines | Where-Object { $_ -cmatch 'SCRIPT ERROR|Parse Error|SHADER ERROR' } | Select-Object -First 10 | ForEach-Object { Write-Host $_ }
  [IO.File]::WriteAllText($cfg, "[display]`nwindow/size/no_focus=true`n")
  $argLine = '--path "' + $script:Root + '" --position ' + $position + ' --resolution 640x360 --fixed-fps 60 --audio-driver Dummy --script res://tools/store/bilder.gd -- "' + $Out + '"'
  if ($Nur) { $argLine += ' ' + ($Nur -replace '\s', '') }
  $r = Invoke-GodotRun $argLine 600 $exe
  $r.lines | Where-Object { $_ -cmatch '^SHOT |ERROR|WARNING|^\s+at: ' } | Select-Object -First 60 | ForEach-Object { Write-Host $_ }
  Write-Host "exit=$($r.code)"
  $exit = $r.code
  if ($r.lines -cmatch 'SCRIPT ERROR') { $exit = 1 }
} finally {
  Remove-Item -LiteralPath $cfg -Force -ErrorAction SilentlyContinue
  Exit-GodotTurn
}
exit $exit
