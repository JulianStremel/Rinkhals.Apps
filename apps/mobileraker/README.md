## Mobileraker companion

Push notifications for [Mobileraker](https://github.com/Clon1998/mobileraker) through the
[Mobileraker companion](https://github.com/Clon1998/mobileraker_companion).

- Needs a Klipper / Moonraker setup reachable on `127.0.0.1:7125` (Rinkhals' Moonraker)
- The configuration is created on first start in `printer_data/config/mobileraker.conf`
  (`/useremain/home/rinkhals/printer_data/config/mobileraker.conf`), editable from Mainsail / Fluidd.
  Restart the app after changing it
- Logs are written to `/useremain/rinkhals/logs/app-mobileraker.log`
- Pillow is not shipped (it needs a native build for the printer). Webcam snapshots are sent
  as delivered by the camera, rotation / flip settings are ignored

## To download the companion

```
docker run --rm -it -v .\apps:/apps ghcr.io/rinkhals-community/rinkhals/build /apps/mobileraker/get-mobileraker.sh
```

## To cache packages

```
docker run --rm -it -v .\apps:/apps ghcr.io/rinkhals-community/rinkhals/build /apps/mobileraker/get-packages.sh
```

## Debugging

On the printer, `./app.sh debug` runs the companion in the foreground, logging to the console.
