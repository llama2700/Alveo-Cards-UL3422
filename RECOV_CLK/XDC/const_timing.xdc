#
# Copyright (c) 2023, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

# 300 MHz LVDS reference clocks
create_clock -period 3.333 -name clk_ddr_lvds_300_p   [get_ports clk_ddr_lvds_300_p]
create_clock -period 3.333 -name clk_sys_lvds_300_p   [get_ports clk_sys_lvds_300_p]

# 161.1328125 MHz GTF reference clocks (MGTREFCLK0 of each GT bank)
create_clock -period 6.207 -name synce_clk_127_p      [get_ports synce_clk_127_lvds_p]
create_clock -period 6.207 -name synce_clk_128_p      [get_ports synce_clk_128_lvds_p]
create_clock -period 6.207 -name synce_clk_129_p      [get_ports synce_clk_129_lvds_p]
create_clock -period 6.207 -name synce_clk_130_p      [get_ports synce_clk_130_lvds_p]
create_clock -period 6.207 -name synce_clk_131_p      [get_ports synce_clk_131_lvds_p]

# 161.1328125 MHz fabric SYNCE inputs
create_clock -period 6.207 -name synce_clk_65_1_p     [get_ports synce_clk_65_1_lvds_p]
create_clock -period 6.207 -name synce_clk_65_2_p     [get_ports synce_clk_65_2_lvds_p]
