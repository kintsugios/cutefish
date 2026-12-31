# What we send back to Cutefish

Every change that Cutefish takes is one patch less to carry here. This list says which of our
patches are submitted, and what to do here once they are merged.

Live state: [everything we have submitted](https://github.com/search?q=org%3Acutefishos+author%3Achrismanivong&type=issues), or

```bash
gh search issues --include-prs --owner cutefishos --author chrismanivong --json repository,number,state,title
```

State below: 2026-12-31.

## Open

| What | Where | Our patch | Once merged |
|---|---|---|---|
| Date on the login and lock screen in the order of the language | [compositor #272](https://github.com/cutefishos/cutefish-compositor/pull/272) | `cutefish-compositor/0106` | drop it |
| Windows of an application with Command+\` or Alt+\` | [compositor #279](https://github.com/cutefishos/cutefish-compositor/pull/279), for [#138](https://github.com/cutefishos/cutefish-compositor/issues/138) | `cutefish-compositor/0107` | drop it |
| Shadows of GTK windows on Xwayland | [compositor #281](https://github.com/cutefishos/cutefish-compositor/pull/281) | `cutefish-compositor/0003`, the part in `xwm.cpp` | drop it |
| Close button of GTK 3 programs on Xwayland | [core #90](https://github.com/cutefishos/cutefish-core/pull/90) | not in this branch yet | drop it, if we have added it by then |
| Number of updates on the icon of Settings | [core #91](https://github.com/cutefishos/cutefish-core/pull/91) | `cutefish-core/0103`, a part | keep only the dropped notification and what concerns Linux Mint |

## Asked first

| What | Where | Our patch | Next |
|---|---|---|---|
| "Force Quit Applications" window | [compositor #278](https://github.com/cutefishos/cutefish-compositor/issues/278) | `cutefish-compositor/0108` | a pull request if they want it |

## Merged

| What | Where | Merged | To do here |
|---|---|---|---|
| Clicks in X11 programs land where the pointer is | [compositor #275](https://github.com/cutefishos/cutefish-compositor/pull/275) | 2026-12-31, `57f66cc` | with the next compositor in `versions`: drop the part in `pointer.cpp` and its test from `cutefish-compositor/0003` |
| No "Hide" and "Quit" in the menu of the desktop | [compositor #274](https://github.com/cutefishos/cutefish-compositor/pull/274), for [#273](https://github.com/cutefishos/cutefish-compositor/issues/273) | 2026-12-31, `1d210eb` | comes with the next compositor in `versions` |

## Candidates

Not submitted yet, small ones first:

- the password dialog in the user's language (`cutefish-core/0102`)
- shake the pointer to find it (`cutefish-compositor/0104`), asked for in [compositor #202](https://github.com/cutefishos/cutefish-compositor/issues/202)
- resize edges on other desktops (`cutefish-toolkit/0002`)
- First Aid for Btrfs and XFS (`disk-utility/0006`)
- the menu bar on every screen and the search (`cutefish-compositor/0001`, `0105`): large, so ask in an issue first

What is KintsugiOS's own stays here: its look and name, iCloud, the installer.

## How

1. Look for an existing issue or pull request first.
2. One change for each pull request, on a branch from upstream's `main` in our fork, without our other patches.
3. Test it there, and on a real computer.
4. Say in the text what macOS does, if that is the reason for the change: it only serves to come closer to the original.
5. Add a line here, and move it when the state changes.
