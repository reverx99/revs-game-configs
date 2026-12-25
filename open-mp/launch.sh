#!/bin/bash
# Official open.mp launcher under Steam's Proton, without starting Steam. See README.md for the setup.
#
#   launch.sh                                             open the launcher
#   launch.sh -h HOST -p PORT -n NICK -g 'Z:\path\game'   join a server directly
#   launch.sh --install MicrosoftEdgeWebView2RuntimeInstallerX64.exe   install WebView2 (once)
ROOT=${ROOT:-$HOME/Games/open-mp}     # contains omp-launcher.exe; proton/ is created here
STEAM=${STEAM:-$HOME/.local/share/Steam}
PROTON=${PROTON:-$STEAM/steamapps/common/Proton - Experimental/proton}

[ -x "$PROTON" ] || { echo "Proton not found: $PROTON (install Proton Experimental in Steam)" >&2; exit 1; }
mkdir -p "$ROOT/proton"
export STEAM_COMPAT_DATA_PATH="$ROOT/proton" STEAM_COMPAT_CLIENT_INSTALL_PATH="$STEAM" SteamAppId=0 SteamGameId=0
if [ "$1" = --install ]; then exec "$PROTON" waitforexitandrun "$(realpath "$2")" /silent /install; fi

export WINEDLLOVERRIDES="vorbisFile=n,b"   # Ultimate ASI Loader (widescreen fix, SilentPatch)
export DXVK_FRAME_RATE=${FPS:-60}
cd "$ROOT" || exit 1
exec "$PROTON" run "$ROOT/omp-launcher.exe" "$@"
