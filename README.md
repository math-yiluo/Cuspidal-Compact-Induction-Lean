# Compact induction of cuspidal representations

Let $F$ be a nonarchimedean local field of residue characteristic $p$, $G$ a connected reductive group over $F$, and $k$ a field of characteristic different from $p$. Every smooth irreducible cuspidal $k$-representation of $G(F)$ is compactly induced from a finite-dimensional irreducible representation of the full stabilizer of a point of the reduced Bruhat–Tits building.

The inducing subspace lies in the fixed space of the strict Moy–Prasad subgroup at the least depth. The choice of its orbit is natural under isomorphisms. For a finite central cover with kernel identified with a subgroup of $k^\times$, the genuine analogue uses the full preimage of the stabilizer. This includes the case where $p$ divides the covering degree.

The mathematical reference is Martin H. Weissman, [*Cuspidal representations of p-adic groups are compactly induced*, version 70](https://github.com/MartyWeissman/compact-induction-theorem/blob/ed183e6459395ec3f0e37f6609702271bb9f9ec3/CI-induction-70.pdf), Theorems 1.1 and A.4.

## Reading the formalization

| Entry point | What to look for |
|---|---|
| [Overview](Langlands/Representation/CuspidalInduction.md) | The inducing pair, two translation conventions, and the proof route |
| [Ordinary and genuine statements](Langlands/Representation/CuspidalInduction/RationalStatements.lean) | `Theorem11`, `GenuineAssignment` and `TheoremA4` |
| [Rational inputs](Langlands/Representation/CuspidalInduction/RationalInput.lean) | Vanishing of Jacquet quotients and the lifts of unipotent radicals |
| [Assembled statement](Langlands/Representation/CuspidalInduction/CompactInductionStatement.lean) | A common filtration, followed by the quantifier over coefficient fields |
| [Closed proof](Langlands/Representation/CuspidalInduction.lean) | `Langlands.cuspidalCompactInduction` |
| [Intertwining](Langlands/Representation/CuspidalInduction/PointTransport.lean) | `CuspidalInduction.NamedOrbits.section12` |

## Source and verification

This is a source extraction from [Langlands Library](https://github.com/math-yiluo/Langlands-lib), published snapshot `30e197dd1734f951bf6fe4c386bc58c15c2697fd`. It includes 10,159 Lean modules with their companion pages. The [snapshot record](audit/snapshot.json) identifies the original commit, source hashes, module counts and dependencies. The [module graph](audit/module-graph.tsv) is computed at module boundaries. See [source notices](ORIGINS.md) for provenance.

**Verification in progress.** The source, module replay, build comparison, and axiom checks passed. The [empty-environment replay](scripts/Reachable.lean) is still running. The [verification record](VERIFICATION.md) describes the completed checks and the [semantic comparison](SEMANTICS.md) connects the paper to the definitions.

The short [Lean examples](Examples.lean) extract the ordinary inducing subspace and the occurring splitting with a genuine inducing orbit.

## Building

Use the recorded Lean version and Mathlib revision. Run the following commands from a checkout on a case-sensitive filesystem.

```sh
python3 scripts/verify.py
lake exe cache get
lake build Proof
lake env lean Proof.lean
lake env lean Examples.lean
```

For a smaller target, `lake build Langlands.Representation.CuspidalInduction.RationalStatements` builds the two representation-theoretic statements and their prerequisites. The full target includes the construction of the building data. To reproduce both kernel checks after the build, run `python3 scripts/reproduce.py --skip-lake-build`. [Proof.lean](Proof.lean) is a consumer of the published theorem.
