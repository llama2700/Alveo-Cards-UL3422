#
# Copyright (c) 2023, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#
################################################################################
#
#  UL3422 GTF RAW Latency 10G Sync constraints
#
#  Pinout pulled from origin/ul3422:QSFP_I2C/XDC/ul3422.xdc
#
################################################################################


################################################################################
#
#  300 MHz LVDS Reference Clocks
#
################################################################################

#  300 MHz Reference clock for DDR1, Bank 66 (1.2V) -- GTF freerun source
set_property PACKAGE_PIN AY22                [get_ports clk_ddr_lvds_300_n]   ;# Bank 66   - 1V2_VCCO  - CLK_DDR_LVDS_300_N        - IO_L13N_T2L_N1_GC_QBC_66_AY22
set_property IOSTANDARD  LVDS                [get_ports clk_ddr_lvds_300_n]   ;# Bank 66   - 1V2_VCCO  - CLK_DDR_LVDS_300_N        - IO_L13N_T2L_N1_GC_QBC_66_AY22
set_property PACKAGE_PIN AW23                [get_ports clk_ddr_lvds_300_p]   ;# Bank 66   - 1V2_VCCO  - CLK_DDR_LVDS_300_P        - IO_L13P_T2L_N0_GC_QBC_66_AW23
set_property IOSTANDARD  LVDS                [get_ports clk_ddr_lvds_300_p]   ;# Bank 66   - 1V2_VCCO  - CLK_DDR_LVDS_300_P        - IO_L13P_T2L_N0_GC_QBC_66_AW23

#  300 MHz Reference clock, Bank 65 (1.8V) -- system clock
set_property PACKAGE_PIN AW18                [get_ports clk_sys_lvds_300_n]   ;# Bank 65   - 1V8_SYS   - CLK_SYS_LVDS_300_N        - IO_L14N_T2L_N3_GC_A05_D21_65_AW18
set_property IOSTANDARD  LVDS                [get_ports clk_sys_lvds_300_n]   ;# Bank 65   - 1V8_SYS   - CLK_SYS_LVDS_300_N        - IO_L14N_T2L_N3_GC_A05_D21_65_AW18
set_property PACKAGE_PIN AW19                [get_ports clk_sys_lvds_300_p]   ;# Bank 65   - 1V8_SYS   - CLK_SYS_LVDS_300_P        - IO_L14P_T2L_N2_GC_A04_D20_65_AW19
set_property IOSTANDARD  LVDS                [get_ports clk_sys_lvds_300_p]   ;# Bank 65   - 1V8_SYS   - CLK_SYS_LVDS_300_P        - IO_L14P_T2L_N2_GC_A04_D20_65_AW19


################################################################################
#
#  GTF SYNCE Reference Clock, Bank 127 (1.5V) -- feeds RAW GTF
#
################################################################################

set_property PACKAGE_PIN AG37                [get_ports synce_clk_127_lvds_n] ;# Bank 127              - SYNCE_CLK_127_LVDS_N      - MGTREFCLK0N_127_AG37
set_property PACKAGE_PIN AG36                [get_ports synce_clk_127_lvds_p] ;# Bank 127              - SYNCE_CLK_127_LVDS_P      - MGTREFCLK0P_127_AG36


################################################################################
#
#  QSFPDD1 Bank 127 channel 0 -- single GTF for internal loopback
#
################################################################################

set_property PACKAGE_PIN AM38                [get_ports {gtf_ch_gtftxp[0]}]   ;# Bank 127              - QSFPDD1_TX1_P             - MGTFTXP0_127_AM38
set_property PACKAGE_PIN AM39                [get_ports {gtf_ch_gtftxn[0]}]   ;# Bank 127              - QSFPDD1_TX1_N             - MGTFTXN0_127_AM39
set_property PACKAGE_PIN AK43                [get_ports {gtf_ch_gtfrxp[0]}]   ;# Bank 127              - QSFPDD1_RX1_P             - MGTFRXP0_127_AK43
set_property PACKAGE_PIN AK44                [get_ports {gtf_ch_gtfrxn[0]}]   ;# Bank 127              - QSFPDD1_RX1_N             - MGTFRXN0_127_AK44


################################################################################
#
#  GTF tile placement -- TODO: capture X/Y from Vivado device view after the
#  first synthesis run targeting Bank 127 channel 0 and uncomment below
#
################################################################################

# set_property LOC GTF_COMMON_X<a>Y<b>  [get_cells -hierarchical -filter {NAME =~ u_gtfwizard_raw_example_top/example_gtf_common_inst/gtf_common_inst}]
# set_property LOC GTF_CHANNEL_X<a>Y<c> [get_cells -hierarchical -filter {NAME =~ u_gtfwizard_raw_example_top/gen_blk_multi_ch[0].u_gtf_wiz_ip_top/inst/gtf_channel_inst/gtf_channel_inst}]


################################################################################
#
#  QPLL clock dedicated route relaxations -- bank-agnostic
#
################################################################################

set_property CLOCK_DEDICATED_ROUTE FALSE          [get_nets u_gtfwizard_raw_example_top/example_gtf_common_inst/gtf_ch_qpll0clk]
set_property CLOCK_DEDICATED_ROUTE ANY_CMT_COLUMN [get_nets u_gtfwizard_raw_example_top/example_gtf_common_inst/gtf_ch_qpll1clk]
set_property CLOCK_DEDICATED_ROUTE ANY_CMT_COLUMN [get_nets u_gtfwizard_raw_example_top/example_gtf_common_inst/gtf_ch_qpll0refclk]
