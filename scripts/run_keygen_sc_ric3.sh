#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <insecure|secure> [depth]"
  exit 1
fi

impl="$1"
depth="${2:-250}"

case "$impl" in
  insecure)
    module_dir="verilog/insecure_modules"
    ;;
  secure)
    module_dir="verilog/secure_modules"
    ;;
  *)
    echo "Invalid implementation: $impl (expected insecure or secure)"
    exit 1
    ;;
esac

workdir="$(mktemp -d /tmp/keygen_sc_ric3.XXXXXX)"
trap 'rm -rf "$workdir"' EXIT

cat >"$workdir/gen_btor.ys" <<EOF
read -formal formal/keygen_sc_harness.sv
read -formal $module_dir/Mult.v
read -formal $module_dir/Divide.v
read -formal $module_dir/gcd.v
read -formal $module_dir/KeyGen.v
prep -top keygen_sc_harness
scc -select; simplemap; select -clear
memory_nordff
async2sync
chformal -assume -early
opt_clean
formalff -setundef -clk2ff -ff2anyinit -hierarchy
chformal -live -fair -cover -remove
opt_clean
check
setundef -undriven -anyseq
opt -fast
rename -witness
hierarchy -simcheck
delete */t:\$print
formalff -assume
flatten
setundef -undriven -anyseq
opt -fast
delete -output
dffunmap
write_btor -s $workdir/keygen_sc.btor
EOF

yosys -q -s "$workdir/gen_btor.ys"

set +e
rIC3 --engine bmc --end "$depth" "$workdir/keygen_sc.btor" | tee "$workdir/ric3.log"
rc="${PIPESTATUS[0]}"
set -e

echo
if [[ "$rc" -eq 10 ]]; then
  echo "[rIC3] Result: SAT (counterexample found; property violated)."
elif [[ "$rc" -eq 20 ]]; then
  echo "[rIC3] Result: UNSAT (property proven for selected engine/mode)."
elif [[ "$rc" -eq 30 ]]; then
  echo "[rIC3] Result: UNKNOWN (no proof; for BMC this means no CEX up to bound $depth)."
else
  echo "[rIC3] Result: solver returned exit code $rc."
fi

exit "$rc"
