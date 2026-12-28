"""Run from a project root or point at a directory of sibling Git clones."""
import argparse
import html
import re
import subprocess
from pathlib import Path

PROJECTS = {
    "async-fifo-cdc": ["fifo_tb"],
    "riscv-single-cycle-cpu": ["riscv_tb", "isa_tb"],
    "adxl345-spi-tilt-sensor": ["tilt_tb"],
    "uart-rx-fifo": ["uart_tb"],
    "fpga-vga-pong": ["pong_tb"],
    "Verilog": ["logic_check"],
}
parser = argparse.ArgumentParser()
parser.add_argument("--root", type=Path, default=Path("."))
parser.add_argument("--seeds", type=int, nargs="+", default=[17, 43, 101])
parser.add_argument("--all", action="store_true", help="Require all six sibling repositories")
args = parser.parse_args()
rows = []


def simulate(folder, top, seed, wr, rd):
    options = []
    if top == "fifo_tb":
        options = [f"-gWR_HALF={wr}", f"-gRD_HALF={rd}"]
    sources = ["rtl/*.v", "tb/*.sv"]
    if top == "logic_check":
        sources = ["rtl/full_adder.v", "rtl/comparator.v", "rtl/mux2X1.v", "tb/logic_check.sv"]
    cmd = "onerror {quit -code 1}\nif {![file isdirectory work]} {vlib work}\n"
    cmd += "vlog " + " ".join(sources) + "\n"
    cmd += "vsim -onfinish stop " + " ".join(options) + f" work.{top} +SEED={seed}\nrun -all\nquit -f"
    try:
        proc = subprocess.run(["vsim", "-c", "-do", cmd], cwd=folder, text=True,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              errors="replace", timeout=90)
        log = proc.stdout
        match = re.search(r"DONE: ([1-9]\d*) PASSED, 0 FAILED", log)
        ok = proc.returncode == 0 and match and not re.search(r"\*\* (Error|Fatal)|\[FAIL\]|Errors: [1-9]", log)
        bins = re.search(r"BINS ([^\r\n]+)", log)
        if top == "fifo_tb" and not bins:
            ok = False
        if not ok:
            print(log[-1400:])
        return (match[1] if ok else "FAIL", bins[1] if bins else "-")
    except subprocess.TimeoutExpired:
        return "FAIL", "Timeout"


for name, tops in PROJECTS.items():
    folder = args.root / name if args.all else args.root
    if args.all and name == "Verilog" and not (folder/"tb/logic_check.sv").exists():
        folder = args.root / "Verilog-GitHub"
    if not args.all and not (folder / "tb" / (tops[0]+".sv")).exists():
        continue
    for top in tops:
        for wr, rd in ([(10,27),(27,10),(10,11)] if top == "fifo_tb" else [(0,0)]):
            for seed in (args.seeds if top in ("fifo_tb","isa_tb") else [17]):
                checks, events = simulate(folder, top, seed, wr, rd)
                row = [top, str(seed) if top in ("fifo_tb","isa_tb") else "-",
                       f"{2*wr}/{2*rd}" if wr else "-", checks, events]
                rows.append(row)
                print(*row, flush=True)
if not rows:
    parser.error("No supported testbench in this directory")
head = ["Bench", "Seed", "Write/read period (ns)", "Checks passed", "Event counts"]
md = ["# ModelSim regression", "", "Each row is one simulation. FIFO comparisons depend on accepted reads. CPU ISA checks count instructions. These counts are not functional coverage percentages.", ""]
md += [" | ".join(r) for r in [head, ["---"]*5] + rows]
Path("RESULTS.md").write_text("\n".join(md)+"\n", encoding="utf-8")
page = "<!doctype html><meta charset=utf-8><title>DV regression</title><style>body{font:16px system-ui;margin:3rem;color:#143450}td,th{padding:.6rem;text-align:left;border-bottom:1px solid #aac}th{background:#e0f3ee}</style><h1>ModelSim regression</h1><table>"
for i, row in enumerate([head]+rows):
    tag = "th" if not i else "td"
    page += "<tr>"+"".join(f"<{tag}>{html.escape(x)}</{tag}>" for x in row)+"</tr>"
Path("regression.html").write_text(page+"</table>",encoding="utf-8")
raise SystemExit(int(any(r[3]=="FAIL" for r in rows)))
