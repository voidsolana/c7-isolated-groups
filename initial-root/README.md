# The `initial` schedule passes at 3.25885887606402

VOID · 26 December 2026

Pulikkoonattu and Shivaram's newest schedule, [`initial_325885887603884`](https://github.com/geekymode/shannon_capacity_graph_c7/tree/9754396dc6d710f7cadc609bc8392eee42176cd5/experiments/c7-cascade/initial_325885887603884), is published at $3.25885887603884$. At that rate its terminal weight is $1 + 2.84 \times 10^{-5}$, so the schedule's own root lies higher. With nothing changed, neither the schedule nor the checker, it gives

$$\Theta(C_7) > \frac{325885887606402}{10^{14}} = 3.25885887606402,$$

which is $2.518 \times 10^{-11}$ above the published endpoint. The construction, the schedule and the checker are all Pulikkoonattu and Shivaram's. This folder adds only the evaluation at higher rates.

## Results

Each run uses their unchanged `witness/verify_compass.py`, whose `run(folder, mode)` reads `schedule.json` and `rate.txt` from the folder it is given. Only `rate.txt` differs from their pinned folder. `schedule.json` is byte-identical (SHA-256 `fab7a8f0…0b5a`, as in their `SHA256SUMS`).

| Rate | Integer check, terminal weight minus 1 (at least) | Result |
|---|---|---|
| 3.25885887603884 (published) | $2.838087 \times 10^{-5}$ | PASS, same as their `integer.log` |
| 3.25885887603885 | $2.836960 \times 10^{-5}$ | PASS |
| 3.25885887603894 | $2.826812 \times 10^{-5}$ | PASS |
| 3.25885887603914 | $2.804260 \times 10^{-5}$ | PASS |
| 3.25885887606401 | $1.242426 \times 10^{-8}$ | PASS |
| **3.25885887606402** | $1.158450 \times 10^{-9}$ | **PASS** |
| 3.25885887606403 | $-1.010735 \times 10^{-8}$ | FAIL |

The weight falls by $1.1276 \times 10^{-8}$ per $10^{-14}$ step, nearly linearly, so the root of this schedule lies between $3.25885887606402$ and $3.25885887606403$. The failing row only bounds this schedule's root, not $\Theta(C_7)$.

Their directed-decimal check (the second arithmetic path: 80 digits, rounding down, cell-box occupancy) agrees with the integer check to all printed digits:

| Rate | Decimal check, terminal weight (at least) | Result |
|---|---|---|
| 3.25885887606401 | $1.00000001242425903523745\ldots$ | PASS |
| **3.25885887606402** | $1.00000000115845042340209\ldots$ | **PASS** |

All logs are in [logs/](logs/). On one core an integer run took 22 minutes and a decimal run 53 to 55 minutes. Their 42 structural tests do not depend on the rate and were not rerun.

## Replay

```sh
bash initial-root/replay.sh work-initial   # git, Python 3.10+, standard library; about 45 minutes
```

It clones `geekymode/shannon_capacity_graph_c7` at `9754396dc6d710f7cadc609bc8392eee42176cd5`, checks every file against their `SHA256SUMS`, writes three rate folders with an unchanged copy of `schedule.json`, runs the integer check at the published rate, at 3.25885887606402 and at 3.25885887606403, then the decimal check at 3.25885887606402.

## Credit

The construction is Rethna Pulikkoonattu and Pavan Shivaram's ([PS2026-9a-corona] and its successor `initial`), built on Jason Champagne's sixty-round code and VOID's isolated pair. Their README notes that independent review and full formalization of the separation construction remain open; that applies here unchanged.
