# Tessera auf dem LCDWIKI / diymore ES3C28P (2,8 Zoll, ESP32-S3)

Diese Konfiguration bringt die [Tessera](https://github.com/MaxGramser/homeassistant_espscreen)-Firmware
(0.77.0, Stand 12.12.2026) auf ein Board, das Tessera offiziell noch nicht kennt:

- LCDWIKI ES3C28P, verkauft unter anderem von diymore als „ESP32 S3 Entwicklungsboard mit 2,8 Zoll Touchdisplay"
- ESP32-S3 mit 16 MB Flash und 8 MB PSRAM
- Display: ILI9341V, 240 × 320 Pixel
- Touch: FT6336G, kapazitiv
- Mikrofon und Lautsprecher über einen ES8311-Codec

## Wie es funktioniert

Tessera kennt das Board nicht. Deshalb baut diese Konfiguration die Firmware auf dem offiziellen Profil
**Guition 4 Zoll** auf (gleicher Chip, gleicher Speicher, kapazitiver Touch) und ersetzt darin die Hardware
durch die des ES3C28P. Die Werte für das Board stammen aus dem Tessera-Pull Request
[#485](https://github.com/MaxGramser/homeassistant_espscreen/pull/485).

| Datei | Inhalt |
| --- | --- |
| `esp-screen-kinderzimmer.yaml` | Die Konfiguration: Tessera-Profil, Plugins, Display-Größe, WLAN |
| `esp-screen-kinderzimmer.local.yaml` | Die Hardware des ES3C28P (Display, Touch, Pins) |
| `esp-screen-kinderzimmer.plugins.yaml` | Die Plugins: Voice-Assistent und Tipp-Sound |

## Was funktioniert

Geprüft an einem Board mit ESPHome 2026.11.2 und 2026.11.3:

- Display, Touch und WLAN-Verbindung zu Home Assistant
- Kachel-Aktionen und Seitenwechsel
- Voice-Assistent: Weckwort auf dem Bildschirm, Antwort von Home Assistant über den Lautsprecher
- Sieben Weckwörter zur Auswahl: Okay Nabu, Hey Jarvis, Hey Mycroft, Alexa, Okay Computer,
  Hey Home Assistant und Hey Peppa Pig. Ob die vier letzten zuverlässig erkannt werden, ist am Board
  noch nicht geprüft.
- Tipp-Sound: eingebaut, ob er hörbar ist, wurde nicht bestätigt

## Einschränkungen

- **Tessera hält das Board für ein anderes.** Der Bildschirm meldet sich als „Waveshare P4 4 Zoll", weil Tessera
  das Voice-Assistent-Plugin nur für Boards mit Mikrofon und Lautsprecher anbietet. Die Vorschau im
  Tessera-Editor wird deshalb für ein 720 × 720 Pixel großes Display gezeichnet und passt nicht zum
  2,8-Zoll-Display. Das Raster nicht im Editor verändern: stehend 1 Spalte und 4 Zeilen, liegend 2 Spalten
  und 3 Zeilen.
- **Keine Kacheln mit Kamerabildern.** Das Display ist dafür zu klein.
- **Nicht angebunden:** die BOOT-Taste als Standby-Taste, die RGB-LED und der MicroSD-Slot.
- **Kein Bluetooth-Proxy.** Er lässt sich auf diesem Board zwar starten, kostet aber viel Arbeits-speicher im Chip:
  Mit ihm in der Firmware blieben nach dem Start rund 46 KB frei, beim Start der Spracherkennung rund 24 KB,
  in einem Lauf 8,5 KB. Ohne ihn sind es rund 137 KB und rund 121 KB. Die Anleitung des Plugins sieht ihn
  ohnehin nur für Boards mit ESP32-P4 vor. Er ist deshalb nicht eingebaut.

## Einrichten

1. Die drei Dateien in den Konfigurationsordner von ESPHome legen.
2. In der `secrets.yaml` dieses Ordners fünf Einträge anlegen: `wifi_ssid`, `wifi_password`,
   `ota_password`, `esp_screen_kinderzimmer__encryption_key` (ein Basis64-Schlüssel mit 32 Bytes) und
   `esp_screen_kinderzimmer__ap_password` (mindestens 8 Zeichen).
3. Firmware bauen und über USB auf das Board schreiben:

   ```sh
   esphome run esp-screen-kinderzimmer.yaml
   ```

   Tessera verlangt eine Version der Reihe 2026.11 (mindestens 2026.11.1). Mit einer Version 2026.12
   verweigert die Tessera-Firmware den Build.
4. In Home Assistant den Bildschirm unter **Einstellungen → Geräte & Dienste → ESPHome** mit seiner
   IP-Adresse und dem Schlüssel `esp_screen_kinderzimmer__encryption_key` hinzufügen.
5. Am Gerät unter **Konfigurieren** erlauben, dass es Aktionen ausführen darf.

Der Name des Bildschirms und das WLAN lassen sich in `esp-screen-kinderzimmer.yaml` ändern.

## Liegend oder stehend

Der Bildschirm wird stehend gebaut (240 × 320 Pixel, Raster 1 Spalte und 4 Zeilen); so ist er im Einsatz
getestet. In `esp-screen-kinderzimmer.yaml` steht dafür `LVGL_ROTATION: "0"`. Mit `LVGL_ROTATION: "90"` wird er
liegend gebaut (320 × 240 Pixel, Raster 2 Spalten und 3 Zeilen). Ob Tessera das Layout im Editor richtig
vorschaut, ist in beiden Fällen nicht geprüft.

## Lizenz

Diese Konfiguration baut auf Tessera auf, das unter der
[AGPL-3.0](https://github.com/MaxGramser/homeassistant_espscreen/blob/main/LICENSE) steht. Sie steht unter
derselben Lizenz. Tessera und die Plugins stammen von MaxGramser und ihren jeweiligen Autoren.
