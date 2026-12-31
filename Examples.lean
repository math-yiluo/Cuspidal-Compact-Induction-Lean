import Langlands.Representation.CuspidalInduction

/-! Two consumer checks. Extract an actual inducing subspace in each case.
The stronger naturality assertion stays available in the original theorem. -/
noncomputable section
open CategoryTheory AlgebraicGeometry
open scoped CategoryTheory.MonObj NNReal ValuativeRel
open Langlands Langlands.GroupScheme Langlands.Geometry.Building
open Langlands.AlgebraicGeometry.PointTopology
open CuspidalInduction CuspidalInduction.Cover
open CuspidalInduction.RootMotion CuspidalInduction.RootMotion.Actual

namespace CompactInductionExamples
attribute [local instance] affineSource pointTopology
universe k u v w
variable {F : Type u} [Field F] [ValuativeRel F] [TopologicalSpace F]
  [IsNonarchimedeanLocalField F]
  (G : GroupScheme (Spec (CommRingCat.of F))) (hG : IsConnectedReductive G)

set_option maxHeartbeats 2400000 in
/-- An ordinary inducing pair at the least strict level. -/
theorem ordinary :
    letI := hG.isAffineHom
    letI : Smooth G.X.hom := hG.smooth
    letI : IsTopologicalGroup (rationalPoints G) := rationalPoint_isTopologicalGroup F G
    ∃ D : KPBuildingDatum G, D.SatisfiesGroupAxioms ∧
      ∃ h : ChartData D.base,
        OrdinaryDepth.Definition24 D.base (weak h) (strict h) ∧
        ∀ (κ : Type k) [Field κ], ((ringChar 𝓀[F] : ℕ) : κ) ≠ 0 →
          ∀ A : SmoothRep.{k,u,w} κ (rationalPoints G), Cuspidal G A →
            ∃ x : D.base.ReducedBuilding,
              let H := MulAction.stabilizer (rationalPoints G) x
              ∃ (o : IsOpen (H : Set (rationalPoints G)))
                (W : Subrepresentation (A.representation.comp H.subtype)),
                W.toSubmodule ≠ ⊥ ∧
                W.toSubmodule ≤ fixedVectors A.representation
                  (strict h x (depth A.representation (strict h))) ∧
                FiniteDimensional κ W.toSubmodule ∧ IsSmooth W.toRepresentation ∧
                W.toRepresentation.IsIrreducible ∧
                Function.Bijective (inducedInclusion A.representation H o W) := by
  let _ := hG.isAffineHom
  let _ : Smooth G.X.hom := hG.smooth
  let _ : IsTopologicalGroup (rationalPoints G) := rationalPoint_isTopologicalGroup F G
  obtain ⟨D,d,h,form,_,all⟩ := Langlands.cuspidalCompactInduction.{k,u,u,w,w} G hG
  refine ⟨D,d,h,form,?_⟩
  intro κ _ hp A cus
  obtain ⟨_,spec,_⟩ := (all κ hp).1.1.2
  obtain ⟨x,o,W,nz,fixed,fin,sm,irr,bij,_⟩ := (spec A cus).2.1.2
  exact ⟨x,o,W,nz,fixed,fin,sm,irr,bij⟩

/-- For every finite central cover with a scalar kernel, extract an occurring
section and a genuine inducing pair for its image. -/
theorem genuine :
    letI := hG.isAffineHom
    ∃ D : KPBuildingDatum G, D.SatisfiesGroupAxioms ∧
      ∃ h : ChartData D.base,
        OrdinaryDepth.Definition24 D.base (weak h) (strict h) ∧
        ∀ (κ : Type k) [Field κ], ((ringChar 𝓀[F] : ℕ) : κ) ≠ 0 →
          ∀ (E : Type v) [Group E] [TopologicalSpace E] [IsTopologicalGroup E] [T2Space E]
            (q : E →* rationalPoints G), Extension q →
            ∀ (Cyc : Subgroup κˣ) (e : q.ker ≃* Cyc),
              ∃ C : Canonical q, C.Coherent (strict h) ∧
                ∀ A : SmoothRep.{k,v,w} κ E, C.GenuineInput e A →
                  ∃ j : At (strict h) q (coverDepth (strict h) q A.representation),
                    Present (K := strict h) j A.representation ∧
                    ∃ O, GenuineOrbit e (strict h) A.representation j O := by
  let _ := hG.isAffineHom
  obtain ⟨D,d,h,form,_,all⟩ := Langlands.cuspidalCompactInduction.{k,u,v,w,w} G hG
  refine ⟨D,d,h,form,?_⟩
  intro κ _ hp E _ _ _ _ q ext Cyc e
  obtain ⟨_,_,_,_,occ,C,coherent,assignment⟩ := (all κ hp).1.2 E q ext Cyc e
  refine ⟨C,coherent,?_⟩
  intro A cus
  obtain ⟨j,hj,_⟩ := (occ A cus.1 cus.2.1).2.2
  obtain ⟨O,spec,_⟩ := assignment
  exact ⟨j,hj,O A cus,(spec A cus).2.2 j hj⟩

#print axioms ordinary
#print axioms genuine
end CompactInductionExamples

