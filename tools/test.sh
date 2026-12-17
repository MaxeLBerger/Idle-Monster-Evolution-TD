#!/usr/bin/env bash
# Wie tools/test.ps1, für Linux und CI: Import, Unit-Tests, Autotest; mit --export der Export-Rauchtest.
# Exit: 0 grün, 1 rot, 2 Zeitlimit, 3 Start-/Skriptfehler. Godot: Variable GODOT, sonst "godot" im PATH.
# Unter Windows (Git Bash) übernimmt test.ps1, damit nur ein Godot gleichzeitig läuft (Mutex).
# QUELLTAL_DIRECT=1 schaltet das ab, nur wenn der Aufrufer den Mutex schon hält.
set -u

EXPORT=0
for arg in "$@"; do
	case "$arg" in
		--export) EXPORT=1 ;;
		*) echo "FEHLER: unbekanntes Argument: $arg"; exit 3 ;;
	esac
done

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && { pwd -W 2>/dev/null || pwd; })"

case "$(uname -s)" in
	MINGW* | MSYS* | CYGWIN*)
		if [ "${QUELLTAL_DIRECT:-0}" != 1 ]; then
			flags=()
			[ "$EXPORT" = 1 ] && flags+=(-Export)
			exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$HERE/test.ps1" ${flags[@]+"${flags[@]}"}
		fi
		;;
esac

GODOT="${GODOT:-godot}"
if ! command -v "$GODOT" >/dev/null 2>&1; then
	echo "FEHLER: Godot nicht gefunden: $GODOT (Variable GODOT setzen)"
	exit 3
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
LOG="$WORK/lauf.log"
RC=0
PASSED=0
FAILED=0
WARNINGS=0
START=$SECONDS

# step NAME ZEITLIMIT ERGEBNIS_PFLICHT STRENG ARBEITSORDNER GODOT-ARGUMENTE...
step() {
	local name=$1 limit=$2 need_summary=$3 strict=$4 dir=$5
	shift 5
	[ "$RC" -eq 0 ] || return 0
	echo "== $name"
	local code=0
	(cd "$dir" && timeout --kill-after=10 "$limit" "$GODOT" --headless "$@") >"$LOG.roh" 2>&1 || code=$?
	sed 's/\x1b\[[0-9;]*m//g' "$LOG.roh" | tr -d '\r' >"$LOG"

	local pattern='SCRIPT ERROR|Parse Error'
	[ "$strict" = 1 ] && pattern="$pattern|ERROR:"
	[ "$need_summary" = 1 ] && grep -aE '^(  FEHL |SUMMARY )' "$LOG"
	WARNINGS=$((WARNINGS + $(grep -acE '^(ERROR|WARNING):|[Ll]eaked' "$LOG")))
	grep -aE '^(ERROR|WARNING):|[Ll]eaked' "$LOG" | head -n5 | sed 's/^/  Hinweis: /'

	local sum errors
	sum="$(grep -aE 'SUMMARY .*passed=[0-9]+ failed=[0-9]+' "$LOG" | tail -n1)"
	if [ -n "$sum" ]; then
		PASSED=$((PASSED + $(echo "$sum" | sed -E 's/.*passed=([0-9]+).*/\1/')))
		FAILED=$((FAILED + $(echo "$sum" | sed -E 's/.*failed=([0-9]+).*/\1/')))
	fi
	errors="$(grep -aE "$pattern" "$LOG" | grep -avE '^  (ok|FEHL) ' | head -n10)"
	if [ -n "$errors" ]; then
		echo "$errors" | sed 's/^/  /'
		RC=3
	elif [ "$code" = 124 ] || [ "$code" = 137 ] || [ "$code" = 2 ]; then
		echo "FEHLER: Zeitlimit ($name)"
		RC=2
	elif [ "$code" != 0 ]; then
		tail -n15 "$LOG" | sed 's/^/  /'
		RC=1
	elif [ "$need_summary" = 1 ] && [ -z "$sum" ]; then
		echo "FEHLER: kein Ergebnis ($name)"
		RC=3
	fi
}

export_smoke() {
	mkdir -p "$ROOT/export" "$WORK/leer"
	: >"$ROOT/export/.gdignore"
	local entry preset id pack
	for entry in "Windows Desktop:windows" "Android:android"; do
		preset="${entry%:*}"
		id="${entry##*:}"
		pack="$ROOT/export/smoke-$id.pck"
		rm -f "$pack" # ein altes Paket darf nie bestehen
		step "export $id" 300 0 1 "$ROOT" --path "$ROOT" --export-pack "$preset" "$pack"
		[ "$RC" -eq 0 ] || return
		if [ ! -f "$pack" ]; then
			echo "FEHLER: kein Paket ($id)"
			RC=3
			return
		fi
		# Aus einem leeren Ordner, damit res:// sicher aus dem Paket kommt.
		step "probe $id" 120 1 1 "$WORK/leer" --main-pack "$pack" --script res://scripts/platform/export_probe.gd
		step "autotest $id" 180 1 1 "$WORK/leer" --main-pack "$pack" --fixed-fps 60 -- --autotest
	done
}

step import 300 0 0 "$ROOT" --path "$ROOT" --import
step unit 300 1 0 "$ROOT" --path "$ROOT" --script res://tests/run_tests.gd
step autotest 180 1 0 "$ROOT" --path "$ROOT" --fixed-fps 60 -- --autotest
[ "$EXPORT" = 1 ] && [ "$RC" -eq 0 ] && export_smoke

echo "SUMMARY suite=test.sh passed=$PASSED failed=$FAILED warnings=$WARNINGS duration_s=$((SECONDS - START)) exit=$RC"
exit "$RC"
