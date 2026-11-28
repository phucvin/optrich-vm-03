; ModuleID = 'traps.a31d8bb653012e42-cgu.0'
source_filename = "traps.a31d8bb653012e42-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

; Function Attrs: nounwind
define dso_local void @trap_double_free() unnamed_addr #0 {
start:
  %p = tail call noundef ptr @optrich_alloc(i64 noundef 8) #2
  tail call void @optrich_free(ptr noundef %p) #2
  tail call void @optrich_free(ptr noundef %p) #2
  ret void
}

; Function Attrs: nounwind
define dso_local noundef i32 @trap_forged_funcref() unnamed_addr #0 {
start:
  %_0 = tail call noundef i32 inttoptr (i64 777 to ptr)(i32 noundef 10) #2
  ret i32 %_0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(read, inaccessiblemem: none, target_mem: none)
define dso_local noundef i32 @trap_forged_handle() unnamed_addr #1 {
start:
  %_0 = load i32, ptr inttoptr (i64 4290672328704 to ptr), align 4294967296, !noundef !1
  ret i32 %_0
}

; Function Attrs: nounwind
define dso_local noundef i32 @trap_oob() unnamed_addr #0 {
start:
  %_2 = tail call noundef ptr @optrich_alloc(i64 noundef 8) #2
  %_3 = getelementptr inbounds nuw i8, ptr %_2, i64 16
  %_0 = load i32, ptr %_3, align 4, !noundef !1
  ret i32 %_0
}

; Function Attrs: nounwind
declare dso_local noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #0

; Function Attrs: nounwind
declare dso_local void @optrich_free(ptr noundef) unnamed_addr #0

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind willreturn memory(read, inaccessiblemem: none, target_mem: none) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
