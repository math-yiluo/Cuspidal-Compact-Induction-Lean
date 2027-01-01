# Verification of the compact induction proof

The original audit below concerns the [first extracted revision](https://github.com/math-yiluo/Cuspidal-Compact-Induction-Lean/tree/7c908cf3d1dafdd3aab546c287bb0936957c12e1). The results below apply to the exact files in its [source inventory](audit/sources.sha256). The [semantic comparison](SEMANTICS.md) explains the mathematical meaning of the hypotheses and the two conclusions.

## Supplement for version 101

The [source record](audit/v101/manifest.json) identifies the [second publication](https://github.com/math-yiluo/Langlands-lib/commit/feeaaae46603764c96e7b47c20d7df7005a39b49). It adds one paired module, [ProjectorComparison](Langlands/Representation/CuspidalInduction/ProjectorComparison.lean), and revises the entry's Markdown page. The original 10,159 Lean files and the two theorem roots are unchanged. The comparison imports three modules already in the extracted closure.

Using the independent build of the original modules, Lean 4.35.0 compiled the new source in isolation. [Comparison.lean](Comparison.lean) checks the nine comparison theorems and a pre-existing cover theorem. All ten axiom sets contain exactly `propext`, `Classical.choice` and `Quot.sound`. The separate [replay checker](scripts/ReplayComparison.lean) excludes the comparison module from the imported environment and replays its 11 declarations, including generated declarations. It checks all nine theorem names and rejects new axioms, unsafe or partial declarations. See the [axiom output](audit/v101/axioms.log) and [replay output](audit/v101/replay.log).

This is a module replay over imports. The earlier empty-environment replay covers exactly the two original roots. The new comparison theorems are separate results. No earlier reachability count includes them.

To repeat just the supplement after fetching the dependencies, run

```sh
lake build Langlands.Representation.CuspidalInduction.ProjectorComparison Langlands.Representation.CuspidalInduction.SplitProjector
lake env lean Comparison.lean
lake env lean --run scripts/ReplayComparison.lean audit/v101/module.txt
```

The full reproduction script also checks this supplement. When passing `--skip-lake-build`, build both `Proof` and the comparison module first.

## Identity and scope

| Item | Version |
|---|---|
| Langlands Library source commit | `30e197dd1734f951bf6fe4c386bc58c15c2697fd` |
| Published GitHub mirror | [db9fbe09](https://github.com/math-yiluo/Langlands-lib/tree/db9fbe09e17094cbacdcfb7cf824b07a044e93fb/Langlands/Representation/CuspidalInduction.lean) |
| Standalone source commit | `7c908cf3d1dafdd3aab546c287bb0936957c12e1` |
| Lean 4.35.0 | `eb6cafb7290e8bd5f2937522d8d804f58f02bafc` |
| Mathlib | `56a005855ea17e0b0958f73ec801ae140b0a1679` |

The standalone checkout is an extraction at module boundaries. Lean's import parser starts at `Langlands.Representation.CuspidalInduction`. It finds 10,159 library modules, comprising 10,106 under Langlands, 16 under Nyll, 36 under StacksFrontier and one under StacksCore. Each has a paired Markdown page. The 20,318 hashes in the first extraction agree with the published source. In the current layout, the three smaller libraries live under [external/](external/). All Lean files retain their original contents and module names. One Markdown link was updated as described in [ORIGINS.md](ORIGINS.md). The entry file, its page and the complete subtree agree with the GitHub mirror by Git object identity. The package lock pins the external dependencies. No additional Weil Conjectures package is required.

The [smaller presentation](audit/representation-statements.txt) has 529 modules. It specifies the representation theory for given filtration data. The [assembled statement](audit/statement.txt) has 6,555 modules and includes construction machinery. The [proof](audit/proof.txt) has 10,159. These are import counts. The declarations actually used by a proof form a different graph.

## Build and comparison

The full library was checked at the operator's submission and validated again at publication. The operator path checks the resulting library without a worker submission or peer-review contract. The following additional checks ran outside the live service against a fresh clone of the standalone source revision.

1. The release build supplied 10,159 compiled modules for the archived source hashes. The import graph from their module headers agrees with the independently parsed source imports. The combined environment contains 21,131 modules, including 10,972 from the Lean toolchain or pinned packages. The external source and object hashes were checked against the sealed toolchain and package files. The Lean toolchain contains the Lake sources under its additional `lake/` directory.
2. An isolated incremental build started with no compiled compact induction modules. For 9,728 unchanged prerequisite modules it reused outputs of a separate earlier clean build, after checking the source and object hashes for each module. Only dependencies of the selected proof entered this cache. The compiler rebuilt [all 431 compact induction modules](audit/rebuild.tsv) directly from the GitHub clone using Lean 4.35.0, with up to four single-threaded invocations. All returned zero. 22 files emitted 26 warnings. There were 25 warnings about unused section variables and one about a non-explicitly used variable. No compilation failed.
3. [Comparison of the two builds](audit/compare.log) read the actual module data and compared imports, names, universe parameters, expression trees of the types and available values, recursor rules and constant information. There were 4,426 entries including one repeated name. All 4,160 bodies compared equal, including theorem proofs. All 431 of the 431 serialized object pairs differed bytewise. All 431 release objects contain the Lake package label used by the service and are 104 bytes larger in 409 cases. For the 22 modules that emitted warnings, the serialized objects also have different absolute source filenames and the size difference is 184 bytes. The separate test of the declarations does not rely on object serialization. The two builds also produced the same module headers, [statement prints](audit/statements.log) and [consumer output](audit/consumer.log).

An [offline Lake test](audit/lake.log) loaded local checkouts at all nine locked package revisions and the release artifacts. It ran the consumer, parsed the source graph and checked the two examples without changing the package manifest.

The [examples](Examples.lean) extract an ordinary inducing subspace and an occurring section with a genuine inducing orbit from the main theorem. They were compiled against both environments and produced the same [axiom reports](audit/examples.log). They are independent consumers, outside the library source inventory.

## Kernel and axiom checks

**Replay over imports.** [CheckModules.lean](scripts/CheckModules.lean) starts with only the imports outside the compact induction subtree. It checks that none of the 431 modules is already loaded. It collects all 4,425 distinct declarations, rejects unsafe or partial inputs and new axioms, then invokes `Lean.Kernel.Environment.replay`. The [log](audit/module-replay.log) identifies two generated theorems also present in independent branches of the external imports. Their signatures and proofs agreed. The checker gave their copies fresh names and replayed the bodies too. This check includes auxiliary results unreachable from the two final roots.

**Replay from empty.** [Reachable.lean](scripts/Reachable.lean) reads candidate terms from the compiled proof and follows dependencies through types, theorem proofs, definitions, opaque bodies, inductive blocks, constructors and recursor rules. It rejects unsafe or partial terms and any axiom outside the stated three. It then starts a new empty kernel environment, replays the collected terms and checks the resulting signatures and theorem bodies against the originals. Both roots and all 227,611 distinct reachable declarations passed. See the [kernel log](audit/kernel.log) and [coverage record](audit/coverage.json).

| Root | Reachable declarations | Theorems |
|---|---:|---:|
| `Langlands.cuspidalCompactInduction` | 227,547 | 179,457 |
| `CuspidalInduction.NamedOrbits.section12` | 125,388 | 95,602 |
| Union, with 125,324 shared declarations counted once | 227,611 | 179,512 |

The empty-environment check covers the transitive proof of these two statements. The module replay separately covers every new module over its external prerequisites. Both use the Lean kernel shipped with the pinned toolchain. An implementation of the kernel in a different language is outside this audit.

**Axioms.** The exact axiom set for each root is `propext`, `Classical.choice` and `Quot.sound`. All 19 [named checks](scripts/Statements.lean) produced this set. The [whole-library scan](audit/declaration-scan.log) examined 183,315 entries in the 10,159 selected library modules. It found zero axiom declarations and zero direct references to `sorryAx`, `Lean.ofReduceBool`, `Lean.ofReduceNat` or `Lean.trustCompiler`. The 75 upstream partial entries have names ending in `._unsafe_rec`. None occurs in the declaration graph of either root.

## Reproduction

Use a case-sensitive filesystem, Python 3.10 or later, Git, the [pinned Lean toolchain](lean-toolchain), and the recorded [Lake manifest](lake-manifest.json). The checkout contains source and verification records. Compiled objects are excluded.

Check the recorded inventory, dependency traversal and checksums offline with

```sh
python3 scripts/check_record.py
```

To build the project and run both kernel checks locally, use

```sh
lake exe cache get
LEAN_NUM_THREADS=2 python3 scripts/reproduce.py
```

This command writes a separate set of logs to `build/replay`. Allow substantial time and memory. It uses the recorded pins, reads the local build and recomputes reachability. It does not need either of the original build caches. To reproduce only the proof replay after a build, run

```sh
mkdir -p build/kernel
lake env lean --run scripts/Reachable.lean build/kernel
python3 scripts/coverage.py build/kernel/declarations.tsv
```

## Evidence formats

* [Declaration graph](audit/declarations.tsv.gz) gives a numeric row identifier, provider module, declaration kind, name and space-separated dependency identifiers. The first two rows are the roots. [Coverage](scripts/coverage.py) reconstructs the two reachable sets, their intersection, name hashes and axiom sets.
* [Header graph](audit/headers.tsv.gz) gives each loaded module and the imports recorded in its compiled header. [External inventory](audit/external.tsv.gz) gives module, package and SHA-256 of the source, main object, server part and private part. An empty part field indicates absence.
* [Object inventory](audit/objects.tsv.gz) gives module, source hash, release object hash, independent object hash and build mode. The mode describes the independent run. [Rebuild rows](audit/rebuild.tsv) give module, UTC start and finish, exit code, warning count and compiler log hash. The optional [comparison utility](scripts/Compare.lean) takes two object directories and a module list.
* [Evidence hashes](audit/evidence.sha256) protect the recorded files against accidental changes. The offline check recomputes them and checks set membership. Running the kernel again is a separate step.
