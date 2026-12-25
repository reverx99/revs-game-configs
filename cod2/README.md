# Call of Duty 2 (in the sandbox)

> **Status: works** (tested briefly: game starts, video 1920x1080 via DXVK, sound OK).
> Sound failed at first because of a half-created prefix (see lesson 3 in the main README);
> setup step 2 below fixes it.

*Türkçe özet aşağıda.*

The game runs inside [`../sandbox/kutu.sh`](../sandbox/kutu.sh): no network, it only sees its own folder.
Because of that, **multiplayer does not work**, by design.

## Layout

```
~/Games/CoD2/game     game files ("Call of Duty 2.exe", main/, miles/ ...)
~/Games/CoD2/prefix   Wine prefix (created below)
~/Games/CoD2/home     fake home folder for the sandbox (created automatically)
```

## Setup

1. Put the game files into `~/Games/CoD2/game`.
2. Create the prefix **inside the sandbox**, and wait for wineserver so the registry is saved:
   ```
   ../sandbox/kutu.sh ~/Games/CoD2 bash -c 'wineboot -i; wineserver -w'
   ```
   Check: `grep -c '^\[' ~/Games/CoD2/prefix/system.reg` should be thousands, not dozens.
3. DXVK: copy `x32/d3d9.dll` from a DXVK release into `~/Games/CoD2/prefix/drive_c/windows/syswow64/`.
4. In `game/main/players/<profile>/config.cfg` set:
   ```
   seta r_mode "1920x1080"
   seta r_aspectRatio "wide 16:9"
   seta com_maxfps "120"
   ```
   `r_mode` must match `GAME_W/GAME_H` in [`oyna.sh`](oyna.sh).
5. Edit the variables at the top of `oyna.sh` and run it. The log of the last start is
   written to `~/Games/CoD2/last-start.log`.

On the first start, answer **No** to "Set optimal settings?": it may change the resolution,
and then the picture is cropped (gamescope keeps its own `-w/-h`).

---

## Türkçe özet

- Oyun kutunun içinde çalışır: internet yok, yalnızca kendi klasörünü görür. Bu yüzden çok oyunculu mod çalışmaz.
- Prefix'i **kutunun içinde** oluştur ve `wineserver -w` ile bekle. Yoksa kayıt defteri diske yazılmaz,
  ses çalışmaz (`waveOutOpen() failed`).
- DXVK'nın `x32/d3d9.dll` dosyasını prefix'in `syswow64` klasörüne koy.
- `config.cfg` içinde `r_mode`, `oyna.sh`'taki `GAME_W/GAME_H` ile aynı olmalı.
- İlk açılışta "Set optimal settings?" sorusuna **No** de.
