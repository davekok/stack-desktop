# Stack desktop

A small desktop on [labwc](https://labwc.github.io/), built from GTK 4 apps
that look alike:

- [StackTask](https://github.com/davekok/stacktask), the bar: pinned and
  running apps, a launcher, tray icons, a clock, notifications.
- [StackTerm](https://github.com/davekok/stackterm), the terminal.
- [StackFolder](https://github.com/davekok/stackfolder), the file manager.
- [StackGreeter](https://github.com/davekok/stackgreeter), the login screen
  for greetd.

![The Stack desktop: StackTask on the left, StackFolder on Pictures and StackTerm in front of it, over the Debian wallpaper](docs/screenshot.png)

This repository holds the Stack session that ties them together, the
`stack-desktop` meta package that installs all of it, and the tooling for the
apt repository at https://apt.davekok.nl.

## Install on Debian 13 (trixie)

    su -c 'curl -fsSLo /usr/share/keyrings/davekok.gpg https://apt.davekok.nl/davekok.gpg'
    su -c 'curl -fsSLo /etc/apt/sources.list.d/davekok.sources https://apt.davekok.nl/davekok.sources'
    su -c 'apt update && apt install stack-desktop'

Then pick "Stack" on the login screen.

StackGreeter comes along (it is recommended) but does not take over the login
screen by itself; to make it the login screen:

    su -c 'stackgreeterctl enable'

See [its README](https://github.com/davekok/stackgreeter#use-it-with-greetd).

The packages:

| Package | What it holds |
|---|---|
| `stack-desktop` | Meta package: the session and the three apps, plus StackGreeter and the tray applets it recommends |
| `stack-session` | The session: `stack-session`, `stack-screenshot`, the labwc defaults and the Stack window theme |
| `stacktask`, `stackterm`, `stackfolder`, `stackgreeter` | The apps, built from their own repositories |

## The session

`stack-session` runs labwc with its config from `~/.stack/labwc` when that
folder exists, else from the defaults in `/etc/xdg/stack/labwc`. To make
changes, copy the defaults first:

    mkdir -p -m 700 ~/.stack && cp -r /etc/xdg/stack/labwc ~/.stack/

The config used to live in `~/.config/stack/labwc`. `stack-session` moves it
to `~/.stack/labwc` once; if both exist, `~/.stack/labwc` is used and the old
folder is left alone.

The default autostart starts stacktask, `stack-theme session`, swayidle
(locks with [StackLock](https://github.com/davekok/stacklock) after 15
minutes idle; no blanking, no suspend), the MATE polkit agent, and nm-applet,
blueman and pasystray when installed. A labwc config of your own in
`~/.stack/labwc` made before Stack desktop 0.1.4 still locks with gtklock,
which stays installed for it; change `gtklock -d` to `stacklock -d` in its
`autostart` and `rc.xml` to switch.

`stack-theme session` comes with [stack-theme](../stack-theme). It runs
swaybg with the Stack theme's background and writes labwc's window colours to
`~/.local/share/themes/Stack`, and does both again whenever the theme
changes. It also switches the desktop between light and dark with the theme,
so other GTK and libadwaita apps follow; those read it through
xdg-desktop-portal, which `stack-session` recommends together with
xdg-desktop-portal-gtk. Without stack-theme installed, the autostart runs swaybg with
Debian's default wallpaper, as before. A copy of the autostart in
`~/.stack/labwc` keeps whatever it says: replace its swaybg line with
`stack-theme session &` to follow the theme.

Keys, besides labwc's window management:

| Key | Does |
|---|---|
| Super+Space, Super+R, Alt+F2 | the StackTask launcher |
| Ctrl+Alt+T | StackTerm |
| Super+E, Ctrl+Alt+F | StackFolder |
| Ctrl+Alt+L | lock the screen |
| Ctrl+Shift+Escape | btop in StackTerm |
| Print, Shift+Print, Alt+Print | a screenshot of the screen, an area, a monitor |
| Ctrl+Alt+Delete | log out |

Screenshots are saved in `~/Pictures/Screenshots`, copied to the clipboard
and announced as a notification.

To install from source instead of the package:

    make
    su -c 'make install'      # PREFIX=/usr/local, SYSCONFDIR=/etc

## The apt repository

`apt/` holds the [reprepro](https://salsa.debian.org/debian/reprepro) config
for https://apt.davekok.nl, served from S3 through CloudFront. To publish,
build the packages (`dpkg-buildpackage -b` in each repository) and run

    apt/publish ../stacktask_*.deb ../stackterm_*.deb ...

which adds them to the repository, signs it and uploads it. It uploads with
the AWS CLI profile `apt-davekok`, for an IAM user that may only write the
repository's bucket and refresh its CloudFront distribution (set
`AWS_PROFILE` to use another).

The same run regenerates and uploads the site at https://apt.davekok.nl
(`apt/site/build`): one static page in the style of https://davekok.nl,
using the [cook](https://codeberg.org/cook) view-model and LCARS components,
and static view models generated from `apt/site/site.json` (projects,
videos), each app's `debian/changelog` and the repository's index. cook is
pinned as submodules in `apt/site/lib/cook` (`git submodule update --init`;
set `COOK` to build from another checkout), and the intro video comes from
`../stack-video/out`.

## License

Stack desktop is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version. See [LICENSE](LICENSE). The window theme's button images come from
xfwm4's Default-hdpi theme (GPL-2 or later).
