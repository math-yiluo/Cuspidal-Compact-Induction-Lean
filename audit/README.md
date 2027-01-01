# Reading the inventory

The first column in [the import graph](module-graph.tsv) is L for sources in this tree or P for Lean, Std, Mathlib or its packages. The second column is the module. Remaining columns list direct imports found by Lean's import parser. The graph starts at the proof entry module. [All sources](sources.sha256) lists SHA-256 digests at the current checkout paths. Lake resolves Nyll, StacksCore and StacksFrontier under [external/](../external/). The module graph and object records use Lean module names without this directory prefix.

* [Representation-theoretic inputs](representation-statements.txt) cover Theorems 1.1 and A.4 for fixed filtration data.
* [Full statement](statement.txt) also brings in the building, the orbit construction and their supporting definitions.
* [Full proof](proof.txt) adds the remaining proofs needed to discharge the geometric inputs.

These are module lists. A theorem may use only a fraction of the declarations available through its imports.
