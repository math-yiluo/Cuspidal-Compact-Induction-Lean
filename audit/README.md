# Reading the inventory

The first column in [the import graph](module-graph.tsv) is L for sources in this tree or P for Lean, Std, Mathlib or its packages. The second column is the module. Remaining columns list direct imports found by Lean's import parser. The graph starts at the proof entry module. [All sources](sources.sha256) lists SHA-256 digests for the original proof at the reorganized checkout paths. The [original overview](v101/original-overview.txt) preserves the former page for that inventory. The [supplement](v101/manifest.json) pins the revised overview and the new comparison pair. Lake resolves Nyll, StacksCore and StacksFrontier under [external/](../external/). The module graph and object records use Lean module names without this directory prefix.

* [Representation-theoretic inputs](representation-statements.txt) cover Theorems 1.1 and A.4 for fixed filtration data.
* [Full statement](statement.txt) also brings in the building, the orbit construction and their supporting definitions.
* [Full proof](proof.txt) adds the remaining proofs needed to discharge the geometric inputs.

These are module lists. A theorem may use only a fraction of the declarations available through its imports.

The comparison is a separate module with all its imports in the core graph. The [additional axiom lists](v101/axioms.log) and [module replay](v101/replay.log) refer only to the supplement and the existing cover comparison. The historical proof manifests and empty-environment replay records remain unchanged.
