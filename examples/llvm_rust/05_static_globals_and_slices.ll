; ModuleID = '05_static_globals_and_slices.b999d9861903b344-cgu.0'
source_filename = "05_static_globals_and_slices.b999d9861903b344-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices7COUNTER.0 = internal unnamed_addr global i32 100, align 4
@_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices7WEIGHTS = internal constant [16 x i8] c"\03\00\00\00\05\00\00\00\07\00\00\00\0B\00\00\00", align 4
@alloc_216b5aca98fdf70e80bac0db88a04971 = private unnamed_addr constant [5 x i8] c"gamma", align 1
@alloc_21bd3b2e578712160ffcb314c9e6b7f0 = private unnamed_addr constant [7 x i8] c"sub_sum", align 1
@alloc_91ccf070497d813b601d208d60979e10 = private unnamed_addr constant [5 x i8] c"name2", align 1
@alloc_8827da0b8547ff603d55b67d07b8c6c4 = private unnamed_addr constant [7 x i8] c"counter", align 1

; 05_static_globals_and_slices::slice_sum
; Function Attrs: nofree noinline norecurse nosync nounwind memory(argmem: read)
define dso_local noundef i32 @_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices9slice_sum(ptr noalias nofree noundef nonnull readonly align 4 captures(address) %s.0, i64 noundef range(i64 0, 2305843009213693952) %s.1) unnamed_addr #0 {
start:
  %_172 = icmp eq i64 %s.1, 0
  br i1 %_172, label %bb2, label %bb3.preheader

bb3.preheader:                                    ; preds = %start
  %0 = add nuw nsw i64 %s.1, 4611686018427387903
  %1 = and i64 %0, 4611686018427387903
  %2 = add nuw nsw i64 %1, 1
  %xtraiter = and i64 %2, 7
  %3 = icmp samesign ult i64 %1, 7
  br i1 %3, label %bb3.epil.preheader, label %bb3.preheader.new

bb3.preheader.new:                                ; preds = %bb3.preheader
  %unroll_iter = and i64 %2, 9223372036854775800
  br label %bb3

bb3:                                              ; preds = %bb3, %bb3.preheader.new
  %acc.sroa.0.04 = phi i32 [ 0, %bb3.preheader.new ], [ %11, %bb3 ]
  %iter.sroa.0.03 = phi ptr [ %s.0, %bb3.preheader.new ], [ %_23.7, %bb3 ]
  %niter = phi i64 [ 0, %bb3.preheader.new ], [ %niter.next.7, %bb3 ]
  %_23 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 4
  %x = load i32, ptr %iter.sroa.0.03, align 4, !noundef !1
  %4 = add i32 %x, %acc.sroa.0.04
  %_23.1 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 8
  %x.1 = load i32, ptr %_23, align 4, !noundef !1
  %5 = add i32 %x.1, %4
  %_23.2 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 12
  %x.2 = load i32, ptr %_23.1, align 4, !noundef !1
  %6 = add i32 %x.2, %5
  %_23.3 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 16
  %x.3 = load i32, ptr %_23.2, align 4, !noundef !1
  %7 = add i32 %x.3, %6
  %_23.4 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 20
  %x.4 = load i32, ptr %_23.3, align 4, !noundef !1
  %8 = add i32 %x.4, %7
  %_23.5 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 24
  %x.5 = load i32, ptr %_23.4, align 4, !noundef !1
  %9 = add i32 %x.5, %8
  %_23.6 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 28
  %x.6 = load i32, ptr %_23.5, align 4, !noundef !1
  %10 = add i32 %x.6, %9
  %_23.7 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03, i64 32
  %x.7 = load i32, ptr %_23.6, align 4, !noundef !1
  %11 = add i32 %x.7, %10
  %niter.next.7 = add i64 %niter, 8
  %niter.ncmp.7 = icmp eq i64 %niter.next.7, %unroll_iter
  br i1 %niter.ncmp.7, label %bb2.loopexit.unr-lcssa, label %bb3

bb2.loopexit.unr-lcssa:                           ; preds = %bb3
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb2, label %bb3.epil.preheader

bb3.epil.preheader:                               ; preds = %bb2.loopexit.unr-lcssa, %bb3.preheader
  %acc.sroa.0.04.epil.init = phi i32 [ 0, %bb3.preheader ], [ %11, %bb2.loopexit.unr-lcssa ]
  %iter.sroa.0.03.epil.init = phi ptr [ %s.0, %bb3.preheader ], [ %_23.7, %bb2.loopexit.unr-lcssa ]
  %lcmp.mod6 = icmp ne i64 %xtraiter, 0
  tail call void @llvm.assume(i1 %lcmp.mod6)
  br label %bb3.epil

bb3.epil:                                         ; preds = %bb3.epil, %bb3.epil.preheader
  %acc.sroa.0.04.epil = phi i32 [ %12, %bb3.epil ], [ %acc.sroa.0.04.epil.init, %bb3.epil.preheader ]
  %iter.sroa.0.03.epil = phi ptr [ %_23.epil, %bb3.epil ], [ %iter.sroa.0.03.epil.init, %bb3.epil.preheader ]
  %epil.iter = phi i64 [ %epil.iter.next, %bb3.epil ], [ 0, %bb3.epil.preheader ]
  %_23.epil = getelementptr inbounds nuw i8, ptr %iter.sroa.0.03.epil, i64 4
  %x.epil = load i32, ptr %iter.sroa.0.03.epil, align 4, !noundef !1
  %12 = add i32 %x.epil, %acc.sroa.0.04.epil
  %epil.iter.next = add i64 %epil.iter, 1
  %epil.iter.cmp.not = icmp eq i64 %epil.iter.next, %xtraiter
  br i1 %epil.iter.cmp.not, label %bb2, label %bb3.epil, !llvm.loop !2

bb2:                                              ; preds = %bb2.loopexit.unr-lcssa, %bb3.epil, %start
  %acc.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %11, %bb2.loopexit.unr-lcssa ], [ %12, %bb3.epil ]
  ret i32 %acc.sroa.0.0.lcssa
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #1 {
start:
; call 05_static_globals_and_slices::slice_sum
  %sum = tail call noundef i32 @_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices9slice_sum(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) getelementptr inbounds nuw (i8, ptr @_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices7WEIGHTS, i64 4), i64 noundef 3) #5
  %0 = load i32, ptr @_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices7COUNTER.0, align 4, !noundef !1
  %1 = add i32 %0, %sum
  store i32 %1, ptr @_RNvCsfVWSp4iJ334_28_05_static_globals_and_slices7COUNTER.0, align 4
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_21bd3b2e578712160ffcb314c9e6b7f0, i32 noundef 7, i32 noundef %sum) #5
; call optrich_host::ffi::trace_str
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_91ccf070497d813b601d208d60979e10, i32 noundef 5, ptr noundef nonnull @alloc_216b5aca98fdf70e80bac0db88a04971, i32 noundef 5) #5
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_8827da0b8547ff603d55b67d07b8c6c4, i32 noundef 7, i32 noundef %1) #5
  ret i32 %1
}

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #2

; optrich_host::ffi::trace_str
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_str(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #4

attributes #0 = { nofree noinline norecurse nosync nounwind memory(argmem: read) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #3 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_str" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #5 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
!2 = distinct !{!2, !3}
!3 = !{!"llvm.loop.unroll.disable"}
