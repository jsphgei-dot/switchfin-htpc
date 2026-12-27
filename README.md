# switchfin-htpc

[Switchfin](https://github.com/dragonflylee/switchfin), the Jellyfin client for controllers, with a fix for playback on
a TV. It's made for the [HTPC Suite](https://github.com/jsphgei-dot/htpc-suite). It keeps Switchfin's app ID and
settings folder, so your sign in and shortcuts carry over.

## Changes from Switchfin

* **No black or colored dashes in the picture after changing the quality** (`0001`). Switchfin's menus leave OpenGL
  blending on, and the video player libmpv expects it off, so a video could be mixed with what was on the screen
  before. It showed with Intel Gen11 graphics on Linux, after going from a 10 bit video to an 8 bit one.
* **Subtitles show at a lower quality** (`0002`). Switchfin 1.0.1 left out subtitle files when the server converts the
  video, and on Linux it couldn't open the address of a subtitle file.
* **Languages for each show** (`0003`). **Languages** on a show's page sets its default audio and subtitle language.
  Audio and subtitles picked while watching carry over to the show's next episodes and leave those defaults alone. Turn
  that off with **Keep for next episodes** in the player's settings. Changing one never changes the other. Both are
  saved in Switchfin on that PC, not on the Jellyfin server.
* **Quality changes and the next episode don't trip up the server** (`0004`). After either, Switchfin sent the end of
  the old stream under the new stream's name. The server kept converting the old one for a minute and could stop the
  new one. The next episode could also lose its place.
* **Subtitles are drawn into converted video** (`0005`). When the server converts the video, it now draws the chosen
  subtitles into the picture, so they have the server's size and styling. This needs Jellyfin 10.10 or later. Older
  servers send them as a separate file, as before.
* **The video quality is remembered** (`0006`). The quality picked in the player stays after Switchfin closes. It went
  back to Auto before.

The Linux build is Flathub's manifest with the patches added. The Windows build follows Switchfin's own.

## Building and releasing

    ./build.sh               # builds ~/.cache/switchfin-htpc/switchfin-htpc.flatpak
    tools/gl_state_test.sh   # plays a clip in the installed build and checks the OpenGL state of each frame

Each push to `main` builds and tests both in `.github/workflows/build.yml`. With the `SWITCHFIN_SIGNING_KEY` secret set
it also releases them, signed. Without it they stay workflow artifacts.

To move to a new Switchfin version, change `upstream-version` and take over Flathub's
[manifest](https://github.com/flathub/fun.dragonfly.switchfin), keeping the patch in its sources.

## License

The patches are under Switchfin's own license (Apache 2.0, see `LICENSE`).

<sub>this code was made using ai assistance</sub>
