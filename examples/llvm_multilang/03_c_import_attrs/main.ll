; ModuleID = 'examples/llvm_multilang/03_c_import_attrs/main.c'
source_filename = "examples/llvm_multilang/03_c_import_attrs/main.c"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@main.lbl = internal constant [18 x i8] c"c.import_attr.fma\00", align 16

@__main_void = hidden alias i32 (), ptr @main

; Function Attrs: nounwind
define hidden noundef i32 @main() #0 {
  %1 = tail call i32 @my_fma(i32 noundef 7, i32 noundef 8, i32 noundef 9) #3
  tail call void @trace_i32(ptr noundef nonnull @main.lbl, i32 noundef 17, i32 noundef %1) #3
  ret i32 %1
}

declare i32 @my_fma(i32 noundef, i32 noundef, i32 noundef) local_unnamed_addr #1

declare void @trace_i32(ptr noundef, i32 noundef, i32 noundef) local_unnamed_addr #2

attributes #0 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" "wasm-import-module"="mathlib" "wasm-import-name"="fma_i32" }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" "wasm-import-module"="host" }
attributes #3 = { nounwind }

!llvm.module.flags = !{!0}
!llvm.ident = !{!1}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{!"Debian clang version 19.1.7 (3+b1)"}
