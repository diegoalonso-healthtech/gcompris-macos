# GCompris for macOS (unofficial builds)

Unofficial macOS builds of [GCompris](https://gcompris.net), the free educational software suite from [KDE](https://kde.org) with 190+ activities for children aged 2 to 10 — including piano, music, reading, maths, logic and computer discovery.

Since version 25.0, GCompris uses Qt 6 and the upstream team no longer publishes macOS packages because they lack the hardware to build and test them. The last official macOS download is version 4.3. This repository builds the **current** GCompris release for **Apple Silicon Macs**, automatically, with GitHub Actions.

> ⚠️ This is **not** an official KDE/GCompris release. Please report problems with these builds here, not to the GCompris team.

## Download

Get the latest `.dmg` from the [Releases](../../releases) page.

Requirements: a Mac with Apple Silicon (M1 or newer) running macOS 15 Sequoia or later.

## Installation

1. Open the `.dmg` and drag **GCompris** into **Applications**.
2. The app is not notarized by Apple, so the first time macOS will block it. To open it:
   - Right-click (or Control-click) GCompris in Applications → **Open** → **Open**, **or**
   - Go to **System Settings → Privacy & Security** and click **Open Anyway**.
3. On first launch GCompris may offer to download voices and extra images. This is optional and comes from the official GCompris servers.

## How it is built

Everything happens in [`.github/workflows/build.yml`](.github/workflows/build.yml) on a GitHub-hosted Apple Silicon runner:

1. Download the official source release from `download.kde.org` (includes translations).
2. Install Qt 6 and build tools with Homebrew.
3. Convert sound files to AAC (the format GCompris uses on macOS) with ffmpeg.
4. Build with CMake, including the `qml-box2d` physics module.
5. Bundle Qt frameworks, plugins and QML modules with `macdeployqt`, sign ad-hoc and verify that nothing depends on Homebrew.
6. Launch the app as a smoke test and package a `.dmg`.

To build a new version, run the workflow manually from the **Actions** tab (leave the version empty to use the latest upstream release).

## Credits and license

GCompris is developed by Timothée Giet, Johnny Jazeix and the GCompris contributors within the KDE community. All credit for the software goes to them — please consider [supporting the project](https://gcompris.net).

The build scripts in this repository are released under the [GNU AGPL v3](LICENSE), the same license as GCompris. The GCompris source code is available from [invent.kde.org/education/gcompris](https://invent.kde.org/education/gcompris).

This work builds on the macOS packaging effort discussed on the [gcompris-devel mailing list](https://mail.kde.org/pipermail/gcompris-devel/2025-January/thread.html). The goal is to contribute a working macOS packaging back upstream.
