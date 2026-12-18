#!/usr/bin/env bash
# Open Quartus's RTL Viewer for an already-elaborated project.
# usage: quartus-rtl.sh <project-dir> <project-name>
#
# Quartus 13.1 has no CLI switch for the RTL Viewer, so this opens the GUI
# on the project and drives Tools > Netlist Viewers > RTL Viewer with xdotool.
# Without xdotool it just opens the project.
set -euo pipefail

dir=$1 proj=$2
QUARTUS=${QUARTUS:-quartus}
export LC_ALL=C   # Quartus 13.1 complains about en_US.UTF-8

cd "$dir"
# Open the project from a startup script rather than as an argument: that way
# skips the "checking for updates" splash, which would steal the keystrokes.
# qui_remain_open_after_script keeps the GUI open after the script finishes.
echo "qui_project_open $proj" > open_project.tcl
echo "qui_remain_open_after_script=on" > quartus.ini
setsid "$QUARTUS" --64bit -t open_project.tcl >quartus_gui.log 2>&1 < /dev/null &

if ! command -v xdotool >/dev/null; then
	echo "xdotool not found: open Tools > Netlist Viewers > RTL Viewer by hand"
	exit 0
fi

# The main window title ends in " - <proj>" once the project has loaded
title="Quartus II.* - $(pwd)/$proj - $proj\$"
win=""
for _ in $(seq 60); do
	win=$(xdotool search --name "$title" 2>/dev/null | tail -1) && [ -n "$win" ] && break
	sleep 0.5
done
if [ -z "$win" ]; then
	echo "Quartus window didn't appear; open Tools > Netlist Viewers > RTL Viewer by hand"
	exit 0
fi

sleep 2   # let the GUI finish loading the project
xdotool windowactivate --sync "$win" 2>/dev/null || true
sleep 0.3
# Tools menu, then down 7 to "Netlist Viewers", into the submenu, then "RTL Viewer"
xdotool key alt+t
sleep 0.8
xdotool key --delay 80 Down Down Down Down Down Down Down Right
sleep 0.5
xdotool key Return
