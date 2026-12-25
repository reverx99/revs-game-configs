# SA-MP on Linux: server browser and launcher (San Andreas Multiplayer)

![SA-MP server browser for Linux](../docs/samp-server-browser.png)

The server list inside the original SA-MP client is empty today because its list server
(`lists.sa-mp.com`) is gone. This folder has a small native replacement:

- [`server-browser.py`](server-browser.py): server list (from the public `api.open.mp`), search,
  ping, passwords, CLEO on/off. Double-click to join. Turkish or English interface.
- [`launch.sh`](launch.sh): joins one server directly, `launch.sh HOST:PORT NICKNAME [PASSWORD]`

Unofficial. Not affiliated with SA-MP, open.mp or Rockstar Games.

## Setup

1. GTA San Andreas **v1.0** (`gta_sa.exe`, 14,383,616 bytes) in `~/Games/GTA-SAMP/game`, Wine prefix with
   DXVK in `~/Games/GTA-SAMP/prefix` (see [`gta-sa/`](../gta-sa/)). Use a separate copy from single player;
   on btrfs/xfs `cp -a --reflink=always` takes almost no extra space.
2. Install the SA-MP 0.3.7 client into the same folder.
3. Install PySide6 with your package manager, then run `./server-browser.py`. It asks for the game folder once.

## Problems we solved

| Problem | Cause and fix |
|---|---|
| **The game closes on the first left click** (`X Error: BadWindow`, `X_UnmapWindow`) | A Wine command (`wine reg add`) ran on the desktop just before the game. Its wineserver was still alive and attached to the desktop display while the game ran on gamescope's display. Run `wineserver -w` in between. |
| **gamescope closes right after starting** | `samp.exe` exits after it starts the game. Keep gamescope open with `wineserver -w`. |
| **Wrong keyboard layout in chat** | gamescope uses the US layout by default. Set `XKB_DEFAULT_LAYOUT` (for example `de`). `launch.sh` reads it from `localectl`. |
| **Nickname is treated as a password** | The second argument of `samp.exe` is the server password. The nickname comes from the registry: `HKCU\Software\SAMP`, `PlayerName`. |
| **`Invalid BASS library version`** | CLEO 5 needs its newer `bass.dll`; the SA-MP installer replaces it with an older one. Put CLEO's file back. |
| **`Incorrect Version`** | The server wants another client version (for example 0.3.DL). |

Many servers ban cheat/CLEO mods. Untick "CLEO mods" or remove them before you play online.
