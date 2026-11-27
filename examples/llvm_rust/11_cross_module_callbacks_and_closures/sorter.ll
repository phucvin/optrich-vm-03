; ModuleID = 'sorter.216cb1913bd4d666-cgu.0'
source_filename = "sorter.216cb1913bd4d666-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define void @insertion_sort_by(ptr noundef %arr, i64 noundef %len, ptr nofree noundef nonnull readonly captures(none) %cmp, ptr noundef %ctx) unnamed_addr #0 !guid !4 {
start:
  %key_rec = alloca [8 x i8], align 4
  %_612 = icmp ugt i64 %len, 1
  br i1 %_612, label %bb2.lr.ph, label %bb10

bb2.lr.ph:                                        ; preds = %start
  %0 = getelementptr inbounds nuw i8, ptr %key_rec, i64 4
  br label %bb4.preheader

bb10:                                             ; preds = %bb9, %start
  ret void

bb4.preheader:                                    ; preds = %bb9, %bb2.lr.ph
  %i.sroa.0.013 = phi i64 [ 1, %bb2.lr.ph ], [ %5, %bb9 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %key_rec)
  %_9 = getelementptr inbounds nuw [8 x i8], ptr %arr, i64 %i.sroa.0.013
  %1 = load i32, ptr %_9, align 4, !noundef !5
  %2 = getelementptr inbounds nuw i8, ptr %_9, i64 4
  %3 = load i32, ptr %2, align 4, !noundef !5
  store i32 %1, ptr %key_rec, align 4
  store i32 %3, ptr %0, align 4
  br label %bb4

bb4:                                              ; preds = %bb4.preheader, %bb6
  %j.sroa.0.010 = phi i64 [ %_18, %bb6 ], [ %i.sroa.0.013, %bb4.preheader ]
  %_18 = add i64 %j.sroa.0.010, -1
  %_17 = getelementptr inbounds nuw [8 x i8], ptr %arr, i64 %_18
  %_15 = call noundef i32 %cmp(ptr noundef %ctx, ptr noundef %_17, ptr noundef nonnull %key_rec) #2
  %_14 = icmp sgt i32 %_15, 0
  br i1 %_14, label %bb6, label %bb9

bb9:                                              ; preds = %bb6, %bb4
  %j.sroa.0.0.lcssa.ph = phi i64 [ 0, %bb6 ], [ %j.sroa.0.010, %bb4 ]
  %_27.1.pre = load i32, ptr %0, align 4
  %_27.0.pre = load i32, ptr %key_rec, align 4
  %_28 = getelementptr inbounds nuw [8 x i8], ptr %arr, i64 %j.sroa.0.0.lcssa.ph
  store i32 %_27.0.pre, ptr %_28, align 4
  %4 = getelementptr inbounds nuw i8, ptr %_28, i64 4
  store i32 %_27.1.pre, ptr %4, align 4
  %5 = add nuw i64 %i.sroa.0.013, 1
  call void @llvm.lifetime.end.p0(ptr nonnull %key_rec)
  %exitcond.not = icmp eq i64 %5, %len
  br i1 %exitcond.not, label %bb10, label %bb4.preheader

bb6:                                              ; preds = %bb4
  %_21.0 = load i32, ptr %_17, align 4, !noundef !5
  %6 = getelementptr inbounds nuw i8, ptr %_17, i64 4
  %_21.1 = load i32, ptr %6, align 4, !noundef !5
  %_25 = getelementptr inbounds nuw [8 x i8], ptr %arr, i64 %j.sroa.0.010
  store i32 %_21.0, ptr %_25, align 4
  %7 = getelementptr inbounds nuw i8, ptr %_25, i64 4
  store i32 %_21.1, ptr %7, align 4
  %_12.not = icmp eq i64 %_18, 0
  br i1 %_12.not, label %bb9, label %bb4
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 -4431602370428640838}
!5 = !{}
