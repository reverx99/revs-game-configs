#!/bin/bash
# Call of Duty 2 — inside the sandbox (no network, no home folder), gamescope fullscreen.
#
# Edit these:
ROOT="$HOME/Games/CoD2"     # contains game/ prefix/ home/  (see cod2/README.md)
SCREEN_W=1920; SCREEN_H=1080  # your monitor
GAME_W=1920;   GAME_H=1080    # must match r_mode in game/main/players/<profile>/config.cfg

KUTU="$(dirname "$(realpath "$0")")/../sandbox/kutu.sh"
export WINEDLLOVERRIDES="d3d9=n,b;winemenubuilder="   # d3d9 = DXVK (see README)
export WINEDEBUG=err+all

# log of the last start (overwritten every time)
exec >"$ROOT/last-start.log" 2>&1

exec gamescope -W "$SCREEN_W" -H "$SCREEN_H" -w "$GAME_W" -h "$GAME_H" -f --force-grab-cursor -- \
  "$KUTU" "$ROOT" bash -c 'wine "Call of Duty 2.exe"; wineserver -w'
