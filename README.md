# Tessera auf dem LCDWIKI / diymore ES3C28P (2,8 Zoll, ESP32-S3)

Diese Konfiguration bringt die [Tessera](https://github.com/MaxGramser/homeassistant_espscreen)-Firmware
(0.77.0, Stand 20.12.2026) auf ein Board, das Tessera offiziell noch nicht kennt:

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
| `esp-screen-kinderzimmer.plugins.yaml` | Die Plugins (Voice-Assistent, Tipp-Sound) und die Weckwörter |
| `tools/build-and-flash.sh` | Prüfen, bauen, aufspielen und den Speicher aus dem Geräte-Log ablesen |

## Was funktioniert

Geprüft an einem Board mit ESPHome 2026.11.2 und 2026.11.3:

- Display, Touch und WLAN-Verbindung zu Home Assistant
- Kachel-Aktionen und Seitenwechsel
- Voice-Assistent: Weckwort auf dem Bildschirm, Antwort von Home Assistant über den Lautsprecher
- Elf Weckwörter zur Auswahl (siehe unten). Am Board getestet sind „Hey Bobo", „Hey Google" und das deutsche
  Modell für „Computer", das nicht zuverlässig genug erkannte und deshalb durch das englische ersetzt wurde.
  Ob das englische Modell für „Computer" und die übrigen Weckwörter zuverlässig erkennen, ist am Board noch
  nicht geprüft.
- Tipp-Sound: eingebaut, ob er hörbar ist, wurde nicht bestätigt
- Update über das WLAN
- BOOT-Taste, RGB-Leuchtdiode mit Effekten und eine Schaltfläche für den Sprachassistenten als Entitäten in
  Home Assistant (siehe unten). Ob Taste, Leuchtdiode und Schaltfläche am Board reagieren, ist noch nicht am Gerät
  geprüft; nur ihre Entitäten und die Effekt-Liste wurden abgefragt.

## Taste und Leuchtdiode

| Entität in Home Assistant | Funktion |
| --- | --- |
| **Button** | Zeigt an, solange die BOOT-Taste gedrückt ist; geeignet für Automationen |
| **Button as standby** | Schalter: Ein Druck auf die Taste schaltet den Standby aus oder weckt den Bildschirm, solange er eingeschaltet ist |
| **LED** | Licht: die RGB-Leuchtdiode auf der Vorderseite, mit Farbe und Helligkeit; nach jedem Start aus |
| **Assistent starten** | Schaltfläche: Der Sprachassistent beginnt zuzuhören, als wäre das Weckwort gesagt worden |

Die LED hat drei Effekte, die auf dem Board laufen: **Pulsieren**, **Pulsieren langsam** und **Farbwechsel**. Das
Pulsieren nimmt die Farbe, die gerade eingestellt ist. Zustand der LED mitsamt Farbe und Effekt lässt sich in
Home Assistant als Szene speichern.

Ob **Assistent starten** den Assistenten genauso zuverlässig beginnt wie ein Weckwort, ist am Board noch nicht
geprüft.

Die Taste ist über das Tessera-Paket für Standby-Tasten eingebunden, die Leuchtdiode direkt über ESPHome, weil
Tessera für diesen Typ keine Vorlage hat. Anders als bei den offiziellen Tessera-Boards lässt sich der Standby über
die Taste abschalten; das ist in `esp-screen-kinderzimmer.local.yaml` eingerichtet.

Die Anschlüsse stammen aus dem Tessera-Pull Request #485: die Taste an GPIO0, die Leuchtdiode an GPIO42.

## Weckwörter

In der Einstellung **Wake phrase** (in Home Assistant und am Bildschirm) stehen elf Weckwörter zur Auswahl.
Lauschen tut jeweils nur das ausgewählte.

| Weckwort | Herkunft des Modells |
| --- | --- |
| Okay Nabu, Hey Jarvis, Hey Mycroft | Offizielle Modelle, im Voice-Assistent-Plugin enthalten |
| Alexa | Offizielles Modell des ESPHome-Modellverzeichnisses |
| Okay Computer, Hey Home Assistant, Hey Peppa Pig | Experimentelle Modelle des ESPHome-Modellverzeichnisses |
| Hey Bobo, Hey Google, Computer, Hi Peppa | Bibliothek von [microwakeword.com](https://microwakeword.com) |

Einiges ist dabei zu wissen:

- **„Hey Bobo" erkennt mit einem Modell für „Hey Bob".** Für „Hey Bobo" selbst gibt es kein Modell. Das Modell
  für „Hey Bob" reagierte in einem Test am Mikrofon auch auf „Hey Bobo". Es kann deshalb auch ansprechen, wenn
  jemand nur „Hey Bobo" sagt: Das Modell heißt „Hey Bob", und die Bibliothek misst seine Erkennung unter
  schwierigen Bedingungen mit rund 20 %. Damit in Home Assistant nicht „Hey Bob" steht, liegt eine eigene Kopie
  der Modelldatei im ESPHome-Ordner (siehe „Einrichten"), in der als Wort „Hey Bobo" eingetragen ist.
- **„Computer" nutzt das englische Modell.** Es erkennt laut Bibliothek besser als das deutsche. Ob die
  Aussprache dabei eine Rolle spielt, ist nicht geprüft.
- **„Hi Peppa" ist nicht „Hey Peppa".** Für „Hey Peppa" und für „Okay Google" gibt es in der Bibliothek kein
  Modell. Ob das Modell für „Hi Peppa" auch auf „Hey Peppa" reagiert, ist nicht geprüft.
- **Die Bibliothek liegt auf einer Website von Dritten.** Die Modelle für Hey Google, Computer und Hi Peppa
  werden beim Bauen von microwakeword.com geladen; ist die Seite nicht erreichbar, scheitert der Build. Die
  Modelle dürfen nur privat und nicht kommerziell genutzt werden.
- **Zwei Listen in Home Assistant:** Neben der Auswahl **Wake phrase** zeigt Home Assistant für jedes Modell
  einen eigenen Schalter. Dieser Schalter gehört zum Modell und dient nicht zur Auswahl.

## Einschränkungen

- **Tessera hält das Board für ein anderes.** Der Bildschirm meldet sich als „Waveshare P4 4 Zoll", weil Tessera
  das Voice-Assistent-Plugin nur für Boards mit Mikrofon und Lautsprecher anbietet. Die Vorschau im
  Tessera-Editor wird deshalb für ein 720 × 720 Pixel großes Display gezeichnet und passt nicht zum
  2,8-Zoll-Display. Das Raster nicht im Editor verändern: stehend 1 Spalte und 4 Zeilen, liegend 2 Spalten
  und 3 Zeilen.
- **Keine Kacheln mit Kamerabildern.** Das Display ist dafür zu klein.
- **Nicht angebunden:** der MicroSD-Slot. Weder Tessera noch Home Assistant haben dafür eine Verwendung, und die
  Belegung seiner Anschlüsse ist nicht vollständig bekannt.
- **Kein Bluetooth-Proxy.** Er lässt sich auf diesem Board zwar starten, kostet aber viel Arbeits-speicher im Chip:
  Mit ihm in der Firmware blieben nach dem Start rund 46 KB frei, beim Start der Spracherkennung rund 24 KB,
  in einem Lauf 8,5 KB. Ohne ihn sind es rund 137 KB und rund 121 KB. Die Anleitung des Plugins sieht ihn
  ohnehin nur für Boards mit ESP32-P4 vor. Er ist deshalb nicht eingebaut.

## Einrichten

1. Die drei Dateien in den Konfigurationsordner von ESPHome legen.
2. Den Ordner `models/hey_bobo` im ESPHome-Ordner anlegen (für das Weckwort „Hey Bobo", siehe unten). Er gehört
   nicht zu diesem Repository, weil die Nutzungsbedingungen von microwakeword.com das Veröffentlichen nicht
   erlauben.
3. In der `secrets.yaml` dieses Ordners fünf Einträge anlegen: `wifi_ssid`, `wifi_password`,
   `ota_password`, `esp_screen_kinderzimmer__encryption_key` (ein Basis64-Schlüssel mit 32 Bytes) und
   `esp_screen_kinderzimmer__ap_password` (mindestens 8 Zeichen).
4. Firmware bauen und auf das Board schreiben. Das Skript aus diesem Repository prüft, baut, spielt auf und
   liest danach den freien Speicher aus dem Geräte-Log:

   ```sh
   zsh tools/build-and-flash.sh        # über USB
   zsh tools/build-and-flash.sh ota    # über das WLAN
   ```

   Ohne das Skript geht es mit `esphome run esp-screen-kinderzimmer.yaml`.

   Tessera verlangt eine Version der Reihe 2026.11 (mindestens 2026.11.1). Mit einer Version 2026.12
   verweigert die Tessera-Firmware den Build. Das Skript benutzt `esphome` aus dem Pfad; eine andere Installation
   wird mit `ESPHOME_PY` angegeben (siehe Kopf des Skripts).
5. In Home Assistant den Bildschirm unter **Einstellungen → Geräte & Dienste → ESPHome** mit seiner
   IP-Adresse und dem Schlüssel `esp_screen_kinderzimmer__encryption_key` hinzufügen.
6. Am Gerät unter **Konfigurieren** erlauben, dass es Aktionen ausführen darf.
7. Das Weckwort in der Einstellung **Wake phrase** auswählen.

### Den Ordner für „Hey Bobo" anlegen

Im ESPHome-Ordner den Ordner `models/hey_bobo` anlegen und darin zwei Dateien speichern:

- `hey_bobo.tflite`: die Modelldatei von `https://microwakeword.com/api/models/1199/model.tflite`
- `manifest.json`: die Beschreibung von `https://microwakeword.com/api/models/1199/manifest.json`, darin bei
  `"wake_word"` den Wert `"Hey Bobo"` und bei `"model"` den Wert `"hey_bobo.tflite"` eintragen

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
