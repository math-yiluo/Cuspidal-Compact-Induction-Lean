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
    let f := "./" ++ name.replace "." "/" ++ ".lean"
    if !(← System.FilePath.pathExists f) then
      IO.println ("P\t" ++ name)
      continue
    let header ← Lean.parseImports' (← IO.FS.readFile f) f
    let edges := header.imports.toList.map (·.module.toString)
    IO.println (String.intercalate "\t" (["L", name] ++ edges))
    todo := edges ++ todo
