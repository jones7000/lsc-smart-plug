# LSC Smart Plug

ESPHome firmware for the LSC Smart Connect power plug (Action), based on the BK7231N or BK7238 chip.
Replaces the Tuya cloud firmware with local control through Home Assistant or the built-in web UI.

Based on [wjtje/lsc-smart-connect-esphome](https://github.com/wjtje/lsc-smart-connect-esphome) (MIT).
Changes compared to the original:

- Shared `common.yaml` with one small file per plug
- Supports newer plugs with the T1-2S-NL module (BK7238)
- Works with upstream ESPHome 2026.11+, no external component needed
- Relay state is restored with a delay after boot to reduce the load on the power supply
- Temperature and uptime sensors, debug build for UART logs
- Nix flake with ESPHome

![BK7231N](images/BK7231N_front.jpg)

## Features

- Relay control via Home Assistant, web UI or the button on the plug
- Current, voltage, power and energy metering
- Status LED and button can be disabled
- OTA updates and fallback access point

## Hardware

There are two variants. The label on the WiFi module tells you which one you have.

| | CB2S | T1-2S-NL |
| --- | --- | --- |
| Chip | BK7231N | BK7238 |
| Config | `hardware/cb2s.yaml` | `hardware/t1-2s.yaml` |
| Relay | P8 | P24 |
| Status LED | P10 | P11 (inverted) |
| Relay LED | P6 | P9 (inverted) |
| Button (inverted) | P7 | P26 |
| BL0937 SEL (inverted) | P11 | P1 |
| BL0937 CF, CF1 | P26, P24 | P6, P8 (inverted) |

> **T1-2S-NL:** The firmware compiles but has not been tested on a real plug yet. The pins come from the
> [ESPHome page for the LSC 3202087.2](https://devices.esphome.io/devices/lsc-plug-32020872/). Check them if your
> model number differs. The power metering values are start values and need calibration.

Parts of the CB2S variant, PCB label **WP02GE-F**:

| Part | Type |
| --- | --- |
| WiFi module | Tuya CB2S (BK7231N) |
| Power metering | BL0937 |
| Relay | JY32FHN-SH-DC3V-A |
| LEDs | blue (status), red (relay) |

> **Warning:** The power supply is not isolated. The whole PCB is at mains potential while plugged in.
> Never open, touch or measure the plug while it is connected to 230 V.

## Getting started

```sh
cp secrets-example.yaml secrets.yaml    # fill in WiFi and IP addresses
nix develop                             # or install ESPHome 2026.11+ yourself
esphome compile power-plug-1.yaml
```

The first flash is done via UART, see [docs/flashing.md](docs/flashing.md). After that, update over WiFi:

```sh
esphome run power-plug-1.yaml --device <ip>
```

To add a plug, copy the `power-plug-<n>.yaml` of the same variant (1-3: CB2S, 4: T1-2S-NL), change the names and
add its IP to `secrets.yaml`.

## Documentation

- [Flashing via UART and reading the boot log](docs/flashing.md)
- [Known issue: plug hangs at power-on](docs/power-on-hang.md)

## License

The original project is licensed under MIT, see [LICENSE.upstream](LICENSE.upstream).
