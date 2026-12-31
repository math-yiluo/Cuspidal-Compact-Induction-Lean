import Lean.CoreM
import Lean.Replay
import Lean.Util.FoldConsts

/-! Kernel audit of the declared roots. Imports supply the candidate terms.
The kernel starts with an empty environment for the final replay. -/
open Lean
namespace CompactInductionAudit

def edges (ci : ConstantInfo) : NameSet := Id.run do
  let mut deps := ci.getUsedConstantsAsSet
  match ci with
  | .thmInfo x => deps := deps ++ x.value.getUsedConstantsAsSet
  | .opaqueInfo x => deps := deps ++ x.value.getUsedConstantsAsSet
  | .inductInfo x =>
    for n in x.all ++ x.ctors do deps := deps.insert n
  | .ctorInfo x => deps := deps.insert x.induct
  | .recInfo x =>
    for n in x.all do deps := deps.insert n
    for rule in x.rules do
      deps := (deps.insert rule.ctor) ++ rule.rhs.getUsedConstantsAsSet
  | _ => pure ()
  return deps

def kind : ConstantInfo → String
  | .axiomInfo _ => "axiom"
  | .thmInfo _ => "theorem"
  | .defnInfo _ => "definition"
  | .opaqueInfo _ => "opaque"
  | .inductInfo _ => "inductive"
  | .recInfo _ => "recursor"
  | .ctorInfo _ => "constructor"
  | .quotInfo _ => "quotient"

def verify (env : Kernel.Environment) (dest : System.FilePath) (roots : Array Name) : IO Unit := do
  let allowed := [`propext, `Classical.choice, `Quot.sound]
  let mut inputs : Std.HashMap Name ConstantInfo := {}
  let mut ids : Std.HashMap Name Nat := {}
  let mut queue := roots
  let mut axioms : NameSet := ∅
  let mut thms := 0
  let out ← IO.FS.Handle.mk (dest / "declarations.tsv") .write
  for n in roots do ids := ids.insert n ids.size
  let mut index := 0
  while index < queue.size do
    let n := queue[index]!
    let some ci := env.find? n | throw <| IO.userError s!"Missing declaration {n}"
    if ci.isUnsafe || ci.isPartial then throw <| IO.userError s!"Unsafe or partial constant {n}"
    if let .axiomInfo _ := ci then
      unless allowed.contains n do throw <| IO.userError s!"Unexpected axiom {n}"
      axioms := axioms.insert n
    if let .thmInfo _ := ci then thms := thms + 1
    inputs := inputs.insert n ci
    let some m := env.const2ModIdx[n]? | throw <| IO.userError s!"Missing module {n}"
    let origin := env.header.modules[m.toNat]!.module
    let mut ds := #[]
    for dep in edges ci do
      if !ids.contains dep then
        ids := ids.insert dep queue.size
        queue := queue.push dep
      ds := ds.push (toString (ids.getD dep 0))
    out.putStrLn (String.intercalate "\t" [toString index, origin.toString, kind ci, n.toString, String.intercalate " " ds.toList])
    index := index + 1
  out.flush
  unless allowed.all (fun n => axioms.contains n) do throw <| IO.userError "Incomplete axiom set"
  IO.println s!"Collected {inputs.size} declarations including {thms} theorems"
  IO.println "Axioms: propext, Classical.choice, Quot.sound"
  IO.println "Starting kernel replay from an empty environment"
  (← IO.getStdout).flush
  let start ← IO.monoMsNow
  let checked ← (← mkEmptyEnvironment).toKernelEnv.replay inputs
  for (n, ci) in inputs.toList do
    let some result := checked.find? n | throw <| IO.userError s!"Not replayed: {n}"
    unless result.type == ci.type && result.levelParams == ci.levelParams do
      throw <| IO.userError s!"Signature mismatch: {n}"
    if let .thmInfo old := ci then
      let .thmInfo newInfo := result | throw <| IO.userError s!"Missing theorem: {n}"
      unless old.value == newInfo.value do throw <| IO.userError s!"Proof term mismatch: {n}"
  for r in roots do
    unless (checked.find? r).isSome do throw <| IO.userError s!"Missing root {r}"
    IO.println s!"Verified {r}"
  IO.println s!"PASS: {inputs.size} declarations in {(← IO.monoMsNow) - start} ms"
end CompactInductionAudit

def main (args : List String) : IO Unit := do
  let [dest] := args | throw <| IO.userError "Expected output directory"
  initSearchPath (← findSysroot)
  let moduleName := "Langlands.Representation.CuspidalInduction".toName
  let imported ← importModules #[{module := moduleName}] {}
  let roots := #["Langlands.cuspidalCompactInduction".toName,
    "CuspidalInduction.NamedOrbits.section12".toName]
  CompactInductionAudit.verify imported.toKernelEnv dest roots

