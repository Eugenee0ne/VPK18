import sys
from pathlib import Path
from systemrdl import RDLCompiler, RDLCompileError
from peakrdl_regblock import RegblockExporter
from peakrdl_regblock.cpuif.avalon import Avalon_Cpuif
from peakrdl_regblock.udps import ALL_UDPS

base_dir = Path(__file__).resolve().parent
output_dir = base_dir / "generate_dir"
input_files = [
    "filter_regs.rdl"
]

# Create an instance of the compiler
rdlc = RDLCompiler()

# Register all UDPs that 'regblock' requires
for udp in ALL_UDPS:
    rdlc.register_udp(udp)

try:
    # Compile your RDL files
    for input_file in input_files:
        rdlc.compile_file(str(base_dir / input_file))

    # Elaborate the design
    root = rdlc.elaborate()
except RDLCompileError:
    # A compilation error occurred. Exit with error code
    sys.exit(1)

# Export a SystemVerilog implementation
output_dir.mkdir(exist_ok=True)
exporter = RegblockExporter()
exporter.export(
    root, str(output_dir),
    cpuif_cls=Avalon_Cpuif,
    retime_read_fanin=True,
    # retime_read_response=True,
    # retime_external_reg=True,
    # retime_external_regfile=True,
    # retime_external_mem=True,
    # retime_external_addrmap=True,
)

# PeakRDL emits a word-wide swacc even for an 8-bit read-only field.
# Qualify only the FIFO side effect, not the Avalon read response.
rtl_path = output_dir / "filter_regs.sv"
rtl = rtl_path.read_bytes()
strobe = b"assign hwif_out.DATA_OUT.pixel.swacc = decoded_reg_strb.DATA_OUT;"
if rtl.count(strobe) != 1:
    raise RuntimeError("Check DATA_OUT byte enables: PeakRDL swacc logic changed")
rtl_path.write_bytes(rtl.replace(strobe, strobe[:-1] + b" && avalon.byteenable[0];"))
