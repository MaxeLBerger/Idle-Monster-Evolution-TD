# Bilder aus dem echten Spiel: lager.png, kampf_start.png, kampf.png (ASCII-only).
# Fenster auf dem zweiten Bildschirm und ohne Fokus, damit der Nutzer ungestoert bleibt.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/shot.ps1 -Out <Ordner> [-Size 1600x900] [-Felder]
# -Felder nimmt nur die 15 Landschaften ohne HUD als PNG und WebP auf.
param([Parameter(Mandatory = $true)][string]$Out, [string]$Size = '1600x900', [switch]$Felder)
. (Join-Path $PSScriptRoot 'godot.ps1')
Add-Type -AssemblyName System.Windows.Forms

$screen = [System.Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1
$position = if ($screen) { '{0},{1}' -f ($screen.Bounds.X + 40), ($screen.Bounds.Y + 60) } else { '40,60' }
# Die Konsolen-Exe oeffnet ein eigenes Konsolenfenster, deshalb die Fenster-Exe.
$exe = $script:Godot -replace '\.console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath $exe)) { Write-Host 'FEHLER: Godot nicht gefunden (GODOT setzen)'; exit 3 }
$null = New-Item -ItemType Directory -Force $Out
$Out = (Resolve-Path -LiteralPath $Out).ProviderPath -replace '\\', '/'
if (-not (Enter-GodotTurn)) { exit 4 }
$cfg = Join-Path $script:Root 'override.cfg'
try {
  if (-not (Test-Path (Join-Path $script:Root '.godot\global_script_class_cache.cfg'))) {
    $null = Invoke-GodotRun ('--headless --path "' + $script:Root + '" --import') 300
  }
  [IO.File]::WriteAllText($cfg, "[display]`nwindow/size/no_focus=true`n")
  $extra = if ($Felder) { ' --felder' } else { '' }
  $r = Invoke-GodotRun ('--path "' + $script:Root + '" --position ' + $position + ' --resolution ' + $Size + ' --fixed-fps 60 -- --shot "' + $Out + '"' + $extra) 180 $exe
  $r.lines | Where-Object { $_ -cmatch '^SHOT |ERROR' } | ForEach-Object { Write-Host $_ }
  if ($r.code -eq 0 -and ($r.lines -cmatch 'SCRIPT ERROR|Parse Error|ERROR:')) { exit 3 }
} finally {
  Remove-Item -LiteralPath $cfg -Force -ErrorAction SilentlyContinue
  Exit-GodotTurn
}
exit $r.code
