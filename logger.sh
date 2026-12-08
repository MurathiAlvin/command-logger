#!/bin/bash

COMMAND_LOG_FILE="$HOME/command-logger/command.txt"
MAX_COMMAND_LOGS=500

# Trim older entries 
trim_logs() {
    local limit="${1:-$MAX_COMMAND_LOGS}"
    if [[ -f "$COMMAND_LOG_FILE" ]]; then
        local tmp_file
        tmp_file=$(mktemp) || return 1
        tail -n "$limit" "$COMMAND_LOG_FILE" > "$tmp_file" && mv "$tmp_file" "$COMMAND_LOG_FILE"
    fi
}

# Log the last executed commands
log_command() {
    local last_cmd
    last_cmd=$(HISTTIMEFORMAT="" history 1 | sed -e 's/^[[:space:]]*[0-9]*[[:space:]]*//')

    # Skip empty lines 
    if [[ -z "$last_cmd" || "$last_cmd" == logs* || "$last_cmd" == trim_logs* ]]; then
        return 0
    fi

    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$last_cmd" >> "$COMMAND_LOG_FILE"
    trim_logs "$MAX_COMMAND_LOGS"
}

# View up to 500 recent commands, search within the 500-command window,
logs() {
    if [[ ! -f "$COMMAND_LOG_FILE" ]]; then
        echo "Log file not found."
        return 1
    fi

    case "${1:-}" in
        search)
            shift
            local term="$*"
            if [[ -z "$term" ]]; then
                echo "Usage: logs search <term>"
                return 1
            fi
            tail -n "$MAX_COMMAND_LOGS" "$COMMAND_LOG_FILE" | grep -i -- "$term"
            ;;
        clear)
            : > "$COMMAND_LOG_FILE"
            echo "Command log cleared."
            ;;
        "")
            tail -n "$MAX_COMMAND_LOGS" "$COMMAND_LOG_FILE"
            ;;
        *[!0-9]*)
            echo "Usage: logs [count] | logs search <term> | logs clear"
            return 1
            ;;
        *)
            tail -n "$1" "$COMMAND_LOG_FILE"
            ;;
    esac
}

# Attach to command without overwriting 
if [[ ! "$PROMPT_COMMAND" == *"log_command"* ]]; then
    PROMPT_COMMAND="log_command${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
