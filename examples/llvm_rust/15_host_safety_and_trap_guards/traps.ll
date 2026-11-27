; ModuleID = 'traps.96c3b3f0cd828842-cgu.0'
source_filename = "traps.96c3b3f0cd828842-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define void @trap_double_free() unnamed_addr #0 !guid !4 {
start:
  %p = tail call noundef ptr @optrich_alloc(i64 noundef 8) #2
  tail call void @optrich_free(ptr noundef %p) #2
  tail call void @optrich_free(ptr noundef %p) #2
  ret void
}

; Function Attrs: nounwind uwtable
define noundef i32 @trap_forged_funcref() unnamed_addr #0 !guid !5 {
start:
  %_0 = tail call noundef i32 inttoptr (i64 777 to ptr)(i32 noundef 10) #2
  ret i32 %_0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(read, inaccessiblemem: none, target_mem: none) uwtable
define noundef i32 @trap_forged_handle() unnamed_addr #1 !guid !6 {
start:
  %_0 = load i32, ptr inttoptr (i64 4290672328704 to ptr), align 4294967296, !noundef !7
  ret i32 %_0
}

; Function Attrs: nounwind uwtable
define noundef i32 @trap_oob() unnamed_addr #0 !guid !8 {
start:
  %_2 = tail call noundef ptr @optrich_alloc(i64 noundef 8) #2
  %_3 = getelementptr inbounds nuw i8, ptr %_2, i64 16
  %_0 = load i32, ptr %_3, align 4, !noundef !7
  ret i32 %_0
}

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind willreturn memory(read, inaccessiblemem: none, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 9125192190485300421}
!5 = !{i64 3127730789107476370}
!6 = !{i64 5679743794286413987}
!7 = !{}
!8 = !{i64 -874604812782235945}
