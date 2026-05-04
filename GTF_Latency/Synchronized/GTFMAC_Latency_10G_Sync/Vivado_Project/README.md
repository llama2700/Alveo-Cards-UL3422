<table class="sphinxhide" width="100%">
 <tr width="100%">
    <td align="center"><img src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%"/><h1>UL3422 Ultra Low Latency Trading</h1>
    </td>
 </tr>
</table>

# Vivado Project (GTF MAC Synchronized, UL3422 / Bank 130)

This folder contains the `setup.tcl` script that recreates the Vivado
project for the GTF MAC Synchronized latency benchmark on the UL3422.

## Build steps

1. Regenerate the GTF wizard sources per
   [`../RTL/gtf_wizard_0/README.md`](../RTL/gtf_wizard_0/README.md).
   Apply the synchronized clock-routing patch documented there before
   continuing.
2. Launch Vivado (>= 2022.2) from this directory and source the build
   script:

   ```tcl
   cd <repo>/GTF_Latency/Synchronized/GTFMAC_Latency_10G_Sync/Vivado_Project
   source ./setup.tcl
   ```

   This creates `project_1/` next to `setup.tcl`, instantiates the IP
   cores (`clk_wiz_0`, `clk_wiz_1` phase MMCM, `ila_0`, `ila_latency`,
   `jtag_axi_0`, `vio_0`, `vio_1`, `AXI_CROSSBAR_GTFMAC`), pulls in the
   `axil_ctrl` block design, and wires up the constraints from
   `../XDC/gtfwizard_0_example_top.xdc`.
3. Run synthesis. Capture the GTF tile X/Y for Bank 130 channel 0 from
   the Vivado device view and uncomment the LOC TODO lines at the bottom
   of `../XDC/gtfwizard_0_example_top.xdc`.
4. Re-run synthesis -> implementation -> bitstream generation. The
   `.bit` and `.ltx` files land under
   `project_1/project_1.runs/impl_1/`.
5. Program the UL3422 via Vivado HW Manager and run the latency tests
   from [`../Scripts/`](../Scripts/README.md).

## Notes

- The cell hierarchy filter in the XDC LOC constraint may need to be
  updated after wizard regen if the wizard wrapper instance names
  changed -- verify against the synthesized design and adjust if Vivado
  reports `get_cells` resolution warnings.
- The VIO instance name `vio_top_level` referenced by
  `../Scripts/helpers.tcl:13` may also be renamed during synthesis.
  Verify after the first synth run and update the script filter if
  needed.
