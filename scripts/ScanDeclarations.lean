import Lean.CoreM
import Lean.Util.FoldConsts

open Lean

def main (args : List String) : IO Unit := do
  let [list] := args | throw <| IO.userError "Expected the list of library modules"
  initSearchPath (← findSysroot)
  let mods ← IO.FS.lines list
  let imp := "Langlands.Representation.CuspidalInduction".toName
  let env ← importModules #[{module := imp}] {}
  let mut wanted : NameSet := {}
  for m in mods do wanted := wanted.insert m.toName
  let mut files := 0
  let mut total := 0
  let mut partials := 0
  let mut untrusted := 0
  let mut flagged := 0
  let mut pathCount := 0
  let mut moduleCount := 0
  let mut ours := 0
  let suspect := ["sorryAx", "Lean.ofReduceBool", "Lean.ofReduceNat", "Lean.trustCompiler"].map String.toName
  for m in env.header.modules, data in env.header.moduleData do
    if wanted.contains m.module then
      files := files + 1
      let here := imp.isPrefixOf m.module
      if here then moduleCount := moduleCount + 1
      for ci in data.constants do
        total := total + 1
        if here then ours := ours + 1
        if ci.isUnsafe then untrusted := untrusted + 1
        if ci.isPartial then
          partials := partials + 1
          IO.println s!"PARTIAL\t{m.module}\t{ci.name}"
        if let .axiomInfo _ := ci then
          IO.println s!"AXIOM {m.module} {ci.name}"
          flagged := flagged + 1
        let used := ci.getUsedConstantsAsSet
        for s in suspect do
          if used.contains s then
            IO.println s!"REFERENCE {m.module} {ci.name} {s}"
            pathCount := pathCount + 1
  unless files == mods.size do throw <| IO.userError s!"Found {files} of {mods.size} library modules"
  IO.println s!"Library modules {files}, entries {total}, unsafe {untrusted}, partial {partials}"
  IO.println s!"Induction modules {moduleCount}, entries {ours}"
  IO.println s!"Axiom declarations {flagged}, direct references to checked names {pathCount}"
  if flagged + pathCount > 0 then throw <| IO.userError "Review flagged declarations"

