# Third-party notices

## FatFs

The files under software/keil/fatfs/ include FatFs R0.15 w/patch1 by ChaN.

Copyright (C) 2022, ChaN, all right reserved.

FatFs module is an open source software. Redistribution and use of FatFs in source and binary forms, with or without modification, are permitted provided that the following condition is met:

1. Redistributions of source code must retain the above copyright notice, this condition and the following disclaimer.

This software is provided by the copyright holder and contributors "AS IS" and any warranties related to this software are DISCLAIMED. The copyright owner or contributors be NOT LIABLE for any damages caused by use of this software.

The original notices in the FatFs source files are retained.

## ARM Cortex-M0 DesignStart

The original project used cortexm0ds_logic.v, whose header identifies the file as confidential and proprietary ARM material and restricts copying to parties authorized under a subsisting license agreement. It is intentionally not included in this public repository. Obtain it only through an authorized ARM delivery.

## Anlogic-generated FPGA IP

The original project includes Anlogic IP Generator outputs for memories, FIFOs, PLLs, DSP blocks and SDRAM/HDMI interfaces. Those generated files contain Anlogic copyright and all-rights-reserved notices or encryption. They are intentionally omitted; regenerate them in an authorized Anlogic TD installation for the target device.

## SDRAM controller source group

The original sdram_cmd.v contains a 正点原子 copyright notice and an all-rights-reserved statement. Because the associated SDRAM controller files are coupled and their exact redistribution permissions have not been confirmed, the whole source group is omitted. Obtain the source under its original terms or replace it with an independently implemented controller.

## Legacy SD reader modules

The technical report identifies an early hardware file-system version as adapted from the wangxuan95 GitHub project. The legacy modules sd_file_reader.v, sd_reader.v and sdcmd_ctrl.v are not included pending verification of the upstream license and exact modification provenance.

## Other third-party material

If you identify additional third-party code or assets in the original source snapshot, preserve their notices and verify redistribution rights before adding them to this repository.
