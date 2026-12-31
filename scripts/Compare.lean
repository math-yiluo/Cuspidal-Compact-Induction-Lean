import Lean.CoreM
open Lean

def moduleData (dir : System.FilePath) (n : String) : IO ModuleData := do
  let base := dir / (n.replace "." "/" ++ ".olean")
  let mut fs := #[base]
  for lev in #[OLeanLevel.server, OLeanLevel.private] do
    let opt := lev.adjustFileName base
    if (← opt.pathExists) then fs := fs.push opt
  let parts ← readModuleDataParts fs
  let some (md,_) := parts.back? | throw <| IO.userError s!"empty module {n}"
  return md

def verify (n : String) (a b : ModuleData) : IO (Nat × Nat) := do
  unless a.imports == b.imports do throw <| IO.userError s!"different imports {n}"
  unless a.constants.size == b.constants.size do throw <| IO.userError s!"different counts {n}"
  let mut rhs : Std.HashMap Name ConstantInfo := {}
  for y in b.constants do rhs := rhs.insert y.name y
  let mut terms := 0
  for x in a.constants do
    let some y := rhs[x.name]? | throw <| IO.userError s!"missing {x.name}"
    unless x.levelParams == y.levelParams && Expr.equal x.type y.type do
      throw <| IO.userError s!"declaration type or universes: {x.name}"
    match x.value? (allowOpaque := true), y.value? (allowOpaque := true) with
    | some v, some w =>
      unless Expr.equal v w do throw <| IO.userError s!"body: {x.name}"
      terms := terms + 1
    | none, none => pure ()
    | _, _ => throw <| IO.userError s!"body availability: {x.name}"
    if let .recInfo v := x then
      let .recInfo w := y | throw <| IO.userError s!"recursor: {x.name}"
      for r in v.rules, s in w.rules do
        unless Expr.equal r.rhs s.rhs do throw <| IO.userError s!"rule: {r.ctor}"
    unless x == y do throw <| IO.userError s!"metadata: {x.name}"
  return (a.constants.size, terms)

def main (args : List String) : IO Unit := do
  let [lhs,rhs,list] := args | throw <| IO.userError "Expected two object roots and a module list"
  let mut count := 0
  let mut bodies := 0
  let names ← IO.FS.lines list
  for n in names do
    let (num,terms) ← verify n (← moduleData lhs n) (← moduleData rhs n)
    count := count + num
    bodies := bodies + terms
  IO.println s!"PASS {names.size} modules, {count} entries, {bodies} bodies including proofs"

