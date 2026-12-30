# Cutefish for KintsugiOS

Builds programs of [CutefishOS](https://github.com/cutefishos) for KintsugiOS
(Linux Mint 27, Ubuntu 26.04), with the toolkit and framework they need:

- the **file manager**, which the installer offers as an alternative to Nemo
- the **Disk Utility** ("Festplattendienstprogramm"), for erasing, partitioning
  and checking disks, also from the live system
- the **system monitor** ("Aktivitätsanzeige")
- **Preview** ("Vorschau"), the viewer for images and PDF documents. In the Cutefish
  session it opens them by default, once installed: `cutefish-core` already names
  it in its `cutefish-mimeapps.list`. A list in `/etc/xdg` or a user's own choice
  comes first.

This branch, `desktop`, is a trial: it also builds the whole Cutefish desktop
(session, compositor, login screen, settings, portal) for the branch
`cutefish-desktop` of iso-builder.

This repository holds no Cutefish sources, only:

- [`versions`](versions): the upstream commits that are built
- `patches/<project>/*.patch`: our changes, applied in name order
- [`build.sh`](build.sh): starts the build container, for CI and by hand
- [`build-packages.sh`](build-packages.sh): what runs in it

## Build

Every push to `main` builds on our build server. This branch is started by
hand (Actions, Packages, Run workflow). The `.deb` files end up there in
`output-desktop` below `STORE`, those of `main` in
`output`, whose packages all go into the normal ISO. A project is only
compiled again if its commit, its patches or a project before it changed; the
first build compiles Skia and takes the longest.

By hand, with less load: `STORE=/some/dir CPUS=4 MEMORY=6g ./build.sh`

## Disk Utility

Our patches make it fit KintsugiOS:

- It knows the live stick, which casper mounts at `/cdrom`, and protects all of it.
- `cutefish-disk-utility --device /dev/sda --erase` opens it with the Erase dialog
  of that disk. The installer can call it like this.
- A disk can be erased as "Empty": a new partition map and nothing else. In the live
  system this is the default for the disks of the computer.
- It shows and stops LVM volumes and shows mounted Btrfs subvolumes. LVM needs the
  package `udisks2-lvm2`; without it, erasing a disk with active LVM volumes fails
  and changes nothing.
- Before an erase that loses data it asks a second time and names what is lost, with
  the systems and users' folders found. It mounts volumes for that so that nothing is
  written, not even the journal; Btrfs and XFS need our udev rule for it, which is in
  the package. What it can't look into safely, it says.
- First Aid only checks Btrfs and never runs `btrfs check --repair`.
- It has its own icon, as the one of the MacTahoe theme shows Apple's logo.

It calls UDisks2, which asks for the password.

## Several screens

Our patches to the compositor make it behave like macOS with more than one screen:

- Every screen has a whole menu bar with the global menu, dimmed on the screens
  without the active window. Menus and panels open on the screen they were clicked on.
- The dock comes to the screen where the pointer keeps pushing against the bottom
  edge. Launchpad opens on the screen with the pointer.

The package build doesn't run the compositor's unit tests. By hand, with the built
toolkit and framework installed: `cmake -B build -DBUILD_TESTING=ON`, then
`menubar_view_test`, `app_menus_test`, `wallpaper_test`, `shell_components_test`
and `launchpad_window_test`.

## Search

`0105-search.patch` adds a search like Spotlight to the compositor, taken over from
the Cinnamon applet `search@kintsugios`. It opens with Command+Space or the
magnifying glass in the menu bar, on the screen with the pointer.

- It finds programs, pages of the settings, commands (lock, restart, trash and so
  on) and files, calculates (`12*7,5`) and converts units (`3 km in mi`).
- Return opens the result or copies the number. Command+Return shows a file in its
  folder. What is opened often moves up.
- Files are found by name in the home folder, without hidden ones. `plocate` keeps
  an index of the user's own in `~/.cache/kintsugi-search`, renewed when the search
  opens and it is older than two minutes. `patches/packaging/0002` adds the dependency.
- The pages of the settings are listed in `search_sources.cpp`: a new page has to be
  added there. Their names are translated by `cutefish-settings`.

Its test is `search_test`.

## Look of KintsugiOS

Most of the look is settings, icons and a look pack, which the package
[look](https://github.com/kintsugios/look) brings. The
patches numbered from `0101` do what settings can't:

- **Compositor:** KintsugiOS's logo and the software manager in the menu at the
  left of the menu bar, a lower menu bar, a tighter dock and rounder windows. It
  needs `0001-menu-bar-on-every-screen.patch`.
- **Services** (`cutefish-core`): GTK programs use the MacTahoe theme when it is
  installed.
- **Toolkit:** the colours of the window controls, menus, corners and sidebars. A
  change here compiles Skia and everything after it again, so it is one patch.

## Update Cutefish

Raise the commits in `versions` together and push. If a patch no longer
applies, the build stops and names it.

## Limits

The toolkit only speaks Wayland. In the X11 session, and for the icons on the
desktop, KintsugiOS uses Nemo.

Of Cutefish's installer only the window is built. Its service, which erases the
disk, is cut out; the window talks to the one in `iso-builder`, which keeps all
data. The window also has pages of our own: Wi-Fi, region, keyboard, where to
install, programs.

Not built: Cutefish's web browser, boot screen, terminal, text editor, video
player, calendar, calculator, clock and computer use, and the packages
`cutefish-desktop` and `cutefish-release`. Those two would rename the system and
add Cutefish's own package source for Debian.

## License

Cutefish is BSD-3-Clause, by Reion Wong; the pointer acceleration in
`cutefish-compositor` comes from Apple and is under the APSL 2.0. Our patches are under the same license.

## License

BSD-3-Clause, like Cutefish itself. The sources of Cutefish are fetched when
building and keep their own licenses; the icons are GPL-3.0.
