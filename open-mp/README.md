# Official open.mp launcher on Linux (Wine / Proton, WebView2)

The [official launcher](https://github.com/openmultiplayer/launcher) got Wine support in October 2026
([#445](https://github.com/openmultiplayer/launcher/pull/445)), **after** v1.7.0. Until a newer release is out,
you need a build from its GitHub Actions page. Check the releases first; if there is something newer than v1.7.0, use that.

Works with Proton Experimental. With plain Wine it may not start:
`WebView2 error 0x80070578` (invalid window handle).

## Setup

1. Install **Proton Experimental** in Steam.
2. Put `omp-launcher.exe` in `~/Games/open-mp`.
3. Download the WebView2 **Evergreen Standalone Installer (x64)** from
   [Microsoft](https://developer.microsoft.com/microsoft-edge/webview2/) (about 300 MB) and install it once:
   `./launch.sh --install MicrosoftEdgeWebView2RuntimeInstallerX64.exe`
4. Run `./launch.sh`. If the first start stays on "Downloading SAMP files", close it and start again.
5. In the settings choose the game folder, for example `Z:\home\you\Games\GTA-SAMP\game`.

Not affiliated with open.mp.
