#!/system/bin/sh
# Shared by service.sh and action.sh. The caller must set MODDIR first.

# Device nodes (Redmi Note 9 / merlin)
CAPACITY=/sys/class/power_supply/battery/capacity
SUSPEND=/sys/class/power_supply/battery/input_suspend
ONLINE=/sys/class/power_supply/charger/online
USB_STATE=/sys/class/android_usb/android0/state

# Print the number assigned to $1 in config.sh, or nothing if there is none.
# The file is parsed rather than executed, so a typo in it cannot crash the
# service. Leading zeros are dropped because the shell treats 08 as octal.
read_config() {
    sed -n "s/^[[:space:]]*$1=[\"']\{0,1\}0*\([0-9]\{1,4\}\).*/\1/p" \
        "$MODDIR/config.sh" 2>/dev/null | tail -n 1
}

# STOP must be a number between 50 and 99
stop_valid() {
    [ -n "$STOP" ] && [ "$STOP" -ge 50 ] && [ "$STOP" -le 99 ]
}

# START must be a number at least 5 below STOP
start_valid() {
    [ -n "$START" ] && [ "$((STOP - START))" -ge 5 ]
}

# Write $1 to input_suspend, only if it does not already hold that value
set_suspend() {
    [ "$(cat "$SUSPEND" 2>/dev/null)" = "$1" ] || echo "$1" > "$SUSPEND"
}
