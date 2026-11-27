; ModuleID = '05_static_globals_and_slices.10fe8a88af8231cb-cgu.0'
source_filename = "05_static_globals_and_slices.10fe8a88af8231cb-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_216b5aca98fdf70e80bac0db88a04971 = private unnamed_addr constant [5 x i8] c"gamma", align 1, !guid !0
@_RNvCs1ssxgBh8Oud_28_05_static_globals_and_slices7COUNTER.0 = internal unnamed_addr global i32 100, align 4, !guid !1
@_RNvCs1ssxgBh8Oud_28_05_static_globals_and_slices7WEIGHTS = internal constant [16 x i8] c"\03\00\00\00\05\00\00\00\07\00\00\00\0B\00\00\00", align 4, !guid !2
@alloc_21bd3b2e578712160ffcb314c9e6b7f0 = private unnamed_addr constant [7 x i8] c"sub_sum", align 1, !guid !3
@alloc_91ccf070497d813b601d208d60979e10 = private unnamed_addr constant [5 x i8] c"name2", align 1, !guid !4
@alloc_8827da0b8547ff603d55b67d07b8c6c4 = private unnamed_addr constant [7 x i8] c"counter", align 1, !guid !5

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !10 {
start:
  %sum = tail call noundef i32 @slice_sum([2 x i64] [i64 ptrtoint (ptr getelementptr inbounds nuw (i32, ptr @_RNvCs1ssxgBh8Oud_28_05_static_globals_and_slices7WEIGHTS, i64 1) to i64), i64 3]) #3
  %0 = load i32, ptr @_RNvCs1ssxgBh8Oud_28_05_static_globals_and_slices7COUNTER.0, align 4, !noundef !11
  %1 = add i32 %0, %sum
  store i32 %1, ptr @_RNvCs1ssxgBh8Oud_28_05_static_globals_and_slices7COUNTER.0, align 4
  tail call void @trace_i32(ptr noundef nonnull @alloc_21bd3b2e578712160ffcb314c9e6b7f0, i64 noundef 7, i32 noundef %sum) #3
  tail call void @trace_str(ptr noundef nonnull @alloc_91ccf070497d813b601d208d60979e10, i64 noundef 5, ptr noundef nonnull @alloc_216b5aca98fdf70e80bac0db88a04971, i64 noundef 5) #3
  tail call void @trace_i32(ptr noundef nonnull @alloc_8827da0b8547ff603d55b67d07b8c6c4, i64 noundef 7, i32 noundef %1) #3
  ret i32 %1
}

; Function Attrs: nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: write, target_mem: none) uwtable
define noundef i32 @slice_sum([2 x i64] %0) unnamed_addr #1 !guid !12 {
start:
  %.fca.0.extract = extractvalue [2 x i64] %0, 0
  %.fca.1.extract = extractvalue [2 x i64] %0, 1
  %1 = inttoptr i64 %.fca.0.extract to ptr
  %2 = icmp ne i64 %.fca.0.extract, 0
  tail call void @llvm.assume(i1 %2)
  %_36.not = icmp eq i64 %.fca.1.extract, 0
  br i1 %_36.not, label %bb4, label %bb3

bb4:                                              ; preds = %bb3, %start
  %acc.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %4, %bb3 ]
  ret i32 %acc.sroa.0.0.lcssa

bb3:                                              ; preds = %start, %bb3
  %i.sroa.0.08 = phi i64 [ %5, %bb3 ], [ 0, %start ]
  %acc.sroa.0.07 = phi i32 [ %4, %bb3 ], [ 0, %start ]
  %3 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %i.sroa.0.08
  %_6 = load i32, ptr %3, align 4, !noundef !11
  %4 = add i32 %_6, %acc.sroa.0.07
  %5 = add nuw i64 %i.sroa.0.08, 1
  %exitcond.not = icmp eq i64 %5, %.fca.1.extract
  br i1 %exitcond.not, label %bb4, label %bb3
}

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_str(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #2

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: write, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #3 = { nounwind }

!llvm.module.flags = !{!6, !7, !8}
!llvm.ident = !{!9}

!0 = !{i64 8497912528247044289}
!1 = !{i64 6077237203383781681}
!2 = !{i64 -8499961223758738305}
!3 = !{i64 8742824061576877833}
!4 = !{i64 -59723311438920657}
!5 = !{i64 1616119259428535709}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"uwtable", i32 2}
!8 = !{i32 7, !"frame-pointer", i32 1}
!9 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!10 = !{i64 -2624081020897602054}
!11 = !{}
!12 = !{i64 -2904395791300334197}
