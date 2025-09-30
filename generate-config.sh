#!/bin/bash

# generate-config.sh - Generate tmux-init config from current tmux sessions

echo "# Generated tmux session configuration from current running sessions"
echo "# Generated on: $(date)"
echo ""
echo "SESSIONS=("

# Get all windows with their details
tmux list-windows -a -F "#{session_name}:#{window_name}:#{pane_current_path}:#{pane_current_command}" | while IFS=: read -r session window path cmd; do
    # Convert absolute paths to use ~ for home directory
    path="${path/#$HOME/~}"

    # Generate a JOBD title from session and window name
    jobd="$(echo "$session" | sed 's/\b\(.\)/\u\1/g') - $(echo "$window" | sed 's/\b\(.\)/\u\1/g')"

    # Skip bash/zsh as commands (they're just shells)
    if [[ "$cmd" == "bash" ]] || [[ "$cmd" == "zsh" ]] || [[ "$cmd" == "fish" ]]; then
        cmd=""
    fi

    # Format the entry
    echo "    \"${session}:${window}:${path}:${jobd}:${cmd}\""
done

echo ")"
echo ""
echo "# To use this configuration:"
echo "# 1. Copy the SESSIONS array above"
echo "# 2. Replace the SESSIONS array in tmux-init.sh"