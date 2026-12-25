# rev's game configs: eski Windows oyunları Linux'ta

**Linux'ta SA-MP / open.mp, GTA San Andreas, Need for Speed: Most Wanted (2005) ve Call of Duty 2**

*English: [README.md](README.md)*

Eski Windows oyunlarını Linux'ta **Wine + DXVK + gamescope** ile çalıştırmak için betikler ve notlar.
Tam güvenmediğin oyunlar için küçük bir **bubblewrap kutusu** da var.

**Oyun dosyası yoktur.** Oyunun kendi kopyanı kullanırsın.

Güncel Wine, gamescope ve DXVK gerekir. Sistemine göre ufak değişiklik yapman gerekebilir.

| Klasör | Ne işe yarar |
|---|---|
| [`sandbox/kutu.sh`](sandbox/kutu.sh) | Wine oyununu kutuda çalıştırır: **internet yok**, **yalnızca kendi klasörünü** görür |
| [`gta-sa/`](gta-sa/) | GTA San Andreas başlatıcısı + `gta_sa.set` içindeki çözünürlüğü düzelten araç |
| [`samp/`](samp/) | SA-MP: Linux için **sunucu listesi** ve başlatıcı, sol tık çökmesi ve Türkçe klavye çözümleri |
| [`open-mp/`](open-mp/) | Resmi open.mp başlatıcısı, Proton ile |
| [`nfs-most-wanted/`](nfs-most-wanted/) | NFS Most Wanted (2005), kutuda, 1920x1080 geniş ekran |
| [`cod2/`](cod2/) | Call of Duty 2, kutunun içinde |

![Linux için SA-MP sunucu listesi](docs/samp-server-browser.png)

## Sorununu bul

| Ne görüyorsun | Nerede |
|---|---|
| Linux'ta SA-MP sunucu listesi boş (Internet / Hosted sekmeleri) | [`samp/`](samp/) |
| GTA SA / SA-MP ilk sol tıkta kapanıyor, `BadWindow`, `X_UnmapWindow` | [`samp/`](samp/#problems-we-solved) |
| gamescope içinde Türkçe klavye çalışmıyor | [`samp/`](samp/#problems-we-solved) |
| CLEO: `Invalid BASS library version` | [`samp/`](samp/#problems-we-solved) |
| open.mp başlatıcısı Wine'da açılmıyor, `WebView2 error 0x80070578` | [`open-mp/`](open-mp/) |
| NFS Most Wanted 320x200 ya da 640x480 açılıyor, 1920x1080 nasıl yapılır | [`nfs-most-wanted/`](nfs-most-wanted/) |
| Güvenmediğin Windows oyununu internetsiz çalıştırmak | [`sandbox/`](sandbox/kutu.sh) |

## Gerekenler

```
# paket yöneticinle kur:
wine gamescope bubblewrap
```

32 bit Direct3D 9 oyunları için DXVK: <https://github.com/doitsujin/dxvk/releases> adresinden bir sürüm indir,
`x32/d3d9.dll` dosyasını `<prefix>/drive_c/windows/syswow64/` içine kopyala ve `WINEDLLOVERRIDES="d3d9=n,b"` ayarla.
(Bazı dağıtımların DXVK paketinde eski oyunların istediği 32 bit `d3d9.dll` yoktur.)

## Öğrendiklerimiz (asıl faydalı kısım)

1. **gamescope'un iç çözünürlüğü (`-w/-h`) oyundaki çözünürlükle aynı olmalı.**
   Oyun menüsünden çözünürlüğü düşürürsen gamescope fark etmez: görüntü büyütülmek yerine sol üst köşede
   kırpılmış görünür. Çözünürlüğü başlatıcı betikten değiştir, oyunda da aynısını seç.
2. **Yanlardaki siyah şeritler** (ör. 1440x900 = 16:10, ekran 16:9) oyundan değil, gamescope'un oranı
   korumasından gelir. `-S stretch` ekranı doldurur (hafif gerilir).
3. **bubblewrap wineserver'ı öldürür → Wine kayıt defteri kaybolur.** `--unshare-pid` ile ana süreç bitince
   kutudaki her şey anında öldürülür, wineserver kayıt defterini diske yazamaz. Belirtisi: yarım kalmış prefix
   (~17.000 yerine birkaç düzine anahtar), ör. ses çalışmaz:
   `err:dsound:get_mmdevenum CoCreateInstance failed: 80040154` / `waveOutOpen() failed`.
   Çözüm: kutu kapanmadan önce **aynı kutunun içinde** `wineserver -w` çalıştır.
4. **Birden fazla ekran:** tam ekran Wine oyunu odak başka ekrana geçince küçülebilir. gamescope içinde
   (`-f --force-grab-cursor`) çalıştırmak çözdü.
5. **Isı:** Eski oyunlar kare sınırı olmadan bir çekirdeği sürekli %100 kullanabilir. `DXVK_FRAME_RATE` ile sınırla.
6. **GTA SA çözünürlük numarası:** oyun çözünürlüğü sıra numarası olarak saklıyor. Numaranın hangi
   çözünürlük olduğunu oyunu görünmez açıp (`gamescope --backend headless`) DXVK'nın
   `Setting display mode: GxY` satırından okuyarak bulabilirsin. Bkz. [`gta-sa/`](gta-sa/).
7. **İki X ekranı aynı wineserver'ı paylaşmamalı.** Oyun gamescope'ta açılmadan hemen önce masaüstünde bir Wine
   komutu çalıştıysa araya `wineserver -w` koy. Yoksa oyun ilk tıklamada kapanabilir (`BadWindow`).
   Ayrıntısı [`samp/`](samp/) içinde.
8. **gamescope varsayılan olarak ABD klavyesi kullanır.** Türkçe Q için `XKB_DEFAULT_LAYOUT=tr` ver.

## Kutu

`sandbox/kutu.sh OYUN_KOKU komut...` bubblewrap kullanır:

- internet yok (içeride yalnızca loopback)
- ev klasörün görünmez; yalnızca `OYUN_KOKU` görünür (okuma-yazma)
- `/usr`, `/etc`, `/sys` salt okunur; ekran kartı `/dev/dri` ile
- ses PulseAudio yuvası ile
- yalnızca gamescope'un kendi X11/Wayland yuvaları, masaüstününkiler **değil**; oyun başka pencerelere
  yazdıklarını okuyamaz
- ortam değişkenleri temizlenir; yalnızca oyunla ilgili olanlar geçer

Güçlü bir koruma katmanı ama mutlak garanti değil: çekirdek ya da bubblewrap açığı ile kaçılabilir.
PulseAudio yuvası yüzünden oyun mikrofonu da açabilir (ama dışarı gönderecek interneti yok). `SANDBOX_SOUND=0` sesi kapatır.

## Lisans

MIT, bkz. [LICENSE](LICENSE). Resmi değildir; oyun adları ve markalar sahiplerine aittir. Bahsedilen modların ve araçların kendi lisansları vardır.
