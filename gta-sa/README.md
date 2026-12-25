# GTA San Andreas

*Türkçe özet aşağıda.*

## Layout

```
~/Games/GTA-SA/game     game files (gta_sa.exe, v1.0)
~/Games/GTA-SA/prefix   Wine prefix
```

Create the prefix and add DXVK:

```
WINEPREFIX=~/Games/GTA-SA/prefix wineboot -i
cp dxvk-x.y.z/x32/d3d9.dll ~/Games/GTA-SA/prefix/drive_c/windows/syswow64/
```

Then edit the variables at the top of [`oyna.sh`](oyna.sh) and run it.

## Optional mods (download from their own pages)

- Widescreen fix (all resolutions, correct HUD): <https://github.com/ThirteenAG/WidescreenFixesPack> (GTASA.WidescreenFix).
  It loads through Ultimate ASI Loader as `vorbisFile.dll`, which is why the launcher has `vorbisFile=n,b`.
- SilentPatch (bug fixes): <https://github.com/CookiePLMonster/SilentPatch>
- CLEO 5 (script mods): <https://github.com/cleolibrary/CLEO5>

Turn off the in-game frame limiter and cap FPS with `FPS=` in the launcher instead.

## Changing the resolution (read this before using the in-game menu)

Inside gamescope, the game resolution must equal gamescope's `-w/-h`.
If you pick another resolution in the game menu, the picture gets cropped into the
top-left corner, and the choice is saved, so the next start is broken too.

The right way:

1. Set `GAME_W/GAME_H` in `oyna.sh`.
2. Find the number of that resolution, with the **same** width/height:
   ```
   ./mod-bul.sh test ~/Games/GTA-SA/game ~/Games/GTA-SA/prefix 1920 1080 50 54 55 56
   # 56 -> 1920x1080 A8R8G8B8
   ```
   Pick the line with `A8R8G8B8` (normal 32-bit color).
3. Write it into `gta_sa.set` (a backup is made):
   ```
   ./mod-bul.sh write ~/Games/GTA-SA/prefix 56
   ```

How the list looked on the test machine (it depends on the inner size and on the GPU/driver,
so check yours):

| gamescope `-w/-h` | 16-bit | 32-bit (A8R8G8B8) | 10-bit (A2R10G10B10) | largest 32-bit |
|---|---|---|---|---|
| 1920x1080 | 1–28 | 29–56 | 57+ | 56 = 1920x1080 |
| 1440x900  | 1–21 | 22–42 | 43+ | 42 = 1440x900 |

Each group is sorted small to large, so the largest 32-bit mode is the last number of the 32-bit group.

---

## Türkçe özet

- Oyun `game/`, Wine klasörü `prefix/`. DXVK'nın `x32/d3d9.dll` dosyasını prefix'in `syswow64` klasörüne koy.
- **Çözünürlüğü oyun menüsünden değiştirme.** gamescope içinde oyunun çözünürlüğü `-w/-h` ile aynı olmalı,
  yoksa görüntü sol üst köşede kırpılır ve bu ayar kaydedildiği için sonraki açılış da bozuk gelir.
- Doğrusu: `oyna.sh`'ta `GAME_W/GAME_H` değerini değiştir, `mod-bul.sh test ...` ile o çözünürlüğün numarasını bul
  (`A8R8G8B8` yazanı seç), sonra `mod-bul.sh write ...` ile ayar dosyasına yaz.
- Oyundaki kare sınırlayıcıyı kapat, FPS'i başlatıcıdaki `FPS=` ile sınırla.
