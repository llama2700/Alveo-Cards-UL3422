#
# Copyright (c) 2023, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT
#

################################################################################
#
#  LVDS Input Clock References...
#
################################################################################

#
#  300 Mhz Reference clock for DDR1, Bank 66 (1.2V) -- GTF freerun source
#
create_clock -period 3.333 -name CLK_CLK_DDR_LVDS_300_P [get_ports clk_ddr_lvds_300_p]

#
#  300 Mhz Reference clock, Bank 65 (1.8V) -- system clock
#
create_clock -period 3.333 -name CLK_CLK_SYS_LVDS_300_P [get_ports clk_sys_lvds_300_p]


#################################################################################
#
# GTF SYNCE INPUT CLOCK PORTS - 161.1343861 Mhz
#
#################################################################################
#
#  Constrain each clock to default 10G frequency of 161.1Mhz
#
create_clock -period 6.207 -name CLK_SYNCE_CLK_127_LVDS_P [get_ports synce_clk_127_lvds_p]
