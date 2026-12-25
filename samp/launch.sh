#!/bin/bash
# GTA San Andreas Multiplayer (SA-MP 0.3.7) — join a server directly, gamescope fullscreen.
#
# Usage:  launch.sh HOST:PORT NICKNAME [SERVER_PASSWORD]
#
# Settings (environment variables):
#   SAMP_DIR     folder with gta_sa.exe, samp.exe and samp.dll   (default ~/Games/GTA-SAMP/game)
#   WINEPREFIX   Wine prefix                                     (default SAMP_DIR/../prefix)
#   SCREEN_W/H   your monitor        GAME_W/H  resolution selected in the game (must match!)
#   FPS          frame cap           NO_CLEO=1 start without CLEO mods (the file is only renamed)
#   XKB_DEFAULT_LAYOUT  keyboard layout, e.g. "de" (gamescope uses "us" if this is empty)

SAMP_DIR=${SAMP_DIR:-$HOME/Games/GTA-SAMP/game}
export WINEPREFIX=${WINEPREFIX:-$(dirname "$SAMP_DIR")/prefix}
SCREEN_W=${SCREEN_W:-1920}; SCREEN_H=${SCREEN_H:-1080}
GAME_W=${GAME_W:-$SCREEN_W}; GAME_H=${GAME_H:-$SCREEN_H}

if [ $# -lt 2 ]; then echo "usage: $0 HOST:PORT NICKNAME [SERVER_PASSWORD]" >&2; exit 1; fi
cd "$SAMP_DIR" || exit 1
[ -f samp.exe ] && [ -f gta_sa.exe ] || { echo "samp.exe / gta_sa.exe not found in $SAMP_DIR" >&2; exit 1; }

# d3d9 = DXVK, vorbisFile = Ultimate ASI Loader (widescreen fix, SilentPatch)
export WINEDLLOVERRIDES="d3d9=n,b;vorbisFile=n,b;winemenubuilder="
export WINEDEBUG=${WINEDEBUG:-err+all}
export DXVK_FRAME_RATE=${FPS:-60}
if [ -z "$XKB_DEFAULT_LAYOUT" ]; then
  l=$(localectl status 2>/dev/null | sed -n 's/.*X11 Layout: *//p')
  [ -n "$l" ] && export XKB_DEFAULT_LAYOUT=$l
fi

if [ "$NO_CLEO" = 1 ]; then [ -f CLEO.asi ] && mv CLEO.asi CLEO.asi.off
elif [ -f CLEO.asi.off ]; then mv CLEO.asi.off CLEO.asi; fi

# samp.exe reads the nickname and the game path from the registry (it has no working -n option)
wine reg add 'HKCU\Software\SAMP' /v PlayerName /d "$2" /f >/dev/null 2>&1
wine reg add 'HKCU\Software\SAMP' /v gta_sa_exe /d "Z:$(realpath gta_sa.exe | tr / '\\')" /f >/dev/null 2>&1

# IMPORTANT: that Wine session is attached to your DESKTOP display. If it is still alive when the
# game starts on gamescope's display, the first left click kills the game (X error: BadWindow).
if ! timeout 10 wineserver -w; then
  echo "This Wine prefix is still in use. Close SA-MP and try again." >&2; exit 2
fi

# samp.exe exits right after starting the game; "wineserver -w" keeps gamescope open until the game ends
exec gamescope $GAMESCOPE_EXTRA -W "$SCREEN_W" -H "$SCREEN_H" -w "$GAME_W" -h "$GAME_H" -f --force-grab-cursor -- \
  bash -c 'wine samp.exe "$@"; wineserver -w' _ "$1" ${3:+"$3"}
