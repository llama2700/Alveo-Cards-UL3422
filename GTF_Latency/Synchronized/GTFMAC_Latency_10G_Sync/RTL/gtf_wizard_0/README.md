# GTF MAC wizard regeneration (UL3422, Bank 130 / QSFPDD2)

This directory holds the GTF wizard sources for the MAC GTF on the UL3422
(Bank 130 channel 0, QSFPDD2 lane 1). The shipped tree is empty --
regenerate the wizard in Vivado before sourcing
`Vivado_Project/setup.tcl`, then re-apply the synchronized clock-routing
patch documented below.

## Steps

1. In Vivado, launch the GTF Wizard with target part `xcvu2p-fsvj2104-3-e`.
2. On the Basic tab set:
   - Transceiver configuration preset: `GTF-10G-MAC`
   - Internal near-end loopback enabled
   - All other preset settings unchanged
3. On the Physical Resources tab select GT Bank 130 channel 0 (QSFPDD2
   lane 1). The exact `GTF_CHANNEL_X<a>Y<c>` coordinate can be read
   directly from the Vivado IP customization GUI for the target part, or
   looked up in the FPGA's package pinout reference.
4. Set the IP module name to `gtfwizard_0` and generate.
5. Right-click the generated IP -> Open IP Example Design. Copy the six
   resulting files (`gtfwizard_0.v`, `gtfwizard_0_top.v`,
   `gtfwizard_0_gtf_channel.v`, `gtfwizard_0_gtf_common.v`,
   `gtfwizard_0_reset_rx_comm.v`, `gtfwizard_0_rules_output.vh`) into this
   directory.
6. Apply the patch in the next section to `gtfwizard_0_top.v`.

## Synchronized clock-routing patch

Reference: original UL3524 source at
`git show ul3524:GTF_Latency/Synchronized/GTFMAC_Latency_10G_Sync/RTL/gtf_wizard_0/gtfwizard_0_top.v`
lines 890-927, 1601, 1639.

After regenerating `gtfwizard_0` for Bank 130 channel 0, find the section
near `assign gtf_txusrclk2_out = gtf_ch_txusrclk2;` in the freshly
generated `gtfwizard_0_top.v`. The wizard's default has a
`BUFG_GT u_txusrclk_inst` and a `BUFG_GT u_rxusrclk_inst` driving txusrclk
and rxusrclk independently from `gtf_ch_txoutclk` and `gtf_ch_rxoutclk`.
Replace that block with:

```verilog
  wire phase_shift_mmcm_lock;
  wire gtf_ch_rxbufgclk;

  // original txusrclk BUFG_GT removed -- replaced by phase MMCM below
  // original rxusrclk BUFG_GT replaced -- now feeds rxbufgclk into MMCM

  BUFG_GT u_rxusrclk_inst (
    .CE      (1'b1),
    .CEMASK  (1'b0),
    .CLR     (1'b0),
    .CLRMASK (1'b0),
    .DIV     (3'd0),
    .I       (gtf_ch_rxoutclk),
    .O       (gtf_ch_rxbufgclk)
  );

  clk_wiz_1 phase_shift_mmcm_inst (
    .txusrclk (gtf_ch_txusrclk),
    .rxusrclk (gtf_ch_rxusrclk),
    .reset    (~gtf_ch_rxprgdivresetdone),
    .locked   (phase_shift_mmcm_lock),
    .clk_in1  (gtf_ch_rxbufgclk)
  );
```

Then in the `gtf_channel` instantiation, change:

- `.gtf_ch_rxuserrdy(rxuserrdy_int)` -> `.gtf_ch_rxuserrdy(rxuserrdy_int & phase_shift_mmcm_lock)` (line ~1601)
- `.gtf_ch_txuserrdy(txuserrdy_int)` -> `.gtf_ch_txuserrdy(txuserrdy_int & phase_shift_mmcm_lock)` (line ~1639)

The `clk_wiz_1` IP is created by `Vivado_Project/setup.tcl` with
`CLKOUT0_PHASE = -180.000`. It produces `txusrclk` (-180 deg) and
`rxusrclk` (0 deg) at the same frequency as the input
`gtf_ch_rxbufgclk` (644.53125 MHz for 10G).

## After first synthesis

The cell hierarchy filter
(`get_cells -hierarchical -filter {NAME =~ i_gtfmac/u_gtf_wiz_ip_top/inst/gtf_common_inst/gtf_common_inst}`)
in `XDC/gtfwizard_0_example_top.xdc` depends on the exact wizard wrapper
hierarchy. After regen and the first synthesis run, verify the cell still
resolves and update the filter if the hierarchy changed. Then capture the
GTF tile X/Y from the Vivado device view and fill in the LOC TODOs at the
bottom of the XDC.
