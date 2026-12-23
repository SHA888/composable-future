import Research.R02B.PX.LTS
import Research.R02B.PX.CF
open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  for m in [`Research.R02B.PX.LTS, `Research.R02B.PX.CF] do
    let some idx := env.getModuleIdx? m | throwError "missing"
    -- transitive closure over the loaded module headers
    let mut seen : Std.HashSet Name := {}
    let mut todo : Array Name := #[m]
    while h : todo.size > 0 do
      let n := todo.back
      todo := todo.pop
      let some i := env.getModuleIdx? n | continue
      for imp in env.header.moduleData[i.toNat]!.imports do
        if !seen.contains imp.module then
          seen := seen.insert imp.module
          todo := todo.push imp.module
    let _ := idx
    let bad := seen.toList.filter (fun n => n == `Research.R02B.BaseStatements || n == `Research.R02B.PX.Spec)
    let res := seen.toList.filter (fun n => (`Research).isPrefixOf n)
    IO.println s!"{m}: olean closure Research modules = {res}; forbidden = {bad}; total modules = {seen.size}"
