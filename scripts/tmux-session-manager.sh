#!/usr/bin/env bash
# Tmux Session Manager - Manage multiple named tmux sessions with persistence
# Usage: tmux-session-manager.sh [session-name] [action]
# Actions: save, restore, list, delete

set -euo pipefail

SESSION_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/sessions"
RESURRECT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"

# Create directories if they don't exist
mkdir -p "$SESSION_DIR" "$RESURRECT_DIR"

show_usage() {
    cat <<EOF
Tmux Session Manager - Manage multiple named tmux sessions with persistence

Usage: tmux-session-manager [command] [options]

Commands:
  list                     List all saved session configurations
  create <name>           Create or switch to a named session
  save <name>             Manually save current session state
  restore <name>          Restore a specific named session
  delete <name>           Delete a named session configuration
  restore-all             Restore all sessions at once
  auto-save               Automatically save all active sessions (for cron/timer)

Examples:
  tmux-session-manager create main       # Create/switch to 'main' session
  tmux-session-manager save work         # Save current session as 'work'
  tmux-session-manager restore dev       # Restore 'dev' session
  tmux-session-manager list              # List all sessions
EOF
}

save_session() {
    local session_name="$1"
    
    # Get the current session if not specified
    if [ -z "$session_name" ]; then
        session_name=$(tmux display-message -p '#{session_name}' 2>/dev/null || echo "")
        if [ -z "$session_name" ]; then
            echo "Error: No active tmux session found"
            return 1
        fi
    fi
    
    # Check if session exists
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        echo "Error: Session '$session_name' does not exist"
        return 1
    fi
    
    # Save session using resurrect (it will automatically save to .local/share/tmux/resurrect)
    tmux send-keys -t "$session_name" "C-s" "s"  # Send Ctrl-s, then 's' for save
    
    echo "Saving session '$session_name'..."
    sleep 1
    
    # Also create a backup of the session state
    local backup_file="$SESSION_DIR/${session_name}.state"
    tmux capture-pane -t "$session_name" -p > "$backup_file" || true
    
    echo "Session '$session_name' saved"
}

restore_session() {
    local session_name="$1"
    
    if [ -z "$session_name" ]; then
        echo "Error: Session name required"
        show_usage
        return 1
    fi
    
    # Use continuum/resurrect to restore
    echo "Restoring session '$session_name'..."
    
    # Trigger continuum restore
    tmux send-keys -t "$session_name" "C-s" "r" 2>/dev/null || true
    
    echo "Session '$session_name' restored"
}

create_session() {
    local session_name="$1"
    
    if [ -z "$session_name" ]; then
        echo "Error: Session name required"
        show_usage
        return 1
    fi
    
    # Check if session already exists
    if tmux has-session -t "$session_name" 2>/dev/null; then
        echo "Session '$session_name' already exists, attaching..."
        tmux attach-session -t "$session_name"
    else
        echo "Creating new session '$session_name'..."
        tmux new-session -d -s "$session_name"
        tmux send-keys -t "$session_name" "# Session: $session_name" Enter
        echo "Session '$session_name' created"
        tmux attach-session -t "$session_name"
    fi
}

list_sessions() {
    echo "Available tmux sessions:"
    tmux list-sessions -F "#{session_name}: #{session_windows} windows" 2>/dev/null || echo "No tmux sessions found"
    
    echo ""
    echo "Saved session configurations:"
    if [ -d "$SESSION_DIR" ]; then
        ls -1 "$SESSION_DIR" 2>/dev/null | sed 's/.state$//' | sort | uniq || echo "No saved sessions"
    else
        echo "No saved sessions"
    fi
}

delete_session() {
    local session_name="$1"
    
    if [ -z "$session_name" ]; then
        echo "Error: Session name required"
        return 1
    fi
    
    # Kill the tmux session if it exists
    if tmux has-session -t "$session_name" 2>/dev/null; then
        tmux kill-session -t "$session_name"
        echo "Killed tmux session '$session_name'"
    fi
    
    # Remove saved state files
    rm -f "$SESSION_DIR/${session_name}.state"
    echo "Deleted session configuration '$session_name'"
}

restore_all_sessions() {
    echo "Restoring all saved sessions..."
    # This relies on continuum's restore feature
    # Simply restart tmux and continuum will handle restoration
    echo "To restore all sessions, restart tmux or use continuum's auto-restore"
}

auto_save() {
    echo "Auto-saving all active tmux sessions..."
    while IFS= read -r session; do
        save_session "$session" || true
    done < <(tmux list-sessions -F "#{session_name}" 2>/dev/null)
    echo "All sessions auto-saved"
}

# Main command dispatcher
main() {
    local command="${1:-list}"
    local arg="${2:-}"
    
    case "$command" in
        list)
            list_sessions
            ;;
        create)
            create_session "$arg"
            ;;
        save)
            save_session "$arg"
            ;;
        restore)
            restore_session "$arg"
            ;;
        delete)
            delete_session "$arg"
            ;;
        restore-all)
            restore_all_sessions
            ;;
        auto-save)
            auto_save
            ;;
        --help|-h|help)
            show_usage
            ;;
        *)
            echo "Unknown command: $command"
            show_usage
            return 1
            ;;
    esac
}

main "$@"
