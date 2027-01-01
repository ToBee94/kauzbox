# Kauzbox 🦉

Zehn eigenständige Programme für den **C64 Ultimate** und das **Ultimate 64**: 48 MHz, zwei SIDs, 16 MB REU.
Dazu **ein Server** und **ein Raumcode**: Handys scannen den QR-Code auf dem C64 und spielen mit, ohne App. Wer das nächste Programm lädt, bleibt im selben Raum.

> **Stand:** Prototypen, im Bau. Geprüft ist fast alles nur im Emulator. Auf einem echten Ultimate 64 (Core 1.41) laufen Intro, Raumcode, Home Street und Sidify.
> Alle zehn sind spielbar.

![Rattenfänger, Alibi, Kauzplanet, Sidify und Wobblers im Emulator](docs/bilder.png)

![Sixteen Idiots: Eisscholle, Bombe, Zwischenstand](docs/idiots.png)

![Home Street '85: Hamburg, Rathausmarkt, Kartendaten von OpenStreetMap-Mitwirkenden](docs/street.png)

![38911: Kuno meldet sich, der Speicher als Landschaft, das Ende](docs/spuk.png)

## Die Programme

| | Programm | Datei | Worum es geht |
|---|---|---|---|
| 1 | Rattenfänger | `ratten` | Tausende Ratten folgen deiner Flöte auf dem SID |
| 2 | Alibi | `alibi` | Eine Stadt lebt einen Tag, einer wird ermordet, du spulst zurück |
| 3 | Kauzplanet | `planet` | Ein 3D-Planet, der seinen Spielern gehört |
| 4 | Sidify | `sidify` | Der C64 spielt ein Lied vom Handy nach: auf zwei SIDs, mit dem echten Gesang dazu oder als Original in 16 Bit |
| 5 | Six Throats | `throats` | Zwei SIDs singen deine Stimme nach, ohne Samples |
| 6 | Wobblers | `wobblers` | Gemalte Wesen lernen laufen |
| 7 | 38911 | `spuk` | In deinem C64 steckt ein verfluchter C64 |
| 8 | Two Decks | `decks` | DJ-Pult mit einem SID-Tune pro Deck |
| 9 | Home Street '85 | `street` | Mit dem BMX durch deine Straße |
| 10 | Sixteen Idiots | `idiots` | 16 Handys, 16 Gesichter, eine Arena |

Alle laufen auch ohne Server mit Joystick in Port 2 (oder W A S D + J). RUN/STOP halten führt zurück in den Vorraum.

## Einstellungen

| Einstellung | Wert | Ultimate 64 (F2) | C64 Ultimate |
|---|---|---|---|
| RAM Expansion Unit, REU Size | Enabled, 16 MB | C64 and Cartridge Settings | Memory Configuration |
| Command Interface | Enabled | C64 and Cartridge Settings | Memory Configuration |
| Turbo Control | U64 Turbo Registers | U64 Specific Settings | Turbo Settings |
| Map Ultimate Audio $DF20-DFFF (nur Sidify) | Enabled | C64 and Cartridge Settings | Memory Configuration |
| System Mode | PAL | U64 Specific Settings | Video Configuration |
| Zweiter SID (Socket 2 oder UltiSID 2) | `$D420` | SID Addressing | SID-Adressen |

Zu jedem Programm gehört eine gleichnamige `.cfg`. Der C64 Ultimate lädt sie laut Changelog ab Firmware 1.2.0 beim Start von selbst, wenn sie neben dem PRG liegt. Ältere Firmware des Ultimate 64 (zum Beispiel 3.10 mit Core 1.41) kennt das nicht: dort die Werte einmal von Hand einstellen und speichern. Die SID-Adressen stehen nicht in der `.cfg`.

Sidify gibt Gesang und Original über „Ultimate Audio“ aus, den 16-Bit-Sampler im Ultimate, und spielt dann das ganze Lied (bis 4 Minuten). Ist er aus, bleiben 4 Bit über die SIDs und die erste Minute. Die Handyseite sagt Bescheid. Lautstärke: + und - oder auf dem Handy.

Das Programm misst beim Start das Tempo und wählt 48 MHz, auf dem Ultimate 64 Stufe 15 und auf dem C64 Ultimate Stufe 14.

### „Kein Server verbunden“

Der Vorraum zeigt den Grund an:

| Anzeige | Abhilfe |
|---|---|
| Das Command Interface ist aus | Im Menü des C64 Ultimate unter „Memory Configuration“ (Ultimate 64: „C64 and Cartridge Settings“) einschalten, Programm neu starten |
| Im Programm steht keine Adresse | PRG vom Server oder aus `c64` laden, oder F5 drücken und Adresse eintippen |
| `84,UNRESOLVED HOST` | Der C64 findet den Namen nicht: DNS im Netzwerkmenü prüfen, oder mit F5 die IP-Adresse eingeben |
| `11,ERROR ON CONNECT` | Port 6464 am Server nicht erreichbar |

## Server mit Docker

```sh
docker compose --profile https up -d
```

Das fertige Image kommt aus der GitHub-Registry (`ghcr.io/tobee94/kauzbox`, für PC und Raspberry Pi) und wird bei jeder Änderung auf `main` neu gebaut. Es reicht, `compose.yml` auf den Server zu kopieren. Selbst bauen: `--build` anhängen. Neue Version: `docker compose pull`, dann neu starten.

Der Befehl startet den Server und Caddy, der das HTTPS-Zertifikat holt. Hinter einem eigenen Proxy ohne `--profile https` starten und die Domain mit WebSocket auf Port 8080 leiten.

| Port | Wofür |
|---|---|
| 80, 443 | Handys |
| 6464 | C64 Ultimate, direktes TCP. Geht nicht durch einen HTTP-Proxy, bei Cloudflare also „DNS only“ |

Die Domain steht in `compose.yml` (`c64.fuewa.systems`), ändern mit `DOMAIN=...` in einer Datei `.env`.
Die Programme lädt man von der Startseite des Servers oder aus dem Ordner [`c64`](c64), dort ist `c64.fuewa.systems` schon eingetragen (neu erzeugen: `python3 tools/release.py <Adresse>`). Die Dateien in `dist` enthalten keine Adresse. Er trägt dabei seine Adresse in die PRG-Dateien ein. Am C64 lässt sie sich mit F5 ändern.

Im Heimnetz ohne Docker: `cd server && npm ci && node server.js`, dann `http://<Rechner>:8080` öffnen.

![Two Decks: zwei Plattenteller, zwei SIDs](docs/decks.png)

![Six Throats: zwei Eulen singen](docs/throats.png)

Zum Anhören, im Emulator aufgenommen: [Six Throats](docs/ton/throats.mp3), [Sidify](docs/ton/sidify.mp3). Six Throats trifft Vokale und Melodie gut, ganze Sätze versteht man nur mit dem Text auf dem Bildschirm.

![Sidify beim Nachspielen](docs/sidify.png)

## Sixteen Idiots

- **Selfies:** Die Kamera läuft direkt auf der Handy-Seite. Im Menü steht `FOTO` bei allen, die noch knipsen. Drückt jemand Feuer, wartet der C64 auf sie, höchstens 60 Sekunden.
- **Computerspieler:** Der C64 füllt auf acht Leute auf. Taste C im Menü oder der Knopf „C64-Spieler“ am Handy schaltet das ab. Wer allein ist, behält einen Gegner.

## KI in 38911

Kuno, der im Speicher von 38911 sitzt, bekommt freie Antworten von Claude (Anthropic). Der Schlüssel kommt als Umgebungsvariable, am einfachsten in eine Datei `.env` neben `compose.yml` (Vorlage: `.env.example`):

```
ANTHROPIC_API_KEY=...
```

Einen Schlüssel gibt es in der [Claude Console](https://platform.claude.com/). Ohne Schlüssel, ohne Netz oder am Limit spricht Kuno seine festen Sätze. Das Limit steht auf 300 Antworten am Tag für den ganzen Server (`KI_TAG`) und 60 je Raum und Stunde (`KI_RAUM`). Was man Kuno schreibt, geht samt Spielernamen an die Claude API. Sein Charakter steht in `server/apps/spuk-kuno.txt`.

## Kartendaten in Home Street '85

Häuser und Straßen kommen von [OpenStreetMap](https://www.openstreetmap.org/copyright) (© OpenStreetMap-Mitwirkende, ODbL). Der Server schickt die eingegebene Adresse an Nominatim und die auf etwa 100 m gerundete Koordinate an einen Overpass-Dienst. Er speichert nur die Karte, nicht die Adresse. Eigene Dienste stellt man mit `NOMINATIM_URL` und `OVERPASS_URL` ein (bei Overpass mehrere mit Komma).

## Bauen und testen

Benötigt: [cc65](https://cc65.github.io), gcc, Python 3 mit numpy und Pillow, Node 22.

```sh
gcc -O3 -w -o emu/u64 emu/u64.c -lm
python3 tools/build.py            # Ergebnis in dist/
cd server && npm ci && npm test   # echter Server, Emulator und Test-Handys
```

Wie man ein Programm schreibt: `docs/API.md`. Das Netzprotokoll: `docs/PROTOKOLL.md`.

## Herkunft

Intro, Schrift, Klangtreiber und der Emulator stammen aus [Nachtfalter Ultimate](https://github.com/ToBee94/nachtfalter) von Kauzbau Studios.
