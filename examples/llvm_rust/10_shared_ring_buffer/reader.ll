; ModuleID = 'reader.e6f56c49d5b055e5-cgu.0'
source_filename = "reader.e6f56c49d5b055e5-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define noundef i32 @read_msg(ptr noundef %rb, ptr nofree noundef writeonly captures(none) %dst, i32 noundef %max_len) unnamed_addr #0 !guid !4 {
start:
  %_44.not = icmp eq i32 %max_len, 0
  br i1 %_44.not, label %bb7, label %bb2.preheader

bb2.preheader:                                    ; preds = %start
  %wide.trip.count = zext i32 %max_len to i64
  br label %bb2

bb2:                                              ; preds = %bb2.preheader, %bb5
  %indvars.iv = phi i64 [ 0, %bb2.preheader ], [ %indvars.iv.next, %bb5 ]
  %b = tail call noundef i32 @ring_pop_byte(ptr noundef %rb) #1
  %_7 = icmp slt i32 %b, 0
  br i1 %_7, label %bb7.loopexit.split.loop.exit, label %bb5

bb7.loopexit.split.loop.exit:                     ; preds = %bb2
  %0 = trunc nuw i64 %indvars.iv to i32
  br label %bb7

bb7:                                              ; preds = %bb5, %bb7.loopexit.split.loop.exit, %start
  %read.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %0, %bb7.loopexit.split.loop.exit ], [ %max_len, %bb5 ]
  ret i32 %read.sroa.0.0.lcssa

bb5:                                              ; preds = %bb2
  %_8 = getelementptr inbounds nuw i8, ptr %dst, i64 %indvars.iv
  %1 = trunc i32 %b to i8
  store i8 %1, ptr %_8, align 1
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, %wide.trip.count
  br i1 %exitcond.not, label %bb7, label %bb2
}

; Function Attrs: nounwind uwtable
declare noundef i32 @ring_pop_byte(ptr noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 -3571832933002568345}
