; ModuleID = 'arena.941983da36e129c3-cgu.0'
source_filename = "arena.941983da36e129c3-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable
define noundef ptr @arena_alloc(ptr nofree noundef captures(none) %a, i32 noundef %size) unnamed_addr #0 !guid !4 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %a, i64 12
  %_5 = load i32, ptr %0, align 4, !noundef !5
  %_4 = add i32 %_5, 7
  %off = and i32 %_4, -8
  %next = add i32 %off, %size
  %1 = getelementptr inbounds nuw i8, ptr %a, i64 8
  %_8 = load i32, ptr %1, align 8, !noundef !5
  %_7 = icmp ugt i32 %next, %_8
  br i1 %_7, label %bb3, label %bb2

bb2:                                              ; preds = %start
  store i32 %next, ptr %0, align 4
  %_9 = load ptr, ptr %a, align 8, !noundef !5
  %_10 = zext i32 %off to i64
  %2 = getelementptr inbounds nuw i8, ptr %_9, i64 %_10
  br label %bb3

bb3:                                              ; preds = %start, %bb2
  %_0.sroa.0.0 = phi ptr [ %2, %bb2 ], [ null, %start ]
  ret ptr %_0.sroa.0.0
}

; Function Attrs: nounwind uwtable
define void @arena_free(ptr noundef %a) unnamed_addr #1 !guid !6 {
start:
  %_3 = load ptr, ptr %a, align 8, !noundef !5
  tail call void @optrich_free(ptr noundef %_3) #2
  tail call void @optrich_free(ptr noundef nonnull %a) #2
  ret void
}

; Function Attrs: nounwind uwtable
define noundef ptr @arena_new(i32 noundef %cap) unnamed_addr #1 !guid !7 {
start:
  %_2 = tail call noundef ptr @optrich_alloc(i64 noundef 16) #2
  %_4 = zext i32 %cap to i64
  %_3 = tail call noundef ptr @optrich_alloc(i64 noundef %_4) #2
  store ptr %_3, ptr %_2, align 8
  %0 = getelementptr inbounds nuw i8, ptr %_2, i64 8
  store i32 %cap, ptr %0, align 8
  %1 = getelementptr inbounds nuw i8, ptr %_2, i64 12
  store i32 0, ptr %1, align 4
  ret ptr %_2
}

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #1

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #1

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 3204335086354645240}
!5 = !{}
!6 = !{i64 -8734958162640898391}
!7 = !{i64 6483286881357000661}
