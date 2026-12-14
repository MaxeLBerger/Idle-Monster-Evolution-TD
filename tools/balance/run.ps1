# Headless Balance-Laeufer (ASCII-only). Alle Godot-Laeufe teilen sich den Mutex aus tools/godot.ps1.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/balance/run.ps1 [-Nur start|fortschritt|endlos|meta]
param([string]$Nur = '')
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
. (Join-Path $PSScriptRoot '..\godot.ps1')

if (-not (Test-Path -LiteralPath $script:Godot)) { Write-Host 'FEHLER: Godot nicht gefunden (GODOT setzen)'; exit 3 }
if (-not (Enter-GodotTurn)) { exit 4 }
try {
  $base = '--headless --path "' + $script:Root + '"'
  $null = Invoke-GodotRun "$base --import" 300
  $extra = if ($Nur) { ' -- --nur=' + $Nur } else { '' }
  $r = Invoke-GodotRun ($base + ' --script res://tools/balance/balance.gd' + $extra) 600
  $r.lines | ForEach-Object { Write-Host $_ }
} finally {
  Exit-GodotTurn
}
exit $r.code
