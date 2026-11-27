; ModuleID = 'bfs.449f1fb07dea50a8-cgu.0'
source_filename = "bfs.449f1fb07dea50a8-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define noundef ptr @run_bfs(ptr nofree noundef readonly captures(none) %g, i32 noundef %src) unnamed_addr #0 !guid !4 {
start:
  %_4 = load i32, ptr %g, align 8, !noundef !5
  %n = zext i32 %_4 to i64
  %_6 = shl nuw nsw i64 %n, 2
  %_5 = tail call noundef ptr @optrich_alloc(i64 noundef %_6) #2
  %_8 = tail call noundef ptr @optrich_alloc(i64 noundef %_6) #2
  %_1010.not = icmp eq i32 %_4, 0
  br i1 %_1010.not, label %bb5, label %bb4.preheader

bb4.preheader:                                    ; preds = %start
  tail call void @llvm.memset.p0.i64(ptr align 4 %_5, i8 -1, i64 %_6, i1 false)
  br label %bb5

bb5:                                              ; preds = %bb4.preheader, %start
  %_15 = zext i32 %src to i64
  %_14 = getelementptr inbounds nuw [4 x i8], ptr %_5, i64 %_15
  store i32 0, ptr %_14, align 4
  store i32 %src, ptr %_8, align 4
  %0 = getelementptr inbounds nuw i8, ptr %g, i64 8
  %1 = getelementptr inbounds nuw i8, ptr %g, i64 16
  br label %bb7

bb6.loopexit:                                     ; preds = %bb12, %bb7
  %qt.sroa.0.1.lcssa = phi i64 [ %qt.sroa.0.015, %bb7 ], [ %qt.sroa.0.2, %bb12 ]
  %_18 = icmp ult i64 %2, %qt.sroa.0.1.lcssa
  br i1 %_18, label %bb7, label %bb14

bb14:                                             ; preds = %bb6.loopexit
  tail call void @optrich_free(ptr noundef nonnull %_8) #2
  ret ptr %_5

bb7:                                              ; preds = %bb5, %bb6.loopexit
  %qh.sroa.0.016 = phi i64 [ 0, %bb5 ], [ %2, %bb6.loopexit ]
  %qt.sroa.0.015 = phi i64 [ 1, %bb5 ], [ %qt.sroa.0.1.lcssa, %bb6.loopexit ]
  %_22 = getelementptr inbounds nuw [4 x i8], ptr %_8, i64 %qh.sroa.0.016
  %u = load i32, ptr %_22, align 4, !noundef !5
  %2 = add nuw i64 %qh.sroa.0.016, 1
  %_26 = zext i32 %u to i64
  %_30 = load ptr, ptr %0, align 8, !noundef !5
  %_29 = getelementptr inbounds nuw [4 x i8], ptr %_30, i64 %_26
  %_28 = load i32, ptr %_29, align 4, !noundef !5
  %_33 = getelementptr inbounds nuw i8, ptr %_29, i64 4
  %_32 = load i32, ptr %_33, align 4, !noundef !5
  %end = zext i32 %_32 to i64
  %_3612 = icmp ult i32 %_28, %_32
  br i1 %_3612, label %bb9.lr.ph, label %bb6.loopexit

bb9.lr.ph:                                        ; preds = %bb7
  %3 = zext i32 %_28 to i64
  %_25 = getelementptr inbounds nuw [4 x i8], ptr %_5, i64 %_26
  %du = load i32, ptr %_25, align 4, !noundef !5
  %4 = add i32 %du, 1
  br label %bb9

bb9:                                              ; preds = %bb9.lr.ph, %bb12
  %qt.sroa.0.114 = phi i64 [ %qt.sroa.0.015, %bb9.lr.ph ], [ %qt.sroa.0.2, %bb12 ]
  %start1.sroa.0.013 = phi i64 [ %3, %bb9.lr.ph ], [ %7, %bb12 ]
  %_41 = load ptr, ptr %1, align 8, !noundef !5
  %_40 = getelementptr inbounds nuw [4 x i8], ptr %_41, i64 %start1.sroa.0.013
  %_39 = load i32, ptr %_40, align 4, !noundef !5
  %v = zext i32 %_39 to i64
  %_44 = getelementptr inbounds nuw [4 x i8], ptr %_5, i64 %v
  %_43 = load i32, ptr %_44, align 4, !noundef !5
  %5 = icmp eq i32 %_43, -1
  br i1 %5, label %bb10, label %bb12

bb10:                                             ; preds = %bb9
  store i32 %4, ptr %_44, align 4
  %_45 = getelementptr inbounds nuw [4 x i8], ptr %_8, i64 %qt.sroa.0.114
  store i32 %_39, ptr %_45, align 4
  %6 = add i64 %qt.sroa.0.114, 1
  br label %bb12

bb12:                                             ; preds = %bb9, %bb10
  %qt.sroa.0.2 = phi i64 [ %6, %bb10 ], [ %qt.sroa.0.114, %bb9 ]
  %7 = add nuw nsw i64 %start1.sroa.0.013, 1
  %exitcond.not = icmp eq i64 %7, %end
  br i1 %exitcond.not, label %bb6.loopexit, label %bb9
}

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 3683166379824381581}
!5 = !{}
