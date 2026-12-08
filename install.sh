#!/bin/bash

# ==========================================
# PARROT OS COMMAND LOGGER INSTALLER
# ==========================================

PROJECT_DIR="$HOME/command-logger"
LOG_FILE="$PROJECT_DIR/command.txt"
LOGGER_FILE="$PROJECT_DIR/logger.sh"
BASHRC="$HOME/.bashrc"

echo "[+] Installing Command Logger..."

mkdir -p "$PROJECT_DIR"
touch "$LOG_FILE"

cat > "$LOGGER_FILE" <<'EOF'
#!/bin/bash

COMMAND_LOG_FILE="$HOME/command-logger/command.txt"
MAX_COMMAND_LOGS=500

trim_logs() {
    local limit="${1:-$MAX_COMMAND_LOGS}"
    if [[ -f "$COMMAND_LOG_FILE" ]]; then
        local tmp_file
        tmp_file=$(mktemp) || return 1
        tail -n "$limit" "$COMMAND_LOG_FILE" > "$tmp_file" && mv "$tmp_file" "$COMMAND_LOG_FILE"
    fi
}

log_command() {
    local last_cmd
    last_cmd=$(HISTTIMEFORMAT="" history 1 | sed -e 's/^[[:space:]]*[0-9]*[[:space:]]*//')

    if [[ -z "$last_cmd" || "$last_cmd" == logs* || "$last_cmd" == trim_logs* ]]; then
        return 0
    fi

    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$last_cmd" >> "$COMMAND_LOG_FILE"
    trim_logs "$MAX_COMMAND_LOGS"
}

logs() {
    local count="${1:-$MAX_COMMAND_LOGS}"
    if [[ -f "$COMMAND_LOG_FILE" ]]; then
        tail -n "$count" "$COMMAND_LOG_FILE"
    else
        echo "Log file not found."
    fi
}

if [[ ! "$PROMPT_COMMAND" == *"log_command"* ]]; then
    PROMPT_COMMAND="log_command${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
EOF

chmod +x "$LOGGER_FILE"

if ! grep -q 'COMMAND LOGGER CONFIGURATION' "$BASHRC"; then
cat >> "$BASHRC" <<'EOF'

# ==========================================
# COMMAND LOGGER CONFIGURATION
# ==========================================

source "$HOME/command-logger/logger.sh"
EOF
fi

echo "[+] Files created successfully."
echo "[+] Bash configuration updated."
echo "[+] Installation completed."
echo
echo "Run this command to activate:"
echo "source ~/.bashrc"
echo
echo "Then use:"
echo "logs        # shows up to 500 latest commands"
echo "logs 50     # shows last 50 commands"
echo "trim_logs   # manually trims file to 500 latest commands"
