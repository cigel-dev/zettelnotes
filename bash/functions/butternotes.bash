#!/usr/bin/env bash
# ButterNotes - Note taking and todo management for ButterBash
# Part of the ButterBash modular configuration system

# Source ButterNotes configuration
if [ -f "$HOME/.config/butternotes/butter.conf" ]; then
    source "$HOME/.config/butternotes/butter.conf"
else
    # Default configuration if no config file found
    BUTTER_NOTES_DIR="${BUTTER_NOTES_DIR:-$HOME/Documents/ButterNotes}"
    NOTES_FILE="$BUTTER_NOTES_DIR/notes.md"
    TODOS_FILE="$BUTTER_NOTES_DIR/todos.md"
    BUTTER_EDITOR="${BUTTER_EDITOR:-${EDITOR:-nano}}"
fi

# Ensure notes directory exists
mkdir -p "$BUTTER_NOTES_DIR"

# Note taking function with clipboard support
note() {
    local note_file="$NOTES_FILE"

    # Migrate from old location if it exists
    if [ -f "$HOME/.notes" ] && [ ! -f "$note_file" ]; then
        mkdir -p "$(dirname "$note_file")"
        echo "# Notes" > "$note_file"
        echo "" >> "$note_file"
        cat "$HOME/.notes" >> "$note_file"
        echo "📦 Migrated notes from ~/.notes to $note_file"
    fi

    # Create file if it doesn't exist
    [ ! -f "$note_file" ] && echo "# Notes" > "$note_file"

    if [ "$#" -eq 0 ]; then
        if [ -f "$note_file" ]; then
            echo "📝 Notes:"
            local count=1
            local in_note=false
            local note_content=""

            while IFS= read -r line; do
                # Check if line starts with timestamp pattern
                if [[ "$line" =~ ^\[([0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}:[0-9]{2})\] ]]; then
                    # If we were already in a note, print it
                    if [ "$in_note" = true ] && [ -n "$note_content" ]; then
                        echo -e "  \033[1;33m[$count]\033[0m $note_content"
                        ((count++))
                    fi
                    # Start new note
                    note_content="$line"
                    in_note=true
                elif [ "$in_note" = true ]; then
                    # Continue current note (multi-line)
                    if [ -n "$line" ]; then
                        note_content="$note_content\n    $line"
                    fi
                fi
            done < "$note_file"

            # Print last note if exists
            if [ "$in_note" = true ] && [ -n "$note_content" ]; then
                echo -e "  \033[1;33m[$count]\033[0m $note_content"
            fi
        else
            echo "📝 No notes yet. Use 'note <text>' to add your first note."
        fi
    elif [ "$1" = "clip" ] || [ "$1" = "clipboard" ]; then
        # Get clipboard content
        local clip_content=""
        if command -v xclip >/dev/null 2>&1; then
            clip_content=$(xclip -selection clipboard -o 2>/dev/null)
        elif command -v xsel >/dev/null 2>&1; then
            clip_content=$(xsel --clipboard --output 2>/dev/null)
        elif command -v wl-paste >/dev/null 2>&1; then
            # Force text output for Wayland
            clip_content=$(wl-paste -t text 2>/dev/null || wl-paste -n 2>/dev/null)
        elif command -v pbpaste >/dev/null 2>&1; then
            clip_content=$(pbpaste 2>/dev/null)
        else
            echo "❌ No clipboard tool found. Install xclip, xsel, or wl-clipboard"
            return 1
        fi

        # Check if content looks like text (not binary)
        if [ -n "$clip_content" ]; then
            if [[ "$clip_content" =~ [^[:print:][:space:]] ]]; then
                echo "⚠️  Clipboard contains non-text data (image, file, etc.)"
                return 1
            fi

            # Check size limit (100KB)
            if [[ ${#clip_content} -gt 102400 ]]; then
                echo "⚠️  Clipboard content too large (${#clip_content} chars)"
                return 1
            fi

            # Handle multi-line content by indenting continuation lines
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] [CLIPBOARD]" >> "$note_file"
            echo "$clip_content" | sed 's/^/  /' >> "$note_file"
            echo "" >> "$note_file"
            echo "📋 Clipboard content added to notes"
        else
            echo "⚠️  Clipboard is empty"
        fi
    elif [ "$1" = "rm" ]; then
        if [ -z "$2" ]; then
            echo "Usage: note rm <note_numbers...>"
            echo "Examples: note rm 3  |  note rm 1 3 5  |  note rm 2-5"
            return 1
        fi

        if [ -f "$note_file" ]; then
            local notes_to_remove=()
            shift # Remove 'remove' from arguments

            # Parse all note numbers/ranges
            for arg in "$@"; do
                if [[ "$arg" =~ ^([0-9]+)-([0-9]+)$ ]]; then
                    # Handle range like "2-5"
                    local start="${BASH_REMATCH[1]}"
                    local end="${BASH_REMATCH[2]}"
                    for ((i=start; i<=end; i++)); do
                        notes_to_remove+=("$i")
                    done
                elif [[ "$arg" =~ ^[0-9]+$ ]]; then
                    # Single number
                    notes_to_remove+=("$arg")
                else
                    echo "⚠️  Invalid note number or range: $arg"
                    return 1
                fi
            done

            # Sort and remove duplicates, then reverse order
            local sorted_notes=($(printf '%s\n' "${notes_to_remove[@]}" | sort -rnu))

            # Create temp file for the new content
            local temp_file="$note_file.tmp"
            > "$temp_file"

            # Parse notes and skip the ones to be removed
            local count=1
            local in_note=false
            local note_content=""
            local note_start_line=""
            local should_skip=false

            while IFS= read -r line; do
                # Check if line starts with timestamp pattern
                if [[ "$line" =~ ^\[([0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{2}:[0-9]{2}:[0-9]{2})\] ]]; then
                    # If we were in a note, decide whether to save it
                    if [ "$in_note" = true ] && [ -n "$note_content" ]; then
                        if [ "$should_skip" = false ]; then
                            echo -e "$note_content" >> "$temp_file"
                        else
                            echo "❌ Removed note #$count: ${note_start_line:0:50}..."
                        fi
                        ((count++))
                    fi

                    # Check if this note should be removed
                    should_skip=false
                    for num in "${sorted_notes[@]}"; do
                        if [ "$count" -eq "$num" ]; then
                            should_skip=true
                            break
                        fi
                    done

                    # Start new note
                    note_content="$line"
                    note_start_line="$line"
                    in_note=true
                elif [ "$in_note" = true ]; then
                    # Continue current note
                    note_content="$note_content\n$line"
                fi
            done < "$note_file"

            # Handle last note
            if [ "$in_note" = true ] && [ -n "$note_content" ]; then
                if [ "$should_skip" = false ]; then
                    echo -e "$note_content" >> "$temp_file"
                else
                    echo "❌ Removed note #$count: ${note_start_line:0:50}..."
                fi
            fi

            # Replace original file with temp file
            mv "$temp_file" "$note_file"
        else
            echo "📝 No notes file exists yet."
        fi
    elif [ "$1" = "clear" ]; then
        if [ -f "$note_file" ]; then
            echo -n "⚠️  Delete all notes? (y/N): "
            read -r confirm
            if [[ "$confirm" =~ ^[yY]$ ]]; then
                echo "# Notes" > "$note_file"
                echo "🗑️  All notes cleared"
            else
                echo "Cancelled"
            fi
        else
            echo "📝 No notes to clear"
        fi
    elif [ "$1" = "edit" ]; then
        ${BUTTER_EDITOR:-${EDITOR:-nano}} "$note_file"
    elif [ "$1" = "help" ]; then
        echo "Usage:"
        echo "  note              - List all notes numbered by entry"
        echo "  note <text>       - Add a new note with timestamp"
        echo "  note clip         - Add clipboard content as note"
        echo "  note rm <n>       - Remove note number n"
        echo "  note rm 1-5       - Remove notes 1 through 5"
        echo "  note rm 1 3 5     - Remove multiple specific notes"
        echo "  note clear        - Delete all notes (with confirmation)"
        echo "  note edit         - Open notes file in editor"
        echo "  note help         - Show this help"
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$note_file"
        echo "✅ Note added to $note_file"
    fi
}

# Todo/Task management function
todo() {
    local todo_file="$TODOS_FILE"

    # Migrate from old location if it exists
    if [ -f "$HOME/.tasks" ] && [ ! -f "$todo_file" ]; then
        mkdir -p "$(dirname "$todo_file")"
        echo "# Todos" > "$todo_file"
        echo "" >> "$todo_file"
        cat "$HOME/.tasks" >> "$todo_file"
        echo "📦 Migrated todos from ~/.tasks to $todo_file"
    fi

    # Create file if it doesn't exist
    [ ! -f "$todo_file" ] && echo "# Todos" > "$todo_file"

    case "$1" in
        ""|list)
            # List all tasks with consistent numbering
            if [ -s "$todo_file" ]; then
                echo "📋 Tasks:"
                local count=1
                while IFS= read -r line; do
                    if [[ "$line" == "[ ]"* ]]; then
                        echo -e "  \033[1;33m[$count]\033[0m ☐ ${line:4}"
                        ((count++))
                    elif [[ "$line" == "[x]"* ]]; then
                        # Keep numbering for completed tasks
                        echo -e "  \033[90m[$count]\033[0m \033[90m☑ ~~${line:4}~~\033[0m"
                        ((count++))
                    fi
                done < "$todo_file"

                # Count summary
                local active=$(grep -c "^\[ \]" "$todo_file" 2>/dev/null || echo 0)
                local done=$(grep -c "^\[x\]" "$todo_file" 2>/dev/null || echo 0)
                echo -e "\n  \033[90m$active active, $done completed\033[0m"
            else
                echo "No tasks yet. Use 'todo <task>' to add your first task."
            fi
            ;;

        done|complete|finish)
            # Mark task as complete
            if [ -z "$2" ]; then
                echo "Usage: todo done <number>"
                return 1
            fi

            local task_num="$2"
            # Validate that task_num is a number
            if ! [[ "$task_num" =~ ^[0-9]+$ ]]; then
                echo "⚠️  Task number must be a number, not '$task_num'"
                echo "Usage: todo done <number>"
                echo "Did you mean: todo \"$1 $task_num\"?"
                return 1
            fi

            local count=1
            local temp_file="$todo_file.tmp"
            local found=false

            while IFS= read -r line; do
                if [[ "$line" == "[ ]"* ]] || [[ "$line" == "[x]"* ]]; then
                    if [ "$count" -eq "$task_num" ]; then
                        if [[ "$line" == "[ ]"* ]]; then
                            # Mark as complete
                            echo "[x] ${line:4} ($(date '+%Y-%m-%d'))" >> "$temp_file"
                            echo "✓ Completed: ${line:4}"
                            found=true
                        elif [[ "$line" == "[x]"* ]]; then
                            # Already completed - toggle back to incomplete
                            local task_text="${line:4}"
                            # Remove the date suffix if present
                            task_text="${task_text% (*}"
                            echo "[ ] $task_text" >> "$temp_file"
                            echo "↩️ Uncompleted: $task_text"
                            found=true
                        fi
                    else
                        echo "$line" >> "$temp_file"
                    fi
                    ((count++))
                else
                    echo "$line" >> "$temp_file"
                fi
            done < "$todo_file"

            if [ "$found" = true ]; then
                mv "$temp_file" "$todo_file"
            else
                rm -f "$temp_file"
                echo "Task #$task_num not found"
                return 1
            fi
            ;;

        clear|clean)
            # Remove completed tasks
            local temp_file="$todo_file.tmp"
            echo "# Todos" > "$temp_file"
            grep "^\[ \]" "$todo_file" >> "$temp_file" 2>/dev/null || true
            local removed_count=$(grep -c "^\[x\]" "$todo_file" 2>/dev/null || echo 0)
            mv "$temp_file" "$todo_file"
            echo "🗑️ Cleared $removed_count completed tasks"
            ;;

        rm)
            # Remove a specific task
            if [ -z "$2" ]; then
                echo "Usage: todo rm <number>"
                return 1
            fi

            local task_num="$2"
            # Validate that task_num is a number
            if ! [[ "$task_num" =~ ^[0-9]+$ ]]; then
                echo "⚠️  Task number must be a number, not '$task_num'"
                echo "Usage: todo rm <number>"
                return 1
            fi

            local count=1
            local temp_file="$todo_file.tmp"
            local found=false

            while IFS= read -r line; do
                if [[ "$line" == "[ ]"* ]] || [[ "$line" == "[x]"* ]]; then
                    if [ "$count" -eq "$task_num" ]; then
                        if [[ "$line" == "[ ]"* ]]; then
                            echo "✗ Removed: ${line:4}"
                        else
                            echo "✗ Removed completed: ${line:4}"
                        fi
                        found=true
                    else
                        echo "$line" >> "$temp_file"
                    fi
                    ((count++))
                else
                    echo "$line" >> "$temp_file"
                fi
            done < "$todo_file"

            if [ "$found" = true ]; then
                mv "$temp_file" "$todo_file"
            else
                rm -f "$temp_file"
                echo "Task #$task_num not found"
                return 1
            fi
            ;;

        help)
            echo "Usage:"
            echo "  todo              - List active tasks (completed shown struck-through)"
            echo "  todo <task>       - Add a new task"
            echo "  todo done <n>     - Mark task #n as complete (strikethrough)"
            echo "  todo rm <n>       - Delete task #n completely"
            echo "  todo clear        - Remove struck-through completed tasks"
            echo "  todo help         - Show this help"
            ;;

        *)
            # Add new task
            echo "[ ] $*" >> "$todo_file"
            echo "✓ Added: $*"
            ;;
    esac
}

# Interactive terminal mode
butter() {
    if [ "$#" -eq 0 ]; then
        # No arguments - interactive mode
        interactive_terminal
    else
        # Handle commands directly
        case "$1" in
            add)
                shift
                note "$*"
                ;;
            clip|clipboard)
                note clip
                ;;
            todo)
                shift
                if [ -n "$*" ]; then
                    todo "$*"
                else
                    todo
                fi
                ;;
            todos)
                todo
                ;;
            list|ls)
                note
                ;;
            edit)
                note edit
                ;;
            help|--help|-h)
                show_butter_help
                ;;
            *)
                # Default: treat as a note
                note "$*"
                ;;
        esac
    fi
}

# Interactive terminal mode
interactive_terminal() {
    echo "🧈 ButterNotes - Interactive Mode"
    echo
    echo "Commands:"
    echo "  n         - Enter notes mode"
    echo "  t         - Enter todos mode"
    echo "  l         - Quick list notes"
    echo "  lt        - Quick list todos"
    echo "  c         - Clear screen"
    echo "  q         - Quit"
    echo

    while true; do
        read -r -p "🧈 butter ❯ " input

        # Split input into command and args
        cmd="${input%% *}"
        args="${input#* }"
        [ "$cmd" = "$args" ] && args=""

        case "$cmd" in
            n|note|notes)
                note_prompt
                ;;
            t|todo|todos)
                todo_prompt
                ;;
            l|list)
                note
                ;;
            lt)
                todo
                ;;
            c|clear|cls)
                clear
                echo "🧈 ButterNotes - Interactive Mode"
                echo
                echo "Commands:"
                echo "  n         - Enter notes mode"
                echo "  t         - Enter todos mode"
                echo "  l         - Quick list notes"
                echo "  lt        - Quick list todos"
                echo "  c         - Clear screen"
                echo "  q         - Quit"
                echo
                ;;
            q|quit|exit)
                break
                ;;
            help|h|?)
                echo "Commands: n (notes), t (todos), l (list notes), lt (list todos), c (clear), q (quit)"
                ;;
            "")
                continue
                ;;
            *)
                echo "Unknown command: $cmd. Type 'help' for commands."
                ;;
        esac
        echo
    done
}

# Note sub-prompt
note_prompt() {
    echo "📝 Notes Mode"
    echo "Commands: a(dd), l(ist), e(dit), rm, c(lip), h(elp), .. (back)"
    echo

    while true; do
        read -r -p "🧈 butter/notes ❯ " input

        # Split input into command and args
        cmd="${input%% *}"
        args="${input#* }"
        [ "$cmd" = "$args" ] && args=""

        case "$cmd" in
            a|add)
                if [ -n "$args" ]; then
                    note "$args"
                else
                    read -r -p "Note text: " text
                    [ -n "$text" ] && note "$text"
                fi
                ;;
            l|ls|list)
                note
                ;;
            e|edit)
                note edit
                ;;
            rm|r|del)
                if [ -n "$args" ]; then
                    note rm $args
                else
                    echo "Usage: rm <note_numbers>"
                    echo "Examples: rm 3  |  rm 1-5  |  rm 1 3 5"
                fi
                ;;
            clear)
                note clear
                ;;
            c|clip)
                note clip
                ;;
            h|help|?)
                echo "Notes Commands:"
                echo "  a       - Add a new note (or just type text)"
                echo "  l       - List all notes"
                echo "  e       - Edit notes file"
                echo "  rm <n>  - Remove note(s)"
                echo "  c       - Save clipboard"
                echo "  clear   - Delete all notes"
                echo "  ..      - Back to main menu (or type 'exit')"
                ;;
            ..|back|exit|quit)
                break
                ;;
            "")
                continue
                ;;
            *)
                # If no command matched, treat it as adding a note
                note "$cmd $args"
                ;;
        esac
        echo
    done
}

# Todo sub-prompt
todo_prompt() {
    echo "✅ Todo Mode"
    echo "Commands: a(dd), l(ist), d(one) <n>, rm <n>, h(elp), .. (back)"
    echo

    while true; do
        read -r -p "🧈 butter/todos ❯ " input

        # Split input into command and args
        cmd="${input%% *}"
        args="${input#* }"
        [ "$cmd" = "$args" ] && args=""

        case "$cmd" in
            a|add)
                if [ -n "$args" ]; then
                    todo "$args"
                else
                    read -r -p "Todo text: " text
                    [ -n "$text" ] && todo "$text"
                fi
                ;;
            l|ls|list)
                todo
                ;;
            d|done|toggle)
                if [ -n "$args" ]; then
                    todo done $args
                else
                    echo "Usage: d <todo_number>"
                fi
                ;;
            rm|r|del)
                if [ -n "$args" ]; then
                    todo rm $args
                else
                    echo "Usage: rm <todo_numbers>"
                fi
                ;;
            clear)
                todo clear
                ;;
            h|help|?)
                echo "Todo Commands:"
                echo "  a       - Add a new todo (or just type text)"
                echo "  l       - List all todos"
                echo "  d <n>   - Toggle todo done/undone"
                echo "  rm <n>  - Remove todo(s)"
                echo "  clear   - Delete all todos"
                echo "  ..      - Back to main menu (or type 'exit')"
                ;;
            ..|back|exit|quit)
                break
                ;;
            "")
                continue
                ;;
            *)
                # If no command matched, treat it as adding a todo
                todo "$cmd $args"
                ;;
        esac
        echo
    done
}

# Show help
show_butter_help() {
    cat << EOF
🧈 ButterNotes - Smart note and todo management

Usage: butter [COMMAND] [ARGS...]

Commands:
  add TEXT           Add a note with TEXT
  clip              Save clipboard content as note
  todo TEXT         Add a todo item
  todos             List all todos
  list              List all notes
  edit              Open notes file in editor
  help              Show this help

Quick Usage:
  butter "Quick note"           # Add note
  butter todo "Fix bug"         # Add todo
  butter clip                   # Save clipboard
  butter                        # Interactive mode

Note: When called without arguments, butter enters interactive mode.
EOF
}