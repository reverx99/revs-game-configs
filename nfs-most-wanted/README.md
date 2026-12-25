# Need for Speed: Most Wanted (2005) on Linux: 1920x1080 widescreen

Runs inside the [sandbox](../sandbox/kutu.sh): no network, no access to your home folder.

## Layout

```
~/Games/NFSMW/game     game files (speed.exe)
~/Games/NFSMW/prefix   Wine prefix, DXVK's x32/d3d9.dll in drive_c/windows/syswow64/
~/Games/NFSMW/home     fake home folder (created automatically)
```

Create the prefix with `../sandbox/kutu.sh ~/Games/NFSMW bash -c 'wineboot -i; wineserver -w'`,
then start the game with [`launch.sh`](launch.sh).

## Widescreen and 1920x1080

1. Get **NFSMostWanted.WidescreenFix** from
   [ThirteenAG/WidescreenFixesPack](https://github.com/ThirteenAG/WidescreenFixesPack/releases/tag/nfsmw)
   and unpack it into `game/`. It loads as `dinput8.dll`, so the launcher has `dinput8=n,b`.
2. After that the game may start in 320x200. Fix it with `./set-resolution.sh 1920 1080`.
   The fix does not use the game's old resolution index; it stores
   `0x80000000 | width << 16 | height` in `HKCU\Software\EA Games\Need for Speed Most Wanted`, `g_RacingResolution`.
3. No gamepad? Set `ImproveGamepadSupport = 0` in `scripts/NFSMostWanted.WidescreenFix.ini` to get keyboard icons.
