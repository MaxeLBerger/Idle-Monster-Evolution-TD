# Gemeinsame Helfer (ASCII-only). Alle Godot-Laeufe aller Sessions laufen nacheinander (ein Mutex).
# Godot-Pfad: Umgebungsvariable GODOT, sonst der Standardpfad unten.

$script:Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path.TrimEnd('\')
$script:Godot = if ($env:GODOT) { $env:GODOT } else { Join-Path $env:USERPROFILE 'Downloads\win64-g472-s165-gs424-editor\godotsteam.472.editor.win64.console.exe' }

function Enter-GodotTurn([int]$WaitS = 900) {
  $script:Mutex = New-Object System.Threading.Mutex($false, 'Local\quelltal-godot')
  try { $got = $script:Mutex.WaitOne(0) } catch [System.Threading.AbandonedMutexException] { $got = $true }
  if (-not $got) {
    Write-Host 'Warte: ein anderer Godot-Lauf ist aktiv ...'
    try { $got = $script:Mutex.WaitOne($WaitS * 1000) } catch [System.Threading.AbandonedMutexException] { $got = $true }
  }
  return $got
}

function Exit-GodotTurn {
  if ($script:Mutex) { $script:Mutex.ReleaseMutex(); $script:Mutex.Dispose(); $script:Mutex = $null }
}

# Startet Godot mit Zeitlimit. Rueckgabe: @{ code; lines }. Bei Zeitlimit wird nur der eigene Prozessbaum beendet.
function Invoke-GodotRun([string]$ArgLine, [int]$TimeoutS, [string]$Exe = $script:Godot, [string]$WorkDir = '') {
  $tmp = Join-Path $env:TEMP ('quelltal-run-{0}-{1}' -f $PID, [IO.Path]::GetRandomFileName())
  if (-not $WorkDir) { $WorkDir = (Get-Location).ProviderPath }
  $p = Start-Process -FilePath $Exe -ArgumentList $ArgLine -WorkingDirectory $WorkDir -NoNewWindow -PassThru -RedirectStandardOutput "$tmp.out" -RedirectStandardError "$tmp.err"
  $null = $p.Handle
  $code = 2
  try {
    if ($p.WaitForExit($TimeoutS * 1000)) { $p.WaitForExit(); $code = $p.ExitCode }
  } finally {
    if (-not $p.HasExited) { & taskkill.exe /T /F /PID $p.Id | Out-Null }
  }
  # Godot setzt auch umgeleitet Farbcodes vor Zeilen: weg damit, sonst greifen "^ERROR:" und Co. nicht.
  $lines = @(Get-Content "$tmp.out", "$tmp.err" -Encoding utf8 -ErrorAction SilentlyContinue | ForEach-Object { $_ -replace '\x1b\[[0-9;]*m', '' })
  Remove-Item "$tmp.out", "$tmp.err" -Force -ErrorAction SilentlyContinue
  return @{ code = $code; lines = $lines }
}
