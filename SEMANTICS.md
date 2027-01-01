# What the two theorems say

This note compares the formal assertions with Martin H. Weissman, [*Cuspidal representations of p-adic groups are compactly induced*, version 70](https://github.com/MartyWeissman/compact-induction-theorem/blob/ed183e6459395ec3f0e37f6609702271bb9f9ec3/CI-induction-70.pdf), especially pp. 1–2, §12 and Appendix A. The pinned manuscript has SHA-256 `1c3b290fd99374c100b404c68d299af479b3067d671ec85b8ac718307ce671fb`. The [printed statements](audit/statements.log) and the [verification record](VERIFICATION.md) serve different purposes. Reading the definitions checks what the claims mean. Kernel replay checks the terms that inhabit those types.

## The outside quantifiers

The [proof entry](Langlands/Representation/CuspidalInduction.lean) fixes a nonarchimedean local field $F$ and a [smooth connected affine group with trivial geometric unipotent radical](Langlands/GroupScheme/Reductive/Basic.lean#L116). Write $H=G(F)$, $X$ for its reduced building and $p$ for the residue characteristic. The [assembled statement](Langlands/Representation/CuspidalInduction/CompactInductionStatement.lean#L20) has the following quantifier order, with the standard topology instances suppressed.

$$
\exists D\,\exists h,\quad
\text{building and filtration laws, reductions}\quad\land\quad
\forall k,\quad p\ne 0\text{ in }k\implies
  (\text{ordinary and genuine conclusions})\land(\text{named choices}).
$$

Here $D$ is a Kaletha–Prasad datum for this group, and $h$ is a compatible chart. The relevant [group axioms](Langlands/Geometry/Building/FullValidity/Assignment.lean#L319) are among the conclusions. The existence proof uses [the building theorem](Langlands/Geometry/Building/GroupAxiomsExistenceProof.lean#L15), [rational descent](Langlands/Geometry/Building/PrasadRationalProof.lean#L191), [the common compact basis](Langlands/BruhatTits/SpecialCompact/JointBasisProof.lean#L17), and [local splittings](Langlands/Covering/KaplanSzpruch/LocalSplittingsProof.lean#L21), together with the [character-filtration comparison](Langlands/Representation/CuspidalInduction/CharacterFiltration.lean). The conditional assembly lemma takes these as inputs. The entry theorem supplies them.

In particular, the base field can have characteristic zero or $p$. The coefficient field $k$ can be imperfect or nonsplitting. The actions on $X$ and the groups $J(x,s)=G(F)_{x,s}$ and $K(x,s)=G(F)_{x,s+}$ are fixed before $k$. The [comparison with Definition 2.4](Langlands/Representation/CuspidalInduction/Definition24.lean#L22) identifies the actual subgroups by transport of the apartment formulas and pullback to rational points. It proves

$$
K(x,s)=\bigcup_{u>s}J(x,u).
$$

This union changes the **level** at fixed $x$. Appendix A uses a second union that changes the **point** at fixed level.

## Theorem 1.1

A [smooth vector](Langlands/Representation/Smooth/Definitions.lean#L29) is fixed by an open subgroup. For an irreducible smooth representation $(\pi,V)$, [cuspidality](Langlands/Representation/CuspidalInduction/RationalInput.lean#L19) requires every proper rational parabolic to have zero Jacquet quotient. The quantifiers range over group schemes and morphisms for the [parabolic](Langlands/GroupScheme/Absolute/Borel.lean#L45) and its [geometric unipotent radical](Langlands/GroupScheme/Rational/LeviSubgroup.lean#L42). For the image $U$ of the radical on rational points, [coinvariants](Langlands/Representation/Jacquet/Coinvariants.lean#L27) are the quotient by the span of $\pi(u)v-v$. A subsingleton quotient is precisely the vanishing test. No supercuspidality hypothesis occurs. Admissibility, in the all-open-subgroups convention, is proved.

The first clause of [Theorem11](Langlands/Representation/CuspidalInduction/RationalStatements.lean#L28) gives attainment of the depth

$$
r=\inf\{s\geq0\mid V^{K(x,s)}\ne 0\ \text{for some }x\in X\}
$$

for every nonzero smooth representation. In the cuspidal case, [Realizes](Langlands/Representation/CuspidalInduction/Statement.lean#L49) gives $x\in X$ and an actual nonzero, finite-dimensional, smooth, irreducible $H_x$-subrepresentation $W$ of $V$ with $W\subseteq V^{K(x,r)}$. The stabilizer is full. The argument does not require the point to be a vertex.

The map tested for bijectivity is [induced by the subtype inclusion](Langlands/Representation/CuspidalInduction/Statement.lean#L37). In the convention $f(gh)=\pi(h)^{-1}f(g)$ it is

$$
\mathrm{c\text{-}Ind}_{H_x}^H W \longrightarrow V,\qquad
f\longmapsto\sum_{gH_x\in H/H_x}\pi(g)f(g).
$$

Inversion converts the left action into the right translation convention in [the library](Langlands/Representation/Induction/Definitions.lean#L181). [LeftModel.bijective_iff](Langlands/Representation/CuspidalInduction/LeftSum.lean#L48) gives the comparison. Finite support on cosets makes this an algebraic sum.

### Why the choice is natural

The [refinement](Langlands/Representation/CuspidalInduction/Phase.lean) lowers the dimension of the support of the projector family at a nonterminal step. The last nonzero images are the fibers of a separated family. Their internal direct sum is the representation space, and irreducibility forces a single orbit. [Comparison of histories](Langlands/Representation/CuspidalInduction/History.lean) and [common refinement](Langlands/Representation/CuspidalInduction/CommonCuts.lean) control choices of auxiliary cuts.

The orbit assignment precedes the universal quantifier over isomorphisms. For every equivariant linear isomorphism $a$ it transports by $(x,W)\mapsto(x,aW)$. This includes automorphisms of the given representation. The [named choice](Langlands/Representation/CuspidalInduction/Simultaneous.lean) also compares carriers in different universes. No uniqueness claim about all possible inducing pairs is involved.

## Genuine representations and Theorem A.4

An [extension](Langlands/Representation/CuspidalInduction/CoverCore.lean#L11) is an open continuous surjective homomorphism $q:E\to H$ with finite central kernel, with the Hausdorff condition on $E$ in the ambient quantifiers. The data identify $\ker q$ with a specified subgroup of $k^\times$. Its action on $V$ is the prescribed scalar action. The [Jacquet condition upstairs](Langlands/Representation/CuspidalInduction/RationalInput.lean#L48) uses the canonical lifts of unipotent radicals. Uniqueness is taken among equivariant lifts. [Coherence](Langlands/Representation/CuspidalInduction/CanonicalCompatibility.lean#L22) includes compatibility on intersections and with depth splittings.

At a level $s$, [UnionSection](Langlands/Representation/CuspidalInduction/UnionSection.lean#L22) is a single conjugation-equivariant section on $\bigcup_{x\in X}K(x,s)$. It restricts to a continuous homomorphism on each $K(x,s)$. The whole union need not be a group. A section occurs if its image on at least one such subgroup fixes a nonzero vector.

### Two points in the depth argument

1. **Passing to the infimum.** To transfer multiplication when the level moves toward $r$, one needs both elements in the domain of one homomorphism. [The subgroup containment lemma](Langlands/Representation/CuspidalInduction/CoverMinimum.lean#L15) gives, for all $s$ sufficiently close to $r$ and every $x$, a $y$ with $K(x,r)\subseteq K(y,s)$. This supplies exactly that local multiplicativity. The [minimum theorem](Langlands/Representation/CuspidalInduction/UnionMinimum.lean) includes occurrence.
2. **Wild covers.** Write $n=|\ker q|$. The kernel embeds in $k^\times$, so $n$ is invertible in $k$ even when $p\mid n$. A finite quotient of the full preimage of a pro-$p$ group has order dividing $n p^a$ for some $a$. This gives [the averaging denominators](Langlands/Representation/CuspidalInduction/WildOrder.lean#L29). The [auxiliary filtration](Langlands/Representation/CuspidalInduction/CoverLevel.lean#L19) uses full preimages below the first occurrence and split strict groups from that level onward. At the boundary the weak group retains the kernel. This distinction prevents duplication of the central kernel in the factorizations.

The [depth and uniqueness statements](Langlands/Representation/CuspidalInduction/RationalStatements.lean#L52) apply to every smooth irreducible genuine representation. The occurring levels form $[r,\infty)$ and at each fixed level at most one splitting occurs. Cuspidality enters the orbit assertion. The [genuine inducing pair](Langlands/Representation/CuspidalInduction/UnionRealization.lean#L20) uses $q^{-1}(H_x)$ as the acting subgroup and $j(K(x,r))$ for the fixed-vector condition.

## Full stabilizer types and §12

[OrbitTypes](Langlands/Representation/CuspidalInduction/OrbitTypes.lean#L16) includes a type test against irreducibles and an isomorphism of $k$-algebras $\operatorname{End}_{H_x}(W)\simeq\operatorname{End}_H(V)$. Both algebras can be nonscalar. The [transporter theorem](Langlands/Representation/CuspidalInduction/PointTransport.lean#L131) is a separate implication from the named choices in the main conclusion. For two members $(x,U)$ and $(y,W)$ of such an orbit, the intertwining space on the intersection of the stabilizers is nonzero precisely when $q(g)x=y$, with $q$ the identity in the ordinary case. The set of such $g$ is also the transporter of the subspaces.

At positive ordinary depth [the parabolic test](Langlands/Representation/CuspidalInduction/RationalStatements.lean#L19) uses the **weak** group, giving $W\cap V^{J(x,r)\cap P(F)}=0$. The **strict** group fixes $W$. This extraction is confined to the general-coefficient statements and their supporting results. The complex inertial classification in Corollary 1.2 and the further complex refinements in Appendix A are outside its scope.

## Version 101

[Version 101](https://github.com/MartyWeissman/compact-induction-theorem/blob/b6864af6d2e85b08da536c91810216cee663d4c4/drafts/v101--CI-induction-101.pdf) retains the ordinary theorem as 1.2.1 and the genuine theorem as A.2.3. The [version 70](https://github.com/MartyWeissman/compact-induction-theorem/blob/ed183e6459395ec3f0e37f6609702271bb9f9ec3/CI-induction-70.pdf) theorem numbers remain in declaration names and historical references. The new PDF has SHA-256 `bbdf10f6e17ed5d867205aa253195cf5a43c227961d6b0ef1d96c490b0c40152`.

| Version 70 | Version 101 | What the Lean statement uses |
|---|---|---|
| Theorem 1.1 | Theorem 1.2.1 | Irreducibility and vanishing of the Jacquet quotients for proper parabolics, full stabilizer and naturality of a selected orbit |
| Definition 2.4 | Definition 2.3.1 | The same weak and strict levels over the valuation extending $v_F$ |
| Proposition 12.1 | Proposition 12.1.1 | Agreement of evaluated histories, including extra cuts |
| Definition A.2, Lemma A.3 | Definition A.2.1, Lemma A.2.2 | A single section on the union and the unique occurring splitting at the minimum |
| Theorem A.4 | Theorem A.2.3 | Genuine inducing pair with a finite scalar kernel, allowing $p$ to divide the degree |

The newer definition of cuspidality also covers reducible smooth modules. Both compact induction statements still assume irreducibility. In [the Lean input](Langlands/Representation/CuspidalInduction/RationalInput.lean#L19) the two conditions are packaged together.

### Two comparisons checked in Lean

[ProjectorComparison](Langlands/Representation/CuspidalInduction/ProjectorComparison.md) explains the following results. [Comparison.lean](Comparison.lean) checks the public names and their axioms.

1. In version 70, Lemma 4.7, the auxiliary return map composed with the forward map yields $A^2$ on the restriction space, where $A$ is the restriction of $e_Ue_{\bar U}$ to its image. In version 101, Lemma 3.6.1, the composite yields $A$. The two return maps differ by precisely this factor. Thus `sameRetraction` identifies the normalized left inverses.
2. In version 101, Definition 8.1.2, the same old facet and apartment must witness both incidence and purity. On an actual simple submodule a nonzero hit by the old projection suffices. The lemmas `twoTests`, `incidence` and `evaluatedSum` give this test and (9.1). Given a central operator on the same module satisfying the tests with the same local groups, factors and indices, `uniqueEvaluation` identifies it with `CutStep.purified`.

For the cover, [`Cover.SectionAt.average_eq_full`](Langlands/Representation/CuspidalInduction/SplitProjector.lean#L86) already identifies the normalized average over the split image with the projector for the chosen genuine character of the full preimage. This matches the initial operation on p. 43. In particular no averaging over the entire preimage for ordinary invariants is needed.

### Scope of the comparison

For a local category-center idempotent $e_x$, the support of the system consists of points with $e_x\ne0$. Its evaluation on $V$ has support where $\pi(e_x)\ne0$. For example, the projector onto a nontrivial complex character of a finite cyclic group is zero on the trivial representation. A class absent from the given representation leaves no record in the evaluated operator. The decrease in dimension in the recursion is for the evaluated support.

The new lemmas compare a single step with aligned data. They do not construct the universal system, prove its classwise propagation and support formula for arbitrary dimension, or identify all stages of an independently constructed universal recursion. The proof of the main theorem uses the one-orbit discrete case. The general orbit-by-orbit decomposition and the alternating-sum localization theorem have broader conclusions. The complex type refinements in Corollary 1.2.2 and §A.3 also remain outside this extraction.

### Reading the older references in the proof files

The following are destinations for a reader following the old argument. Several are changes in strength or in the order of proof, so a global replacement of numbers would be misleading.

| Draft 70 | Draft 101 | Subject |
|---|---|---|
| §§2.3–2.4, Definition 2.5, Lemma 2.7, Proposition 2.8 | §§2.3–2.5, Definition 2.3.2, Lemma 2.5.1, Proposition 2.5.2 | Cuts, ordered factors and motion along a ray |
| Definitions 3.4–3.6, Lemma 3.7, Proposition 3.8 | §§4.1–4.6, especially 4.6.3 and 4.6.5 | Consistency split into face identities and evaluated convexity |
| Lemma 3.10, Proposition 3.11, Corollary 3.12, Proposition 3.13 | 5.3.1–5.3.3 and 5.5.2 | Finite support of a section, localization, refinement and the initial sheaf |
| Proposition 4.3, Corollary 4.4, Lemmas 4.6–4.7 | 3.4.3–3.4.4, 3.5.2, 3.6.1–3.6.2 | Opposite averages, pure part and passage to a subgroup |
| §5, especially Example 5.5 and Proposition 5.7 | §6, especially 6.4.1–6.4.3 | Changing depth, direction or apartment |
| Definitions 6.3–6.4 and Proposition 6.7 | §§4.4 and 8.1–8.3, (9.1), 10.1.1–10.1.2 | Floating, selection, face identities and variation |
| Definition 7.2, Lemma 7.4, Propositions 7.6–7.8 | §§7.2–7.4 and 8.4 | Propagation, incident facets and restriction to a smaller flat |
| Lemmas 8.1–8.5, Proposition 8.6 | §§9.2–9.5, Theorem 9.1.1 | Construction of a line and proof of convexity |
| Theorem 9.1, Corollary 9.2 | Theorems 8.2.1 and 9.1.1, Corollary 9.5.1 | Preservation separated into universal and evaluated assertions |
| Lemmas 10.1–10.2, Proposition 10.3 | Lemmas 10.1.3–10.1.4, Proposition 10.2.1 | Increasing and decreasing depth, attainment and dimension |
| Theorem 11.1, Lemma 11.5, Proposition 11.6 | Theorem 11.1.1, Lemma 11.4.1, Proposition 11.4.2 | Jacquet injection and the direction-independent crossing criterion |
| Proposition 11.7, Theorem 11.8 | Proposition 11.6.1, Theorem 11.6.2 | Discreteness and dimension drop for a broader cuspidal input |
| §12.2 | Proposition 5.4.1 and §12.2 | General discrete support and its specialization to one orbit |

The historical numbers also occur in Lean comments, including the entry theorem, and in paired pages such as `History.md`, `Opposite.md`, `OrderedSpan.md`, `CoverMinimum.md` and `SplitIsotypic.md`. The index provides both references without renaming existing declarations.
