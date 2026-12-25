#!/bin/bash
# mod-bul.sh — find / set the resolution saved in GTA San Andreas' gta_sa.set
#
# GTA SA does not save the resolution as "1920x1080" but as a NUMBER: the index
# in the game's video-mode list (int32 at byte 2870 of gta_sa.set, v1.0 layout:
# see CMenuManager::SaveSettings in the gta-reversed project).
# The list is grouped by color format (16-bit, 32-bit, 10-bit), each group
# sorted small -> large, and it DEPENDS on gamescope's inner size (-w/-h).
# So always test with the same -w/-h as your launcher.
#
# Find what numbers mean (runs the game invisibly on a throwaway copy of the
# prefix; your real prefix is not touched):
#   mod-bul.sh test GAME_DIR PREFIX WIDTH HEIGHT number [number...]
#   e.g. mod-bul.sh test ~/Games/GTA-SA/game ~/Games/GTA-SA/prefix 1920 1080 40 50 56
#   -> "56 -> 1920x1080 A8R8G8B8"   (A8R8G8B8 = normal 32-bit, pick this one)
#
# Write a number into your real gta_sa.set (a backup is made first):
#   mod-bul.sh write PREFIX number

OFFSET=2870

setfile() { echo "$1/drive_c/users/$USER/Documents/GTA San Andreas User Files/gta_sa.set"; }

writenum() {  # file number
  python3 -c "import struct,sys; f=open(sys.argv[1],'r+b'); f.seek($OFFSET); f.write(struct.pack('<i',int(sys.argv[2])))" "$1" "$2"
}

case "$1" in
  write)
    PREFIX=$2; N=$3
    SET=$(setfile "$PREFIX")
    [ -f "$SET" ] || { echo "not found: $SET (start the game once first)"; exit 1; }
    cp -a "$SET" "$SET.backup-$(date +%Y%m%d-%H%M%S)"
    writenum "$SET" "$N"
    echo "now: $(od -An -t d4 -j $OFFSET -N 4 "$SET" | tr -d ' ')"
    ;;
  test)
    GAME=$2; PREFIX=$(realpath "$3"); W=$4; H=$5; shift 5
    COPY="$PREFIX.mod-bul-tmp"
    rm -rf "$COPY"
    cp -a --reflink=auto "$PREFIX" "$COPY" || exit 1   # instant & free on btrfs/XFS
    trap 'WINEPREFIX="$COPY" wineserver -k 2>/dev/null; rm -rf "$COPY"' EXIT
    SET=$(setfile "$COPY")
    [ -f "$SET" ] || { echo "not found: $SET (start the game once first)"; exit 1; }
    LOG=$(mktemp)
    export WINEPREFIX="$COPY" WINEDLLOVERRIDES="d3d9=n,b;vorbisFile=n,b;winemenubuilder="
    for n in "$@"; do
      writenum "$SET" "$n"
      ( cd "$GAME" && exec gamescope --backend headless -w "$W" -h "$H" -W "$W" -H "$H" -- wine gta_sa.exe ) >"$LOG" 2>&1 &
      GP=$!
      for i in $(seq 1 50); do grep -q 'Setting display mode' "$LOG" && break; sleep 0.5; done
      sleep 1
      kill "$GP" 2>/dev/null; wineserver -k 2>/dev/null; wait "$GP" 2>/dev/null
      SIZE=$(grep -m1 -oP 'Setting display mode: \K[0-9]+x[0-9]+' "$LOG")
      FMT=$(grep -m1 -oP 'Format:\s+D3D9Format::\K\S+' "$LOG")
      echo "$n -> ${SIZE:-did not start} $FMT"
    done
    rm -f "$LOG"
    ;;
  *)
    sed -n '2,20p' "$0"; exit 1;;
esac
