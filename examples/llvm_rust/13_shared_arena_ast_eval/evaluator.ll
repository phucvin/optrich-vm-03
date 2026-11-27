; ModuleID = 'evaluator.d97755988db8c3de-cgu.0'
source_filename = "evaluator.d97755988db8c3de-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: nofree nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) uwtable
define noundef i32 @eval_ast(ptr nofree noundef readonly captures(none) %node) unnamed_addr #0 !guid !4 {
start:
  br label %tailrecurse

tailrecurse:                                      ; preds = %bb1, %start
  %accumulator.tr = phi i32 [ 1, %start ], [ %3, %bb1 ]
  %node.tr = phi ptr [ %node, %start ], [ %_9, %bb1 ]
  %0 = load i32, ptr %node.tr, align 8, !noundef !5
  switch i32 %0, label %bb1 [
    i32 0, label %bb3
    i32 1, label %bb2
  ]

bb1:                                              ; preds = %tailrecurse
  %1 = getelementptr inbounds nuw i8, ptr %node.tr, i64 8
  %_7 = load ptr, ptr %1, align 8, !noundef !5
  %_6 = tail call noundef i32 @eval_ast(ptr noundef %_7) #1
  %2 = getelementptr inbounds nuw i8, ptr %node.tr, i64 16
  %_9 = load ptr, ptr %2, align 8, !noundef !5
  %3 = mul i32 %_6, %accumulator.tr
  br label %tailrecurse

bb3:                                              ; preds = %tailrecurse
  %4 = getelementptr inbounds nuw i8, ptr %node.tr, i64 4
  %5 = load i32, ptr %4, align 4, !noundef !5
  br label %common.ret

common.ret:                                       ; preds = %bb3, %bb2
  %.pn = phi i32 [ %8, %bb2 ], [ %5, %bb3 ]
  %common.ret.op = mul i32 %.pn, %accumulator.tr
  ret i32 %common.ret.op

bb2:                                              ; preds = %tailrecurse
  %6 = getelementptr inbounds nuw i8, ptr %node.tr, i64 8
  %_3 = load ptr, ptr %6, align 8, !noundef !5
  %_2 = tail call noundef i32 @eval_ast(ptr noundef %_3) #1
  %7 = getelementptr inbounds nuw i8, ptr %node.tr, i64 16
  %_5 = load ptr, ptr %7, align 8, !noundef !5
  %_4 = tail call noundef i32 @eval_ast(ptr noundef %_5) #1
  %8 = add i32 %_4, %_2
  br label %common.ret
}

attributes #0 = { nofree nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 -2112319565117239412}
!5 = !{}
