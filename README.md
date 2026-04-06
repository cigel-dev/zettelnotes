# butternotes

![Made for Debian](https://img.shields.io/badge/Made_for-Debian-A81D33?style=for-the-badge)
![Made for Linux](https://img.shields.io/badge/Made_for-Linux-FCC624?style=for-the-badge)
![Rofi Powered](https://img.shields.io/badge/Rofi-Powered-4EAA25?style=for-the-badge)

Rofi-based note and project manager. Quick capture via rofi, edit in `$EDITOR`.

Part of the butter suite alongside [buttertodo](https://codeberg.org/justaguylinux/buttertodo).

> Part of the [JustAGuy Linux](https://codeberg.org/justaguylinux) productivity toolkit.

## Philosophy

**Inbox workflow** - capture first, organize later:
- Quick capture via rofi input dialogs
- Real editing happens in your `$EDITOR`
- Plain markdown files that sync with mobile apps
- No shell integration required - just launch and go

**Two workflows:**
1. **Notes** (`notes.md`) - timestamped stream of consciousness
2. **Projects** (`projects/<name>/`) - organized documentation with multiple files

---

## Install

```bash
git clone https://codeberg.org/justaguylinux/butternotes.git
cd butternotes && ./install.sh
```

**Dependencies:**
- `rofi` - UI (CLI commands work without it)
- `notify-send` - desktop notifications (optional)
- `xclip` or `wl-clipboard` - clipboard support (optional)

---

## Usage

### Rofi UI

Just run `butternotes` to launch the rofi interface:

```
butternotes → Main Menu
  ├── Notes (n)      → view, add, delete, edit
  │     └── Note     → action menu (replace, copy, delete, edit)
  ├── Projects (n)   → browse, create, delete
  │     └── Project  → file browser (add, edit, delete files)
  ├── Search         → search across everything
  └── + Quick note   → fast capture
```

**Note Actions:** Select a note to get an action menu:
- **Replace** - type new text in rofi (updates timestamp)
- **Move to project** - move note to a project (or create new project)
- **Copy to clipboard** - copy note content
- **Delete** - remove the note
- **Edit in $EDITOR** - open notes.md in your editor

**Keybinds:**
| Key | Action |
|-----|--------|
| `Enter` | Select / Open |
| `Alt+a` | Add new (note, project, or file) |
| `Alt+d` | Delete |
| `Alt+e` | Edit in $EDITOR |
| `Esc` | Back / Quit |

### CLI Commands

```bash
# Notes
butternotes                      # Launch rofi UI
butternotes "quick thought"      # Add note directly
butternotes --quick              # Launcher-style quick-add popup (bind to a key)
butternotes --quick-clip         # Quick-add pre-filled with clipboard content
butternotes clip                 # Save clipboard as note (CLI only)
butternotes list                 # List all notes
butternotes rm 3                 # Delete note #3
butternotes edit                 # Open notes.md in $EDITOR
butternotes undo                 # Undo last action
butternotes search term          # Search notes and projects

# Projects
butternotes project              # List all projects
butternotes project work         # Edit project in $EDITOR
butternotes project new work     # Create new project
butternotes project work "note"  # Add note to project
butternotes project rm work      # Delete project
```

---

## File Structure

butternotes and buttertodo share the same data directory:

```
~/.butter/
├── notes.md                 # butternotes
├── todos.md                 # buttertodo
└── projects/                # butternotes
    └── work/                # project directory
        ├── notes.md
        └── ideas.md
```

**Note format** (plain markdown):
```markdown
[2025-01-15 09:30:15] Quick thought about something
[2025-01-15 09:31:22] Another note here
[2025-01-15 09:32:18] [CLIPBOARD]
  Pasted content goes here
  with indentation preserved
```

**Mobile sync**: Place `~/.butter/` in your cloud folder (Nextcloud, Dropbox, Syncthing) or symlink it.

---

## Configuration

Environment variables (set in your shell rc):

```bash
# Shared data location (default: ~/.butter)
export BUTTER_DIR="$HOME/Nextcloud/butter"

# Rofi theme (default: ~/.config/butternotes/theme.rasi)
export BUTTERNOTES_THEME="$HOME/.config/rofi/notes.rasi"

# Editor (default: $EDITOR or nvim)
export BUTTER_EDITOR="nvim"

# Terminal for launching editor from rofi (default: x-terminal-emulator)
export TERMINAL="wezterm"
```

### XDG Base Directory

Data defaults to `~/.butter`. If you prefer XDG compliance, use a symlink or set `BUTTER_DIR`:

```bash
# Symlink option
mkdir -p ~/.local/state/butter
ln -s ~/.local/state/butter ~/.butter

# Or set the env var in your shell rc
export BUTTER_DIR="$HOME/.local/state/butter"
```

---

## Theming

Two themes are installed to `~/.config/butternotes/`:
- `theme.rasi` - main rofi UI theme
- `quick.rasi` - compact launcher-style theme for `--quick` and `--quick-clip`

Edit either file to match your desktop. `quick.rasi` imports `theme.rasi` so colors stay consistent automatically.

**Recommended keybinds** (add to your WM config):
```
butternotes --quick        # quick note popup
butternotes --quick-clip   # quick note pre-filled with clipboard
```

---

## Troubleshooting

**Rofi not launching:**
- Install rofi: `sudo apt install rofi` (Debian/Ubuntu)
- CLI commands still work without rofi

**Clipboard not working:**
- X11: `sudo apt install xclip`
- Wayland: `sudo apt install wl-clipboard`

**Notes not saving:**
- Check `~/.butter/` exists and is writable

**Notifications not showing:**
- Install libnotify: `sudo apt install libnotify-bin`

---

## Related Projects

- [buttertodo](https://codeberg.org/justaguylinux/buttertodo) - Rofi-based todo manager (shares ~/.butter/)
- [butterbash](https://codeberg.org/justaguylinux/butterbash) - Modular bash configuration

---

## License

GPL-2.0 - See [LICENSE](LICENSE) for details.

## Support

<a href="https://www.buymeacoffee.com/justaguylinux" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png" alt="Buy me a coffee" /></a>

## Connect

- [YouTube](https://youtube.com/@justaguylinux) — tutorials and guides
- [Codeberg](https://codeberg.org/justaguylinux) — source code and projects
- [The Butter Lab](https://lab.justaguylinux.com) — Discourse forum
- [The Churn](https://justaguylinux.chat) — community chat (Fluxer)
- [Wiki](https://justaguy.wiki) — documentation and guides
- [Mastodon](https://fosstodon.org/@justaguylinux) — @justaguylinux@fosstodon.org
- [Butterbian](https://butterbian.org) — a Debian-based distro

---

Made with butter by JustAGuyLinux
