<p><a href="https://www.opensourcesdrlab.com"><img src="images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# PlutoSky-R2

Hardware files, firmware and documentation for the **OpenSourceSDRLab PlutoSky R2**, a PlutoSDR-compatible software-defined radio with a Zynq-7020 (CLG484), an AD9361 or AD9363 transceiver, Gigabit Ethernet on the FPGA and a hardware-locked 10 MHz reference.

<p align="center">
  <img src="images/PlutoSky-R2-top.jpg" alt="PlutoSky R2, top view" width="45%">
  <img src="images/PlutoSky-R2-ports.jpg" alt="PlutoSky R2, 10M_IN, Ethernet, DEBUG and USB ports" width="45%">
</p>

## Product link

<https://opensourcesdrlab.com/products/plutosky-r2>

## User manual

- PlutoSky R2 User Manual: <https://blog.opensourcesdrlab.com/archives/plutosky-r2-user-manual>
- Tezuka firmware on the PlutoSky R2: <https://blog.opensourcesdrlab.com/archives/plutosky-r2-tezuka-firmware-user-manual>
- openwifi on the PlutoSky R2: <https://blog.opensourcesdrlab.com/archives/plutosky-r2-openwifi-user-manual>
- GNU Radio video transmission (QPSK file and live camera links): [docs/GNU-Radio-Video-Transmission.md](docs/GNU-Radio-Video-Transmission.md) ([PDF](docs/GNU-Radio-Video-Transmission.pdf)); flowgraphs in [`gnuradio/`](gnuradio)

Videos:

- PlutoSky R2 on Windows: <https://www.youtube.com/watch?v=a-ufK1EsBNM>
- PlutoSky R1 and R2 on Ubuntu: <https://www.youtube.com/watch?v=t9zjT0DF9BU>, <https://www.youtube.com/watch?v=1UBGZGpJbus>

## About the board

- RF transceiver: Analog Devices **AD9361** or **AD9363** (by SKU), 2 transmit and 2 receive channels on SMA connectors; optional Analog Devices **ADL5611** transmit amplifiers on both TX channels (by SKU)
- SoC: Xilinx Zynq **XC7Z020-2CLG484I**, 1 GB DDR3, QSPI flash, microSD slot
- Interfaces: **Gigabit Ethernet connected to the PL** (FPGA), USB-C **USB 2.0** (OTG), USB-C **DEBUG** (JTAG + UART), GPIO expansion header
- Clocking: **10 MHz reference input** (10M_IN) locks the on-board 40 MHz oscillator through a hardware PLL; external 40 MHz clock option
- Firmware: Analog Devices PlutoSDR v0.40 port for SD boot; Tezuka and openwifi images are also available, with factory QSPI firmware for recovery
- The [v0.40 firmware port](firmware/source/README.md#v040-source-port) provides automatic SD boot, USB IIO support, Ethernet PHY initialization and reception from both RX channels. See the download and build instructions for details.
- [BrowSDR](https://browsdr.jlynx.net) supports the PlutoSky R2 for browser-based reception over WebUSB, with a spectrum display, waterfall and audio demodulation. Use Chrome or Edge and connect the board's USB2.0 port.
- Works with libiio, IIO Oscilloscope, GNU Radio, MATLAB and other PlutoSDR software

## Quick start

1. Install the PlutoSDR USB drivers from Analog Devices (Windows) and connect the **USB2.0** port.
2. The board answers at `192.168.2.1`; check with `iio_info -u ip:192.168.2.1`.
3. Open [BrowSDR](https://browsdr.jlynx.net), IIO Oscilloscope, GNU Radio or another PlutoSDR program.

The full steps, boot modes, firmware updates and the bare-metal Vivado/Vitis test designs are in the **[Quick Start Guide](docs/Quick-Start-Guide.md)** ([PDF](docs/Quick-Start-Guide.pdf)).

## Repository layout

| Path | Contents |
|---|---|
| `hardware/` | Board schematic (PDF) |
| `hardware/mechanical/` | Board 3D model (`PlutoSky-R2_3D.step`) |
| `firmware/` | Where to get the prebuilt firmware; `firmware/source/` has the firmware source changes |
| `vivado/AD936X/` | Bare-metal AD936X reference design: Analog Devices HDL library and `fmcomms2` project adapted to this board (`AD936X_PL/projects/fmcomms2/zc702/zc702.xpr`), no-OS AD9361 application sources and `system_top.xsa` (`AD936X_PS/`) |
| `vivado/Peripheral_Test/` | Vivado project with the Zynq PS configuration of this board (`Test_PL/`), test program sources and `design_1_wrapper.xsa` (`Test_PS/`) |
| `gnuradio/` | GNU Radio 3.10 examples: software loopback, single-board RF loopback, file transfer and live camera video between two PCs |
| `docs/` | Quick Start Guide and GNU Radio video transmission guide (Markdown and PDF) |
| `images/` | Product photos; `images/gnuradio/` has the figures of the GNU Radio guide |

## Downloads (Releases)

Large files are attached to the [Releases](../../releases) page instead of being stored in the repository:

| File | Contents |
|---|---|
| `PlutoSky-R2_SD-card-firmware_v0.40.zip` | v0.40 SD boot files: `BOOT.bin`, `pluto.itb` and `uEnv.txt` |
| `PlutoSky-R2_firmware-source_v0.40.zip` | Firmware patches, build instructions and source provenance |
| `jtag_spi_openwifi.zip` | openwifi image for the QSPI flash, written over JTAG (see the openwifi user manual) |
| `PlutoSky-R2_AD936X_prebuilt_Vivado2021.1.zip` | Bare-metal AD936X design: bitstream, `.xsa`, FSBL, application `.elf` and `boot.bif` |
| `PlutoSky-R2_Peripheral-Test_prebuilt_Vivado2021.1.zip` | Bare-metal peripheral tests: bitstream, `.xsa`, FSBL, LED / DDR / USB test `.elf` files and `boot.bif` |
| `PlutoSky-R2_GNURadio-demos.zip` | The GNU Radio examples of the `gnuradio/` folder in one download |
| `SHA256SUMS.txt` | SHA-256 checksums of the files above |

Legacy v0.38 SD and factory QSPI recovery images are retained in older releases.

Check a download with `shasum -a 256 -c SHA256SUMS.txt` (macOS / Linux) or `certutil -hashfile <file> SHA256` (Windows).

## Licence

Files created by OpenSourceSDRLab are released under the [Apache License 2.0](LICENSE). The firmware is built from Analog Devices PlutoSDR firmware, Linux, U-Boot and buildroot (and, for openwifi, the openwifi project) and remains under their own licences (mostly GPL). The sources in `vivado/` come from Analog Devices and Xilinx/AMD and keep their own licences. See [NOTICE.md](NOTICE.md).

## Support

- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>
- Blog and user manuals: <https://blog.opensourcesdrlab.com>

---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
