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

It also builds the whole Cutefish desktop: session, compositor, login screen,
settings and portal. The branch `main` is older and has only the programs.

This repository holds no Cutefish sources, only:

- [`versions`](versions): the upstream commits that are built
- `patches/<project>/*.patch`: our changes, applied in name order
- [`build.sh`](build.sh): starts the build container, for CI and by hand
- [`build-packages.sh`](build-packages.sh): what runs in it

## Build

Every push to `main` builds on GitHub and puts the packages in the release
[packages](https://github.com/kintsugios/cutefish/releases/tag/packages). From there
they are signed and published in [KintsugiOS's package source](https://github.com/kintsugios/apt),
which is started by hand.

A project is only compiled again if its commit, its patches, its packaging or
a project it is built from changed. A change to one program takes about 7 minutes;
one to the toolkit or framework compiles Skia or everything after it and takes up
to 50. GitHub forgets the finished builds after a week without a run; the next
run then compiles everything.

By hand, with less load: `STORE=/some/dir CPUS=4 MEMORY=6g ./build.sh`.
The packages are then in `result`, the finished builds stay below `STORE`.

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
- Started from RescueOS it protects only the partition of RescueOS, so the system next to
  it can be erased and installed again.
- First Aid only checks Btrfs and never runs `btrfs check --repair`.
- It has its own icon, as the one of the icon theme shows Apple's logo.

It calls UDisks2, which asks for the password.

## Several screens

Our patches to the compositor make it behave like macOS with more than one screen:

- Every screen has a whole menu bar with the global menu, dimmed on the screens
  without the active window. Menus and panels open on the screen they were clicked on.
- The dock comes to the screen where the pointer keeps pushing against the bottom
  edge. Launchpad opens on the screen with the pointer.

- Windows of a display that is unplugged go to the others and return when it comes back
  (`0115`), to their place and as they are: maximised, in full screen or minimised, on
  whatever desk. One that was moved, resized or given another state meanwhile stays. A
  dialog opened meanwhile goes along with its window.
- A display is known by what it says of itself, at any port. Two identical ones without a
  serial number are told apart by their ports; if both move, as on a dock, they
  keep the order of the ports. Swapping their cables swaps them.
- Places are kept until the next login. Ending mirroring counts as a display coming back.
  Closing the lid with another display connected only makes the built-in one dark. It stays
  part of the layout, so its windows stay on it, where macOS moves them.
- Every display has its own Spaces (`0116`), as with "Displays have separate Spaces" on
  macOS. The switch is in the settings under Dock & Desktop > Mission Control
  (`patches/settings/0108`) and is on by default. It takes effect at once, where macOS
  asks for a new login. Off, all displays switch together, and the menu bar and
  the dock are on the primary one alone.
- Control+arrow, swipes and new Spaces concern the display with the pointer. The Spaces
  are numbered through all displays, the primary one first. Mission Control shows each
  display's own and takes windows from one display to another.
- The windows of the first Space of an unplugged display join what the primary one shows;
  its other Spaces stay Spaces there. All of them return with the display, except what the
  user took to another Space. Names and numbers of Spaces are kept for each display.
- A Space cannot be dragged to another display as a whole, which macOS can.

The package build doesn't run the compositor's unit tests. By hand, with the built
toolkit and framework installed: `cmake -B build -DBUILD_TESTING=ON`, then
`menubar_view_test`, `app_menus_test`, `wallpaper_test`, `shell_components_test`,
`launchpad_window_test`, `shell_surface_multi_display_test`, `display_runtime_test`,
`desks_test` and `overview_test`.

## Arranging displays

`settings/0107-arrange-displays.patch` makes System Settings > Displays work like
macOS with more than one display. It builds on the dragging Cutefish has itself;
with one display nothing of it shows.

- "Arrange…" opens a sheet with the displays to scale, with their names on the
  wallpaper. A display snaps to the edges of the others while it is dragged; it
  can't overlap them or leave a gap. Every drop applies at once. The arrow keys
  move the selected display to a side of the others.
- The white menu bar marks the main display. Drag it to another display to make
  that one the main display. The other screens keep their menu bar, and the dock
  still follows the pointer.
- Hold Option and drag a display onto another one to mirror it. Option can also be
  pressed during the drag.
- "Use as" chooses the same for the selected display: Main Display, Extended
  Display or Mirror for another one. This is also how mirroring ends.
- While a display is held, its real screen has a red border
  (`cutefish-compositor/0117-highlight-display.patch`).

The compositor saves the arrangement for each set of displays and refuses one
without a usable screen. A new resolution or refresh rate still asks for
confirmation and goes back by itself.

The tests are `settings-scenario-tests --gtest_filter='DisplayPageTest.*'` in
settings, and `display_config_service_test` and `display_highlight_test` in the
compositor. They work with simulated displays.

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

`0118-output-for-custom-shortcuts.patch` prepares a search outside the compositor: the
command of a custom shortcut gets the name of the screen with the pointer in
`CUTEFISH_OUTPUT`. Nothing uses it yet. It is for Cutefish too and has nothing of ours.

## Quick Look

The space bar preview of the file manager also shows PDFs, video and sound
(`patches/filemanager/0101` and `0102`). Space or Escape closes it, the arrow
keys move to the next file with the preview open.

- **PDF:** every page in one column, scrolled, with "Page 3 of 12", in a window
  that suits the first page. Page Up, Page Down, Home and End scroll.
- **Video:** plays by itself over a row with play and pause, the position and the
  volume. A click on the picture pauses.
- **Sound:** the cover if the file has one, title, artist and album, and the same row.
- A file that can't be shown (a PDF with a password, a damaged file) stays the
  card of any other file and says why.

The file manager also draws the desktop, so it never reads these files itself.
Each is read by a helper in `/usr/libexec` that is killed when the preview closes
or moves on, which is also what stops the sound:

- `cutefish-quicklook-pdf` draws pages with the framework's PDFium.
- `cutefish-quicklook-media` plays with libmpv, which decodes on the graphics card
  where it can (VA-API on Intel Macs). It opens only the file itself, nothing on
  a server and no playlist. `patches/packaging/0003` adds the build dependency;
  `libmpv2` is installed with Linux Mint's Celluloid already.

Both draw into memory the file manager hands them and talk to it in JSON lines
over a socket. Pictures cross as pixels, so there is no change to the toolkit;
the price is one copy per picture.

A helper is not trusted. It is killed without waiting for its end, so one that
hangs on a dead network mount does not freeze the desktop. Its own memory is
limited (2 GiB for PDFs, 4 GiB for video and sound) and it is the first process
to go when memory runs out. It may send only short lines, and only so many a
second. A PDF page that takes more than 15 seconds stays empty and the rest of
the document is drawn by a new helper.

Its test is `QuickLook*` in `filemanager-tests`, which needs both helpers built.

## Columns view

"As Columns" in the View menu, or the third button in the header, shows the folders
of the path side by side, like the Finder. Left and Right move between them.

- `patches/filemanager/0103` is upstream's open pull request
  [92](https://github.com/cutefishos/filemanager/pull/92) by piazzean, unchanged but
  for one menu row. Once upstream merges it, drop it and check what of `0104`, our
  fixes, is still needed.
- With one folder selected, whose contents show in the next column, Paste, New Folder
  and the search go into that folder. Rename, the trash and Quick Look are for the
  selected item itself.
- Before a folder gets a column, a thread checks that it answers. Selecting one on a
  server that is gone therefore freezes nothing; opening it still does, as in
  every view.
- The trash, search results and folders that are not local show the list instead.
- Command+1, 2 and 3 choose icons, list and columns (`0105`). Command+4 is the
  gallery in the Finder and does nothing here.
- Dragging a divider resizes the column at its left, until its folder's column goes.
  With Option all columns get one width, which new windows start with
  (`columnWidth` in the file manager's settings). A double click fits the column to
  the names on screen, with Option each column to its own. The Finder does the same
  as far as reports tell; Apple documents none of it.
- With one file selected, the last column shows its preview (`0106`): the thumbnail
  or the icon, name, kind, size and dates, all from the listing and the thumbnail
  cache. "Hide Preview" in the View menu, Command+Shift+P, turns it off. "Last
  opened" is the file's access time, which most systems renew once a day at most
  and other programs renew too.

Its tests are `ColumnViewTest`, `ColumnBrowserTest`, `ColumnWidthTest`,
`FilePreviewTest`, `ColumnPathsTest` and `HeaderTest.DigitsChooseTheView` in `filemanager-tests`.

## Menus of the file manager

`patches/filemanager/0111` brings the menus closer to the Finder's. Cutefish has no
request or pull request for any of it, so it is only used in KintsugiOS for now.

- The desktop has the Go and Window menus and a whole File menu, also with no window open.
- New in the File and Edit menus: Duplicate (Command+D), Show Original of a link
  (Command+R), Quick Look (Command+Y), Add to Sidebar, Eject (Command+E) and Copy as
  Pathname (Option+Command+C).
- Go: Documents, Desktop, Downloads, Home, Computer, with the Finder's keys.
- Connect to Server from the desktop shows only its dialog; a window opens once the server
  is connected.
- Window: every window by its name, Bring All to Front, Move Tab to New Window, Merge
  All Windows.
  The desktop has its own connection to the compositor, so it asks for the activation
  tokens itself and hands them to the windows.

The new keys work only with the Command shortcuts. A copy is called "name (1)", as when
pasting, not "name copy" as in the Finder. What Cutefish has a request for is left
out: a new folder with the selection (#81) and links on the desktop (#76).

Two patches of the compositor belong to it:

- `0120`: an entry of the menu bar may bring windows of its application to the front.
  Without it the window list and Bring All to Front do nothing.
- `0128`: a window without menus, such as the preferences of an application, keeps the menus of its application.
- `0129`: shortcuts with a symbol show the symbol (⌘-) instead of its name (⌘minus).
- `0121`: with the desktop in front the menu bar shows the name of the file manager,
  as a Mac shows "Finder", not "Desktop".

The tests are `MainMenuTest` in `filemanager-tests`, and `main_menu_protocol_test` and
`app_menus_test` of the compositor.

## Users and Shared

`/home` is called "Users" in the file manager and `/home/Shared` "Shared"
(`patches/filemanager/0116`), as on a Mac. [kintsugios-base](https://github.com/kintsugios/base)
makes that folder, and `/Users` as a link to `/home`. A path such as `/Users/anna` opens
`/home/anna`, and the link is not listed, as it would be a second "Users".
The home folder has the name of its user everywhere, only Go > Home keeps its name.
The Disk Utility does not take `Shared` for a user (`patches/disk-utility/0008`).

## The menus for the Touch Bar

`cutefish-compositor/0126` puts the active application and the menus the menu bar shows for it on
the session bus, as `org.kintsugios.ActiveMenu1`. The
[Touch Bar](https://github.com/kintsugios/touchbar) offers some of the entries as buttons. `Get`
returns them, `Activate` chooses one, and only one that is shown and enabled; `Prepare` has the
application bring a submenu up to date. `app_menus_test` covers it.

`settings/0112` adds **Keyboard > Touch Bar Settings** and **Keyboard Shortcuts > Function Keys**, as macOS has
them: what the bar shows, the Control Strip, what holding fn shows, and the applications that always get the
function keys. The pages are only there on a computer with a Touch Bar and its program running.

`cutefish-compositor/0127` adds what the Touch Bar needs for the spaces (`List`, `Activate` and `Changed` of
`org.cutefish.Desks1`), for Notification Center (`toggleNotificationCenter` of `org.cutefish.MenuBar`) and for
**View > Customize Touch Bar…** (`SetExtraEntry` and `ExtraEntryActivated` of `org.kintsugios.ActiveMenu1`).

## Several names, tags and the gallery

As in the Finder, and our own patches, as Cutefish has neither yet
(`filemanager/0119`, `0120`):

- **Rename…** with several files selected opens a dialog: replace text, add text, or
  a format with a number or the date. It is one step for undo
  (`cutefish-framework/0101` undoes the moves last first).
- **Tags** are kept in the file itself, in the extended attribute `user.xdg.tags`
  that other file managers use as well. The seven colours are stored by their
  English names and shown in the session's language. Copies keep them
  (`cutefish-framework/0102`), a filesystem without such attributes drops them, and
  files on a server are not asked for theirs. A tag in the sidebar walks the home
  folder for its files, without hidden folders; there is no index.
  The row of dots in the context menu is `cutefish-toolkit/0103`.
- **as Gallery** (Command or Control and 4) shows the selected file large over a strip of
  the others. The picture comes from the thumbnail cache, at most 1024 pixels wide.
- `filemanager/0121` is a fix of Cutefish's own: Undo stayed grey after the first operation
  since the login, if it was a quick one.
- `filemanager/0122`: the list and the columns show a standard folder's name in the session's
  language, as the icon view does.

## The pages of a PDF

`preview/0102` edits the pages of a PDF as Preview does in macOS. In the sidebar Control and Shift
select several pages; they can be

- dragged to another place, into the sidebar of another window, or out to a folder as a PDF file,
- turned with Command+L and Command+R, and deleted with the Delete key,
- added with Edit > Insert, a blank page or the pages of another file, or by dropping PDF files
  between two pages.

Nothing is written before Command+S. Undo works after saving too, File > Revert To brings back the
document as it was opened, and closing asks about changes. The page count in the header says
"Edited" until then. File > Export as PDF writes a copy.

Each edit is a list of pages; `qpdf` puts a file of them together in a private temporary folder, and
saving replaces the document in one step. Text, links, form fields, page numbers and encryption stay.
The pages are not drawn again. What a deleted page said is gone from the file, also when the table of
contents pointed there. A document whose author forbids changes cannot be edited. Saving breaks a
digital signature, as it does on the Mac.

With a PDF open the Delete key no longer moves the file to the trash.

Tests: `PagesTest` and `EditingTest` in `preview-ui-tests`.

## The network in the file manager

`patches/filemanager/0112` shows the computers of the network like the Finder: "Network"
at the end of the sidebar's Locations, Go > Network (Shift+Command+K), and above a server
in the path bar. Cutefish has no request or pull request for finding them by itself, so
it is only used in KintsugiOS for now.

- It lists the computers that announce shared folders with Bonjour (`_smb._tcp`), as
  avahi-daemon hears them. `patches/packaging/0005` recommends that and libnss-mdns.
  They come and go while the folder is open; this computer itself is left out.
- Opening one connects with the saved password, then as a guest, and asks only when
  neither works. It is not added to the recent servers.
- A bar above the server's shares says "Connected as: Guest" or the account, with
  "Connect As…" or "Disconnect". A folder that a guest may not open asks for the account.
- Connected servers are in Locations, no longer in a section of their own.

`patches/filemanager/0115` adds the Windows computers, which do not announce themselves
with Bonjour. macOS finds them with NetBIOS; here they are asked with WS-Discovery, which
Windows' own "Network" uses.

- While the folder is open, a question goes to every network each ten seconds (UDP
  239.255.255.250, port 3702, IPv4), and who answers is asked once for its name (HTTP,
  mostly port 5357). Who does not answer for about 40 seconds goes.
- A computer that Bonjour finds as well is there once. Printers and this computer are
  left out.
- It is opened by its `.local` name when avahi-daemon knows that, otherwise by its address.
- A Windows computer only answers when network discovery is on, which it is in networks
  set to "Private". A firewall on this computer has to let the answers in.

Not there: screen sharing, and computers that only know NetBIOS. The tests of both are
`NetworkTest` in `filemanager-tests`.

## Windows of an application, Force Quit

Two shortcuts of macOS in the compositor. Their names in Settings > Keyboard >
Shortcuts come from `patches/settings/0103`.

- **Command+\` and Command+<** (`0107`) go through the windows of the application in
  front on the current desk, with Shift backwards, without the panel of
  Command+Tab. Minimised windows are left out. Both keys work on every keyboard: the
  one left of the 1 and the one left of Y on ISO keyboards, found by position on
  other than US layouts. The PC shortcuts have Alt+\`. With only one window the
  key goes to the application.
- **Option+Command+Escape** or "Force Quit…" in the logo menu (`0108`) opens a window
  with the running applications, over full screen too, but not on the lock screen.
  The chosen one is ended through `WindowManager::forceQuit`, like one that does not
  respond, with all its processes. The PC shortcuts have no key for it; one can be
  set in the settings. In the question, Return presses the button that has the
  focus, at first the red one.
- What a launcher script started ends as a whole: its systemd scope
  (`app-cutefish-…`) is found through the window's process. Not if another listed
  application is in it, and never a terminal's: what was started there ends alone.
  Quitting the terminal itself ends all of it, and the question names those
  applications.
- Never offered are the compositor and everything else `cutefish-session` starts,
  and the desktop portals. The file manager is the exception: the session starts it
  again, so it is offered as "Relaunch". After five quick relaunches the session
  gives up on it until the next login; changing that needs `cutefish-core`. An
  application without a window is not listed.
- The menu of the desktop has only "Hide Others". That was a patch of ours, and
  upstream has taken it over.

The tests are `accelerator_switching_test`, `accelerator_dispatch_test`,
`menu_shortcut_test`, `app_menus_test` and `force_quit_test`.

## Applications that see or control the computer

As on macOS, an application asks before it sees the screen or uses the pointer and the
keyboard. The gate is Cutefish's desktop portal, with its pull request 8 (the RemoteDesktop
portal) and the compositor's pull request 225, and our corrections on top:

- The dialog names the application by its desktop entry. **Always allow** counts for that
  application alone; Settings > Privacy lists those applications and takes the permission
  back. An application that cannot be identified is asked about every time.
- Recording the screen has its own permission and its own list there. The dialog offers
  **Always allow this app** for a display, never for a window. Without it, or once the
  application is removed from the list, it is asked about again
  (`patches/xdg-desktop-portal-cutefish/0004`). Removing does not end a recording that
  is already running.
- An application that asks for several displays gets a dialog where several can be chosen;
  all others share one (`patches/cutefish-core/0107`,
  `patches/xdg-desktop-portal-cutefish/0005`). When one of the remembered displays is
  unplugged, the dialog asks again.
- Characters come out right on every keyboard layout, and the pointer lands where it
  should at every scale (`patches/xdg-desktop-portal-cutefish/0002`).
- A consumer that starts again on a still screen gets a picture at once (`0003`), and a
  change drawn between two frames is shown (`patches/cutefish-compositor/0131`).
- The stop button in the menu bar ends control and picture.

Tested with RustDesk 1.5.5 from its .deb, without its root service. At scales other than
100 % its clicks miss: it converts coordinates only for KDE and niri. It asks for the screen
at each connection. A program running as root, or one that may open `/dev/uinput`, does
not pass through the portal. `ConnectToEIS` is missing, so programs that need it, such
as Deskflow, cannot control the computer.

## Programs for X11

They draw at the next whole scale and the compositor makes the picture smaller, as macOS
does at its scaled resolutions (`patches/cutefish-compositor/0134`). Without it they were
far too small at 125 % to 175 %, because their toolkits only know whole scales. When the
scale changes, a running GTK 3 program keeps its font size until it is started again.

## Input sources

Several keyboard layouts, chosen and switched as on macOS. The compositor has the
switching (`patches/cutefish-compositor/0114`), the settings have the pages
(`patches/settings/0106`).

- **Settings > Keyboard > Input Sources:** a list to add to, remove from and reorder
  by dragging. A layout to add is found by language or by name, and a small keyboard
  shows what it types. At most four, which is what one keymap holds.
- **Control+Space** goes back to the source used before, **Control+Option+Space** to
  the next one. Holding Control shows the list, and each further press of Space goes
  on in it. With one source the keys go to the application. Both can be changed under
  Shortcuts.
- **The fn key** pressed by itself goes to the next source, or does nothing. The
  setting is only there if a keyboard reports the key; many PC keyboards don't.
- **The input menu** in the menu bar comes with the second source and can be turned
  off. The lock screen shows the source too, and a click goes to the next.
- "Automatically switch to a document's input source" keeps one for each window.
- A layout chosen before this stays. The login screen stores one layout and gets the
  first with Latin letters. The next session starts with the source last used.
- Command shortcuts keep their keys with every source, Command+\` and Command+<
  included. With a layout without Latin letters they are those of the US layout.

Not there: switching with Caps Lock, which macOS has only for sources without Latin
letters, and the input methods of Fcitx in the menu. With two sources Control+Space no
longer reaches Fcitx. The badge at the text cursor needs an application that tells the
compositor where the cursor is.

The tests are `input_sources_test`, `input_source_indicator_test`,
`keyboard_settings_test`, `xkb_tracker_test`, `accelerator_switching_test`,
`menubar_view_test` and `auth_ui_test`; in the settings the `Keyboard*` and
`InputSourcesPage*` ones.

## Printers & Scanners

A page of our own in the settings (`patches/settings/0104` and `0105`), as Cutefish has
none.

- It lists the printers with their state, the default printer and the paper size. A
  printer opens with its queue, where jobs are held, resumed and cancelled, with
  "Pause" and "Remove", and with its name and location, which can be changed. Ink and
  toner are shown as CUPS last heard of them. What changes elsewhere shows up within
  five seconds.
- **Add Printer** lists what needs no driver: printers that speak IPP in the network,
  and at USB through `ipp-usb`. It goes on looking while it is open. A
  printer it does not find is added by its address, if it speaks IPP. Shared Windows
  printers and those with a driver of their own are set up in `system-config-printer`,
  which the page opens.
- The default printer is the computer's. One the user had set for themselves
  (`~/.cups/lpoptions`) is dropped then, as it would win.
- The paper size goes to every printer that takes A4 or US Letter, not to label
  printers. A new printer gets the size of the others, or `/etc/papersize`. It is
  written into the printer's PPD, which print dialogs go by. CUPS starts a running
  job again when that changes, so a printer that is printing keeps its size.
- Scanners are looked for once, for 30 seconds at most, and open `simple-scan` with
  that scanner. A device that prints and scans is one entry, if the model of both is the
  same and there is only one of it. Webcams, which SANE lists too, are left out. A
  scanner that SANE reaches in several ways is there once, through `sane-airscan`, if
  the address is the same. Without an address it cannot be told from two scanners.

It reads through libcups in threads of its own and changes through `cups-pk-helper`,
never as root itself. On Linux Mint members of `sudo` and `lpadmin` need no password
for that; others are asked for an administrator's. Without the helper everything can
still be seen, and without a print server the page waits for one.

A printer is never added under a name in use: CUPS would change the one that has it,
also one the user may not print to, or a temporary one CUPS made for a program. An idle
temporary one is removed first, so that the new one gets its name.

It asks the print server `cups-pk-helper` changes: this computer's, or the one in
`/etc/cups/client.conf`; not that of `CUPS_SERVER` or `~/.cups/client.conf`.

The password is asked for before the page looks at what is there and changes it, as that
may take a while. For this it calls the helper with something it refuses only after the
password, such as an option without a value.

A printer that takes the connection and does not answer keeps CUPS busy for minutes. The
page waits until CUPS itself drops the printer: deleting it meanwhile takes it from under
a thread of CUPS that still uses it. The dialog can be closed, the page tells the result.
Until then such a printer cannot be removed, also after leaving the page and coming back,
but after quitting the settings they no longer know. Print jobs of other printers can be
held and cancelled meanwhile; `cups-pk-helper` may take a minute to get to it.

A new printer is let go before CUPS asks it what it can do. Quitting meanwhile leaves
a printer that works. In the moment before, some milliseconds, it would stay paused
or without a driver: remove it and add it again.

Not there: "Last Printer Used" as the default, which CUPS does not know, test pages,
options such as two-sided printing, and groups of printers (classes), which are only
shown. `cups-browsed` may bring a printer back that was removed.

The tests are `printers_test` in `settings-logic-tests` and `settings-scenario-tests`.
With `SETTINGS_TEST_PRINTER` set they also change a real CUPS: only in a container.

## Disk encryption, Startup Disk and earlier states

Three places in System Settings that only show with the package behind them:

- **Privacy > Disk encryption** (`settings/0110`, `settings/0111`) is the switch for
  [encryption](https://github.com/kintsugios/encryption), with the recovery key. A disk
  without encryption gets it after a restart, in the background, and the page shows how far
  it is. At the end it asks for the password in a dialog of its own: polkit's helper has no
  access to the disk and could not hand it on.
- **General > Startup Disk** (`settings/0113`) restarts into RescueOS, through
  [boot](https://github.com/kintsugios/boot).
- **General > Software Update** (`settings/0114`) lists the states of the system from before
  the last updates and goes back to one, through
  [snapshots](https://github.com/kintsugios/snapshots).

## Folders in the Dock

A folder in the dock opens as a stack, as on macOS (`0110` to `0113`, asked for in
cutefishos/cutefish-compositor#78). It stands right of the divider, with the
minimised windows and the Trash. "Downloads" is there at first; once removed it
stays away.

- **Model, menu and grid** (`0110`): the context menu sorts, chooses between the
  folder's icon and its first items on top of each other, and removes the folder. The
  grid scrolls, and folders open inside it. Arrows, Return, Escape and typing a name
  work. While it is open the icon is a pane of glass with a triangle.
- **Fan and list** (`0111`): "Automatic" is a fan as long as everything fits, at most
  ten items, else the grid. One chosen as a fan is as tall as the screen allows. A dock
  at the side has no fan. See below for its shape.
- **Drag and drop** (`0112`): folders come to the dock, change places and leave it by
  dragging. A folder put there is never moved or copied. Files dropped on one go into
  the folder, items can be dragged out.
- **What is new, and a closer look** (`0113`): the icon of "Downloads" bounces when a
  download is complete. A file held over a folder for a moment opens it in the file
  manager. The space bar shows the current item in Quick Look, above the stack; a click
  into that window leaves the stack open.
- Folders are read on threads of their volume, so a dead network mount holds up nothing
  but its own stack. A link to a folder on a network volume shows as a folder if the
  volume tells so within 300 ms, else as a file, which still opens.
- The compositor decodes no file, only what is in the thumbnail cache. What is missing
  there it asks the file manager for (`filemanager/0110-thumbnails-for-the-dock.patch`),
  but not for files on a server. Images and fonts of more than 64 MB or 100 megapixels
  get none this way.
- A launcher shows with an icon of the theme, never with a picture it names by its path:
  anybody can put one into the downloads. A path that cannot be looked at ended the whole
  session, for any launcher, until `cutefish-toolkit/0003-icons-that-cannot-be-looked-at.patch`.
- Files open with their default application. Programs, and launchers that are not
  installed, are only shown in the file manager, which asks before it runs one.
- Dropped files are moved by the file manager's service (`org.cutefish.FileOperations`),
  which keeps both of two files with one name. A notification tells what went wrong.
  Nothing asks to replace and nothing shows progress, as the service leaves both to
  whoever gave it the files. What needs an administrator is refused.
- Settings: `Dock/Stacks` in `shell.conf`, a list of entries such as
  `added stack fan /home/user/Downloads`.

The shape of the fan was measured in two pictures, one of a fan of eight in macOS 10.15
and one of a short fan in macOS 26. In points:

| | Measured | Here |
|---|---|---|
| From item to item, and icon size | 64 to 64.5 | 64, whatever size the dock has |
| Arc | a circle of about 3000, upright at the dock's icon, 79.5 below the first item | the same |
| Tilt | 1.6° at the first item, 1.2° more at each | the same |
| Name | plate 27 to 30 high, corners about 7 | 28 and 7 |
| Current item | plate 64 high, corners 10.5 to 11, behind name and icon | 64 and 11 |
| Disc of the last entry | 0.92 of an icon | the same |
| Tile in the dock | 0.76 of an icon | the same |

Assumed, as no picture shows it: that a long fan of macOS 26 has the arc of macOS 10.15,
the tile with an open grid, names cut at 240 points with their padding, the fan leaning
the other way with its names on the right near the left edge of the screen, and that it
shrinks to 0.8 before it shows fewer items.

The tests are `dock_stacks_test` and `DockStackTest` in `shell_components_test`.

## Look of KintsugiOS

Most of the look is settings, icons and a look pack, which the package
[look](https://github.com/kintsugios/look) brings. The
patches numbered from `0101` do what settings can't:

- **Compositor:** KintsugiOS's logo and the software manager in the menu at the
  left of the menu bar, a lower menu bar, a tighter dock and rounder windows. It
  needs `0001-menu-bar-on-every-screen.patch`.
- **Services** (`cutefish-core`): GTK programs use the theme that the look names in
  `cutefish/gtk-theme.conf` in `~/.local/share` or `/usr/share`, when it is installed.
- **Toolkit:** the colours of the window controls, menus, corners and sidebars. A
  change here compiles Skia and everything after it again, so it is one patch.

## Update Cutefish

Raise the commits in `versions` together and push. If a patch no longer
applies, the build stops and names it.

Which patches are submitted to Cutefish, and which can go once they are merged:
[UPSTREAM.md](UPSTREAM.md).

## Limits

The toolkit only speaks Wayland. In the X11 session, and for the icons on the
desktop, KintsugiOS uses Nemo.

Of Cutefish's installer only the window is built. Its service, which erases the
disk, is cut out; the window talks to the one in `iso-builder`, which keeps all
data. The window also has pages of our own: Wi-Fi, region, keyboard, where to
install, programs, and from the menu the way back to an earlier state of a system (`0104`).

Cutefish's calculator, clock and video player are built, too. Videos open in the
video player by Cutefish's own defaults. `patches/calculator/0101` makes the
calculator look and count as in macOS: orange operators, grey functions, a key
that changes the sign, and the number format of the region.
`patches/packaging/0006` lets `cutefish-core` recommend the three and the terminal, so
systems that already run KintsugiOS get them with an update, and each can be removed.

`patches/settings/0116` adds Login Items to System Settings > General: the applications
that open at login, and a switch for each program that starts in the background. Both are
the autostart files every desktop uses.
`0117` adds the firewall under Network and Sharing under General with Remote Login, `0119`
file and printer sharing. The package `kintsugios-sharing` does the work; without it
neither page is there.

The terminal is built, too. `patches/terminal/0101` gives it the look of Terminal in
macOS 26: the colours of its profiles Clear Dark and Clear Light, following the
system, the title with the folder, the program and the size, and a login shell.
Apple's font SF Mono may not be passed on, so new windows use DejaVu Sans Mono, a
relative of Apple's Menlo. `0102` splits the window with Command+D into two panes of the
same session, and `patches/cutefish-compositor/0130` lets the shortcut through.
`0103` adds Terminal's profiles: Clear, Basic, Homebrew, Pro and the others, each with
its text, window, tab, shell, keyboard and advanced settings. `.terminal` files from a
Mac can be imported, and Command+I shows the inspector.
`patches/packaging/0007` brings JetBrains Mono as a
second choice for the settings.

Not built: Cutefish's web browser, boot screen, text editor, calendar
and computer use, and the packages
`cutefish-desktop` and `cutefish-release`. Those two would rename the system and
add Cutefish's own package source for Debian.

## License

Cutefish is BSD-3-Clause, by Reion Wong; the pointer acceleration in
`cutefish-compositor` comes from Apple and is under the APSL 2.0. Our patches are
BSD-3-Clause too. The sources of Cutefish are fetched when building and keep their
own licenses; the icons are GPL-3.0.
