# PlutoSky R2 firmware source (QSPI flash and SD-card PlutoSDR firmware)

This directory contains the [v0.40 port](#v040-source-port) with a hardware-tested
SD build, plus the [legacy v0.38 port](#legacy-v038-port). Automatic boot,
USB IIO detection, Ethernet PHY initialization, and IQ capture from both RX
channels passed on a PlutoSky R2. The [validation details](#validation-status)
describe the tested configuration and coverage.

## v0.40 source port

`plutosky-r2-plutosdr-fw-v0.40.patch` ports the board changes to the exact
Analog Devices v0.40 release and its submodules:

| Component | Upstream repository | Commit |
|---|---|---|
| plutosdr-fw | <https://github.com/analogdevicesinc/plutosdr-fw> | `cdf8dadba3a72dfe35ba73a76a387ce9297bd25c` (tag `v0.40`) |
| linux | <https://github.com/analogdevicesinc/linux> | `bf1d49f17fa9e15bc40be2615ef67cdf023f660a` |
| u-boot | <https://github.com/analogdevicesinc/u-boot> | `b234cb3ae435f30c7d85ab589193fc9b93c7586d` |
| buildroot | <https://github.com/analogdevicesinc/buildroot> | `2e2994de5213abfa63ab5cf5f9291bf62b53d094` |
| br2-external | <https://github.com/analogdevicesinc/br2-external> | `46fb2fa54870cbddd0e5a6a26548c410723b0815` |
| hdl | <https://github.com/analogdevicesinc/hdl> | `b62abeff22d613d08e1aeb7f94850ab6a6576a74` |

### Changes from the v0.38 patch

- Linux board device trees now live in `linux/arch/arm/boot/dts/xilinx/`.
  They retain the R2's 1 GB RAM, LVDS AD9361 interface, SD controller, MIO 46 USB
  reset, MIO 7 LED, MIO 10 button, and Realtek PHY behind the PL GMII-to-RGMII
  bridge. The USB reset uses v0.40's corrected active-low polarity. ADALM-only
  TDD and one-bit ADC/DAC nodes are omitted because the R2 FPGA design does not
  provide those peripherals. The LED name matches the upstream update scripts.
  The Ethernet PHY uses Clause 22 ID detection rather than the forced ID in the
  old patch, allowing the RTL8211F driver to bind.
- U-Boot is now `u-boot/`. Its Pluto environment is in
  `include/configs/zynq_pluto_sdr.h`, rather than `zynq-common.h`. The port uses
  the R2 button/LED GPIOs, defaults to 2R2T, selects the R2 device tree without
  ADALM revision detection, and enables MMC/FAT plus generic filesystem commands
  used by `load`. ADALM clock GPIO-hog edits are omitted because those nodes are
  not present on the R2.
- Linux, U-Boot and DFU agree on the 32 MiB QSPI layout: bootloader at `0`,
  environment at `0x100000`, persistent settings at `0x120000`, and a 30 MiB
  firmware partition at `0x200000`. The old U-Boot-only 14 MiB limit is removed.
- Board scripts now live in `br2-external/board/adi/pluto/`. The Ethernet
  fallback remains `192.168.1.10`. Upstream firmware-version reporting and USB
  serial derivation are retained; the v0.38 patch's fixed version and shared
  serial number are not copied into v0.40.
- The FPGA port retains the XC7Z020-2CLG484 pinout, 32-bit DDR interface,
  PL Ethernet and ADF4001 PLL initialization while retaining v0.40 HDL changes.
- `make sdimg` packages the same FIT image used by QSPI. SD/JTAG startup uses
  a default environment in RAM without resetting or saving the QSPI environment.
  The build refuses to download the stock ADALM XSA, whose hardware configuration
  does not match this board.

### Build v0.40

Use Linux and Vivado/Vitis **2025.1**, plus the dependencies in the upstream
[v0.40 README](https://github.com/analogdevicesinc/plutosdr-fw/blob/v0.40/README.md).
The Arm GNU cross-toolchain is provided by Buildroot. The older Vivado 2022.2
and Linaro setup in the legacy instructions below applies only to the v0.38 port.

```bash
git clone --branch v0.40 https://github.com/analogdevicesinc/plutosdr-fw.git
cd plutosdr-fw
git submodule update --init

# Check the exact commits and all hunks before changing the upstream checkout.
bash /path/to/PlutoSky-R2/firmware/source/check-v0.40.sh "$PWD"
patch --batch --fuzz=0 -p1 < /path/to/PlutoSky-R2/firmware/source/plutosky-r2-plutosdr-fw-v0.40.patch

export VIVADO_SETTINGS=/opt/Xilinx/2025.1/Vivado/settings64.sh
make TARGET=pluto
make TARGET=pluto sdimg
```

Use `patch -p1` from the upstream top-level directory: this patch intentionally
modifies files inside several Git submodules, rather than changing their Git
references. It targets `TARGET=pluto` for the PlutoSky R2 board.

Initialize the top-level submodules without `--recursive`: the pinned U-Boot
tree contains a vendored mbedTLS framework Git reference without a corresponding
URL, which makes recursive submodule initialization fail. That nested framework
is not required by this U-Boot configuration.

The QSPI artifacts remain in `build/`. SD boot uses these three files from
`build_sdimg/` at the root of a FAT32 card:

| File | Contents |
|---|---|
| `BOOT.bin` | Board-built FSBL, FPGA bitstream and U-Boot |
| `pluto.itb` | Linux, root filesystem and board device trees in a FIT image |
| `uEnv.txt` | Generated U-Boot environment |

This differs from the five-file standalone kernel/ramdisk format of v0.38.
With power disconnected from both USB ports, insert the card and set both BOOT
switches up/on. Test builds through SD boot and leave the released factory
firmware in QSPI as a recovery option. To return to it, power off, remove the card
and set switch 1 up/on and switch 2 down/off.

### Validation status

The patch has been checked against the pinned upstream files with strict
whitespace checking. The patched Linux kernel, all three board device trees,
and U-Boot compile with GCC 13 in WSL. U-Boot's generated environment and
MMC/FAT/generic filesystem configuration have been checked. The two ADF4001
Verilog modules compile, and the SD packaging target passes a dry run.

A local SD software test candidate has booted automatically on a PlutoSky R2.
It initializes the AD9361, exposes the USB IIO interface, and binds the RTL8211F
PHY driver. Local `iio_readdev` tests captured 4,096 complex IQ samples
(16,384 bytes) from each of RX1 and RX2 with exit status zero.

That candidate reuses the manufacturer's v0.38 FPGA and FSBL, together with the
official ADI v0.40 root filesystem and the R2 network-script change. It validates
the software boot path and basic local receive DMA, not the updated HDL or a
complete firmware build from source. The FPGA/FSBL payloads, boot header and
SD-file checksums were verified before testing. QSPI firmware was not replaced.

The test used the factory FPGA and FSBL, so it does not cover newly synthesized
HDL, a newly generated FSBL, or a full Buildroot build. RF tuning and signal
quality, TX paths, host USB streaming performance, Ethernet data transfer, the
PLL/reference clock, button/LED behavior, settings persistence and return to the
factory QSPI firmware were not part of this test. On the test unit, the upstream USB serial
derivation returned an empty serial and Windows reported an RNDIS driver error;
these remain known limitations. The local captures do not establish RF performance
or host USB streaming compatibility.

## Legacy v0.38 port

The older PlutoSky R2 factory QSPI and SD-card images were based on Analog Devices PlutoSDR firmware **v0.38**, ported to the XC7Z020-2CLG484 board. The legacy patch is retained for recovery and historical builds against the exact upstream commits. It reproduces the source tree of those images (version string `v0.38-5-g76414-dirty`):

| Component | Upstream repository | Commit (plutosdr-fw v0.38) |
|---|---|---|
| plutosdr-fw (build scripts) | <https://github.com/analogdevicesinc/plutosdr-fw> | `0359a0b9a474567ab658619f3edf53ac65594f5a` (tag `v0.38`) |
| linux | <https://github.com/analogdevicesinc/linux> | `e14e351533f934047ba0473e836e561682ec67fe` |
| u-boot-xlnx | <https://github.com/analogdevicesinc/u-boot-xlnx> | `90401ce9ce029e5563f4dface63914d42badf5bc` |
| buildroot | <https://github.com/analogdevicesinc/buildroot> | `f70f4aff40bcc16e3d9a920984d034ad108f4993` |
| hdl | <https://github.com/analogdevicesinc/hdl> | `1978df2985ce230f3a50b717accd7066609866ec` |

`plutosky-r2-plutosdr-fw-v0.38.patch` changes these files:

- `linux/arch/arm/boot/dts/zynq-pluto-sdr*.dts*`, `linux/arch/arm/configs/zynq_pluto_defconfig`: 1 GB DDR, SD card (SDHCI), Gigabit Ethernet in the PL (Realtek PHY), button and LED GPIOs of this board;
- `u-boot-xlnx/arch/arm/dts/zynq-pluto-sdr.dts`, `u-boot-xlnx/board/xilinx/zynq/board.c`, `u-boot-xlnx/configs/zynq_pluto_defconfig`, `u-boot-xlnx/include/configs/zynq-common.h`: 1 GB DDR, SD-card boot, 14 MB QSPI firmware partition, `mode=2r2t` default, DFU button GPIO;
- `buildroot/board/pluto/S23udc`: USB gadget start-up script (fixed firmware version string and USB serial number, see below);
- `buildroot/board/pluto/S40network`: Ethernet address `192.168.1.10` when `ipaddr_eth` is not set;
- `hdl/projects/pluto/system_bd.tcl`, `system_constr.xdc`, `system_project.tcl`, `system_top.v`: FPGA design for the XC7Z020-2CLG484 pin-out, 32-bit DDR and the PL Ethernet;
- `hdl/projects/pluto/ADF4001_init.v`, `ADF4001_spi_drive.v` (new): start-up configuration of the ADF4001 PLL that locks the 40 MHz oscillator to the 10 MHz reference input;
- `Makefile`: builds `uImage` and the SD-card boot files (`make sdimg`).

> **Note:** the `S23udc` change writes a fixed USB serial number instead of the flash chip's unique ID, so every board built from this source reports the same serial. When several boards are connected to one PC, address them by IP address (set a different IP in each board's `config.txt`).

### Build v0.38

Needs Linux, Vivado/Vitis 2022.2 and the tools listed in the plutosdr-fw README.

```
git clone --recursive --branch v0.38 https://github.com/analogdevicesinc/plutosdr-fw.git
cd plutosdr-fw
git submodule update --init --recursive      # checks out the commits listed above
patch -p1 < /path/to/plutosky-r2-plutosdr-fw-v0.38.patch
export VIVADO_SETTINGS=/opt/Xilinx/Vivado/2022.2/settings64.sh
make            # QSPI/DFU firmware (build/pluto.dfu, build/boot.dfu ...)
make sdimg      # SD-card boot files in build_sdimg/
```

## Licences

The patch modifies files of the projects above and is distributed under the licence of each modified file (GPL-2.0 for Linux and U-Boot, GPL-2.0-or-later for buildroot, the Analog Devices HDL licence for `hdl/`). See [NOTICE.md](../../NOTICE.md).
