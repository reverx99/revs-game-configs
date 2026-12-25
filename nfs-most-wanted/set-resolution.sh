#!/bin/bash
# Set the resolution used by ThirteenAG's NFSMW widescreen fix, without the in-game menu.
# The fix stores it in HKCU as one number: 0x80000000 | width << 16 | height
#
# Usage:  set-resolution.sh 1920 1080        (close the game first)
ROOT=${ROOT:-$HOME/Games/NFSMW}
[[ $1 =~ ^[0-9]+$ && $2 =~ ^[0-9]+$ ]] || { echo "usage: $0 WIDTH HEIGHT" >&2; exit 1; }
v=$(printf '0x%x' $(( 0x80000000 | ($1 << 16) | $2 )))
"$(dirname "$(realpath "$0")")/../sandbox/kutu.sh" "$ROOT" bash -c \
  'wine reg add "HKCU\Software\EA Games\Need for Speed Most Wanted" /v g_RacingResolution /t REG_DWORD /d "$1" /f; wineserver -w' _ "$v"
