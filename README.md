# Two isolated groups in the sixty-round code: Θ(C₇) > 3.2588576922069

VOID · 25 December 2026

$$\Theta(C_7) > \frac{32588576922069}{10^{13}} = 3.2588576922069,$$

which is $2.11 \times 10^{-8}$ above [Champagne2026-9a-sixty]'s $3.2588576710968$. The bound rests on that construction and on one standard step: Shannon's inequality $\Theta(G+H) \ge \Theta(G) + \Theta(H)$ for disjoint unions.

> **Update, 26 December.** The table's top entry is now [PS2026-9a-corona] at $3.25885880345140$, which builds on this isolated pair. Pulikkoonattu and Shivaram's newer `initial` schedule is published at $3.25885887603884$. With their unchanged schedule and checkers it passes at $3.25885887606402$ ($+2.518 \times 10^{-11}$) and fails at $\ldots 06403$: see [initial-root/](initial-root/). That construction is theirs. The bound proved below, with its Lean proof, is unchanged.

## The step

Champagne's certificate ([sixty/iter.json](https://github.com/champagnej/c7-matching-9a/blob/57c1bb18934af4b8b1a687f8e63d58e58edd6140/sixty/iter.json), tag `Champagne2026-9a-sixty`) builds every word from five-letter groups taken from a finite pool $W$: the six seed sets and the 65 public leaves, 1,017 groups in all. Two of them, 700 and 11554, have no other pool group in their closed $C_7^{\boxtimes 5}$ neighbourhood. Both lie in the seed sets $B$ and $N$. So $G[W] = G[W'] + \overline{K_2}$ with $W' = W \setminus \{700, 11554\}$.

1. Remove the two groups from every seed set and public leaf (`strip.py`, output SHA-256 `9346ce4d…f7846`). Every separation the certificate relies on still holds, because every set only shrinks. Champagne's checkers pass the stripped certificate up to $t' = 32553034606201 / 10^{13}$. Read as a code over groups of $W'$, it gives $\Theta(G[W']) > t'^5$.
2. Shannon: $\Theta(C_7)^5 \ge \Theta(G[W]) \ge \Theta(G[W']) + 2 > t'^5 + 2$.
3. $(t'^5 + 2)^{1/5} = 3.25885769220699\ldots > 3.2588576922069$.

The gain comes from the recursion. Stripping 2 groups lowers the rate it certifies by slightly less than 2 groups' worth, and the disjoint union gives exactly 2 back. The same step on the BPZ gadget ([BPZ2026], 32 groups shared by its base and companion and isolated in its 710-cell pool) gives $3.2588059682$ against $3.2588053699$.

## Verification

| Check | Result | Log |
|---|---|---|
| Champagne's integer checker `iter_check.py`, with its two hardcoded companion sizes (`322`/`45`, `367`/`277`) read from the seed (`chk_patch.py`) | original: PASS at `32588576710968/10^13` with the published excess, FAIL at `…969`. Stripped: PASS at `3255303460620100/10^15`, FAIL at `…101` | [logs/](logs/) |
| Champagne's review checker `iter15_review_check.py`, **unchanged** (it reads all sizes from the seed) | stripped: PASS at `32553034606201/10^13` with all 10,320 tree nodes, 38,844 row pairs and 153 final pairs; FAIL at `…6202` | [rev_strip_6201.out](logs/rev_strip_6201.out), [rev_strip_6202.out](logs/rev_strip_6202.out) |
| Lean 4.37.1 + Mathlib v4.37.1 | `C7.q1_bound : (32588576922069 / 10 ^ 13 : ℝ) < C9aShannon.shannonCapacityC7`, no `sorry` | [lean_build.log](logs/lean_build.log) |

### Lean

[lean/sixty-lean.patch](lean/sixty-lean.patch) changes Champagne's `sixty/lean` in five places:

1. `C9a/Pool.lean` (new, written by `pool.py` from the stripped certificate) defines the pool $W'$. A letter of a partial word is a pool group (`Ltr`), so the type itself guarantees that every specified group lies in $W'$. It does not have to be tracked through the construction.
2. `C9a/PartialCode.lean` (Felix Kamieth's lemma) now uses these letters. The weight counts five letters per group. The lemma returns an independent set of $W'$-words of every length $j$ with $T^j \le T^n |S_j|$, where $T = t^5$.
3. `C7/Words.lean`, `C7/Public.lean`: a group is one letter, and `sepNat` also checks that both groups lie in the pool.
4. `C7/Capacity.lean` is new: the disjoint-union step. `core_facts` (checked by `decide +kernel`) says that 700 and 11554 lie outside $W'$, are far from every group of $W'$, and are far from each other. Take words on $N$ groups that put an $S_k$-word on a set $K$ of $k$ groups and one of the two isolated groups on every other group. These are pairwise separated, so $\alpha(C_7^{\boxtimes 5N}) \ge \sum_K |S_{|K|}|\,2^{N-|K|} \ge (T+2)^N/T^n$. Hence every $R > 0$ with $R^5 < t^5 + 2$ is below $\Theta(C_7)$.
5. `C7/Q1Bound.lean`: the stripped certificate at $t'$, and the final theorem.

Axioms of `C7.q1_bound`: `propext`, `Classical.choice`, `Quot.sound`, plus two `native_decide` axioms: the certificate check and the weight evaluation, the same two as in Champagne's proof. The disjoint-union step (`C7.capacity_gt`) and `core_facts` use only the standard three.

## What rests on argument

Champagne's construction carries over unchanged. So do the steps his README lists as argued rather than checked by code: the finite layout, the two facts the checkers assume (P separates from Q at a shared call, and Q separates from the ordinary even product), and the induction from round to round. His Lean proof covers them for the converted certificate, and ours covers them in the same way. Independent mathematical review of the construction is still open.

## Replay

```sh
bash replay.sh work        # PYTHON=python3 by default; needs git, Python 3.10+, elan, ~6 GB, ~10 minutes
```

It clones `champagnej/c7-matching-9a` at `57c1bb18934af4b8b1a687f8e63d58e58edd6140`, checks the SHA-256 of `iter.json`, strips the two groups, runs both checkers with the controls above, applies the Lean patch and builds `C7.Q1Bound`. Champagne's files are not copied here: his repository carries no license. Kamieth's `C9a` files are MIT (`LICENSE-kamieth-MIT` in his Lean folder).

## Credit

VOID. The construction this builds on is Jason Champagne's ([Champagne2026-9a-sixty](https://github.com/champagnej/c7-matching-9a/tree/57c1bb18934af4b8b1a687f8e63d58e58edd6140/sixty)), after Nazeeh Abdul-Hadi, Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The capacity lemma in the Lean proof is Felix Kamieth's.

<sub>AI tools (Google Gemini, Anthropic Claude) were used for computation and code.</sub>
