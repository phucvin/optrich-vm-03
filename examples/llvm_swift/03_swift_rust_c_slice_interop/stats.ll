; ModuleID = 'stats.1ab5189407eff81c-cgu.0'
source_filename = "stats.1ab5189407eff81c-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_ffbf198e1a70e713c084d7eeba8b0032 = private unnamed_addr constant [14 x i8] c"rust.slice.ptr", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @rust_sum_and_bias(ptr noundef %ptr, i64 noundef %len, i32 noundef %bias) unnamed_addr #0 {
start:
; call stats::trace_handle
  tail call void @_RNvCs2ia6aUeQLj4_5stats12trace_handle(ptr noundef nonnull @alloc_ffbf198e1a70e713c084d7eeba8b0032, i32 noundef 14, ptr noundef %ptr) #3
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %ptr) ]
  %_242 = icmp eq i64 %len, 0
  br i1 %_242, label %bb3, label %bb4.preheader

bb4.preheader:                                    ; preds = %start
  %0 = add i64 %len, 4611686018427387903
  %1 = and i64 %0, 4611686018427387903
  %2 = add nuw nsw i64 %1, 1
  %xtraiter = and i64 %2, 3
  %3 = icmp samesign ult i64 %1, 3
  br i1 %3, label %bb4.epil.preheader, label %bb4.preheader.new

bb4.preheader.new:                                ; preds = %bb4.preheader
  %unroll_iter = and i64 %2, 9223372036854775804
  br label %bb4

bb4:                                              ; preds = %bb4, %bb4.preheader.new
  %sum.sroa.0.04 = phi i32 [ 0, %bb4.preheader.new ], [ %15, %bb4 ]
  %iter.sroa.0.03 = phi ptr [ %ptr, %bb4.preheader.new ], [ %_30.3, %bb4 ]
  %niter = phi i64 [ 0, %bb4.preheader.new ], [ %niter.next.3, %bb4 ]
  %_30 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 4
  %4 = load i32, ptr %iter.sroa.0.03, align 4, !noundef !1
  %5 = add i32 %4, %bias
  store i32 %5, ptr %iter.sroa.0.03, align 4
  %6 = add i32 %5, %sum.sroa.0.04
  %_30.1 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 8
  %7 = load i32, ptr %_30, align 4, !noundef !1
  %8 = add i32 %7, %bias
  store i32 %8, ptr %_30, align 4
  %9 = add i32 %8, %6
  %_30.2 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 12
  %10 = load i32, ptr %_30.1, align 4, !noundef !1
  %11 = add i32 %10, %bias
  store i32 %11, ptr %_30.1, align 4
  %12 = add i32 %11, %9
  %_30.3 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 16
  %13 = load i32, ptr %_30.2, align 4, !noundef !1
  %14 = add i32 %13, %bias
  store i32 %14, ptr %_30.2, align 4
  %15 = add i32 %14, %12
  %niter.next.3 = add i64 %niter, 4
  %niter.ncmp.3 = icmp eq i64 %niter.next.3, %unroll_iter
  br i1 %niter.ncmp.3, label %bb3.loopexit.unr-lcssa, label %bb4

bb3.loopexit.unr-lcssa:                           ; preds = %bb4
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb3, label %bb4.epil.preheader

bb4.epil.preheader:                               ; preds = %bb3.loopexit.unr-lcssa, %bb4.preheader
  %sum.sroa.0.04.epil.init = phi i32 [ 0, %bb4.preheader ], [ %15, %bb3.loopexit.unr-lcssa ]
  %iter.sroa.0.03.epil.init = phi ptr [ %ptr, %bb4.preheader ], [ %_30.3, %bb3.loopexit.unr-lcssa ]
  %lcmp.mod6 = icmp ne i64 %xtraiter, 0
  tail call void @llvm.assume(i1 %lcmp.mod6)
  br label %bb4.epil

bb4.epil:                                         ; preds = %bb4.epil, %bb4.epil.preheader
  %sum.sroa.0.04.epil = phi i32 [ %18, %bb4.epil ], [ %sum.sroa.0.04.epil.init, %bb4.epil.preheader ]
  %iter.sroa.0.03.epil = phi ptr [ %_30.epil, %bb4.epil ], [ %iter.sroa.0.03.epil.init, %bb4.epil.preheader ]
  %epil.iter = phi i64 [ %epil.iter.next, %bb4.epil ], [ 0, %bb4.epil.preheader ]
  %_30.epil = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03.epil, i64 4
  %16 = load i32, ptr %iter.sroa.0.03.epil, align 4, !noundef !1
  %17 = add i32 %16, %bias
  store i32 %17, ptr %iter.sroa.0.03.epil, align 4
  %18 = add i32 %17, %sum.sroa.0.04.epil
  %epil.iter.next = add i64 %epil.iter, 1
  %epil.iter.cmp.not = icmp eq i64 %epil.iter.next, %xtraiter
  br i1 %epil.iter.cmp.not, label %bb3, label %bb4.epil, !llvm.loop !2

bb3:                                              ; preds = %bb3.loopexit.unr-lcssa, %bb4.epil, %start
  %sum.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %15, %bb3.loopexit.unr-lcssa ], [ %18, %bb4.epil ]
  ret i32 %sum.sroa.0.0.lcssa
}

; stats::trace_handle
; Function Attrs: nounwind
declare dso_local void @_RNvCs2ia6aUeQLj4_5stats12trace_handle(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #2

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_handle" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #3 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
!2 = distinct !{!2, !3}
!3 = !{!"llvm.loop.unroll.disable"}
