#!/bin/bash
# Monitor script for BMC firmware upgrade
# Handles retry logic with 2-minute delay and configurable max retry count

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BINARY="$SCRIPT_DIR/upgrade_firmware"
CONFIG="$SCRIPT_DIR/upgrade_config.txt"
LOG_FILE="$SCRIPT_DIR/upgrade_log.txt"

# Read max_retry_count from config
MAX_RETRY=3
if [ -f "$CONFIG" ]; then
    CONFIG_VAL=$(grep "^max_retry_count=" "$CONFIG" | cut -d= -f2)
    if [ -n "$CONFIG_VAL" ]; then
        MAX_RETRY=$CONFIG_VAL
    fi
fi

log_msg() {
    local msg="$1"
    local ts
    ts=$(date "+%Y-%m-%d %H:%M:%S")
    echo "[$ts] $msg" >> "$LOG_FILE"
    echo "[$ts] $msg"
}

# Get the first failed step from the last run by scanning log
get_last_failed_step() {
    if [ -f "$LOG_FILE" ]; then
        local step
        step=$(grep "\[FAIL\]" "$LOG_FILE" | tail -1 | sed -n 's/.*Step \([0-9]*\) .*/\1/p')
        if [ -n "$step" ]; then
            echo "$step"
            return 0
        fi
    fi
    echo "1"
    return 0
}

# Check if all steps succeeded
check_all_success() {
    if [ -f "$LOG_FILE" ]; then
        if grep -q "All steps completed successfully" "$LOG_FILE"; then
            return 0
        fi
    fi
    return 1
}

START_STEP=1
RETRY_COUNT=0

# If log already exists, check if we're retrying
if [ -f "$LOG_FILE" ]; then
    if check_all_success; then
        log_msg "[MONITOR] All steps already completed, exiting"
        exit 0
    elif grep -q "\[FAIL\]" "$LOG_FILE"; then
        START_STEP=$(get_last_failed_step)
        # Count existing retries
        RETRY_COUNT=$(grep -c "\[RETRY\]" "$LOG_FILE" 2>/dev/null)
    fi
fi

log_msg "[MONITOR] Starting upgrade monitor (max retry: $MAX_RETRY, start step: $START_STEP)"

while [ $RETRY_COUNT -lt $MAX_RETRY ]; do
    if [ $RETRY_COUNT -gt 0 ]; then
        log_msg "[MONITOR] Waiting 120 seconds before retry $RETRY_COUNT/$MAX_RETRY..."
        sleep 120
    fi

    log_msg "[MONITOR] Launching upgrade_firmware --auto $START_STEP"
    "$BINARY" --auto "$START_STEP"
    EXIT_CODE=$?

    if [ $EXIT_CODE -eq 0 ]; then
        log_msg "[MONITOR] All steps completed successfully"
        exit 0
    fi

    RETRY_COUNT=$((RETRY_COUNT + 1))
    log_msg "[MONITOR] upgrade_firmware failed at step $EXIT_CODE (retry $RETRY_COUNT/$MAX_RETRY)"

    if [ $RETRY_COUNT -ge $MAX_RETRY ]; then
        log_msg "[MONITOR] Max retry count ($MAX_RETRY) reached, giving up"
        exit 1
    fi

    START_STEP=$EXIT_CODE
done

log_msg "[MONITOR] Max retry count ($MAX_RETRY) reached, giving up"
exit 1
