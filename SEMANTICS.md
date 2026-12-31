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
