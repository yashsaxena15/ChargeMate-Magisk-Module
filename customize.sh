# Sourced by the Magisk installer after the module files are extracted.

OLD_CONFIG=/data/adb/modules/chargemate/config.sh

ui_print "-----------------------------------"
ui_print "   ChargeMate $(grep_prop version "$MODPATH/module.prop") by Yash"
ui_print "-----------------------------------"

# Updating replaces the whole module folder, so carry the user's limits over
if [ -f "$OLD_CONFIG" ]; then
    cp -f "$OLD_CONFIG" "$MODPATH/config.sh"
    ui_print "- Kept your existing config.sh"
else
    ui_print "- Charging limit: 85% - 95% (default)"
fi

if [ ! -e /sys/class/power_supply/battery/input_suspend ] ||
   [ ! -e /sys/class/power_supply/charger/online ]; then
    ui_print "! Warning: charging control nodes not found."
    ui_print "! This device may not be supported."
fi

ui_print "- Edit config.sh to change limits"
ui_print "- Use Action button to reload config"
ui_print "-----------------------------------"
