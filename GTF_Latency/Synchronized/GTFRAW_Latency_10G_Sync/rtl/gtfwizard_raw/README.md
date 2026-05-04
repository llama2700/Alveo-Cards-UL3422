# GTF RAW wizard regeneration (UL3422, Bank 127 / QSFPDD1)

This directory holds the GTF wizard example design generated for the RAW GTF
(QSFPDD1, GT Bank 127 channel 0 on UL3422). The shipped tree is empty --
regenerate it in Vivado before sourcing `Vivado_Project/setup.tcl`.

## Steps

1. In Vivado, launch the GTF Wizard with target part `xcvu2p-fsvj2104-3-e`.
2. On the Basic tab set:
   - Transceiver configuration preset: `GTF-10G-RAW`
   - All other preset settings unchanged
3. On the Physical Resources tab select GT Bank 127 channel 0 (the lane that
   maps to QSFPDD1 lane 1, single channel, NUM_CHANNEL = 1).
4. Set the IP module name to `gtfwizard_raw` and generate.
5. Right-click the generated IP -> Open IP Example Design. Copy the resulting
   `gtfwizard_raw/` (the wizard sources) into this directory. The
   `phase_shift_mmcm` IP (`gtfwizard_raw_example_clk_wiz.xci`) already lives
   under `../../ip/gtfwizard_raw_example_clk_wiz/` and is imported by
   `setup.tcl`.

## Synchronized clock-routing patch

The outer wrapper `gtfwizard_raw_top0` passes `COMMON_CLOCK = "true"` by
default, so synthesis with no override expects the synchronized variant. After
regen, the wizard's `gtfwizard_raw_top.v` must include the BUFG_GT +
`clk_wiz_1` phase MMCM block wrapped in a `generate if (COMMON_CLOCK ==
"true")` so that the wizard's freshly emitted defaults can be re-applied
without losing the patch.

Insert the following where the wizard generates the txusrclk/rxusrclk BUFG_GTs
(around line 907 of the freshly emitted `gtfwizard_raw_top.v`):

```verilog
generate
if ( COMMON_CLOCK == "true") begin
  // synchronized clock routing
  wire gtf_ch_rxbufgclk;
  BUFG_GT u_rxusrclk_inst (
    .CE      ( 1'b1             ),
    .CEMASK  ( 1'b0             ),
    .CLR     ( 1'b0             ),
    .CLRMASK ( 1'b0             ),
    .DIV     ( 3'd0             ),
    .I       ( gtf_ch_rxoutclk  ),
    .O       ( gtf_ch_rxbufgclk )
  );

  clk_wiz_1 phase_shift_mmcm_inst (
    .reset     ( ~gtf_ch_rxprgdivresetdone ),
    .locked    ( phase_shift_mmcm_lock     ),
    .clk_in1   ( gtf_ch_rxbufgclk          ),
    .txusrclk  ( gtf_ch_txusrclk           ),
    .rxusrclk  ( gtf_ch_rxusrclk           )
  );
end else begin
  // original async clock routing -- keep wizard default
  BUFG_GT u_txusrclk_inst (
    .CE(1'b1), .CEMASK(1'b0), .CLR(1'b0), .CLRMASK(1'b0),
    .DIV(3'd0), .I(gtf_ch_txoutclk), .O(gtf_ch_txusrclk)
  );
  BUFG_GT u_rxusrclk_inst (
    .CE(1'b1), .CEMASK(1'b0), .CLR(1'b0), .CLRMASK(1'b0),
    .DIV(3'd0), .I(gtf_ch_rxoutclk), .O(gtf_ch_rxusrclk)
  );
end
endgenerate
```

Plus the user-ready gating (already in the original around line 979):

```verilog
assign i_gtf_ch_rxcdrhold = gtf_ch_rxcdrhold || gtf_ch_rxcdrhold_reset_ctl;
assign i_rxuserrdy_int    = rxuserrdy_int & phase_shift_mmcm_lock;
assign i_txuserrdy_int    = txuserrdy_int & phase_shift_mmcm_lock;
```

And in `../imports/gtfwizard_raw_example_top.v` around line 286, the
RXCDRHOLD tieoff:

```verilog
generate
if ( COMMON_CLOCK == "true") begin
  assign gtf_ch_rxcdrhold = 0;
end else begin
  assign gtf_ch_rxcdrhold = RXCDRHOLD;
end
endgenerate
```

The `clk_wiz_1` IP is created by `setup.tcl` with `CLKOUT0_PHASE = -180.000`.
It produces `txusrclk` (-180 deg) and `rxusrclk` (0 deg) at the same frequency
as the input `gtf_ch_rxbufgclk` (644.53125 MHz for 10G).

## GTF tile placement

After the first synthesis run, fill in the `GTF_COMMON_X<a>Y<b>` and
`GTF_CHANNEL_X<a>Y<c>` LOC constraints in `../../xdc/constraint_io.xdc`
(currently commented out) with the GTF tile coordinates captured from the
Vivado device view.
