#!/bin/bash
# kutu.sh — run a command (usually wine) inside a bubblewrap sandbox.
#
# The sandboxed program gets NO network and does NOT see your home folder.
# Only GAME_ROOT is visible (read-write). Inside it:
#   GAME_ROOT/game    game files (working directory)
#   GAME_ROOT/prefix  Wine prefix
#   GAME_ROOT/home    fake $HOME (created if missing)
#
# Also visible: /usr, /etc, /sys (read-only), the GPU (/dev/dri), the PulseAudio
# socket, and ONLY gamescope's own X11 / Wayland sockets (not your desktop's),
# so the game cannot read keystrokes or windows of your other programs.
#
# Usage:  kutu.sh GAME_ROOT command [args...]
# Example (create a prefix):
#   kutu.sh ~/Games/CoD2 bash -c 'wineboot -i; wineserver -w'
#
# IMPORTANT: always end with "wineserver -w" inside the same sandbox.
# When the main process exits, bubblewrap kills everything in the sandbox,
# including wineserver, and the Wine registry is never written to disk.

if [ $# -lt 2 ]; then
  echo "usage: $0 GAME_ROOT command [args...]" >&2
  exit 1
fi

K=$(realpath "$1"); shift
R=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
mkdir -p "$K/home"

a=(--unshare-all --die-with-parent --new-session --clearenv
   --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/sbin /sbin
   --symlink usr/lib /lib --symlink usr/lib64 /lib64
   --ro-bind /etc /etc --ro-bind /sys /sys
   --proc /proc --dev /dev --tmpfs /dev/shm --dev-bind /dev/dri /dev/dri
   --tmpfs /tmp --tmpfs /run --perms 0700 --dir "$R"
   --bind "$K" "$K" --chdir "$K/game"
   --setenv HOME "$K/home" --setenv XDG_RUNTIME_DIR "$R" --setenv PATH /usr/bin
   --setenv WINEPREFIX "$K/prefix"
   --setenv WINEDLLOVERRIDES "${WINEDLLOVERRIDES:-winemenubuilder=}"
   --setenv LANG "${LANG:-C.UTF-8}")

# sound (PulseAudio / pipewire-pulse socket). It also gives access to the microphone:
# start with SANDBOX_SOUND=0 the first time you run something you do not trust.
[ "${SANDBOX_SOUND:-1}" = 1 ] && [ -S "$R/pulse/native" ] && a+=(--ro-bind "$R/pulse/native" "$R/pulse/native")

# only gamescope's own X display (DISPLAY is set by gamescope)
if [ -n "$DISPLAY" ]; then
  n=${DISPLAY#:}; n=${n%%.*}
  S="/tmp/.X11-unix/X$n"
  if [ -S "$S" ]; then
    a+=(--ro-bind "$S" "$S" --setenv DISPLAY "$DISPLAY")
  fi
  if [ -n "$XAUTHORITY" ] && [ -f "$XAUTHORITY" ]; then
    a+=(--ro-bind "$XAUTHORITY" "$XAUTHORITY" --setenv XAUTHORITY "$XAUTHORITY")
  fi
fi

# gamescope's Wayland socket (used by its Vulkan WSI layer)
if [ -n "$GAMESCOPE_WAYLAND_DISPLAY" ] && [ -S "$R/$GAMESCOPE_WAYLAND_DISPLAY" ]; then
  a+=(--ro-bind "$R/$GAMESCOPE_WAYLAND_DISPLAY" "$R/$GAMESCOPE_WAYLAND_DISPLAY")
fi

# pass through only the variables games need (everything else is cleared)
while IFS='=' read -r k v; do
  case "$k" in
    GAMESCOPE*|ENABLE_GAMESCOPE*|WINEDEBUG|DXVK_*|VKD3D_*|MESA_*|SDL_*|XCURSOR_*)
      a+=(--setenv "$k" "$v");;
  esac
done < <(env)

exec bwrap "${a[@]}" -- "$@"
