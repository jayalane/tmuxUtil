#!/bin/bash

# tmux-init.sh - Initialize or restore tmux sessions with predefined commands
# Usage: ./tmux-init.sh

set -x

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Define your sessions here
# Format: "session_name:window_name:directory:jobd:command"
# Generated from current tmux sessions - you can customize these
SESSIONS=(
    "0:harness:~/change:Harness Editor:emacs-30.1"
    "0:btop:~:System Monitor:btop"
    "0:sre-repos:~/src/sre-repos:SRE Repos:emacs-30.1"
    "0:gcpVM:~:GCP VM:"
    "0:dd-chord:~/dd:DD Chord:emacs-30.1"
    "0:miro:~/miro/miro_screenshots_fixed:Miro Screenshots:"
    "0:harness2:~/change/.harness/orgs/p_developer_platform_engineering/projects/um_test_app/pipelines:Harness Pipelines:"
    "0:miro:~/miro:Miro:"
    "0:pmset:~:Power Settings:"
)

# Function to check if tmux session exists
session_exists() {
    tmux has-session -t "$1" 2>/dev/null
}

# Function to create a new session or window
create_session() {
    local config="$1"
    IFS=':' read -r session window dir jobd cmd <<< "$config"

    # Expand tilde to home directory
    dir="${dir/#\~/$HOME}"

    # Check if session exists
    if ! session_exists "$session"; then
        echo -e "${GREEN}Creating session: $session${NC}"
        # Create new session with first window
        if [ -n "$cmd" ]; then
            tmux new-session -d -s "$session" -n "$window" -c "$dir" \
                "export JOBD='$jobd'; $cmd"
        else
            tmux new-session -d -s "$session" -n "$window" -c "$dir" \
                "export JOBD='$jobd'; exec bash"
        fi
    else
        # Session exists, check if window exists
        if ! tmux list-windows -t "$session" | grep -q "^[0-9]*: $window"; then
            echo -e "${YELLOW}Adding window '$window' to session '$session'${NC}"
            # Use -a flag to append window with automatic index
            if [ -n "$cmd" ]; then
                tmux new-window -a -t "$session" -n "$window" -c "$dir" \
                    "export JOBD='$jobd'; $cmd"
            else
                tmux new-window -a -t "$session" -n "$window" -c "$dir" \
                    "export JOBD='$jobd'; exec bash"
            fi
        else
            echo -e "${RED}Session '$session' window '$window' already exists${NC}"
        fi
    fi
}

# Main script
echo "=== TMux Session Initializer ==="
echo

# Check if tmux is installed
if ! command -v tmux &> /dev/null; then
    echo -e "${RED}Error: tmux is not installed${NC}"
    exit 1
fi

# Check if tmux server is running
if ! tmux ls &>/dev/null; then
    echo "Starting new tmux server..."
fi

# Process each session configuration
for session_config in "${SESSIONS[@]}"; do
    create_session "$session_config"
done

echo
echo -e "${GREEN}Session initialization complete!${NC}"
echo

# List current sessions
echo "Current tmux sessions:"
tmux ls 2>/dev/null || echo "No sessions running"

echo
echo "To attach to a session, use: tmux attach -t <session_name>"
echo "To attach to tmux (or create if none exist): tmux attach || tmux"
