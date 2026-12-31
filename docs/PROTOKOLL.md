# Protokoll C64 <-> Server (TCP, Port 6464)

Jede Nachricht: Länge der Nutzdaten (2 Byte, niederwertiges zuerst), Art (1 Byte), Nutzdaten. Der C64 baut die Verbindung über das Ultimate Command Interface auf. Die Strecke ist unverschlüsselt.

| Server → C64 | Nutzdaten |
|---|---|
| 1 RAUM | Code (4), Token (8), QR-Kantenlänge (1), QR-Zeilen (33 × 5 Byte) |
| 2 DA | Platz, Farbe, Name (8) |
| 3 WEG | Platz |
| 4 JOYSTICKS | 16 Byte, je Platz ein Byte |
| 5 EREIGNIS | Platz, Art, bis 64 Byte |
| 6 STÜCK | Marke, REU-Adresse (3), bis 2048 Byte |
| 7 FERTIG | Marke, Länge (3) |
| 8 FEHLER | Marke |

| C64 → Server | Nutzdaten |
|---|---|
| 1 HALLO | Version, Programmnummer, Token (8) |
| 2 AN HANDY | Platz (255 = alle), Art, Daten |
| 3 DATEI | Marke, REU-Zieladresse (3), Name |
| 4 WEITER | bestätigt ein STÜCK; höchstens 6 sind unbestätigt unterwegs |

Das Token liegt im REU bei `$FEFF00`. Das nächste Programm liest es dort und landet im selben Raum. Ohne Verbindung verfällt ein Raum nach 30 Minuten.

Handys sprechen JSON über WebSocket (`/ws`), Dateien gehen per `POST /up/<Raum>/<Sitzung>/<Art>` (höchstens 8 MB, nur im Arbeitsspeicher).
