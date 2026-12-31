#!/system/bin/sh

MODDIR="${0%/*}"
. "$MODDIR/common.sh"

# Wait until boot is fully complete, then let the system stabilize.
# Skipped when restarted from the Action button.
if [ "$(getprop sys.boot_completed)" != "1" ]; then
    until [ "$(getprop sys.boot_completed)" = "1" ]; do
        sleep 5
    done
    sleep 10
fi

# Unsupported device: nothing to control
[ -e "$SUSPEND" ] && [ -e "$ONLINE" ] || exit 1

# Load user config, falling back to safe values if it is invalid
STOP=$(read_config STOP)
START=$(read_config START)
stop_valid || STOP=95
start_valid || START=$((STOP - 10))

LAST_ONLINE="0"

while true; do
    level=$(cat "$CAPACITY")
    online=$(cat "$ONLINE")
    usb_state=$(cat "$USB_STATE" 2>/dev/null)

    if [ "$online" != "1" ]; then
        # Charger disconnected or power cut — reset suspend
        set_suspend 0
    elif [ "$usb_state" = "CONFIGURED" ]; then
        # USB data connection active — skip charging control
        set_suspend 0
    elif [ "$level" -ge "$STOP" ]; then
        # Pause charging at STOP%. Checked against the node on every pass, so
        # charging is paused again if something else re-enabled it.
        set_suspend 1
    elif [ "$level" -le "$START" ] || [ "$LAST_ONLINE" != "1" ]; then
        # Resume at START%, or right away on a fresh charger connection
        set_suspend 0
    fi

    LAST_ONLINE="$online"
    sleep 30
done
