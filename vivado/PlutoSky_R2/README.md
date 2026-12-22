# PlutoSky R2 `system_top` FPGA build

This directory contains the PlutoSky R2 board-specific HDL source copied from the previously successful Vivado 2022.2 build in `G:\r2xsa\hdl`.

The design targets `xc7z020clg484-2` and includes the R2 DDR, AD9361 LVDS interface, ADF4001 initialization, RGMII, and MDIO connections.

## Generated artifacts

- `system_top.xsa`: exported hardware platform
- `system_top.bit`: FPGA bitstream

The XSA was regenerated with Vivado 2022.2 on December 22, 2026. Its archive contains `system.hwh`, `ps7_init` files, and the bitstream.

## Rebuild

Run `build-system-top.sh` from an MSYS2 Bash shell with Vivado 2022.2 installed at `G:\vivado_2022\Vivado\2022.2`. The launcher in `bin/vivado` points to that installation. The build runs from `hdl/projects/pluto` and copies the resulting artifacts back to this directory.