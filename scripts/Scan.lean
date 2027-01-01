import Lean.Elab.ParseImportsFast

open Lean

def main (args : List String) : IO Unit := do
  let mut todo := args
  let mut visited : Std.HashSet String := {}
  repeat
    let name :: rest := todo | break
    todo := rest
    if visited.contains name then continue
    visited := visited.insert name
    let rel := name.replace "." "/" ++ ".lean"
    let bundled := "external/" ++ rel
    let f := if ← System.FilePath.pathExists bundled then bundled else rel
    if !(← System.FilePath.pathExists f) then
      IO.println ("P\t" ++ name)
      continue
    let header ← Lean.parseImports' (← IO.FS.readFile f) f
    let edges := header.imports.toList.map (·.module.toString)
    IO.println (String.intercalate "\t" (["L", name] ++ edges))
    todo := edges ++ todo
