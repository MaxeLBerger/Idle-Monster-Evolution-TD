# Rechnet alle Klaenge neu (ASCII-only). Laeuft wie jeder Godot-Lauf ueber den gemeinsamen Mutex.
. (Join-Path $PSScriptRoot '..\godot.ps1')
if (-not (Enter-GodotTurn)) { exit 4 }
try {
  $r = Invoke-GodotRun ('--headless --path "' + $script:Root + '" --script res://tools/audio/rendern.gd') 420
  $r.lines | ForEach-Object { Write-Host $_ }
} finally {
  Exit-GodotTurn
}
exit $r.code
