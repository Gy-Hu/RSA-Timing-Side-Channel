# SymbiYosys (sby) Quick Start

This directory provides a minimal `sby` flow for self-composition checking on
`KeyGen`.

## Prerequisites

- `sby`
- a solver supported by `sby` (examples here use `boolector`)

## Run

Insecure implementation (expected to **fail**):

```bash
sby -f formal/keygen_sc_insecure.sby
```

Secure implementation (expected to **pass** for bounded depth 250):

```bash
sby -f formal/keygen_sc_secure.sby
```

Pono backend (faster BMC in this setup):

```bash
sby -f formal/keygen_sc_insecure_pono.sby
sby -f formal/keygen_sc_secure_pono.sby
```

Latest `sby` + rIC3 backend:

```bash
python3 /tmp/sby/sbysrc/sby.py -f formal/keygen_sc_insecure_ric3.sby
python3 /tmp/sby/sbysrc/sby.py -f formal/keygen_sc_secure_ric3.sby
```

## What is checked

- `formal/keygen_sc_harness.sv` instantiates two copies of `KeyGen`.
- It uses shared public control (`start`) and different secret primes
  (`p_1/q_1`, `p_2/q_2`).
- The checked property is:

```verilog
assert(finish_1 == finish_2);
```

This is the same constant-time self-composition idea used in the JasperGold TCL
flow.

## Notes

- `WIDTH` is set to `4` in the harness to keep bounded checks practical.
- The repository's `CheckPrime_comb.v` is very large and can be problematic for
  open-source frontends. This harness constrains primes directly and does not
  instantiate `CheckPrime_comb`.
- The preinstalled `sby v0.48` on this machine does not recognize `rIC3` in
  `[engines]`. Use the latest `sby` frontend for `rIC3` runs.
- `aigsmt none` is set for `rIC3` tasks to skip optional witness conversion.
