#!/system/bin/sh

# Magisk runs this as "./action.sh", so resolve the full path. It is needed to
# tell our service.sh apart from the service.sh of other modules.
MODDIR=$(cd "${0%/*}" && pwd)
. "$MODDIR/common.sh"

echo "================================================"
echo "          ChargeMate - Reload Config"
echo "================================================"

# Load new config
STOP=$(read_config STOP)
START=$(read_config START)

# Validate STOP value
if ! stop_valid; then
    echo "ERROR: Invalid STOP value ($STOP). Must be 50-99."
    echo "Keeping old config."
    exit 1
fi

# Validate START value
if ! start_valid; then
    echo "ERROR: Invalid START value ($START)."
    echo "START must be at least 5% below STOP."
    echo "Keeping old config."
    exit 1
fi

echo "New config loaded:"
echo "  STOP  : $STOP%"
echo "  START : $START%"
echo "------------------------------------------------"

if [ ! -e "$SUSPEND" ] || [ ! -e "$ONLINE" ]; then
    echo "ERROR: Charging control nodes not found."
    echo "This device is not supported."
    exit 1
fi

# Kill old service process (every copy, but only this module's)
for pid in $(pgrep -f "$MODDIR/service.sh"); do
    kill "$pid" && echo "Old service stopped. (PID: $pid)"
done

# Safety reset before restart
set_suspend 0

# Start new service in background, detached from the Action window
setsid sh "$MODDIR/service.sh" </dev/null >/dev/null 2>&1 &

# Give it time to apply the new limits, so the status below is accurate
sleep 2

if pgrep -f "$MODDIR/service.sh" >/dev/null; then
    echo "Service restarted successfully!"
else
    echo "ERROR: Service failed to start."
    exit 1
fi
echo "------------------------------------------------"

# Show current status
level=$(cat "$CAPACITY")
suspend=$(cat "$SUSPEND")
online=$(cat "$ONLINE")
usb_state=$(cat "$USB_STATE" 2>/dev/null)

echo "Battery  : $level%"

if [ "$online" = "1" ]; then
    echo "Charger  : Connected"
    echo "USB Mode : $usb_state"
    [ "$suspend" = "1" ] && echo "Status   : PAUSED" || echo "Status   : CHARGING"
else
    echo "Charger  : Disconnected"
    echo "Status   : IDLE"
fi

echo "================================================"
