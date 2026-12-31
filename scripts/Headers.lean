import Lean.CoreM
open Lean

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let env ← importModules #[{module := "Langlands.Representation.CuspidalInduction".toName}] {}
  for m in env.header.modules, data in env.header.moduleData do
    let names := data.imports.toList.map (·.module.toString)
    IO.println (String.intercalate "\t" (m.module.toString :: names))

