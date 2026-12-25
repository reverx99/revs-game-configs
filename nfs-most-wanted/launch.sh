#!/bin/bash
# Need for Speed: Most Wanted (2005) — inside the sandbox (no network, no home folder), gamescope fullscreen.
#
# Edit these (or set them as environment variables):
ROOT=${ROOT:-$HOME/Games/NFSMW}                  # contains game/ prefix/ home/  (see README.md)
SCREEN_W=${SCREEN_W:-1920}; SCREEN_H=${SCREEN_H:-1080}   # your monitor
GAME_W=${GAME_W:-$SCREEN_W}; GAME_H=${GAME_H:-$SCREEN_H} # must match the game's resolution

SANDBOX="$(dirname "$(realpath "$0")")/../sandbox/kutu.sh"
# d3d9 = DXVK, dinput8 = Ultimate ASI Loader (widescreen fix)
export WINEDLLOVERRIDES="d3d9=n,b;dinput8=n,b;winemenubuilder="
export WINEDEBUG=${WINEDEBUG:-err+all}
export DXVK_FRAME_RATE=${FPS:-60}

exec >"$ROOT/last-start.log" 2>&1   # log of the last start (overwritten every time)
exec gamescope $GAMESCOPE_EXTRA -W "$SCREEN_W" -H "$SCREEN_H" -w "$GAME_W" -h "$GAME_H" -f --force-grab-cursor -- \
  "$SANDBOX" "$ROOT" bash -c 'wine speed.exe; wineserver -w'
