; ModuleID = 'parser.cd5fe12732f69238-cgu.0'
source_filename = "parser.cd5fe12732f69238-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite) uwtable
define noundef i32 @parse_kv(ptr noundef %input, i32 noundef %len, ptr nofree noundef writeonly captures(none) %out, i32 noundef %max_entries) unnamed_addr #0 !guid !4 {
start:
  %_627 = icmp ne i32 %len, 0
  %_828 = icmp ne i32 %max_entries, 0
  %or.cond29 = and i1 %_627, %_828
  br i1 %or.cond29, label %bb4.preheader.preheader, label %bb24

bb4.preheader.preheader:                          ; preds = %start
  %0 = zext i32 %len to i64
  %1 = zext i32 %max_entries to i64
  br label %bb4.preheader

bb4.preheader:                                    ; preds = %bb4.preheader.preheader, %bb18
  %indvars.iv36 = phi i64 [ 0, %bb4.preheader.preheader ], [ %indvars.iv.next37, %bb18 ]
  %pos.sroa.0.030 = phi i32 [ 0, %bb4.preheader.preheader ], [ %spec.select18, %bb18 ]
  %2 = add nuw i32 %pos.sroa.0.030, 1
  %umax = tail call i32 @llvm.umax.i32(i32 %len, i32 %2)
  br label %bb5

bb24.loopexit:                                    ; preds = %bb18
  %3 = trunc nuw i64 %indvars.iv.next37 to i32
  br label %bb24

bb24:                                             ; preds = %bb24.loopexit, %start
  %count.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %3, %bb24.loopexit ]
  ret i32 %count.sroa.0.0.lcssa

bb5:                                              ; preds = %bb4.preheader, %bb6
  %pos.sroa.0.119 = phi i32 [ %pos.sroa.0.030, %bb4.preheader ], [ %9, %bb6 ]
  %_15 = zext i32 %pos.sroa.0.119 to i64
  %_14 = getelementptr inbounds nuw i8, ptr %input, i64 %_15
  %_13 = load i8, ptr %_14, align 1, !noundef !5
  %4 = icmp eq i8 %_13, 61
  br i1 %4, label %bb9, label %bb6

bb9:                                              ; preds = %bb5, %bb6
  %pos.sroa.0.1.lcssa = phi i32 [ %pos.sroa.0.119, %bb5 ], [ %umax, %bb6 ]
  %key_len = sub i32 %pos.sroa.0.1.lcssa, %pos.sroa.0.030
  %5 = zext i1 %4 to i32
  %spec.select = add nuw i32 %pos.sroa.0.1.lcssa, %5
  %_2221 = icmp ult i32 %spec.select, %len
  br i1 %_2221, label %bb14.preheader, label %bb18

bb14.preheader:                                   ; preds = %bb9
  %6 = zext i32 %pos.sroa.0.1.lcssa to i64
  %7 = zext i1 %4 to i64
  %8 = add nuw nsw i64 %6, %7
  br label %bb14

bb6:                                              ; preds = %bb5
  %9 = add i32 %pos.sroa.0.119, 1
  %exitcond.not = icmp eq i32 %9, %umax
  br i1 %exitcond.not, label %bb9, label %bb5

bb14:                                             ; preds = %bb14.preheader, %bb15
  %indvars.iv = phi i64 [ %8, %bb14.preheader ], [ %indvars.iv.next, %bb15 ]
  %_25 = getelementptr inbounds nuw i8, ptr %input, i64 %indvars.iv
  %_24 = load i8, ptr %_25, align 1, !noundef !5
  %10 = icmp eq i8 %_24, 59
  br i1 %10, label %bb18.loopexit.split.loop.exit, label %bb15

bb18.loopexit.split.loop.exit:                    ; preds = %bb14
  %11 = trunc nuw i64 %indvars.iv to i32
  br label %bb18

bb18:                                             ; preds = %bb15, %bb18.loopexit.split.loop.exit, %bb9
  %pos.sroa.0.3.lcssa = phi i32 [ %spec.select, %bb9 ], [ %11, %bb18.loopexit.split.loop.exit ], [ %len, %bb15 ]
  %_22.lcssa = phi i32 [ 0, %bb9 ], [ 1, %bb18.loopexit.split.loop.exit ], [ 0, %bb15 ]
  %val_len = sub i32 %pos.sroa.0.3.lcssa, %spec.select
  %spec.select18 = add nuw i32 %_22.lcssa, %pos.sroa.0.3.lcssa
  %entry = getelementptr inbounds nuw [32 x i8], ptr %out, i64 %indvars.iv36
  %_36 = zext i32 %pos.sroa.0.030 to i64
  %_35 = getelementptr inbounds nuw i8, ptr %input, i64 %_36
  store ptr %_35, ptr %entry, align 8
  %12 = getelementptr inbounds nuw i8, ptr %entry, i64 8
  store i32 %key_len, ptr %12, align 8
  %_38 = zext i32 %spec.select to i64
  %_37 = getelementptr inbounds nuw i8, ptr %input, i64 %_38
  %13 = getelementptr inbounds nuw i8, ptr %entry, i64 16
  store ptr %_37, ptr %13, align 8
  %14 = getelementptr inbounds nuw i8, ptr %entry, i64 24
  store i32 %val_len, ptr %14, align 8
  %indvars.iv.next37 = add nuw nsw i64 %indvars.iv36, 1
  %_6 = icmp ult i32 %spec.select18, %len
  %_8 = icmp samesign ult i64 %indvars.iv.next37, %1
  %or.cond = select i1 %_6, i1 %_8, i1 false
  br i1 %or.cond, label %bb4.preheader, label %bb24.loopexit

bb15:                                             ; preds = %bb14
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %_22 = icmp samesign ult i64 %indvars.iv.next, %0
  br i1 %_22, label %bb14, label %bb18
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #1

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 5092738411945481392}
!5 = !{}
