import Lean.CoreM
import Lean.Replay

open Lean

def main (args : List String) : IO Unit := do
  initSearchPath (← findSysroot)
  let some arg := args.head? | throw <| IO.userError "Need a list of modules"
  let mods := (← IO.FS.lines arg).map String.toName
  let target := "Langlands.Representation.CuspidalInduction.ProjectorComparison".toName
  let mut ext := #[]
  let mut seen : NameSet := ∅
  let mut incoming : Std.HashMap Name ConstantInfo := {}
  let mut shared := 0
  for m in mods do
    unless target.isPrefixOf m do throw <| IO.userError s!"unexpected module {m}"
    let file ← findOLean m
    let mut paths := #[file]
    for lev in #[OLeanLevel.server, OLeanLevel.private] do
      let f := lev.adjustFileName file
      if (← f.pathExists) then paths := paths.push f
    let parts ← readModuleDataParts paths
    let some (base,_) := parts[0]? | throw <| IO.userError "empty module"
    let some (data,_) := parts.back? | throw <| IO.userError "empty module"
    for imp in base.imports do
      if target.isPrefixOf imp.module then
        unless mods.contains imp.module do
          throw <| IO.userError s!"missing provider {imp.module} required by {m}"
      else if !seen.contains imp.module then
        seen := seen.insert imp.module
        ext := ext.push imp
    for n in data.constNames, ci in data.constants do
      if let some prev := incoming[n]? then
        unless prev == ci do throw <| IO.userError s!"conflicting constants {n}"
        shared := shared + 1
      if ci.isUnsafe || ci.isPartial then throw <| IO.userError s!"unsafe or partial declaration {n}"
      if let .axiomInfo _ := ci then throw <| IO.userError s!"new axiom {n}"
      incoming := incoming.insert n ci
  IO.println s!"Modules {mods.size}, direct external inputs {ext.size}, unique declarations {incoming.size}, repeated entries {shared}"
  let imports ← importModules ext {}
  for m in imports.header.moduleNames do
    if target.isPrefixOf m then throw <| IO.userError s!"non-independent input {m}"
  let old := imports.toKernelEnv
  -- Elaboration of incomparable modules can independently generate the same
  -- congruence theorem. Check its signature, then force an independent check
  -- of its proof term under a fresh name as well.
  for (n,ci) in incoming.toList do
    if let some prev := old.find? n then
      let .thmInfo t := ci | throw <| IO.userError s!"unexpected overlap {n}"
      let .thmInfo u := prev | throw <| IO.userError s!"not a theorem {n}"
      unless t.type == u.type && t.levelParams == u.levelParams && t.all == u.all do
        throw <| IO.userError s!"incompatible theorem {n}"
      let fresh := Name.str n "_independentReplay"
      if incoming.contains fresh || (old.find? fresh).isSome || t.value.getUsedConstantsAsSet.contains n then
        throw <| IO.userError s!"invalid replay name or reference {n}"
      IO.println s!"Shared theorem {n}, same proof term {t.value == u.value}. Checking body under {fresh}"
      incoming := incoming.erase n
      incoming := incoming.insert fresh (.thmInfo {t with name := fresh, all := [fresh]})
  IO.println s!"Loaded {imports.header.moduleNames.size} external modules. Replaying new declarations."
  let verified ← old.replay incoming
  for (n,_) in incoming.toList do
    if (verified.find? n).isNone then throw <| IO.userError s!"unverified {n}"
  unless mods == #[target] do throw <| IO.userError "Expected the comparison module"
  for key in ["CuspidalInduction.ProjectorComparison.pureAverage", "CuspidalInduction.ProjectorComparison.compareBeta", "CuspidalInduction.ProjectorComparison.sameRetraction", "CuspidalInduction.ProjectorComparison.split101", "CuspidalInduction.ProjectorComparison.onePower", "CuspidalInduction.ProjectorComparison.twoTests", "CuspidalInduction.ProjectorComparison.evaluatedSum", "CuspidalInduction.ProjectorComparison.incidence", "CuspidalInduction.ProjectorComparison.uniqueEvaluation"] do
    unless incoming.contains key.toName do throw <| IO.userError s!"missing {key}"
  IO.println s!"PASS {mods.size} modules, {incoming.size} declarations, no new axioms"
