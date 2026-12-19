# Firmware

The prebuilt firmware files are attached to the [Releases](../../../releases) page:

| File | Contents |
|---|---|
| `PlutoSky-R2_SD-card-firmware_v0.40.zip` | v0.40 SD boot files: `BOOT.bin`, `pluto.itb` and `uEnv.txt` |
| `PlutoSky-R2_firmware-source_v0.40.zip` | Firmware patches, build instructions and source provenance |
| `jtag_spi_openwifi.zip` | openwifi image and JTAG flashing scripts |

The SD card shipped with the board contains the Tezuka firmware; see the [Tezuka user manual](https://blog.opensourcesdrlab.com/archives/plutosky-r2-tezuka-firmware-user-manual).

To install v0.40, copy `BOOT.bin`, `pluto.itb` and `uEnv.txt` to the root of a
FAT32 microSD card. Disconnect both USB cables, insert the card, set both BOOT
switches up/on, then reconnect the board.

Legacy v0.38 SD and factory QSPI recovery images remain in older releases.
Factory recovery instructions are in the [Quick Start Guide](../docs/Quick-Start-Guide.md), section 6.

Source code and build instructions: [v0.40 port](source/README.md#v040-source-port).
The [legacy v0.38 patch](source/README.md#legacy-v038-port) is retained for recovery and historical builds.
