# Fertige Programme bauen: export/Quelltal.exe und export/Quelltal.apk (ASCII-only).
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/export.ps1 [-Platform windows|android|all] [-Release] [-Check]
# -Check   nur pruefen, was fuer den Export fehlt (baut nichts).
# -Release Release statt Debug. Android-Release braucht einen eigenen Schluessel (docs/android.md).
# Debug-Programme fuer Windows werden danach mit dem Autotest gestartet.
# Exit: 0 gruen, 1 rot, 2 Zeitlimit, 3 Voraussetzung fehlt, 4 kein Godot-Platz frei.
param([ValidateSet('windows', 'android', 'all')][string]$Platform = 'all', [switch]$Release, [switch]$Check)
. (Join-Path $PSScriptRoot 'godot.ps1')

if (-not (Test-Path -LiteralPath $script:Godot)) { Write-Host 'FEHLER: Godot nicht gefunden (Umgebungsvariable GODOT setzen)'; exit 3 }

# Ordnername der Export-Vorlagen, z. B. "4.7.2.stable".
$version = (& $script:Godot --version | Select-Object -Last 1).Trim()
$version = $version -replace '\.(official|custom_build).*$', ''
$templates = Join-Path $env:APPDATA "Godot\export_templates\$version"

function Get-EditorSetting([string]$Key) {
  $file = Get-ChildItem (Join-Path $env:APPDATA 'Godot') -Filter 'editor_settings-4*.tres' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $file) { return '' }
  $line = Get-Content $file.FullName | Where-Object { $_.StartsWith("$Key = ") } | Select-Object -First 1
  if (-not $line) { return '' }
  return $line.Substring($Key.Length + 3).Trim('"') -replace '\\\\', '\'
}

function Get-Missing([string]$Target) {
  $missing = @()
  $mode = if ($Release) { 'release' } else { 'debug' }
  $template = if ($Target -eq 'windows') { "windows_${mode}_x86_64.exe" } else { "android_${mode}.apk" }
  if (-not (Test-Path -LiteralPath (Join-Path $templates $template))) { $missing += "Export-Vorlage $template in $templates" }
  if ($Target -eq 'android') {
    $sdk = Get-EditorSetting 'export/android/android_sdk_path'
    if (-not $sdk) { $sdk = $env:ANDROID_HOME }
    if (-not $sdk -or -not (Test-Path -LiteralPath (Join-Path $sdk 'platform-tools\adb.exe'))) {
      $missing += 'Android SDK mit platform-tools (Godot: Editor-Einstellungen, Export, Android, Android SDK Path)'
    } elseif (-not (Get-ChildItem (Join-Path $sdk 'build-tools') -Recurse -Filter 'apksigner.bat' -ErrorAction SilentlyContinue)) {
      $missing += 'Android build-tools (apksigner)'
    }
    $java = Get-EditorSetting 'export/android/java_sdk_path'
    if (-not $java) { $java = $env:JAVA_HOME }
    if (-not $java -or -not (Test-Path -LiteralPath (Join-Path $java 'bin\java.exe'))) { $missing += 'Java 17 (JDK)' }
    if ($Release) {
      if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH) { $missing += 'Release-Schluessel (GODOT_ANDROID_KEYSTORE_RELEASE_PATH, _USER, _PASSWORD)' }
    } else {
      $key = Get-EditorSetting 'export/android/debug_keystore'
      if (-not $key -or -not (Test-Path -LiteralPath $key)) { $missing += 'Debug-Schluessel (debug.keystore)' }
    }
  }
  return $missing
}

$targets = if ($Platform -eq 'all') { @('windows', 'android') } else { @($Platform) }
$blocked = @{}
foreach ($t in $targets) {
  $missing = @(Get-Missing $t)
  if ($missing.Count -gt 0) {
    $blocked[$t] = $true
    Write-Host "== $t : es fehlt"
    $missing | ForEach-Object { Write-Host "  - $_" }
  } else {
    Write-Host "== $t : alles da"
  }
}
$exit = if ($blocked.Count -gt 0) { 3 } else { 0 }
if ($Check -or $blocked.Count -eq $targets.Count) { exit $exit }

if (-not (Enter-GodotTurn)) { exit 4 }
try {
  $out = Join-Path $script:Root 'export'
  $null = New-Item -ItemType Directory -Force $out
  [IO.File]::WriteAllText((Join-Path $out '.gdignore'), '')
  $flag = if ($Release) { '--export-release' } else { '--export-debug' }
  $base = '--headless --path "' + $script:Root + '"'
  $null = Invoke-GodotRun "$base --import" 300
  foreach ($t in $targets | Where-Object { -not $blocked[$_] }) {
    $preset = if ($t -eq 'windows') { 'Windows Desktop' } else { 'Android' }
    $file = Join-Path $out $(if ($t -eq 'windows') { 'Quelltal.exe' } else { 'Quelltal.apk' })
    Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue  # ein altes Ergebnis darf nie bestehen
    Write-Host "== export $t"
    $r = Invoke-GodotRun "$base $flag `"$preset`" `"$file`"" 900
    $errors = @($r.lines | Where-Object { $_ -cmatch 'SCRIPT ERROR|Parse Error|ERROR:' })
    if ($r.code -ne 0 -or $errors.Count -gt 0 -or -not (Test-Path -LiteralPath $file)) {
      $r.lines | Select-Object -Last 20 | ForEach-Object { Write-Host "  $_" }
      $exit = 1
      continue
    }
    Write-Host ("  {0} ({1:N1} MB)" -f $file, ((Get-Item -LiteralPath $file).Length / 1MB))
    if ($t -eq 'windows' -and -not $Release) {
      $console = Join-Path $out 'Quelltal.console.exe'
      if (-not (Test-Path -LiteralPath $console)) { $console = $file }
      Write-Host '== Autotest im fertigen Programm'
      $r = Invoke-GodotRun '--headless --fixed-fps 60 -- --autotest' 180 $console $out
      $r.lines | Where-Object { $_ -cmatch '^(  FEHL |SUMMARY )' } | ForEach-Object { Write-Host $_ }
      if ($r.code -ne 0 -or -not ($r.lines -cmatch 'SUMMARY suite=autotest')) { $exit = 1 }
    }
  }
} finally {
  Exit-GodotTurn
}
exit $exit
