## v3.2 — Bug Fixes
- Fixed Action button leaving old service copies running, or stopping another module's service
- Fixed Action button always showing CHARGING, even when charging was paused
- Fixed empty or invalid config values silently turning off the charging limit
- Charging is now paused again if the system re-enables it above STOP
- Your config.sh is now kept when the module is updated
- Fixed the installer script

## v3.1 — Bug Fix
- Fixed critical bug: charging not starting when charger reconnected at 85–95% range
- Improved Action button status display — shows IDLE when charger disconnected
- Added Magisk in-app update support via updateJson

## v3.0
- Added Action button support for instant config reload without reboot
- Added config validation with error messages
- Added real-time status display in Action output

## v2.0
- Added configurable STOP and START values via config.sh
- Added USB data connection detection (MTP, PTP, tethering bypass)
- Added charger disconnect safety reset

## v1.0
- Initial release with fixed 95/85% charging limits
