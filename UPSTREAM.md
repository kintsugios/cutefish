# What we send back to Cutefish

Every change that Cutefish takes is one patch less to carry here. What they decline, we maintain as a
patch that is only used in KintsugiOS. This list says which of our patches are submitted, and what to do
here once they are merged or declined.

Live state: [everything we have submitted](https://github.com/search?q=org%3Acutefishos+author%3Achrismanivong&type=issues), or

```bash
gh search issues --include-prs --owner cutefishos --author chrismanivong --json repository,number,state,title
```

State below: 2027-01-01.

## Open

| What | Where | Our patch | Once merged |
|---|---|---|---|
| Date on the login and lock screen in the order of the language | [compositor #272](https://github.com/cutefishos/cutefish-compositor/pull/272) | `cutefish-compositor/0106` | drop it |
| Windows of an application with Command+\` or Alt+\` | [compositor #279](https://github.com/cutefishos/cutefish-compositor/pull/279), for [#138](https://github.com/cutefishos/cutefish-compositor/issues/138) | `cutefish-compositor/0107` | drop it |
| Shadows of GTK windows on Xwayland | [compositor #281](https://github.com/cutefishos/cutefish-compositor/pull/281) | `cutefish-compositor/0003` | drop it |
| Close button of GTK 3 programs on Xwayland | [core #90](https://github.com/cutefishos/cutefish-core/pull/90) | `cutefish-core/0001` | drop it |
| Number of updates on the icon of Settings | [core #91](https://github.com/cutefishos/cutefish-core/pull/91) | `cutefish-core/0103`, a part | keep only the dropped notification and what concerns Linux Mint |
| Shake the pointer to find it | [compositor #283](https://github.com/cutefishos/cutefish-compositor/pull/283), for [#202](https://github.com/cutefishos/cutefish-compositor/issues/202) | `cutefish-compositor/0104` | drop it |
| Password dialog in the user's language | [core #92](https://github.com/cutefishos/cutefish-core/pull/92) | `cutefish-core/0102` | drop it |
| First Aid only checks Btrfs | [disk-utility #24](https://github.com/cutefishos/disk-utility/pull/24) | `disk-utility/0006`, a part | drop that part |
| First Aid doesn't advise to erase an XFS volume with a dirty journal | [disk-utility #25](https://github.com/cutefishos/disk-utility/pull/25) | `disk-utility/0006`, the rest | drop that part |
| Softer shadows of the notifications and their stack in the dark appearance | [compositor #287](https://github.com/cutefishos/cutefish-compositor/pull/287) | `cutefish-compositor/0125`, a part | drop that part, keep `notifications.shadow` of the look |
| A look can give the hung volume and the separate modules a shadow | [compositor #288](https://github.com/cutefishos/cutefish-compositor/pull/288) | `cutefish-compositor/0125`, a part | drop that part |
| The same two settings in the look format | [looks #5](https://github.com/cutefishos/looks/pull/5), after #288 | none | nothing |

## Asked first

| What | Where | Our patch | Next |
|---|---|---|---|
| "Force Quit Applications" window | [compositor #278](https://github.com/cutefishos/cutefish-compositor/issues/278) | `cutefish-compositor/0108` | a pull request if they want it |
| Menu bar on every screen | [compositor #282](https://github.com/cutefishos/cutefish-compositor/issues/282) | `cutefish-compositor/0001` | wait for the answer: [#266](https://github.com/cutefishos/cutefish-compositor/pull/266) adds bars too |

## Testing stage

Branches in our forks, each with a test that fails without the change. No pull request yet: first a test on a
real computer, then the decision to submit.

| What | Branch | Our patch | Before a pull request |
|---|---|---|---|
| The recent servers in "Connect to Server" show their address and can be clicked | [filemanager `fix-recent-servers-width`](https://github.com/kintsugios/filemanager/tree/fix-recent-servers-width) | `filemanager/0114` | click one in the dialog |
| The open list of a box in a row closes when its items change | [toolkit `fix-row-combo-box-open-list`](https://github.com/kintsugios/cutefish-toolkit/tree/fix-row-combo-box-open-list) | `cutefish-toolkit/0004` | have a list change while it is open |
| The desktop and the file manager's windows stay when a monitor is plugged in or out | [compositor `fix-desktop-output-while-reconfiguring`](https://github.com/kintsugios/cutefish-compositor/tree/fix-desktop-output-while-reconfiguring) | `cutefish-compositor/0119` | plug a monitor in and out with windows open |

## Merged

| What | Where | Merged | To do here |
|---|---|---|---|
| Clicks in X11 programs land where the pointer is | [compositor #275](https://github.com/cutefishos/cutefish-compositor/pull/275) | 2026-12-31, `57f66cc` | done, no patch of ours any more |
| No "Hide" and "Quit" in the menu of the desktop | [compositor #274](https://github.com/cutefishos/cutefish-compositor/pull/274), for [#273](https://github.com/cutefishos/cutefish-compositor/issues/273) | 2026-12-31, `1d210eb` | done, needs no patch |

## Declined

Nothing so far.

If Cutefish doesn't want a change, that is their decision, and we don't submit it again unless something
new speaks for it. We then maintain it as a patch in `patches/`, which is only used in KintsugiOS. It moves
to this section, with the reason given.

## Candidates

Not submitted yet:

- a window that stays away when EGL reads its first configure (`cutefish-toolkit/0102`): with tests, but needs a rebase, as
  [toolkit #67](https://github.com/cutefishos/cutefish-toolkit/pull/67) changed the same place for another problem
- an icon that cannot be looked at ends no program (`cutefish-toolkit/0003`): needs a test first
- corrections to the RemoteDesktop portal (`xdg-desktop-portal-cutefish/0002`): for the author of
  [portal #8](https://github.com/cutefishos/xdg-desktop-portal-cutefish/pull/8); `0001` is that pull request, drop it once merged.
  `cutefish-compositor/0132` is [compositor #225](https://github.com/cutefishos/cutefish-compositor/pull/225), `0133` builds on it
- a picture at once for a consumer that starts again (`xdg-desktop-portal-cutefish/0003`): same problem as
  [portal #9](https://github.com/cutefishos/xdg-desktop-portal-cutefish/pull/9), which waits a second
- a change drawn between two captured frames (`cutefish-compositor/0131`): [compositor #292](https://github.com/cutefishos/cutefish-compositor/pull/292), drop it once merged
- "Always allow" for screen recording and its list (`cutefish-core/0106`, `xdg-desktop-portal-cutefish/0004`, `settings/0120`): no request there, KintsugiOS only at first
- several displays in one recording (`cutefish-core/0107`, `xdg-desktop-portal-cutefish/0005`): no request there, KintsugiOS only at first
- a fresh portal at login (`cutefish-core/0109`): no request for an updated portal; [portal #6](https://github.com/cutefishos/xdg-desktop-portal-cutefish/pull/6) is for a compositor that starts again. KintsugiOS only at first
- releases in Software Update and one progress bar (`settings/0121`, `cutefish-core/0108`, `cutefish-framework/0103`): no request there, KintsugiOS only at first
- X11 programs at the next whole scale (`cutefish-compositor/0134`): no request there, KintsugiOS only at first
- resize edges on other desktops (`cutefish-toolkit/0002`): needs a rebase and a test first
- the search (`cutefish-compositor/0105`): not as it is, as Cutefish doesn't want it [inside the compositor](https://github.com/cutefishos/cutefish-compositor/pull/89)

What is KintsugiOS's own stays here and is not offered: its look and name, iCloud, the installer, the disk encryption
with its login (`cutefish-dm/0101`, `settings/0110`, `settings/0111`), RescueOS (`disk-utility/0007`,
`settings/0113`), and going back to an earlier state of the system (`settings/0114`).

## How

1. Look for an existing issue or pull request first.
2. One change for each pull request, on a branch from upstream's `main` in our fork, without our other patches.
3. Test it there, and on a real computer.
4. Say in the text what macOS does, if that is the reason for the change: it only serves to come closer to the original.
5. Add a line here, and move it when the state changes.
