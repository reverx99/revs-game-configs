#!/bin/bash
# GTA San Andreas — Wine + DXVK, gamescope fullscreen.
#
# Edit these:
ROOT="$HOME/Games/GTA-SA"     # contains game/ (gta_sa.exe) and prefix/
SCREEN_W=1920; SCREEN_H=1080  # your monitor
GAME_W=1920;   GAME_H=1080    # MUST be the resolution selected in the game
FPS=60                        # frame cap; lower = less heat

cd "$ROOT/game" || exit 1
export WINEPREFIX="$ROOT/prefix"
# d3d9 = DXVK, vorbisFile = Ultimate ASI Loader (from the widescreen fix)
export WINEDLLOVERRIDES="d3d9=n,b;vorbisFile=n,b;winemenubuilder="
export DXVK_FRAME_RATE=$FPS

# -w/-h = what the game sees, -W/-H = what goes to the monitor.
# Add "-S stretch" to fill a 16:9 screen with a 4:3 / 16:10 game (no black bars).
exec gamescope -W "$SCREEN_W" -H "$SCREEN_H" -w "$GAME_W" -h "$GAME_H" -f --force-grab-cursor -- \
  wine gta_sa.exe
