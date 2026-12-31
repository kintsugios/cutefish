# Cutefish for KintsugiOS

Builds the file manager of [CutefishOS](https://github.com/cutefishos) for
KintsugiOS (Linux Mint 27, Ubuntu 26.04), with the toolkit and framework it
needs. The installer offers it as an alternative to Nemo.

This repository holds no Cutefish sources, only:

- [`versions`](versions): the upstream commits that are built
- `patches/<project>/*.patch`: our changes, applied in name order
- [`build.sh`](build.sh): starts the build container, for CI and by hand
- [`build-packages.sh`](build-packages.sh): what runs in it

## Build

This branch is older and no longer built automatically: the current packages
come from the branch [`look`](https://github.com/kintsugios/cutefish/tree/look).
The `.deb` files end up in `output` below `STORE`. A project is only
compiled again if its commit, its patches or a project before it changed; the
first build compiles Skia and takes the longest.

By hand, with less load: `STORE=/some/dir CPUS=4 MEMORY=6g ./build.sh`

## Update Cutefish

Raise the commits in `versions` together and push. If a patch no longer
applies, the build stops and names it.

## Limits

The toolkit only speaks Wayland. In the X11 session, and for the icons on the
desktop, KintsugiOS uses Nemo.

## License

Cutefish is BSD-3-Clause, by Reion Wong. Our patches are under the same license.
