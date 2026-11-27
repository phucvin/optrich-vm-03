; ModuleID = 'transform.761bea266c6dfbf1-cgu.0'
source_filename = "transform.761bea266c6dfbf1-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e3467bc9714282b0f1ab0275283b19bf = private unnamed_addr constant [13 x i8] c"transform_buf", align 1, !guid !0

; Function Attrs: nounwind uwtable
define void @normalize_and_scale(ptr noundef %ptr, i64 noundef %len, i32 noundef %bias, i32 noundef %scale) unnamed_addr #0 !guid !5 {
start:
  tail call void @trace_handle(ptr noundef nonnull @alloc_e3467bc9714282b0f1ab0275283b19bf, i64 noundef 13, ptr noundef %ptr) #1
  %_103.not = icmp eq i64 %len, 0
  br i1 %_103.not, label %bb4, label %bb3

bb4:                                              ; preds = %bb3, %start
  ret void

bb3:                                              ; preds = %start, %bb3
  %i.sroa.0.04 = phi i64 [ %1, %bb3 ], [ 0, %start ]
  %p = getelementptr inbounds nuw [4 x i8], ptr %ptr, i64 %i.sroa.0.04
  %_15 = load i32, ptr %p, align 4, !noundef !6
  %_14 = add i32 %_15, %bias
  %0 = mul i32 %_14, %scale
  store i32 %0, ptr %p, align 4
  %1 = add nuw i64 %i.sroa.0.04, 1
  %exitcond.not = icmp eq i64 %1, %len
  br i1 %exitcond.not, label %bb4, label %bb3
}

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind }

!llvm.module.flags = !{!1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i64 -1721595717552245953}
!1 = !{i32 8, !"PIC Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 1}
!4 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!5 = !{i64 5643494767990126097}
!6 = !{}
