## Mobileraker companion

Push notifications for [Mobileraker](https://github.com/Clon1998/mobileraker) through the
[Mobileraker companion](https://github.com/Clon1998/mobileraker_companion), unmodified.

- Needs a Klipper / Moonraker setup reachable on `127.0.0.1:7125` (Rinkhals' Moonraker)
- The configuration is created on first start in `printer_data/config/mobileraker.conf`
  (`/useremain/home/rinkhals/printer_data/config/mobileraker.conf`), editable from Mainsail / Fluidd.
  Restart the app after changing it
- Logs are written to `/useremain/rinkhals/logs/app-mobileraker.log`
- The app ships without git metadata: `get-mobileraker.sh` records what `git describe` says in
  `mobileraker.version`, and `tools/git` hands it to the companion, which reports its version that way.
  `tools/git` is only in the PATH of the companion. It always answers `git describe` from `mobileraker.version`
  (a real git would fail, or describe another repository the app folder is in) and passes every other call to a real git if there is one

## Development and deployment

Commands below are run from the root of this repository, on Linux / macOS. On Windows, write the
mounted paths as `.\apps` and `.\build`.

### Update the companion

`get-mobileraker.sh` fetches the companion at the commit pinned in `MOBILERAKER_VERSION` into
`mobileraker/` and records its `git describe` in `mobileraker.version`. This is what the auto-bump
workflow runs when upstream `main` moves:

```
docker run --rm -v ./apps:/apps ghcr.io/rinkhals-community/rinkhals/build sh /apps/mobileraker/get-mobileraker.sh
```

### Update the Python packages

`get-packages.sh` rebuilds `lib/`. Pillow needs a native build for the printer, so it runs in the
armv7 / uclibc image, through QEMU:

```
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
docker run --rm --platform linux/arm/v7 -v ./build/cache/pip:/root/.cache/pip -v ./apps:/apps ghcr.io/jbatonnet/armv7-uclibc:rinkhals sh /apps/mobileraker/get-packages.sh
```

Both scripts write as root: hand the files back with `sudo chown -R $(id -u):$(id -g) apps/mobileraker`
before committing them.

### Try it on a printer

Copy the app to the printer over SFTP (user `root`, password `rockchip`):

```
docker run --rm -it -e KOBRA_IP=x.x.x.x -v ./build:/build -v ./apps:/apps --entrypoint=/bin/sh rclone/rclone:1.68.2 /build/deploy-app.sh mobileraker
```

Then, over SSH on the printer, enable and start it:

```
touch /useremain/home/rinkhals/apps/mobileraker.enabled
/useremain/home/rinkhals/apps/mobileraker/app.sh start
tail -f /useremain/rinkhals/logs/app-mobileraker.log
```

`deploy-app.sh` mirrors the app folder and deletes anything else in it on the printer, a `.enabled`
file inside it included: enable the app with `mobileraker.enabled` next to the folder as above, or
from the Rinkhals touch UI.

`./app.sh debug` runs the companion in the foreground on the printer, logging to the console.

### Build an SWU package

```
docker run --rm -e KOBRA_MODEL_CODE=K3 -v ./build:/build -v ./apps:/apps ghcr.io/rinkhals-community/rinkhals/build sh /build/build-swu.sh /apps/mobileraker /build/dist/update.swu
```

`KOBRA_MODEL_CODE` is `K3` (Kobra 3 and Kobra 2 Pro), `KS1` or `K3M`. Copy `build/dist/update.swu` as
`aGVscF9zb3Nf/update.swu` on a FAT32 USB drive and plug it in the printer. The **Build apps** workflow
builds the packages for all models.

The `ghcr.io/rinkhals-community` images can only be pulled by the community organization. From a fork
or your own machine, use the public `ghcr.io/jbatonnet/rinkhals/build` instead, and set it as the
`BUILD_IMAGE` repository variable for the workflows.
