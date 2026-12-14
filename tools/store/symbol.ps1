# Entwuerfe fuer das App-Symbol rendern (ASCII-only). Fenster auf dem zweiten Bildschirm, ohne Fokus.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/store/symbol.ps1 -Out <Ordner>
param([Parameter(Mandatory = $true)][string]$Out)
. (Join-Path $PSScriptRoot '..\godot.ps1')
Add-Type -AssemblyName System.Windows.Forms

$screen = [System.Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1
$position = if ($screen) { '{0},{1}' -f ($screen.Bounds.X + 40), ($screen.Bounds.Y + 60) } else { '40,60' }
$exe = $script:Godot -replace '\.console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath $exe)) { Write-Host 'FEHLER: Godot nicht gefunden (GODOT setzen)'; exit 3 }
$null = New-Item -ItemType Directory -Force $Out
$Out = (Resolve-Path -LiteralPath $Out).ProviderPath -replace '\\', '/'
if (-not (Enter-GodotTurn)) { exit 4 }
$cfg = Join-Path $script:Root 'override.cfg'
try {
  $imp = Invoke-GodotRun ('--headless --path "' + $script:Root + '" --import') 300
  $imp.lines | Where-Object { $_ -cmatch 'SCRIPT ERROR|Parse Error|SHADER ERROR' } | Select-Object -First 10 | ForEach-Object { Write-Host $_ }
  [IO.File]::WriteAllText($cfg, "[display]`nwindow/size/no_focus=true`n")
  $r = Invoke-GodotRun ('--path "' + $script:Root + '" --position ' + $position + ' --resolution 640x360 --fixed-fps 60 --script res://tools/store/symbol.gd -- "' + $Out + '"') 300 $exe
  $r.lines | Where-Object { $_ -cmatch '^SHOT |ERROR|WARNING|^\s+at: ' } | Select-Object -First 40 | ForEach-Object { Write-Host $_ }
  Write-Host "exit=$($r.code)"
} finally {
  Remove-Item -LiteralPath $cfg -Force -ErrorAction SilentlyContinue
  Exit-GodotTurn
}
exit $r.code
