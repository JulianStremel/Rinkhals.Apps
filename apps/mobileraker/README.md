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

## To download the companion

```
docker run --rm -it -v .\apps:/apps ghcr.io/rinkhals-community/rinkhals/build /apps/mobileraker/get-mobileraker.sh
```

## To cache packages

Pillow needs a native build for the printer, so packages are installed from the armv7 / uclibc image:

```
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
docker run --platform=linux/arm/v7 --rm -it -v .\build\cache\pip:/root/.cache/pip -v .\build:/build -v .\apps:/apps ghcr.io/rinkhals-community/armv7-uclibc /apps/mobileraker/get-packages.sh
```

## Debugging

On the printer, `./app.sh debug` runs the companion in the foreground, logging to the console.
