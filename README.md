# Flucht aus dem Nebelgarten

Ein gruseliges Verfolgungsspiel: Vier Kinder gegen den Laternenmann.

## Spielen

1. [Nebelgarten-Setup.exe herunterladen](https://github.com/Imasie/nebelgarten/raw/main/download/Nebelgarten-Setup.exe) und starten.
3. Windows zeigt vielleicht „Der Computer wurde durch Windows geschützt“. Dann auf **Weitere Informationen** und **Trotzdem ausführen** klicken.

Das Spiel sucht beim Start selbst nach Updates und bietet sie zum Neustart an.

## Zusammen spielen (direkt, ohne Server)

1. Einer klickt auf **Lobby erstellen**.
2. Jeder Freund klickt auf **Beitreten** und schickt dem Host seinen Beitritts-Code.
3. Der Host fügt den Code in der Lobby ein und schickt den Antwort-Code zurück.
4. Der Freund fügt den Antwort-Code ein und klickt auf **Verbinden**.

## Ein Update veröffentlichen

1. In `spiel/index.html` die Zahl bei `const GAME_VERSION` erhöhen.
2. `update/index.html` ist dieselbe Datei, nur mit `<script src="three.min.js">` statt dem cdnjs-Link.
3. In `update/version.json` dieselbe Zahl eintragen. Die App lädt das Update beim nächsten Start.

## Ordner

- `spiel/index.html` – das Spiel
- `update/` – das holt sich die App als Update
- `app/` – Windows-App (Electron) mit Update-System und Setup-Skript
