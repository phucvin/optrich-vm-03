; ModuleID = 'checksum.ee4fe8b64fd0f03b-cgu.0'
source_filename = "checksum.ee4fe8b64fd0f03b-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_b138ffaee967cd0757c65f41f2b206d9 = private unnamed_addr constant [12 x i8] c"checksum_buf", align 1, !guid !0

; Function Attrs: nounwind uwtable
define noundef i32 @hash_slice(ptr noundef %ptr, i64 noundef %len) unnamed_addr #0 !guid !5 {
start:
  tail call void @trace_handle(ptr noundef nonnull @alloc_b138ffaee967cd0757c65f41f2b206d9, i64 noundef 12, ptr noundef %ptr) #1
  %_84.not = icmp eq i64 %len, 0
  br i1 %_84.not, label %bb4, label %bb3

bb4:                                              ; preds = %bb3, %start
  %h.sroa.0.0.lcssa = phi i32 [ 17, %start ], [ %0, %bb3 ]
  ret i32 %h.sroa.0.0.lcssa

bb3:                                              ; preds = %start, %bb3
  %h.sroa.0.06 = phi i32 [ %0, %bb3 ], [ 17, %start ]
  %i.sroa.0.05 = phi i64 [ %1, %bb3 ], [ 0, %start ]
  %_10 = mul i32 %h.sroa.0.06, 31
  %_12 = getelementptr inbounds nuw [4 x i8], ptr %ptr, i64 %i.sroa.0.05
  %_11 = load i32, ptr %_12, align 4, !noundef !6
  %0 = add i32 %_11, %_10
  %1 = add nuw i64 %i.sroa.0.05, 1
  %exitcond.not = icmp eq i64 %1, %len
  br i1 %exitcond.not, label %bb4, label %bb3
}

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind }

!llvm.module.flags = !{!1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i64 2411770817140266481}
!1 = !{i32 8, !"PIC Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 1}
!4 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!5 = !{i64 -8614558801011709173}
!6 = !{}
