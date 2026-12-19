#!/bin/sh
# Run by greetd as the logged-in user (see GreeterContext.qml: sessionCommand).
# Logs the whole hand-off so a failed login leaves evidence behind.
log="/tmp/greetd-session-$(id -u).log"
exec >"$log" 2>&1

echo "== $(date '+%F %T.%N') session start (pid $$)"
ps -o pid,sid,tty,stat,cmd -p $$
echo "-- env:"; env | sort

trap 'echo "!! wrapper got SIGHUP  $(date +%T.%N)"' HUP
trap 'echo "!! wrapper got SIGTERM $(date +%T.%N)"' TERM

# Login shell so ~/.profile, /etc/profile.d, PATH etc. are applied.
sh -lc 'echo "-- profile done, starting uwsm"; uwsm start hyprland.desktop'
rc=$?
echo "== $(date '+%F %T.%N') uwsm exited rc=$rc (129=HUP 143=TERM)"
