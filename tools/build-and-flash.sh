#!/bin/zsh
# Prueft die Konfiguration des Bildschirms, baut die Firmware mit ESPHome, spielt sie auf und liest danach
# den freien Speicher und Fehler aus dem Geraete-Log.
#
#   zsh tools/build-and-flash.sh           ueber USB (das Board muss am Kabel haengen)
#   zsh tools/build-and-flash.sh ota       ueber das WLAN (das Board muss im Netzwerk erreichbar sein)
#
# Einstellungen ueber Umgebungsvariablen:
#   ESPHOME_PY     Python mit dem zu verwendenden ESPHome, z. B. .venv/bin/python.
#                  Ohne Angabe wird "esphome" aus dem PATH benutzt.
#                  Tessera verlangt eine Version der Reihe 2026.11 (mindestens 2026.11.1).
#   ESPHOME_DIR    Ordner mit den drei Konfigurationsdateien und der secrets.yaml. Standard: ~/esphome
#   USB_PORT       Anschluss des Boards. Standard: /dev/cu.usbmodem1401 (mit "ls /dev/cu.*" herausfinden)
#   DEVICE_HOST    Adresse des Boards im Netzwerk. Standard: esp-screen-kinderzimmer.local
setopt err_exit

ESPHOME_DIR="${ESPHOME_DIR:-$HOME/esphome}"
KONFIG="esp-screen-kinderzimmer.yaml"
USB_PORT="${USB_PORT:-/dev/cu.usbmodem1401}"
DEVICE_HOST="${DEVICE_HOST:-esp-screen-kinderzimmer.local}"
if [[ -n "$ESPHOME_PY" ]]; then
  PYTHON=("$ESPHOME_PY")
else
  PYTHON=(esphome)
fi
LOGORDNER="${TMPDIR:-/tmp}/kinderzimmer-build"
mkdir -p "$LOGORDNER"

if [[ "$1" == "ota" ]]; then
  ZIEL="$DEVICE_HOST"
  UEBER="WLAN"
else
  ZIEL="$USB_PORT"
  UEBER="USB"
fi

cd "$ESPHOME_DIR"
[[ -f "$KONFIG" ]] || { echo "Konfiguration nicht gefunden: $ESPHOME_DIR/$KONFIG"; exit 1; }
[[ -f models/hey_bobo/manifest.json ]] || echo "Hinweis: models/hey_bobo fehlt (siehe README); der Build schlaegt dann daran fehl."

sauber() { sed -E 's/\x1b\[[0-9;]*m//g' "$1" | tr '\r' '\n'; }
geraete_log() { sauber "$LOGORDNER/geraet.log" | grep -E '^\[[0-9:.]+\]\['; }

print "Konfiguration pruefen ($(date '+%H:%M:%S'))"
"${PYTHON[@]}" -m esphome config "$KONFIG" > "$LOGORDNER/config.log" 2>&1 || {
  print "KONFIGURATION FEHLGESCHLAGEN"; sauber "$LOGORDNER/config.log" | grep -v -E '^INFO|^WARNING|^image:|^  ' | tail -8; exit 1; }

print "Bauen ($(date '+%H:%M:%S'))"
"${PYTHON[@]}" -m esphome compile "$KONFIG" > "$LOGORDNER/compile.log" 2>&1 || {
  print "BUILD FEHLGESCHLAGEN"; sauber "$LOGORDNER/compile.log" | grep -i -E 'error|undefined|overflow' | tail -8; exit 1; }

if [[ "$UEBER" == "USB" ]]; then
  [[ -e "$USB_PORT" ]] || { echo "Board ist nicht am USB ($USB_PORT); fuer das WLAN 'ota' als Argument angeben"; exit 1; }
else
  ping -c 2 -t 3 "$DEVICE_HOST" > /dev/null 2>&1 || { echo "Board ist nicht im Netzwerk erreichbar ($DEVICE_HOST)"; exit 1; }
fi

print "Aufspielen ueber $UEBER ($(date '+%H:%M:%S'))"
"${PYTHON[@]}" -m esphome upload "$KONFIG" --device "$ZIEL" > "$LOGORDNER/upload.log" 2>&1 || {
  print "UPLOAD FEHLGESCHLAGEN"; tail -5 "$LOGORDNER/upload.log"; exit 1; }
print "Aufgespielt ($(date '+%H:%M:%S'))"

"${PYTHON[@]}" -m esphome logs "$KONFIG" --device "$ZIEL" > "$LOGORDNER/geraet.log" 2>&1 &
LOGPID=$!
sleep 60
kill $LOGPID 2>/dev/null || true

print "=== SPEICHER IM CHIP"
geraete_log | grep -E 'health:(1768|1776|1797|1803)|heap_watch:1[0-9]+\]|failed allocations' | tail -6 | cut -c1-170
print "=== WECKWOERTER, AUDIO, FEHLER"
geraete_log | grep -i -E 'wake|micro_wake|audio|voice|\[E\]|abort|Guru' | grep -v -E 'pressure:|lvgl took' | tail -10 | cut -c1-190
print "=== ENDE ($(date '+%H:%M:%S')) | Protokolle: $LOGORDNER"
