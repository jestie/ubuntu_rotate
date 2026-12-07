# Ubuntu Rotate

A live wallpaper for Ubuntu's GNOME desktop: the Ubuntu "circle of friends" logo slowly turns clockwise on an aubergine background, while its three circles fade through orange, yellow, white and red.

![Preview (sped up about 3x)](docs/preview.gif)

*Preview sped up about 3x. On the desktop, the logo makes one full turn every 90 seconds and each circle changes colour every 5 or 6 seconds.*

- The video is a 30-second loop with no visible jump. The logo looks the same after a third of a turn, and the colours are timed to match.
- It's 1080p VP9 and about 10 MB, so most Intel, AMD and NVIDIA GPUs decode it in hardware. It uses around 5% CPU on an 8th-gen Intel laptop.
- Every frame is drawn by code (`render.py`), so you can re-render it at any resolution or change the colours.

## Requirements

- Ubuntu (or another distro) running **GNOME Shell 45 to 50**. Tested on Ubuntu 26.04 with GNOME 50 on Wayland.
- The **[Hanabi](https://github.com/jeffshee/gnome-ext-hanabi)** GNOME extension, which plays a video as your wallpaper.

## Quick install

### 1. Install Hanabi's dependencies

```bash
sudo apt install git meson gir1.2-gst-plugins-base-1.0 gir1.2-gst-plugins-bad-1.0 \
    gstreamer1.0-libav gstreamer1.0-gtk4 gstreamer1.0-plugins-bad
```

Optional, for hardware video decoding:

```bash
# Intel
sudo apt install intel-media-va-driver vainfo
# AMD
sudo apt install mesa-va-drivers vainfo
```

### 2. Build and install Hanabi

Hanabi isn't on extensions.gnome.org, so you build it from source. The commands below are what worked on GNOME 50. If your GNOME version is different, check [Hanabi's README](https://github.com/jeffshee/gnome-ext-hanabi) for the right branch.

```bash
git clone -b javascript https://github.com/jeffshee/gnome-ext-hanabi.git
cd gnome-ext-hanabi
make install
```

Then **log out and back in**, which GNOME on Wayland needs before it picks up a new extension.

### 3. Install the wallpaper

```bash
git clone https://github.com/jestie/ubuntu_rotate.git
cd ubuntu_rotate
./install.sh
```

The install script:

1. copies `ubuntu-spin.webm` to `~/Videos/Wallpapers/`
2. points Hanabi at that video and mutes it
3. enables the Hanabi extension

That's it. Your desktop should now be spinning.

**Doing it by hand instead:** open the **Extensions** app, open Hanabi's settings, and choose `ubuntu-spin.webm` as the video.

## Troubleshooting

**The wallpaper shows but doesn't move.** Hanabi is probably paused. Its power-saving options can pause playback whenever a window is maximized or fullscreen, even one hidden behind other windows. Open Hanabi's settings and set **Pause on Maximize or Fullscreen** to **Never**, or run:

```bash
gsettings set io.github.jeffshee.hanabi-extension pause-on-maximize-or-fullscreen 0
```

You can check whether it's actually playing with:

```bash
gdbus call --session -d io.github.jeffshee.HanabiRenderer \
  -o /io/github/jeffshee/HanabiRenderer \
  -m org.freedesktop.DBus.Properties.Get io.github.jeffshee.HanabiRenderer isPlaying
```

`(<true>,)` means it's playing.

**`gsettings` says "No such schema".** Hanabi installed for your user only. Add `GSETTINGS_SCHEMA_DIR=~/.local/share/glib-2.0/schemas` in front of the command. `install.sh` does this for you.

**Nothing at all after installing Hanabi.** Log out and back in, then run `gnome-extensions info hanabi-extension@jeffshee.github.io`. It should show `State: ACTIVE`.

**The top bar and dock disappear after the laptop wakes from sleep.** They come back when you press the Super key, then vanish again as soon as you open an app. Waking up makes GNOME re-detect the screens, Hanabi restarts its video player, and that can leave the shell treating the wallpaper as a fullscreen window. Install the resume fix, which restarts Hanabi cleanly about 5 seconds after every wake-up:

```bash
./install-resume-fix.sh            # remove later with: ./install-resume-fix.sh --remove
```

If it happens anyway, run `~/.local/share/ubuntu-rotate/hanabi-restart.sh` to fix it on the spot. Each restart is logged in `journalctl --user -u ubuntu-rotate-resume.service`.

## Build it yourself (other resolutions, your own colours)

You need Python with pycairo and GStreamer's VP9 encoder:

```bash
sudo apt install python3-cairo gstreamer1.0-tools gstreamer1.0-plugins-good
```

Then build:

```bash
./build.sh                          # 1920x1080 -> ubuntu-spin.webm
./build.sh 2560x1440 spin-1440.webm # any resolution
./install.sh spin-1440.webm         # use your new video
```

A 1080p build takes about 5 minutes on a laptop: roughly 3.5 minutes to render 900 frames and under 2 minutes to encode.

To change the look, edit the constants at the top of `render.py`:

| Constant | What it does |
| --- | --- |
| `PALETTE` | Colours the circles cycle through |
| `BG_INNER`, `BG_OUTER` | Background gradient, centre to edge |
| `LOOP_S` | Seconds per 120° turn. Bigger is slower; a full turn takes 3× this |
| `LOGO_SCALE` | Logo size relative to screen height |

To preview a single frame without building the whole video:

```bash
python3 render.py /tmp/preview --frame 0
```

## Licence

The code is released under the [MIT License](LICENSE).

Ubuntu and the Ubuntu logo are trademarks of Canonical Ltd. This is an unofficial fan project, not affiliated with or endorsed by Canonical. The logo is used here only to decorate your own desktop.
