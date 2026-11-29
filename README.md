# ALTIMIT SDDM Theme

A responsive SDDM greeter for ALTIMIT OS.

## Features

- Responsive layout scaled to the detected display geometry.
- Animated particle network background.
- Login controls open from the connection prompt.
- Session selection in the bottom-right cog menu.
- Ambient music and interface sounds from the supplied audio files.

## Install

On Arch, install Qt Multimedia and an MP3 decoder:

```sh
sudo pacman -S qt5-multimedia gst-libav gst-plugins-good
```

From the extracted theme directory, copy the files into SDDM's theme folder:

```sh
sudo install -d /usr/share/sddm/themes/altimit
sudo cp -a . /usr/share/sddm/themes/altimit/
```

Set `Current=altimit` under `[Theme]` in your SDDM configuration.


## Assets

`assets/altimitwordmark.svg` is the supplied source wordmark. The white SVG and transparent 4× PNG are greeter variants; the PNG avoids a Qt SVG image-plugin dependency.
