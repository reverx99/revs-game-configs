# rev's game configs: old Windows games on Linux

**SA-MP / open.mp, GTA San Andreas, Need for Speed: Most Wanted (2005) and Call of Duty 2 on Linux**

*Türkçe: [README.tr.md](README.tr.md)*

Scripts and notes for running old Windows games on Linux with **Wine + DXVK + gamescope**,
plus a small **bubblewrap sandbox** for games you don't fully trust.

**No game files are included.** Bring your own copy of the game.

Needs a recent Wine, gamescope and DXVK. You may need small changes for your setup.

| Folder | What |
|---|---|
| [`sandbox/kutu.sh`](sandbox/kutu.sh) | Runs a Wine game in a sandbox: **no network**, sees **only its own folder** |
| [`gta-sa/`](gta-sa/) | GTA San Andreas launcher + a tool to fix the resolution saved in `gta_sa.set` |
| [`samp/`](samp/) | SA-MP: native **server browser** and launcher, fixes for the click crash and keyboard layout |
| [`open-mp/`](open-mp/) | The official open.mp launcher under Proton |
| [`nfs-most-wanted/`](nfs-most-wanted/) | NFS Most Wanted (2005) in the sandbox, 1920x1080 widescreen |
| [`cod2/`](cod2/) | Call of Duty 2 inside the sandbox |

![SA-MP server browser for Linux](docs/samp-server-browser.png)

## Find your problem

| What you see | Where |
|---|---|
| SA-MP server list is empty (Internet / Hosted tabs) on Linux | [`samp/`](samp/) |
| GTA SA / SA-MP closes on the first left click, `X Error of failed request: BadWindow`, `X_UnmapWindow` | [`samp/`](samp/#problems-we-solved) |
| Wrong keyboard layout inside gamescope | [`samp/`](samp/#problems-we-solved) |
| CLEO: `Invalid BASS library version! Expected at least 2.4.7.0` | [`samp/`](samp/#problems-we-solved) |
| open.mp launcher does not open in Wine, `WebView2 error 0x80070578` | [`open-mp/`](open-mp/) |
| NFS Most Wanted starts in 320x200 or 640x480, how to get 1920x1080 | [`nfs-most-wanted/`](nfs-most-wanted/) |
| GTA San Andreas picture cropped in the top-left corner in gamescope | [Lessons learned](#lessons-learned-the-useful-part) |
| No sound in a bubblewrap sandbox, `CoCreateInstance failed: 80040154` | [Lessons learned](#lessons-learned-the-useful-part) |
| Run a Windows game you do not trust without network access | [`sandbox/`](sandbox/kutu.sh) |

## Requirements

```
# install with your package manager:
wine gamescope bubblewrap
```

DXVK for 32-bit Direct3D 9 games: download a release from
<https://github.com/doitsujin/dxvk/releases>, copy `x32/d3d9.dll` to
`<prefix>/drive_c/windows/syswow64/` and set `WINEDLLOVERRIDES="d3d9=n,b"`.
(Some distro DXVK packages do not include the 32-bit `d3d9.dll` that old games need.)

## Lessons learned (the useful part)

1. **gamescope's inner resolution (`-w/-h`) must equal the in-game resolution.**
   If you lower the resolution in the game menu, gamescope does not notice: the picture is drawn
   in the top-left corner (cropped) instead of being scaled up. Change the resolution in the
   launcher script, then select the same one in the game.
2. **Black bars on the sides** (e.g. 1440x900 = 16:10 on a 16:9 screen) come from gamescope keeping
   the aspect ratio, not from the game. `-S stretch` fills the screen (slightly stretched).
3. **bubblewrap kills wineserver → the Wine registry is lost.** With `--unshare-pid`, when the main
   process exits, everything in the sandbox is killed immediately, so wineserver never writes the
   registry to disk. Symptom: a half-created prefix (a few dozen registry keys instead of ~17,000),
   e.g. no sound: `err:dsound:get_mmdevenum CoCreateInstance failed: 80040154` /
   `waveOutOpen() failed`. Fix: run `wineserver -w` **inside the same sandbox** before it exits.
4. **More than one monitor:** a fullscreen Wine game can minimize itself when focus moves to another screen.
   Running it inside gamescope (`-f --force-grab-cursor`) fixed that.
5. **Heat:** old games often spin a CPU core at 100 % without a frame cap. Limit FPS with `DXVK_FRAME_RATE`.
6. **A resolution trick for GTA SA:** the game saves the resolution as an index number, which you
   can discover by starting the game invisibly (`gamescope --backend headless`) and reading
   DXVK's `Setting display mode: WxH` log line. See [`gta-sa/`](gta-sa/).
7. **Never let two X displays share one wineserver.** If a Wine command ran on your desktop just before
   the game starts in gamescope, run `wineserver -w` first. Otherwise the game can die on the first click
   (`BadWindow`). Details in [`samp/`](samp/).
8. **gamescope uses the US keyboard layout by default.** Set `XKB_DEFAULT_LAYOUT`.

## The sandbox

`sandbox/kutu.sh GAME_ROOT command...` uses bubblewrap:

- no network (only loopback inside)
- your home folder is invisible; only `GAME_ROOT` is visible (read-write)
- `/usr`, `/etc`, `/sys` read-only; GPU via `/dev/dri`
- sound via the PulseAudio socket
- only gamescope's own X11/Wayland sockets, **not** your desktop's, so the game can't read
  what you type in other windows
- environment is cleared; only game-related variables are passed

It is a strong layer of protection, not a guarantee: a kernel or bubblewrap exploit could still
escape. Note that with the PulseAudio socket the game could also open the microphone (but it has
no network to send anything). `SANDBOX_SOUND=0` turns sound off.

## License

MIT, see [LICENSE](LICENSE). Unofficial; game names and trademarks belong to their owners. Mods and tools mentioned here have their own licenses.
