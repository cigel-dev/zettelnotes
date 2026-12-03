# ZettelNotes

**ZettelNotes** ist ein Rofi-basierter **Org-Mode-, Projekt- & Denote-Zettelkasten-Manager** für Linux (Wayland / Niri & X11).  
Es verbindet schnelle Gedankenerfassung (`inbox.org`), projektbezogene Org-Notizen (`projects/`) und einen vollwertigen **Denote-Zettelkasten** (`denote/`) mit direkter Übergabe an **ZettelTodo** (`todo.org`) und **Emacs**.

> Fork & Weiterentwicklung von [ButterNotes](https://github.com) (GPL-2.0) – angepasst an einen reinen Org-Mode- & Denote-Workflow.

---

## Features

- **Denote-Zettelkasten (`~/org/denote/`)**
  - Erzeugt 100 % Denote-konforme Dateinamen: `YYYYMMDDTHHMMSS--slug__tag1_tag2.org` (inkl. sauberer Umlaut-Umwandlung `ä→ae`, `ö→oe`, `ü→ue`, `ß→ss`).
  - Schreibt den vollständigen Denote-Org-Header (`#+title:`, `#+date:`, `#+filetags:`, `#+identifier:`).
  - **Rofi-Multi-Select** (`Tab` / `Shift+Enter`) für deine **14 Kern-Schlagwörter** sowie freie eigene Tags.
  - **Tag-Filter** (`Alt+t`), **Denote-Link-Kopie** (`[[denote:ID][Titel]]`) und **Follow-up-Aufgaben** direkt nach ZettelTodo.
- **Schnelle Inbox (`~/org/inbox.org`)**
  - Sekundenschnelle Erfassung über Rofi-Popup (`--quick`) oder Zwischenablage (`--quick-clip`).
  - Ein-Klick-Triage: Inbox-Eintrag direkt **in einen Denote-Zettel umwandeln**, **an ZettelTodo übergeben** oder **in ein Projekt verschieben**.
- **Projekt-Verwaltung (`~/org/projects/<projekt>/`)**
  - Verwaltet `.org`-Dateien pro Projektordner mit automatischem Org-Grundgerüst (`* Übersicht`, `* Aufgaben`, `* Notizen`).
- **Globale Volltextsuche**
  - Durchsucht gleichzeitig Inbox, alle Projekt-`.org`-Dateien und den gesamten Denote-Zettelkasten und öffnet Treffer direkt im Editor (`emacsclient`).

---

## Die 14 Kern-Schlagwörter (Denote)

Beim Erstellen oder Filtern eines Denote-Zettels stehen folgende 14 Standard-Tags per Mehrfachauswahl (`Tab`) bereit:

| Kategorie | Schlagwörter |
| :--- | :--- |
| **Wissen & Struktur** | `konzept`, `wissen`, `referenz`, `anleitung` |
| **Technik & Systeme** | `architektur`, `system`, `integration`, `sicherheit` |
| **Arbeit & Reflexion** | `projekt`, `entscheidung`, `review`, `ideen` |
| **Probleme & Aktionen** | `fehler`, `todo` |

*(Eigene Schlagwörter können zusätzlich jederzeit direkt im Rofi-Prompt eingetippt werden.)*

---

## Installation

### Voraussetzungen
- `rofi` (Wayland-Fork empfohlen unter Niri, z. B. `rofi-wayland`)
- `wl-clipboard` (`wl-copy` / `wl-paste`) unter Wayland oder `xclip` unter X11
- `libnotify` (`notify-send`, optional für Desktop-Benachrichtigungen)
- `emacs` / `emacsclient` (oder ein anderer `$EDITOR`)

### Einrichten
```bash
git clone git@github.com:cigel-dev/zettelnotes.git ~/Projekte/zettelnotes
cd ~/Projekte/zettelnotes
./install.sh
```

Installierte Pfade:
- Skript: `~/.local/bin/zettelnotes`
- Rofi-Themes: `~/.config/zettelnotes/theme.rasi` & `quick.rasi`
- Org-Datenverzeichnis: `~/org/` (`inbox.org`, `projects/`, `denote/`)

---

## Verwendung (CLI & Rofi)

### Rofi-Oberfläche
```bash
zettelnotes                  # Hauptmenü öffnen
zettelnotes --denote-new     # Direkt neuen Denote-Zettel anlegen
zettelnotes --quick          # Kompaktes Quick-Note-Popup (Inbox)
zettelnotes --quick-clip     # Quick-Note mit Inhalt der Zwischenablage
```

### Tastenkürzel in Rofi

| Ansicht | Kürzel | Aktion |
| :--- | :--- | :--- |
| **Denote-Browser** | `Enter` | Aktionsmenü (Emacs öffnen, Follow-up Todo, Denote-Link kopieren, Löschen) |
| **Denote-Browser** | `Alt+a` | Neuen Denote-Zettel erstellen |
| **Denote-Browser** | `Alt+t` | Nach Kern-Schlagwort filtern |
| **Denote-Browser** | `Alt+d` | Markierten Zettel löschen |
| **Inbox** | `Alt+a` / `Alt+d` / `Alt+e` | Neue Notiz / Löschen / `inbox.org` im Editor öffnen |
| **Tag-Auswahl** | `Tab` / `Shift+Enter` | Mehrere Schlagwörter markieren |

### Kommandozeile (CLI)
```bash
# Denote Zettelkasten
zettelnotes denote                                 # Rofi-Denote-Browser
zettelnotes denote new "Niri IPC Architektur" "architektur,system"
zettelnotes denote list [tag]                      # Alle Zettel (optional nach Tag)
zettelnotes denote search "emacs"                  # Volltextsuche im Zettelkasten

# Inbox
zettelnotes add "Kurzer Gedanke"                   # Notiz in inbox.org speichern
zettelnotes clip                                   # Zwischenablage speichern
zettelnotes list                                   # Inbox-Notizen anzeigen
zettelnotes rm 1                                   # Notiz Nr. 1 löschen
zettelnotes undo                                   # Letzte Löschung/Änderung rückgängig

# Projekte
zettelnotes project                                # Projekte auflisten
zettelnotes project new homelab                    # Neues Projekt anlegen
zettelnotes project homelab add "Backup prüfen"    # Notiz an notes.org anhängen
```

---

## Integration mit Niri & Emacs

### Beispiel-Keybinds für Niri (`~/.config/niri/config.kdl`)
```kdl
binds {
    Mod+N       { spawn "zettelnotes"; }
    Mod+Shift+N { spawn "zettelnotes" "--denote-new"; }
    Mod+Alt+N   { spawn "zettelnotes" "--quick"; }
}
```

### Umgebungsvariablen (optional)
```bash
export ZETTELNOTES_ORG_DIR="\$HOME/org"
export ZETTELNOTES_DENOTE_DIR="\$HOME/org/denote"
export ZETTELNOTES_EDITOR="emacsclient -c -n"
```

---

## Lizenz & Credits

Veröffentlicht unter der **GNU General Public License v2.0 (GPL-2.0)** – siehe [LICENSE](LICENSE).  
Ursprüngliche Codebasis: [ButterNotes](https://github.com) von Drew (JustAGuyLinux).
