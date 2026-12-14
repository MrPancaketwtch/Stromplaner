#!/usr/bin/env bash
# Schreibt den Release-Text auf GitHub: Neuerungen aus dem Changelog plus Download-Tabelle.
# Aufruf: scripts/release-notizen.sh v1.6.0   (braucht GH_TOKEN und GH_REPO)
set -euo pipefail

VERSION="$1"
V="${VERSION#v}"
BETA=""
case "$V" in *-*) BETA="> **Beta-Version zum Testen** – kann noch Fehler enthalten. Installierte Stromplaner-Versionen aktualisieren sich nicht automatisch auf Betas; wer eine Beta installiert, bekommt spätere Betas und die fertige Version als Update."; esac
# „## Neu in …“ liest auch der Update-Dialog auf dem Mac
NEU="$(node "$(dirname "$0")/changelog-notizen.js" "$V")"
NOTIZEN="$(mktemp)"

cat > "$NOTIZEN" << NOTES
${BETA}

${NEU}

## Herunterladen

| Plattform | Datei |
|---|---|
| 🪟 **Windows** | \`Stromplaner-Setup-${V}.exe\` |
| 🍎 **macOS (Apple Silicon / M-Series)** | \`Stromplaner-${V}-arm64.dmg\` |
| 🍎 **macOS (Intel)** | \`Stromplaner-${V}.dmg\` |
| 🤖 **Android (Handy-App)** | \`Stromplaner-${V}.apk\` |
| 🌐 **PWA (Web)** | [Jetzt öffnen](https://mrpancaketwtch.github.io/Stromplaner/) |

> **macOS-Hinweis:** Beim ersten Öffnen meldet macOS, dass die App nicht überprüft werden kann. Dann unter **Systemeinstellungen → Datenschutz & Sicherheit** ganz unten **Dennoch öffnen** wählen (bis macOS 14 geht auch Rechtsklick auf die App → **Öffnen**).
>
> **Android:** Die APK wird einige Minuten nach den Desktop-Dateien angehängt. Zum Installieren „Installation aus unbekannten Quellen“ für den Browser bzw. Dateimanager erlauben.

---

Die anderen Dateien (\`.yml\`, \`.blockmap\`, \`.zip\`) werden intern für automatische In-App-Updates benötigt und müssen nicht manuell heruntergeladen werden.
NOTES

gh release edit "$VERSION" --repo "$GH_REPO" --notes-file "$NOTIZEN"
