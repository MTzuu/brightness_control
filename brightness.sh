#!/bin/sh
# External Monitor Brightness Control Script
# Uses ddcutil to control monitor brightness via DDC/CI

# Get all connected displays
get_all_displays() {
    ddcutil detect 2>/dev/null | grep -oP 'Display \K\d+' | sort -n
}

# Function to get current brightness (from first display)
get_brightness() {
    local displays=($(get_all_displays))
    if [ ${#displays[@]} -eq 0 ]; then
        return 1
    fi
    ddcutil --display "${displays[0]}" getvcp 10 2>/dev/null | grep -oP 'current value =\s*\K\d+'
}

# Function to set brightness on all displays
set_brightness() {
    local value=$1
    # Clamp value between 0 and 100
    if [ "$value" -lt 0 ]; then
        value=0
    elif [ "$value" -gt 100 ]; then
        value=100
    fi
    
    local displays=($(get_all_displays))
    for display in "${displays[@]}"; do
        ddcutil --display "$display" setvcp 10 "$value" 2>/dev/null &
    done
    wait
}

# Main script logic
case "$1" in
    get)
        get_brightness
        ;;
    set)
        if [ -z "$2" ]; then
            echo "Usage: $0 set <value>"
            exit 1
        fi
        set_brightness "$2"
        ;;
    up)
        current=$(get_brightness)
        if [ -n "$current" ]; then
            new=$((current + ${2:-5}))
            set_brightness "$new"
        fi
        ;;
    down)
        current=$(get_brightness)
        if [ -n "$current" ]; then
            new=$((current - ${2:-5}))
            set_brightness "$new"
        fi
        ;;
    *)
        echo "Usage: $0 {get|set <value>|up [step]|down [step]}"
        echo "  get          - Get current brightness"
        echo "  set <value>  - Set brightness to value (0-100)"
        echo "  up [step]    - Increase brightness by step (default: 5)"
        echo "  down [step]  - Decrease brightness by step (default: 5)"
        echo ""
        echo "Environment variables:"
        echo "  DDCUTIL_DISPLAY - Display number (default: 1)"
        exit 1
        ;;
esac
