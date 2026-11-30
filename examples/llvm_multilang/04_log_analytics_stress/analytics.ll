; ModuleID = 'analytics.cbca2a2ee9865606-cgu.0'
source_filename = "analytics.cbca2a2ee9865606-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_dc0abd0ae268541ab80c7e8d938104eb = private unnamed_addr constant [61 x i8] c"examples/llvm_multilang/04_log_analytics_stress/analytics.rs\00", align 1
@alloc_32539715bb268721af40d0d2b3844c7e = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_dc0abd0ae268541ab80c7e8d938104eb, [16 x i8] c"<\00\00\00\00\00\00\00J\00\00\00\12\00\00\00" }>, align 8

; core::slice::sort::unstable::ipnsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: noinline nounwind
define dso_local void @_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable7ipnsortmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.0, i64 noundef range(i64 0, 2305843009213693952) %v.1, ptr noalias nofree noundef nonnull %is_less) unnamed_addr #0 {
start:
  %_4.i = icmp samesign ult i64 %v.1, 2
  br i1 %_4.i, label %bb7, label %bb2.i

bb2.i:                                            ; preds = %start
  %_28.i = getelementptr inbounds nuw i8, ptr %v.0, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !1)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !4)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !6)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !9)
  %_3.i.i = load i32, ptr %_28.i, align 4, !alias.scope !11, !noalias !12, !noundef !13
  %_4.i.i = load i32, ptr %v.0, align 4, !alias.scope !12, !noalias !11, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_10.i20.not = icmp eq i64 %v.1, 2
  br i1 %_0.i.i, label %bb4.i.preheader, label %bb11.i.preheader

bb11.i.preheader:                                 ; preds = %bb2.i
  br i1 %_10.i20.not, label %bb2, label %bb12.i

bb4.i.preheader:                                  ; preds = %bb2.i
  br i1 %_10.i20.not, label %bb2, label %bb5.i

bb12.i:                                           ; preds = %bb11.i.preheader, %bb15.i
  %_4.i.i4 = phi i32 [ %_3.i.i3, %bb15.i ], [ %_3.i.i, %bb11.i.preheader ]
  %run_len.sroa.0.0.i18 = phi i64 [ %0, %bb15.i ], [ 2, %bb11.i.preheader ]
  %_40.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %run_len.sroa.0.0.i18
  %_3.i.i3 = load i32, ptr %_40.i, align 4, !alias.scope !14, !noalias !19, !noundef !13
  %_0.i.i5 = icmp ult i32 %_3.i.i3, %_4.i.i4
  br i1 %_0.i.i5, label %_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit, label %bb15.i

bb15.i:                                           ; preds = %bb12.i
  %0 = add nuw nsw i64 %run_len.sroa.0.0.i18, 1
  %exitcond.not = icmp eq i64 %0, %v.1
  br i1 %exitcond.not, label %bb2, label %bb12.i

bb5.i:                                            ; preds = %bb4.i.preheader, %bb7.i
  %_4.i.i7 = phi i32 [ %_3.i.i6, %bb7.i ], [ %_3.i.i, %bb4.i.preheader ]
  %run_len.sroa.0.1.i21 = phi i64 [ %1, %bb7.i ], [ 2, %bb4.i.preheader ]
  %_34.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %run_len.sroa.0.1.i21
  %_3.i.i6 = load i32, ptr %_34.i, align 4, !alias.scope !22, !noalias !27, !noundef !13
  %_0.i.i8 = icmp ult i32 %_3.i.i6, %_4.i.i7
  br i1 %_0.i.i8, label %bb7.i, label %_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb7.i:                                            ; preds = %bb5.i
  %1 = add nuw nsw i64 %run_len.sroa.0.1.i21, 1
  %exitcond26.not = icmp eq i64 %1, %v.1
  br i1 %exitcond26.not, label %bb2, label %bb5.i

_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb12.i, %bb5.i
  %_0.sroa.0.0.i = phi i64 [ %run_len.sroa.0.1.i21, %bb5.i ], [ %run_len.sroa.0.0.i18, %bb12.i ]
  %_8 = icmp samesign uge i64 %v.1, %_0.sroa.0.0.i
  tail call void @llvm.assume(i1 %_8)
  %_9 = icmp eq i64 %v.1, %_0.sroa.0.0.i
  br i1 %_9, label %bb2, label %bb20

bb2:                                              ; preds = %bb15.i, %bb7.i, %bb4.i.preheader, %bb11.i.preheader, %_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  br i1 %_0.i.i, label %bb3, label %bb7

bb20:                                             ; preds = %_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %_11 = or i64 %v.1, 1
  %2 = tail call range(i64 3, 64) i64 @llvm.ctlz.i64(i64 %_11, i1 true)
  %_34 = trunc nuw nsw i64 %2 to i32
  %_33 = shl nuw nsw i32 %_34, 1
  %limit = xor i32 %_33, 126
; call core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.0, i64 noundef %v.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable_or_null(4) null, i32 noundef %limit, ptr noalias nofree noundef nonnull %is_less) #21
  br label %bb7

bb7.loopexit.unr-lcssa:                           ; preds = %bb6.i
  %3 = and i64 %v.1, 2
  %lcmp.mod.not = icmp eq i64 %3, 0
  br i1 %lcmp.mod.not, label %bb7, label %bb6.i.epil.preheader

bb6.i.epil.preheader:                             ; preds = %bb7.loopexit.unr-lcssa, %bb3
  %i.sroa.0.018.i.epil.init = phi i64 [ 0, %bb3 ], [ %15, %bb7.loopexit.unr-lcssa ]
  %lcmp.mod45 = trunc i64 %_132 to i1
  tail call void @llvm.assume(i1 %lcmp.mod45)
  %4 = xor i64 %i.sroa.0.018.i.epil.init, -1
  %_12.i.epil = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %i.sroa.0.018.i.epil.init
  %_16.i.epil = getelementptr [4 x i8], ptr %_19, i64 %4
  %5 = load i32, ptr %_12.i.epil, align 4, !alias.scope !30, !noalias !33, !noundef !13
  %6 = load i32, ptr %_16.i.epil, align 4, !alias.scope !33, !noalias !30
  store i32 %6, ptr %_12.i.epil, align 4, !alias.scope !30, !noalias !33
  store i32 %5, ptr %_16.i.epil, align 4, !alias.scope !33, !noalias !30
  br label %bb7

bb7:                                              ; preds = %bb6.i.epil.preheader, %bb7.loopexit.unr-lcssa, %start, %bb2, %bb20
  ret void

bb3:                                              ; preds = %bb2
  %_132 = lshr i64 %v.1, 1
  %_19 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %v.1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !30)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !33)
  %7 = icmp eq i64 %_132, 1
  br i1 %7, label %bb6.i.epil.preheader, label %bb3.new

bb3.new:                                          ; preds = %bb3
  %unroll_iter = and i64 %_132, 1152921504606846974
  br label %bb6.i

bb6.i:                                            ; preds = %bb6.i, %bb3.new
  %i.sroa.0.018.i = phi i64 [ 0, %bb3.new ], [ %15, %bb6.i ]
  %niter = phi i64 [ 0, %bb3.new ], [ %niter.next.1, %bb6.i ]
  %8 = xor i64 %i.sroa.0.018.i, -1
  %_12.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %i.sroa.0.018.i
  %_16.i = getelementptr [4 x i8], ptr %_19, i64 %8
  %9 = load i32, ptr %_12.i, align 4, !alias.scope !30, !noalias !33, !noundef !13
  %10 = load i32, ptr %_16.i, align 4, !alias.scope !33, !noalias !30
  store i32 %10, ptr %_12.i, align 4, !alias.scope !30, !noalias !33
  store i32 %9, ptr %_16.i, align 4, !alias.scope !33, !noalias !30
  %11 = xor i64 %i.sroa.0.018.i, -2
  %12 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %i.sroa.0.018.i
  %_12.i.1 = getelementptr inbounds nuw i8, ptr %12, i64 4
  %_16.i.1 = getelementptr [4 x i8], ptr %_19, i64 %11
  %13 = load i32, ptr %_12.i.1, align 4, !alias.scope !30, !noalias !33, !noundef !13
  %14 = load i32, ptr %_16.i.1, align 4, !alias.scope !33, !noalias !30
  store i32 %14, ptr %_12.i.1, align 4, !alias.scope !30, !noalias !33
  store i32 %13, ptr %_16.i.1, align 4, !alias.scope !33, !noalias !30
  %15 = add nuw nsw i64 %i.sroa.0.018.i, 2
  %niter.next.1 = add i64 %niter, 2
  %niter.ncmp.1 = icmp eq i64 %niter.next.1, %unroll_iter
  br i1 %niter.ncmp.1, label %bb7.loopexit.unr-lcssa, label %bb6.i
}

; core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nofree nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none)
define internal fastcc noundef nonnull ptr @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef nonnull %0, ptr noundef nonnull %1, ptr noundef nonnull %2, i64 noundef range(i64 0, 288230376151711744) %n) unnamed_addr #1 {
start:
  %_6 = icmp samesign ugt i64 %n, 7
  br i1 %_6, label %bb1, label %bb6

bb1:                                              ; preds = %start
  %n81 = lshr i64 %n, 3
  %_12 = shl nuw nsw i64 %n81, 2
  %_10 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %_12
  %_14 = mul nuw nsw i64 %n81, 7
  %_13 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %_14
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %3 = tail call fastcc noundef ptr @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef %0, ptr noundef %_10, ptr noundef %_13, i64 noundef %n81) #21
  %_16 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %_12
  %_18 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %_14
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %4 = tail call fastcc noundef ptr @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef %1, ptr noundef %_16, ptr noundef %_18, i64 noundef %n81) #21
  %_20 = getelementptr inbounds nuw [4 x i8], ptr %2, i64 %_12
  %_22 = getelementptr inbounds nuw [4 x i8], ptr %2, i64 %_14
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %5 = tail call fastcc noundef ptr @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef %2, ptr noundef %_20, ptr noundef %_22, i64 noundef %n81) #21
  br label %bb6

bb6:                                              ; preds = %start, %bb1
  %c.sroa.0.0 = phi ptr [ %5, %bb1 ], [ %2, %start ]
  %b.sroa.0.0 = phi ptr [ %4, %bb1 ], [ %1, %start ]
  %a.sroa.0.0 = phi ptr [ %3, %bb1 ], [ %0, %start ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !35)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !38)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !40), !noalias !43
  tail call void @llvm.experimental.noalias.scope.decl(metadata !46), !noalias !43
  %_3.i.i = load i32, ptr %a.sroa.0.0, align 4, !alias.scope !48, !noalias !49, !noundef !13
  %_4.i.i = load i32, ptr %b.sroa.0.0, align 4, !alias.scope !50, !noalias !51, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_4.i.i3 = load i32, ptr %c.sroa.0.0, align 4, !alias.scope !52, !noalias !57, !noundef !13
  %_0.i.i4 = icmp ult i32 %_3.i.i, %_4.i.i3
  %6 = xor i1 %_0.i.i, %_0.i.i4
  %_0.i.i7 = icmp ult i32 %_4.i.i, %_4.i.i3
  %_12.i = xor i1 %_0.i.i, %_0.i.i7
  %c.b.i = select i1 %_12.i, ptr %c.sroa.0.0, ptr %b.sroa.0.0
  %_0.sroa.0.0.i = select i1 %6, ptr %a.sroa.0.0, ptr %c.b.i
  ret ptr %_0.sroa.0.0.i
}

; core::slice::sort::shared::smallsort::insertion_sort_shift_left::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define internal fastcc void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 captures(address) %v.0, i64 noundef range(i64 1, 32) %v.1, i64 noundef range(i64 1, 14) %offset) unnamed_addr #2 {
start:
  %_5 = icmp samesign ugt i64 %offset, %v.1
  br i1 %_5, label %bb2, label %bb3

bb2:                                              ; preds = %start
  tail call void @llvm.trap()
  unreachable

bb3:                                              ; preds = %start
  %v_end = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %v.1
  %_10.not1 = icmp samesign eq i64 %v.1, %offset
  br i1 %_10.not1, label %bb7, label %bb5.preheader

bb5.preheader:                                    ; preds = %bb3
  %0 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %offset
  br label %bb5

bb7:                                              ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit, %bb3
  ret void

bb5:                                              ; preds = %bb5.preheader, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %tail.sroa.0.02 = phi ptr [ %_14, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit ], [ %0, %bb5.preheader ]
  %1 = getelementptr inbounds i8, ptr %tail.sroa.0.02, i64 -4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !60)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !63)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !65)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !68)
  %_3.i.i.i = load i32, ptr %tail.sroa.0.02, align 4, !alias.scope !70, !noalias !71, !noundef !13
  %_4.i.i.i = load i32, ptr %1, align 4, !alias.scope !71, !noalias !70, !noundef !13
  %_0.i.i.i = icmp ult i32 %_3.i.i.i, %_4.i.i.i
  br i1 %_0.i.i.i, label %bb4.i.preheader, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb4.i.preheader:                                  ; preds = %bb5
  store i32 %_4.i.i.i, ptr %tail.sroa.0.02, align 4
  %_17.i1 = icmp eq ptr %v.0, %1
  br i1 %_17.i1, label %bb10.i, label %bb6.i

bb4.i:                                            ; preds = %bb6.i
  store i32 %_4.i.i2.i, ptr %sift.sroa.0.0.i2, align 4
  %_17.i = icmp eq ptr %v.0, %2
  br i1 %_17.i, label %bb10.i, label %bb6.i

bb6.i:                                            ; preds = %bb4.i.preheader, %bb4.i
  %sift.sroa.0.0.i2 = phi ptr [ %2, %bb4.i ], [ %1, %bb4.i.preheader ]
  %2 = getelementptr inbounds i8, ptr %sift.sroa.0.0.i2, i64 -4
  %_4.i.i2.i = load i32, ptr %2, align 4, !alias.scope !72, !noalias !77, !noundef !13
  %_0.i.i3.i = icmp ult i32 %_3.i.i.i, %_4.i.i2.i
  br i1 %_0.i.i3.i, label %bb4.i, label %bb10.i

bb10.i:                                           ; preds = %bb4.i, %bb6.i, %bb4.i.preheader
  %sift.sroa.0.0.i.lcssa = phi ptr [ %v.0, %bb4.i.preheader ], [ %v.0, %bb4.i ], [ %sift.sroa.0.0.i2, %bb6.i ]
  store i32 %_3.i.i.i, ptr %sift.sroa.0.0.i.lcssa, align 4, !noalias !80
  br label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb5, %bb10.i
  %_14 = getelementptr inbounds nuw i8, ptr %tail.sroa.0.02, i64 4
  %_10.not = icmp eq ptr %v_end, %_14
  br i1 %_10.not, label %bb7, label %bb5
}

; core::slice::sort::unstable::heapsort::heapsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nofree noinline norecurse nosync nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define dso_local void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort8heapsortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 captures(none) %v.0, i64 noundef range(i64 0, 2305843009213693952) %v.1, ptr noalias nofree nonnull readnone captures(none) %is_less) unnamed_addr #3 {
start:
  %_54 = lshr i64 %v.1, 1
  %0 = add nuw nsw i64 %_54, %v.1
  %_13.not12 = icmp eq i64 %0, 0
  br i1 %_13.not12, label %bb7, label %bb9

bb7:                                              ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit, %start
  ret void

bb9:                                              ; preds = %start, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %iter.sroa.0.013 = phi i64 [ %_14, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit ], [ %0, %start ]
  %_14 = add nsw i64 %iter.sroa.0.013, -1
  %_9.not = icmp ugt i64 %v.1, %_14
  br i1 %_9.not, label %bb11, label %bb2

bb2:                                              ; preds = %bb9
  %1 = sub nuw nsw i64 %_14, %v.1
  br label %bb14

bb11:                                             ; preds = %bb9
  %_8.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %_14
  %_10.sroa.0.0.copyload.i = load i32, ptr %v.0, align 4, !alias.scope !85
  %2 = load i32, ptr %_8.i, align 4, !alias.scope !85
  store i32 %2, ptr %v.0, align 4, !alias.scope !85
  store i32 %_10.sroa.0.0.copyload.i, ptr %_8.i, align 4, !alias.scope !85
  br label %bb14

bb14:                                             ; preds = %bb11, %bb2
  %sift_idx.sroa.0.0 = phi i64 [ %1, %bb2 ], [ 0, %bb11 ]
  %_12 = tail call i64 @llvm.umin.i64(i64 %_14, i64 %v.1)
  %_4.i = icmp ule i64 %sift_idx.sroa.0.0, %_12
  tail call void @llvm.assume(i1 %_4.i)
  %_9.i8 = shl nuw nsw i64 %sift_idx.sroa.0.0, 1
  %3 = or disjoint i64 %_9.i8, 1
  %_11.not.i9 = icmp samesign ugt i64 %_12, %3
  br i1 %_11.not.i9, label %bb3.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb3.i:                                            ; preds = %bb14, %bb15.i
  %4 = phi i64 [ %6, %bb15.i ], [ %3, %bb14 ]
  %_9.i11 = phi i64 [ %_9.i, %bb15.i ], [ %_9.i8, %bb14 ]
  %node.sroa.0.0.i10 = phi i64 [ %child.sroa.0.0.i, %bb15.i ], [ %sift_idx.sroa.0.0, %bb14 ]
  %_14.i = add nuw nsw i64 %_9.i11, 2
  %_13.i = icmp samesign ugt i64 %_12, %_14.i
  br i1 %_13.i, label %bb4.i, label %bb7.i

bb4.i:                                            ; preds = %bb3.i
  %_20.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %4
  %_23.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %_14.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !88)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !91)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !93)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !96)
  %_3.i.i = load i32, ptr %_20.i, align 4, !alias.scope !98, !noalias !99, !noundef !13
  %_4.i.i = load i32, ptr %_23.i, align 4, !alias.scope !99, !noalias !98, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_16.i = zext i1 %_0.i.i to i64
  %5 = add nuw nsw i64 %4, %_16.i
  br label %bb7.i

bb7.i:                                            ; preds = %bb4.i, %bb3.i
  %child.sroa.0.0.i = phi i64 [ %5, %bb4.i ], [ %4, %bb3.i ]
  %_29.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %node.sroa.0.0.i10
  %_32.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %child.sroa.0.0.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !100)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !103)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !105)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !108)
  %_3.i.i5 = load i32, ptr %_29.i, align 4, !alias.scope !110, !noalias !111, !noundef !13
  %_4.i.i6 = load i32, ptr %_32.i, align 4, !alias.scope !111, !noalias !110, !noundef !13
  %_0.i.i7 = icmp ult i32 %_3.i.i5, %_4.i.i6
  br i1 %_0.i.i7, label %bb15.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb15.i:                                           ; preds = %bb7.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !112)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !115)
  store i32 %_4.i.i6, ptr %_29.i, align 4, !alias.scope !112, !noalias !115
  store i32 %_3.i.i5, ptr %_32.i, align 4, !alias.scope !115, !noalias !112
  %_9.i = shl nuw nsw i64 %child.sroa.0.0.i, 1
  %6 = or disjoint i64 %_9.i, 1
  %_11.not.i = icmp samesign ugt i64 %_12, %6
  br i1 %_11.not.i, label %bb3.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb7.i, %bb15.i, %bb14
  %_13.not = icmp eq i64 %_14, 0
  br i1 %_13.not, label %bb7, label %bb9
}

; core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nounwind
define internal fastcc void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %0, i64 noundef range(i64 0, 2305843009213693952) %1, ptr noalias nofree noundef readonly align 4 captures(address) dereferenceable_or_null(4) %2, i32 noundef range(i32 0, 127) %3, ptr noalias nofree noundef nonnull %is_less) unnamed_addr #4 {
start:
  %stack_array.i = alloca [128 x i8], align 4
  %_590 = icmp samesign ult i64 %1, 33
  br i1 %_590, label %bb3, label %bb5.preheader

bb5.preheader:                                    ; preds = %start
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %bb6, label %bb7

bb5:                                              ; preds = %bb1.backedge
  %5 = icmp eq i32 %87, 0
  br i1 %5, label %bb6, label %bb7

bb3:                                              ; preds = %bb1.backedge, %start
  %v.sroa.15.0.lcssa = phi i64 [ %1, %start ], [ %v.sroa.15.0.be, %bb1.backedge ]
  %v.sroa.0.0.lcssa = phi ptr [ %0, %start ], [ %v.sroa.0.0.be, %bb1.backedge ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !117)
  %_4.i = icmp samesign ult i64 %v.sroa.15.0.lcssa, 2
  br i1 %_4.i, label %bb22, label %bb4.i

bb4.i:                                            ; preds = %bb3
  call void @llvm.lifetime.start.p0(ptr nonnull %stack_array.i), !noalias !117
  %len_div_26.i = lshr i64 %v.sroa.15.0.lcssa, 1
  %no_merge.i = icmp samesign ult i64 %v.sroa.15.0.lcssa, 18
  %v.1.len_div_26.i = select i1 %no_merge.i, i64 %v.sroa.15.0.lcssa, i64 %len_div_26.i
  %_30.i = getelementptr [4 x i8], ptr %v.sroa.0.0.lcssa, i64 %len_div_26.i
  %_31.i = sub nuw nsw i64 %v.sroa.15.0.lcssa, %len_div_26.i
  br label %bb8.i

bb8.i:                                            ; preds = %bb19.i, %bb4.i
  %region.sroa.8.0.i = phi i64 [ %v.1.len_div_26.i, %bb4.i ], [ %_31.i, %bb19.i ]
  %region.sroa.0.0.i = phi ptr [ %v.sroa.0.0.lcssa, %bb4.i ], [ %_30.i, %bb19.i ]
  %_13.i = icmp ugt i64 %region.sroa.8.0.i, 12
  br i1 %_13.i, label %bb9.i, label %bb11.i

bb11.i:                                           ; preds = %bb8.i
  %_18.i = icmp samesign ugt i64 %region.sroa.8.0.i, 8
  br i1 %_18.i, label %bb12.i, label %bb16.i

bb9.i:                                            ; preds = %bb8.i
  %v_b.i.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !120)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !123)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !125)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !128)
  %_3.i.i.i.i.i = load i32, ptr %v_b.i.i.i, align 4, !alias.scope !130, !noalias !133, !noundef !13
  %_4.i.i.i.i.i = load i32, ptr %region.sroa.0.0.i, align 4, !alias.scope !134, !noalias !135, !noundef !13
  %_14.i.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i.i.i, i32 %_4.i.i.i.i.i)
  %6 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i.i, i32 %_4.i.i.i.i.i)
  %v_a.i.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 4
  %v_b.i1.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 40
  tail call void @llvm.experimental.noalias.scope.decl(metadata !136)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !139)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !141)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !144)
  %_3.i.i.i2.i.i = load i32, ptr %v_b.i1.i.i, align 4, !alias.scope !146, !noalias !147, !noundef !13
  %_4.i.i.i3.i.i = load i32, ptr %v_a.i.i.i, align 4, !alias.scope !148, !noalias !149, !noundef !13
  %_14.i4.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i2.i.i, i32 %_4.i.i.i3.i.i)
  %7 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i2.i.i, i32 %_4.i.i.i3.i.i)
  %v_a.i5.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 8
  %v_b.i6.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 36
  tail call void @llvm.experimental.noalias.scope.decl(metadata !150)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !153)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !155)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !158)
  %_3.i.i.i7.i.i = load i32, ptr %v_b.i6.i.i, align 4, !alias.scope !160, !noalias !161, !noundef !13
  %_4.i.i.i8.i.i = load i32, ptr %v_a.i5.i.i, align 4, !alias.scope !162, !noalias !163, !noundef !13
  %_14.i9.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i7.i.i, i32 %_4.i.i.i8.i.i)
  %8 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i7.i.i, i32 %_4.i.i.i8.i.i)
  %v_a.i10.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 12
  %v_b.i11.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 28
  tail call void @llvm.experimental.noalias.scope.decl(metadata !164)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !167)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !169)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !172)
  %_3.i.i.i12.i.i = load i32, ptr %v_b.i11.i.i, align 4, !alias.scope !174, !noalias !175, !noundef !13
  %_4.i.i.i13.i.i = load i32, ptr %v_a.i10.i.i, align 4, !alias.scope !176, !noalias !177, !noundef !13
  %_14.i14.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i12.i.i, i32 %_4.i.i.i13.i.i)
  %9 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i12.i.i, i32 %_4.i.i.i13.i.i)
  %v_a.i15.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 20
  %v_b.i16.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 44
  tail call void @llvm.experimental.noalias.scope.decl(metadata !178)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !181)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !183)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !186)
  %_3.i.i.i17.i.i = load i32, ptr %v_b.i16.i.i, align 4, !alias.scope !188, !noalias !189, !noundef !13
  %_4.i.i.i18.i.i = load i32, ptr %v_a.i15.i.i, align 4, !alias.scope !190, !noalias !191, !noundef !13
  %_14.i19.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i17.i.i, i32 %_4.i.i.i18.i.i)
  %10 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i17.i.i, i32 %_4.i.i.i18.i.i)
  %v_a.i20.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 24
  %v_b.i21.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !192)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !195)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !197)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !200)
  %_3.i.i.i22.i.i = load i32, ptr %v_b.i21.i.i, align 4, !alias.scope !202, !noalias !203, !noundef !13
  %_4.i.i.i23.i.i = load i32, ptr %v_a.i20.i.i, align 4, !alias.scope !204, !noalias !205, !noundef !13
  %_14.i24.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i22.i.i, i32 %_4.i.i.i23.i.i)
  %11 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i22.i.i, i32 %_4.i.i.i23.i.i)
  %_14.i29.i.i = tail call i32 @llvm.umax.i32(i32 %11, i32 %7)
  %12 = tail call i32 @llvm.umin.i32(i32 %11, i32 %7)
  %_14.i34.i.i = tail call i32 @llvm.umax.i32(i32 %9, i32 %8)
  %13 = tail call i32 @llvm.umin.i32(i32 %9, i32 %8)
  %v_a.i35.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 16
  %_4.i.i.i38.i.i = load i32, ptr %v_a.i35.i.i, align 4, !alias.scope !206, !noalias !211, !noundef !13
  %_14.i39.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i19.i.i, i32 %_4.i.i.i38.i.i)
  %14 = tail call i32 @llvm.umin.i32(i32 %_14.i19.i.i, i32 %_4.i.i.i38.i.i)
  %_14.i44.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i9.i.i, i32 %_14.i14.i.i)
  %15 = tail call i32 @llvm.umin.i32(i32 %_14.i9.i.i, i32 %_14.i14.i.i)
  %_14.i49.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i4.i.i, i32 %_14.i24.i.i)
  %16 = tail call i32 @llvm.umin.i32(i32 %_14.i4.i.i, i32 %_14.i24.i.i)
  %_14.i54.i.i = tail call i32 @llvm.umax.i32(i32 %14, i32 %6)
  %17 = tail call i32 @llvm.umin.i32(i32 %14, i32 %6)
  %_14.i59.i.i = tail call i32 @llvm.umax.i32(i32 %13, i32 %12)
  %18 = tail call i32 @llvm.umin.i32(i32 %13, i32 %12)
  %_14.i64.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i29.i.i, i32 %_14.i34.i.i)
  %19 = tail call i32 @llvm.umin.i32(i32 %_14.i29.i.i, i32 %_14.i34.i.i)
  %_14.i69.i.i = tail call i32 @llvm.umax.i32(i32 %16, i32 %15)
  %20 = tail call i32 @llvm.umin.i32(i32 %16, i32 %15)
  %_14.i74.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i49.i.i, i32 %_14.i44.i.i)
  %21 = tail call i32 @llvm.umin.i32(i32 %_14.i49.i.i, i32 %_14.i44.i.i)
  %_14.i79.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i.i.i, i32 %_14.i39.i.i)
  %22 = tail call i32 @llvm.umin.i32(i32 %_14.i.i.i, i32 %_14.i39.i.i)
  %_14.i84.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i64.i.i, i32 %_14.i54.i.i)
  %23 = tail call i32 @llvm.umin.i32(i32 %_14.i64.i.i, i32 %_14.i54.i.i)
  %_14.i89.i.i = tail call i32 @llvm.umax.i32(i32 %21, i32 %10)
  %24 = tail call i32 @llvm.umin.i32(i32 %21, i32 %10)
  %_14.i94.i.i = tail call i32 @llvm.umax.i32(i32 %22, i32 %_14.i69.i.i)
  %25 = tail call i32 @llvm.umin.i32(i32 %22, i32 %_14.i69.i.i)
  %_14.i99.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i79.i.i, i32 %_14.i74.i.i)
  %26 = tail call i32 @llvm.umin.i32(i32 %_14.i79.i.i, i32 %_14.i74.i.i)
  store i32 %_14.i99.i.i, ptr %v_b.i.i.i, align 4, !alias.scope !214
  %_14.i104.i.i = tail call i32 @llvm.umax.i32(i32 %24, i32 %17)
  %27 = tail call i32 @llvm.umin.i32(i32 %24, i32 %17)
  %_14.i109.i.i = tail call i32 @llvm.umax.i32(i32 %25, i32 %19)
  %28 = tail call i32 @llvm.umin.i32(i32 %25, i32 %19)
  %_14.i114.i.i = tail call i32 @llvm.umax.i32(i32 %20, i32 %23)
  %29 = tail call i32 @llvm.umin.i32(i32 %20, i32 %23)
  %_14.i119.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i94.i.i, i32 %_14.i84.i.i)
  %30 = tail call i32 @llvm.umin.i32(i32 %_14.i94.i.i, i32 %_14.i84.i.i)
  %_14.i124.i.i = tail call i32 @llvm.umax.i32(i32 %26, i32 %_14.i89.i.i)
  %31 = tail call i32 @llvm.umin.i32(i32 %26, i32 %_14.i89.i.i)
  %_14.i129.i.i = tail call i32 @llvm.umax.i32(i32 %18, i32 %27)
  %32 = tail call i32 @llvm.umin.i32(i32 %18, i32 %27)
  store i32 %32, ptr %region.sroa.0.0.i, align 4, !alias.scope !214
  %_14.i134.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i104.i.i, i32 %_14.i59.i.i)
  %33 = tail call i32 @llvm.umin.i32(i32 %_14.i104.i.i, i32 %_14.i59.i.i)
  %_14.i139.i.i = tail call i32 @llvm.umax.i32(i32 %31, i32 %30)
  %34 = tail call i32 @llvm.umin.i32(i32 %31, i32 %30)
  %_14.i144.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i109.i.i, i32 %_14.i114.i.i)
  %35 = tail call i32 @llvm.umin.i32(i32 %_14.i109.i.i, i32 %_14.i114.i.i)
  %_14.i149.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i119.i.i, i32 %_14.i124.i.i)
  %36 = tail call i32 @llvm.umin.i32(i32 %_14.i119.i.i, i32 %_14.i124.i.i)
  store i32 %_14.i149.i.i, ptr %v_b.i16.i.i, align 4, !alias.scope !214
  %_14.i154.i.i = tail call i32 @llvm.umax.i32(i32 %28, i32 %_14.i129.i.i)
  %37 = tail call i32 @llvm.umin.i32(i32 %28, i32 %_14.i129.i.i)
  %_14.i159.i.i = tail call i32 @llvm.umax.i32(i32 %29, i32 %33)
  %38 = tail call i32 @llvm.umin.i32(i32 %29, i32 %33)
  %_14.i164.i.i = tail call i32 @llvm.umax.i32(i32 %34, i32 %_14.i134.i.i)
  %39 = tail call i32 @llvm.umin.i32(i32 %34, i32 %_14.i134.i.i)
  %_14.i169.i.i = tail call i32 @llvm.umax.i32(i32 %36, i32 %_14.i139.i.i)
  %40 = tail call i32 @llvm.umin.i32(i32 %36, i32 %_14.i139.i.i)
  store i32 %_14.i169.i.i, ptr %v_b.i1.i.i, align 4, !alias.scope !214
  %_14.i174.i.i = tail call i32 @llvm.umax.i32(i32 %38, i32 %37)
  %41 = tail call i32 @llvm.umin.i32(i32 %38, i32 %37)
  store i32 %41, ptr %v_a.i.i.i, align 4, !alias.scope !214
  %_14.i179.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i159.i.i, i32 %_14.i154.i.i)
  %42 = tail call i32 @llvm.umin.i32(i32 %_14.i159.i.i, i32 %_14.i154.i.i)
  %_14.i184.i.i = tail call i32 @llvm.umax.i32(i32 %35, i32 %39)
  %43 = tail call i32 @llvm.umin.i32(i32 %35, i32 %39)
  %_14.i189.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i144.i.i, i32 %_14.i164.i.i)
  %44 = tail call i32 @llvm.umin.i32(i32 %_14.i144.i.i, i32 %_14.i164.i.i)
  %_14.i194.i.i = tail call i32 @llvm.umax.i32(i32 %42, i32 %_14.i174.i.i)
  %45 = tail call i32 @llvm.umin.i32(i32 %42, i32 %_14.i174.i.i)
  store i32 %45, ptr %v_a.i5.i.i, align 4, !alias.scope !214
  %_14.i199.i.i = tail call i32 @llvm.umax.i32(i32 %43, i32 %_14.i179.i.i)
  %46 = tail call i32 @llvm.umin.i32(i32 %43, i32 %_14.i179.i.i)
  %_14.i204.i.i = tail call i32 @llvm.umax.i32(i32 %_14.i184.i.i, i32 %44)
  %47 = tail call i32 @llvm.umin.i32(i32 %_14.i184.i.i, i32 %44)
  store i32 %_14.i204.i.i, ptr %v_b.i11.i.i, align 4, !alias.scope !214
  %_14.i209.i.i = tail call i32 @llvm.umax.i32(i32 %40, i32 %_14.i189.i.i)
  %48 = tail call i32 @llvm.umin.i32(i32 %40, i32 %_14.i189.i.i)
  store i32 %48, ptr %v_b.i21.i.i, align 4, !alias.scope !214
  store i32 %_14.i209.i.i, ptr %v_b.i6.i.i, align 4, !alias.scope !214
  %_14.i214.i.i = tail call i32 @llvm.umax.i32(i32 %46, i32 %_14.i194.i.i)
  %49 = tail call i32 @llvm.umin.i32(i32 %46, i32 %_14.i194.i.i)
  store i32 %49, ptr %v_a.i10.i.i, align 4, !alias.scope !214
  store i32 %_14.i214.i.i, ptr %v_a.i35.i.i, align 4, !alias.scope !214
  %_14.i219.i.i = tail call i32 @llvm.umax.i32(i32 %47, i32 %_14.i199.i.i)
  %50 = tail call i32 @llvm.umin.i32(i32 %47, i32 %_14.i199.i.i)
  store i32 %50, ptr %v_a.i15.i.i, align 4, !alias.scope !214
  store i32 %_14.i219.i.i, ptr %v_a.i20.i.i, align 4, !alias.scope !214
  br label %bb16.i

bb12.i:                                           ; preds = %bb11.i
  %v_b.i.i7.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 12
  tail call void @llvm.experimental.noalias.scope.decl(metadata !215)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !218)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !220)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !223)
  %_3.i.i.i.i8.i = load i32, ptr %v_b.i.i7.i, align 4, !alias.scope !225, !noalias !228, !noundef !13
  %_4.i.i.i.i9.i = load i32, ptr %region.sroa.0.0.i, align 4, !alias.scope !229, !noalias !230, !noundef !13
  %_14.i.i10.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i.i8.i, i32 %_4.i.i.i.i9.i)
  %51 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i8.i, i32 %_4.i.i.i.i9.i)
  %v_a.i.i11.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 4
  %v_b.i1.i12.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 28
  tail call void @llvm.experimental.noalias.scope.decl(metadata !231)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !234)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !236)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !239)
  %_3.i.i.i2.i13.i = load i32, ptr %v_b.i1.i12.i, align 4, !alias.scope !241, !noalias !242, !noundef !13
  %_4.i.i.i3.i14.i = load i32, ptr %v_a.i.i11.i, align 4, !alias.scope !243, !noalias !244, !noundef !13
  %_14.i4.i15.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i2.i13.i, i32 %_4.i.i.i3.i14.i)
  %52 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i2.i13.i, i32 %_4.i.i.i3.i14.i)
  %v_a.i5.i16.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 8
  %v_b.i6.i17.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 20
  tail call void @llvm.experimental.noalias.scope.decl(metadata !245)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !248)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !250)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !253)
  %_3.i.i.i7.i18.i = load i32, ptr %v_b.i6.i17.i, align 4, !alias.scope !255, !noalias !256, !noundef !13
  %_4.i.i.i8.i19.i = load i32, ptr %v_a.i5.i16.i, align 4, !alias.scope !257, !noalias !258, !noundef !13
  %_14.i9.i20.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i7.i18.i, i32 %_4.i.i.i8.i19.i)
  %53 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i7.i18.i, i32 %_4.i.i.i8.i19.i)
  %v_a.i10.i21.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 16
  %v_b.i11.i22.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !259)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !262)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !264)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !267)
  %_3.i.i.i12.i23.i = load i32, ptr %v_b.i11.i22.i, align 4, !alias.scope !269, !noalias !270, !noundef !13
  %_4.i.i.i13.i24.i = load i32, ptr %v_a.i10.i21.i, align 4, !alias.scope !271, !noalias !272, !noundef !13
  %_14.i14.i25.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i12.i23.i, i32 %_4.i.i.i13.i24.i)
  %54 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i12.i23.i, i32 %_4.i.i.i13.i24.i)
  %_14.i19.i26.i = tail call i32 @llvm.umax.i32(i32 %_14.i4.i15.i, i32 %51)
  %55 = tail call i32 @llvm.umin.i32(i32 %_14.i4.i15.i, i32 %51)
  %_14.i24.i27.i = tail call i32 @llvm.umax.i32(i32 %54, i32 %53)
  %56 = tail call i32 @llvm.umin.i32(i32 %54, i32 %53)
  %_14.i29.i28.i = tail call i32 @llvm.umax.i32(i32 %_14.i14.i25.i, i32 %_14.i.i10.i)
  %57 = tail call i32 @llvm.umin.i32(i32 %_14.i14.i25.i, i32 %_14.i.i10.i)
  %v_b.i31.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 24
  %_3.i.i.i32.i.i = load i32, ptr %v_b.i31.i.i, align 4, !alias.scope !273, !noalias !278, !noundef !13
  %_14.i34.i29.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i32.i.i, i32 %_14.i9.i20.i)
  %58 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i32.i.i, i32 %_14.i9.i20.i)
  %_14.i39.i30.i = tail call i32 @llvm.umax.i32(i32 %56, i32 %55)
  %59 = tail call i32 @llvm.umin.i32(i32 %56, i32 %55)
  %_14.i44.i31.i = tail call i32 @llvm.umax.i32(i32 %57, i32 %52)
  %60 = tail call i32 @llvm.umin.i32(i32 %57, i32 %52)
  %_14.i49.i32.i = tail call i32 @llvm.umax.i32(i32 %58, i32 %_14.i24.i27.i)
  %61 = tail call i32 @llvm.umin.i32(i32 %58, i32 %_14.i24.i27.i)
  %_14.i54.i33.i = tail call i32 @llvm.umax.i32(i32 %_14.i29.i28.i, i32 %_14.i19.i26.i)
  %62 = tail call i32 @llvm.umin.i32(i32 %_14.i29.i28.i, i32 %_14.i19.i26.i)
  %_14.i59.i34.i = tail call i32 @llvm.umax.i32(i32 %61, i32 %60)
  %63 = tail call i32 @llvm.umin.i32(i32 %61, i32 %60)
  %_14.i64.i35.i = tail call i32 @llvm.umax.i32(i32 %_14.i34.i29.i, i32 %_14.i44.i31.i)
  %64 = tail call i32 @llvm.umin.i32(i32 %_14.i34.i29.i, i32 %_14.i44.i31.i)
  %_14.i69.i36.i = tail call i32 @llvm.umax.i32(i32 %62, i32 %_14.i49.i32.i)
  %65 = tail call i32 @llvm.umin.i32(i32 %62, i32 %_14.i49.i32.i)
  %_14.i74.i37.i = tail call i32 @llvm.umax.i32(i32 %63, i32 %59)
  %66 = tail call i32 @llvm.umin.i32(i32 %63, i32 %59)
  store i32 %66, ptr %region.sroa.0.0.i, align 4, !alias.scope !281
  %_14.i79.i38.i = tail call i32 @llvm.umax.i32(i32 %_14.i59.i34.i, i32 %_14.i39.i30.i)
  %67 = tail call i32 @llvm.umin.i32(i32 %_14.i59.i34.i, i32 %_14.i39.i30.i)
  %_14.i84.i39.i = tail call i32 @llvm.umax.i32(i32 %65, i32 %64)
  %68 = tail call i32 @llvm.umin.i32(i32 %65, i32 %64)
  %_14.i89.i40.i = tail call i32 @llvm.umax.i32(i32 %_14.i54.i33.i, i32 %_14.i64.i35.i)
  %69 = tail call i32 @llvm.umin.i32(i32 %_14.i54.i33.i, i32 %_14.i64.i35.i)
  store i32 %_14.i89.i40.i, ptr %v_b.i11.i22.i, align 4, !alias.scope !281
  %_14.i94.i41.i = tail call i32 @llvm.umax.i32(i32 %68, i32 %67)
  %70 = tail call i32 @llvm.umin.i32(i32 %68, i32 %67)
  %_14.i99.i42.i = tail call i32 @llvm.umax.i32(i32 %_14.i84.i39.i, i32 %_14.i79.i38.i)
  %71 = tail call i32 @llvm.umin.i32(i32 %_14.i84.i39.i, i32 %_14.i79.i38.i)
  %_14.i104.i43.i = tail call i32 @llvm.umax.i32(i32 %_14.i69.i36.i, i32 %69)
  %72 = tail call i32 @llvm.umin.i32(i32 %_14.i69.i36.i, i32 %69)
  store i32 %_14.i104.i43.i, ptr %v_b.i1.i12.i, align 4, !alias.scope !281
  %_14.i109.i44.i = tail call i32 @llvm.umax.i32(i32 %70, i32 %_14.i74.i37.i)
  %73 = tail call i32 @llvm.umin.i32(i32 %70, i32 %_14.i74.i37.i)
  store i32 %73, ptr %v_a.i.i11.i, align 4, !alias.scope !281
  store i32 %_14.i109.i44.i, ptr %v_a.i5.i16.i, align 4, !alias.scope !281
  %_14.i114.i45.i = tail call i32 @llvm.umax.i32(i32 %71, i32 %_14.i94.i41.i)
  %74 = tail call i32 @llvm.umin.i32(i32 %71, i32 %_14.i94.i41.i)
  store i32 %74, ptr %v_b.i.i7.i, align 4, !alias.scope !281
  store i32 %_14.i114.i45.i, ptr %v_a.i10.i21.i, align 4, !alias.scope !281
  %_14.i119.i46.i = tail call i32 @llvm.umax.i32(i32 %72, i32 %_14.i99.i42.i)
  %75 = tail call i32 @llvm.umin.i32(i32 %72, i32 %_14.i99.i42.i)
  store i32 %75, ptr %v_b.i6.i17.i, align 4, !alias.scope !281
  store i32 %_14.i119.i46.i, ptr %v_b.i31.i.i, align 4, !alias.scope !281
  br label %bb16.i

bb16.i:                                           ; preds = %bb12.i, %bb9.i, %bb11.i
  %presorted_len.sroa.0.0.i = phi i64 [ 13, %bb9.i ], [ 9, %bb12.i ], [ 1, %bb11.i ]
  %_5.i.i = icmp samesign ugt i64 %presorted_len.sroa.0.0.i, %region.sroa.8.0.i
  br i1 %_5.i.i, label %bb2.i.i, label %bb3.i.i

bb2.i.i:                                          ; preds = %bb16.i
  tail call void @llvm.trap()
  unreachable

bb3.i.i:                                          ; preds = %bb16.i
  %v_end.i.i = getelementptr inbounds nuw [4 x i8], ptr %region.sroa.0.0.i, i64 %region.sroa.8.0.i
  %_10.not1.i.i = icmp samesign eq i64 %region.sroa.8.0.i, %presorted_len.sroa.0.0.i
  br i1 %_10.not1.i.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb5.preheader.i.i

bb5.preheader.i.i:                                ; preds = %bb3.i.i
  %76 = getelementptr inbounds nuw [4 x i8], ptr %region.sroa.0.0.i, i64 %presorted_len.sroa.0.0.i
  br label %bb5.i.i

bb5.i.i:                                          ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i, %bb5.preheader.i.i
  %tail.sroa.0.02.i.i = phi ptr [ %_14.i.i, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i ], [ %76, %bb5.preheader.i.i ]
  %77 = getelementptr inbounds i8, ptr %tail.sroa.0.02.i.i, i64 -4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !282)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !285)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !287)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !290)
  %_3.i.i.i.i47.i = load i32, ptr %tail.sroa.0.02.i.i, align 4, !alias.scope !292, !noalias !295, !noundef !13
  %_4.i.i.i.i48.i = load i32, ptr %77, align 4, !alias.scope !296, !noalias !297, !noundef !13
  %_0.i.i.i.i.i = icmp ult i32 %_3.i.i.i.i47.i, %_4.i.i.i.i48.i
  br i1 %_0.i.i.i.i.i, label %bb4.i.i.i.preheader, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i

bb4.i.i.i.preheader:                              ; preds = %bb5.i.i
  store i32 %_4.i.i.i.i48.i, ptr %tail.sroa.0.02.i.i, align 4, !alias.scope !298
  %_17.i.i.i136 = icmp eq ptr %region.sroa.0.0.i, %77
  br i1 %_17.i.i.i136, label %bb10.i.i.i, label %bb6.i.i.i

bb4.i.i.i:                                        ; preds = %bb6.i.i.i
  store i32 %_4.i.i2.i.i.i, ptr %sift.sroa.0.0.i.i.i137, align 4, !alias.scope !298
  %_17.i.i.i = icmp eq ptr %region.sroa.0.0.i, %78
  br i1 %_17.i.i.i, label %bb10.i.i.i, label %bb6.i.i.i

bb6.i.i.i:                                        ; preds = %bb4.i.i.i.preheader, %bb4.i.i.i
  %sift.sroa.0.0.i.i.i137 = phi ptr [ %78, %bb4.i.i.i ], [ %77, %bb4.i.i.i.preheader ]
  %78 = getelementptr inbounds i8, ptr %sift.sroa.0.0.i.i.i137, i64 -4
  %_4.i.i2.i.i.i = load i32, ptr %78, align 4, !alias.scope !299, !noalias !304, !noundef !13
  %_0.i.i3.i.i.i = icmp ult i32 %_3.i.i.i.i47.i, %_4.i.i2.i.i.i
  br i1 %_0.i.i3.i.i.i, label %bb4.i.i.i, label %bb10.i.i.i

bb10.i.i.i:                                       ; preds = %bb4.i.i.i, %bb6.i.i.i, %bb4.i.i.i.preheader
  %sift.sroa.0.0.i.lcssa.i.i = phi ptr [ %region.sroa.0.0.i, %bb4.i.i.i.preheader ], [ %region.sroa.0.0.i, %bb4.i.i.i ], [ %sift.sroa.0.0.i.i.i137, %bb6.i.i.i ]
  store i32 %_3.i.i.i.i47.i, ptr %sift.sroa.0.0.i.lcssa.i.i, align 4, !alias.scope !298, !noalias !307
  br label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i: ; preds = %bb10.i.i.i, %bb5.i.i
  %_14.i.i = getelementptr inbounds nuw i8, ptr %tail.sroa.0.02.i.i, i64 4
  %_10.not.i.i = icmp eq ptr %v_end.i.i, %_14.i.i
  br i1 %_10.not.i.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb5.i.i

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i: ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i, %bb3.i.i
  br i1 %no_merge.i, label %bb24.sink.split.i, label %bb19.i

bb19.i:                                           ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  %_25.not.i = icmp eq ptr %region.sroa.0.0.i, %v.sroa.0.0.lcssa
  br i1 %_25.not.i, label %bb8.i, label %bb33.i

bb33.i:                                           ; preds = %bb19.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !312)
  %_9.i.i = add nsw i64 %v.sroa.15.0.lcssa, -1
  %79 = getelementptr inbounds nuw [4 x i8], ptr %stack_array.i, i64 %_9.i.i
  %80 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.0.lcssa, i64 %_9.i.i
  %81 = getelementptr i8, ptr %_30.i, i64 -4
  br label %bb17.i.i

bb15.i.i:                                         ; preds = %bb17.i.i
  %left_end.i.i = getelementptr i8, ptr %_14.i.i49.i, i64 4
  %right_end.i.i = getelementptr i8, ptr %_12.i.i.i, i64 4
  %_37.i.i = and i64 %v.sroa.15.0.lcssa, 1
  %_20.i.i = icmp eq i64 %_37.i.i, 0
  br i1 %_20.i.i, label %bb8.i.i, label %bb4.i.i

bb4.i.i:                                          ; preds = %bb15.i.i
  %left_nonempty.i.i = icmp ult ptr %_14.i16.i.i, %left_end.i.i
  %left.sroa.0.0.right.sroa.0.0.i.i = select i1 %left_nonempty.i.i, ptr %_14.i16.i.i, ptr %_12.i15.i.i
  %82 = load i32, ptr %left.sroa.0.0.right.sroa.0.0.i.i, align 4, !alias.scope !315
  store i32 %82, ptr %_16.i.i.i, align 4, !noalias !315
  %_25.i.i = zext i1 %left_nonempty.i.i to i64
  %_24.i.i = getelementptr inbounds nuw [4 x i8], ptr %_14.i16.i.i, i64 %_25.i.i
  %_28.i.i = xor i1 %left_nonempty.i.i, true
  %_27.i.i = zext i1 %_28.i.i to i64
  %_26.i.i = getelementptr inbounds nuw [4 x i8], ptr %_12.i15.i.i, i64 %_27.i.i
  br label %bb8.i.i

bb8.i.i:                                          ; preds = %bb4.i.i, %bb15.i.i
  %right.sroa.0.1.i.i = phi ptr [ %_12.i15.i.i, %bb15.i.i ], [ %_26.i.i, %bb4.i.i ]
  %left.sroa.0.1.i.i = phi ptr [ %_14.i16.i.i, %bb15.i.i ], [ %_24.i.i, %bb4.i.i ]
  %_29.i.i = icmp ne ptr %left_end.i.i, %left.sroa.0.1.i.i
  %_30.i.i = icmp ne ptr %right_end.i.i, %right.sroa.0.1.i.i
  %or.cond.i.i = select i1 %_29.i.i, i1 true, i1 %_30.i.i, !prof !316
  br i1 %or.cond.i.i, label %bb12.i.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, !prof !316

bb12.i.i:                                         ; preds = %bb8.i.i
; call core::slice::sort::shared::smallsort::panic_on_ord_violation
  tail call void @_RNvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort22panic_on_ord_violation() #22, !noalias !312
  unreachable

bb17.i.i:                                         ; preds = %bb17.i.i, %bb33.i
  %dst.sroa.0.027.i.i = phi ptr [ %_16.i.i.i, %bb17.i.i ], [ %stack_array.i, %bb33.i ]
  %left.sroa.0.026.i.i = phi ptr [ %_14.i16.i.i, %bb17.i.i ], [ %v.sroa.0.0.lcssa, %bb33.i ]
  %right.sroa.0.025.i.i = phi ptr [ %_12.i15.i.i, %bb17.i.i ], [ %_30.i, %bb33.i ]
  %left_rev.sroa.0.024.i.i = phi ptr [ %_14.i.i49.i, %bb17.i.i ], [ %81, %bb33.i ]
  %right_rev.sroa.0.023.i.i = phi ptr [ %_12.i.i.i, %bb17.i.i ], [ %80, %bb33.i ]
  %dst_rev.sroa.0.022.i.i = phi ptr [ %85, %bb17.i.i ], [ %79, %bb33.i ]
  %iter.sroa.0.021.i.i = phi i64 [ %_34.i.i, %bb17.i.i ], [ 0, %bb33.i ]
  %_34.i.i = add nuw nsw i64 %iter.sroa.0.021.i.i, 1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !317)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !320)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !322), !noalias !325
  tail call void @llvm.experimental.noalias.scope.decl(metadata !328), !noalias !325
  %_3.i.i.i.i = load i32, ptr %right.sroa.0.025.i.i, align 4, !alias.scope !330, !noalias !331, !noundef !13
  %_4.i.i.i.i = load i32, ptr %left.sroa.0.026.i.i, align 4, !alias.scope !332, !noalias !333, !noundef !13
  %_0.i.i.i.i = icmp ult i32 %_3.i.i.i.i, %_4.i.i.i.i
  %is_l.i14.i.i = xor i1 %_0.i.i.i.i, true
  %83 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i, i32 %_4.i.i.i.i)
  store i32 %83, ptr %dst.sroa.0.027.i.i, align 4, !noalias !334
  %_13.i.i.i = zext i1 %_0.i.i.i.i to i64
  %_12.i15.i.i = getelementptr inbounds nuw [4 x i8], ptr %right.sroa.0.025.i.i, i64 %_13.i.i.i
  %_15.i.i.i = zext i1 %is_l.i14.i.i to i64
  %_14.i16.i.i = getelementptr inbounds nuw [4 x i8], ptr %left.sroa.0.026.i.i, i64 %_15.i.i.i
  %_16.i.i.i = getelementptr inbounds nuw i8, ptr %dst.sroa.0.027.i.i, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !336)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !339)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !341), !noalias !344
  tail call void @llvm.experimental.noalias.scope.decl(metadata !347), !noalias !344
  %_3.i.i17.i.i = load i32, ptr %right_rev.sroa.0.023.i.i, align 4, !alias.scope !349, !noalias !350, !noundef !13
  %_4.i.i18.i.i = load i32, ptr %left_rev.sroa.0.024.i.i, align 4, !alias.scope !351, !noalias !352, !noundef !13
  %_0.i.i19.i.i = icmp ult i32 %_3.i.i17.i.i, %_4.i.i18.i.i
  %is_l.i.i.i = xor i1 %_0.i.i19.i.i, true
  %84 = tail call i32 @llvm.umax.i32(i32 %_3.i.i17.i.i, i32 %_4.i.i18.i.i)
  store i32 %84, ptr %dst_rev.sroa.0.022.i.i, align 4, !noalias !353
  %_13.neg.i.i.i = sext i1 %is_l.i.i.i to i64
  %_12.i.i.i = getelementptr [4 x i8], ptr %right_rev.sroa.0.023.i.i, i64 %_13.neg.i.i.i
  %_15.neg.i.i.i = sext i1 %_0.i.i19.i.i to i64
  %_14.i.i49.i = getelementptr [4 x i8], ptr %left_rev.sroa.0.024.i.i, i64 %_15.neg.i.i.i
  %85 = getelementptr inbounds i8, ptr %dst_rev.sroa.0.022.i.i, i64 -4
  %exitcond.not.i.i = icmp eq i64 %_34.i.i, %len_div_26.i
  br i1 %exitcond.not.i.i, label %bb15.i.i, label %bb17.i.i

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i: ; preds = %bb8.i.i
  %86 = shl nuw nsw i64 %v.sroa.15.0.lcssa, 2
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 4 %v.sroa.0.0.lcssa, ptr nonnull align 4 %stack_array.i, i64 %86, i1 false)
  br label %bb24.sink.split.i

bb24.sink.split.i:                                ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  call void @llvm.lifetime.end.p0(ptr nonnull %stack_array.i), !noalias !117
  br label %bb22

bb6:                                              ; preds = %bb5, %bb5.preheader
  %v.sroa.0.094.lcssa = phi ptr [ %0, %bb5.preheader ], [ %v.sroa.0.0.be, %bb5 ]
  %v.sroa.15.093.lcssa = phi i64 [ %1, %bb5.preheader ], [ %v.sroa.15.0.be, %bb5 ]
; call core::slice::sort::unstable::heapsort::heapsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable8heapsort8heapsortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.sroa.0.094.lcssa, i64 noundef %v.sroa.15.093.lcssa, ptr noalias nofree nonnull poison) #21
  br label %bb22

bb7:                                              ; preds = %bb5.preheader, %bb5
  %limit.sroa.0.091134 = phi i32 [ %87, %bb5 ], [ %3, %bb5.preheader ]
  %ancestor_pivot.sroa.0.092133 = phi ptr [ %ancestor_pivot.sroa.0.0.be, %bb5 ], [ %2, %bb5.preheader ]
  %v.sroa.15.093132 = phi i64 [ %v.sroa.15.0.be, %bb5 ], [ %1, %bb5.preheader ]
  %v.sroa.0.094131 = phi ptr [ %v.sroa.0.0.be, %bb5 ], [ %0, %bb5.preheader ]
  %87 = add nsw i32 %limit.sroa.0.091134, -1
  %len_div_82.i = lshr i64 %v.sroa.15.093132, 3
  %b.idx.i = shl nuw nsw i64 %len_div_82.i, 4
  %b.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 %b.idx.i
  %c.idx.i = mul nuw nsw i64 %len_div_82.i, 28
  %c.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 %c.idx.i
  %_12.i = icmp samesign ult i64 %v.sroa.15.093132, 64
  br i1 %_12.i, label %bb3.i, label %bb5.i

bb5.i:                                            ; preds = %bb7
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %_17.i = tail call fastcc noundef ptr @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef nonnull readonly align 4 %v.sroa.0.094131, ptr noundef readonly %b.i, ptr noundef readonly %c.i, i64 noundef %len_div_82.i) #21
  br label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb3.i:                                            ; preds = %bb7
  tail call void @llvm.experimental.noalias.scope.decl(metadata !355)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !358)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !360), !noalias !363
  tail call void @llvm.experimental.noalias.scope.decl(metadata !366), !noalias !363
  %_3.i.i.i = load i32, ptr %v.sroa.0.094131, align 4, !alias.scope !368, !noalias !371, !noundef !13
  %_4.i.i.i = load i32, ptr %b.i, align 4, !alias.scope !373, !noalias !374, !noundef !13
  %_0.i.i.i = icmp ult i32 %_3.i.i.i, %_4.i.i.i
  %_4.i.i4.i = load i32, ptr %c.i, align 4, !alias.scope !375, !noalias !380, !noundef !13
  %_0.i.i5.i = icmp ult i32 %_3.i.i.i, %_4.i.i4.i
  %88 = xor i1 %_0.i.i.i, %_0.i.i5.i
  %_0.i.i8.i = icmp ult i32 %_4.i.i.i, %_4.i.i4.i
  %_12.i.i = xor i1 %_0.i.i.i, %_0.i.i8.i
  %c.b.i.i = select i1 %_12.i.i, ptr %c.i, ptr %b.i
  %_0.sroa.0.0.i.i = select i1 %88, ptr %v.sroa.0.094131, ptr %c.b.i.i
  br label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb5.i, %bb3.i
  %_0.sroa.0.0.i.sink.i = phi ptr [ %_0.sroa.0.0.i.i, %bb3.i ], [ %_17.i, %bb5.i ]
  %89 = ptrtoint ptr %_0.sroa.0.0.i.sink.i to i64
  %90 = ptrtoint ptr %v.sroa.0.094131 to i64
  %91 = sub nuw i64 %89, %90
  %index.sroa.0.0.i = lshr exact i64 %91, 2
  %_18.i21 = icmp samesign ugt i64 %v.sroa.15.093132, %index.sroa.0.0.i
  tail call void @llvm.assume(i1 %_18.i21)
  %.not = icmp eq ptr %ancestor_pivot.sroa.0.092133, null
  br i1 %.not, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge, label %bb11

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge: ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %_10.sroa.0.0.copyload.i.i.pre = load i32, ptr %v.sroa.0.094131, align 4, !alias.scope !383
  %_8.i.i.phi.trans.insert = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 %91
  %.pre = load i32, ptr %_8.i.i.phi.trans.insert, align 4, !alias.scope !383
  br label %bb7.i

bb22:                                             ; preds = %bb24.sink.split.i, %bb3, %bb6
  ret void

bb7.i:                                            ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge, %bb11
  %92 = phi i32 [ %.pre, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge ], [ %_4.i.i, %bb11 ]
  %_10.sroa.0.0.copyload.i.i = phi i32 [ %_10.sroa.0.0.copyload.i.i.pre, %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge ], [ %_10.sroa.0.0.copyload.i.i.pre105, %bb11 ]
  %_8.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 %91
  store i32 %92, ptr %v.sroa.0.094131, align 4, !alias.scope !383
  store i32 %_10.sroa.0.0.copyload.i.i, ptr %_8.i.i, align 4, !alias.scope !383
  %_13.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !388)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !391)
  %_9.i.i23 = load i32, ptr %_13.i.i, align 4, !alias.scope !393, !noalias !391, !noundef !13
  %93 = getelementptr [4 x i8], ptr %v.sroa.0.094131, i64 %v.sroa.15.093132
  %unroll_end.i.i = getelementptr i8, ptr %93, i64 -4
  %state.sroa.13.048.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 8
  %_1849.i.i = icmp ult ptr %state.sroa.13.048.i.i, %unroll_end.i.i
  %_4.i.i.i8.pre.pre.i.i = load i32, ptr %v.sroa.0.094131, align 4, !alias.scope !394, !noalias !388
  br i1 %_1849.i.i, label %bb5.i.i29, label %bb12.preheader.i.i

bb12.preheader.i.i:                               ; preds = %bb5.i.i29, %bb7.i
  %state.sroa.0.0.lcssa.i.i = phi ptr [ %_13.i.i, %bb7.i ], [ %_16.i28.i.i, %bb5.i.i29 ]
  %state.sroa.25.0.lcssa.i.i = phi i64 [ 0, %bb7.i ], [ %99, %bb5.i.i29 ]
  %state.sroa.13.0.lcssa.i.i = phi ptr [ %state.sroa.13.048.i.i, %bb7.i ], [ %state.sroa.13.0.i.i, %bb5.i.i29 ]
  %is_done55.i.i = icmp eq ptr %93, %state.sroa.13.0.lcssa.i.i
  br i1 %is_done55.i.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i

bb14.i.i:                                         ; preds = %bb12.preheader.i.i, %bb14.i.i
  %state.sroa.25.158.i.i = phi i64 [ %95, %bb14.i.i ], [ %state.sroa.25.0.lcssa.i.i, %bb12.preheader.i.i ]
  %state.sroa.13.157.i.i = phi ptr [ %_16.i.i.i27, %bb14.i.i ], [ %state.sroa.13.0.lcssa.i.i, %bb12.preheader.i.i ]
  %state.sroa.0.156.i.i = phi ptr [ %state.sroa.13.157.i.i, %bb14.i.i ], [ %state.sroa.0.0.lcssa.i.i, %bb12.preheader.i.i ]
  %_3.i.i.i.i.i24 = load i32, ptr %state.sroa.13.157.i.i, align 4, !alias.scope !395, !noalias !400, !noundef !13
  %_0.i.i.i.i.i25 = icmp ult i32 %_3.i.i.i.i.i24, %_4.i.i.i8.pre.pre.i.i
  %left.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i, i64 %state.sroa.25.158.i.i
  %94 = load i32, ptr %left.i.i.i, align 4, !alias.scope !393, !noalias !406
  store i32 %94, ptr %state.sroa.0.156.i.i, align 4, !alias.scope !393, !noalias !406
  store i32 %_3.i.i.i.i.i24, ptr %left.i.i.i, align 4, !alias.scope !393, !noalias !406
  %_15.i.i.i26 = zext i1 %_0.i.i.i.i.i25 to i64
  %95 = add i64 %state.sroa.25.158.i.i, %_15.i.i.i26
  %_16.i.i.i27 = getelementptr inbounds nuw i8, ptr %state.sroa.13.157.i.i, i64 4
  %is_done.i.i = icmp eq ptr %93, %_16.i.i.i27
  br i1 %is_done.i.i, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i

bb5.i.i29:                                        ; preds = %bb7.i, %bb5.i.i29
  %state.sroa.13.052.i.i = phi ptr [ %state.sroa.13.0.i.i, %bb5.i.i29 ], [ %state.sroa.13.048.i.i, %bb7.i ]
  %state.sroa.25.051.i.i = phi i64 [ %99, %bb5.i.i29 ], [ 0, %bb7.i ]
  %state.sroa.0.050.i.i = phi ptr [ %_16.i28.i.i, %bb5.i.i29 ], [ %_13.i.i, %bb7.i ]
  %_3.i.i.i19.i.i = load i32, ptr %state.sroa.13.052.i.i, align 4, !alias.scope !407, !noalias !412, !noundef !13
  %_0.i.i.i21.i.i = icmp ult i32 %_3.i.i.i19.i.i, %_4.i.i.i8.pre.pre.i.i
  %left.i25.i.i = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i, i64 %state.sroa.25.051.i.i
  %96 = load i32, ptr %left.i25.i.i, align 4, !alias.scope !393, !noalias !418
  store i32 %96, ptr %state.sroa.0.050.i.i, align 4, !alias.scope !393, !noalias !418
  store i32 %_3.i.i.i19.i.i, ptr %left.i25.i.i, align 4, !alias.scope !393, !noalias !418
  %_15.i27.i.i = zext i1 %_0.i.i.i21.i.i to i64
  %97 = add i64 %state.sroa.25.051.i.i, %_15.i27.i.i
  %_16.i28.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.0.050.i.i, i64 8
  %_3.i.i.i31.i.i = load i32, ptr %_16.i28.i.i, align 4, !alias.scope !419, !noalias !424, !noundef !13
  %_0.i.i.i33.i.i = icmp ult i32 %_3.i.i.i31.i.i, %_4.i.i.i8.pre.pre.i.i
  %left.i37.i.i = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i, i64 %97
  %98 = load i32, ptr %left.i37.i.i, align 4, !alias.scope !393, !noalias !430
  store i32 %98, ptr %state.sroa.13.052.i.i, align 4, !alias.scope !393, !noalias !430
  store i32 %_3.i.i.i31.i.i, ptr %left.i37.i.i, align 4, !alias.scope !393, !noalias !430
  %_15.i39.i.i = zext i1 %_0.i.i.i33.i.i to i64
  %99 = add i64 %97, %_15.i39.i.i
  %state.sroa.13.0.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.0.050.i.i, i64 12
  %_18.i.i = icmp ult ptr %state.sroa.13.0.i.i, %unroll_end.i.i
  br i1 %_18.i.i, label %bb5.i.i29, label %bb12.preheader.i.i

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i: ; preds = %bb14.i.i, %bb12.preheader.i.i
  %state.sroa.0.1.lcssa.i.i = phi ptr [ %state.sroa.0.0.lcssa.i.i, %bb12.preheader.i.i ], [ %state.sroa.13.157.i.i, %bb14.i.i ]
  %state.sroa.25.1.lcssa.i.i = phi i64 [ %state.sroa.25.0.lcssa.i.i, %bb12.preheader.i.i ], [ %95, %bb14.i.i ]
  %_0.i.i.i9.i.i = icmp ult i32 %_9.i.i23, %_4.i.i.i8.pre.pre.i.i
  %left.i13.i.i = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i, i64 %state.sroa.25.1.lcssa.i.i
  %100 = load i32, ptr %left.i13.i.i, align 4, !alias.scope !393, !noalias !431
  store i32 %100, ptr %state.sroa.0.1.lcssa.i.i, align 4, !alias.scope !393, !noalias !431
  store i32 %_9.i.i23, ptr %left.i13.i.i, align 4, !alias.scope !393, !noalias !431
  %_15.i15.i.i = zext i1 %_0.i.i.i9.i.i to i64
  %101 = add i64 %state.sroa.25.1.lcssa.i.i, %_15.i15.i.i
  %_15.not.i = icmp ugt i64 %v.sroa.15.093132, %101
  br i1 %_15.not.i, label %_RNvMNtCsdYfpy0cm6B4_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit, label %bb9.i28

bb9.i28:                                          ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  tail call void @llvm.trap()
  unreachable

_RNvMNtCsdYfpy0cm6B4_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit: ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  %_8.i5.i = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.094131, i64 %101
  %_10.sroa.0.0.copyload.i6.i = load i32, ptr %v.sroa.0.094131, align 4, !alias.scope !435
  %102 = load i32, ptr %_8.i5.i, align 4, !alias.scope !435
  store i32 %102, ptr %v.sroa.0.094131, align 4, !alias.scope !435
  store i32 %_10.sroa.0.0.copyload.i6.i, ptr %_8.i5.i, align 4, !alias.scope !435
  %_13.i32 = getelementptr inbounds nuw i8, ptr %_8.i5.i, i64 4
  %103 = xor i64 %101, -1
  %_14.i33 = add i64 %v.sroa.15.093132, %103
; call core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.sroa.0.094131, i64 noundef %101, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable_or_null(4) %ancestor_pivot.sroa.0.092133, i32 noundef %87, ptr noalias nofree noundef nonnull %is_less) #21
  br label %bb1.backedge

bb11:                                             ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %_18 = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 %91
  tail call void @llvm.experimental.noalias.scope.decl(metadata !438)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !441)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !443)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !446)
  %_3.i.i = load i32, ptr %ancestor_pivot.sroa.0.092133, align 4, !alias.scope !448, !noalias !449, !noundef !13
  %_4.i.i = load i32, ptr %_18, align 4, !alias.scope !449, !noalias !448, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_10.sroa.0.0.copyload.i.i.pre105 = load i32, ptr %v.sroa.0.094131, align 4
  br i1 %_0.i.i, label %bb7.i, label %bb7.i41

bb7.i41:                                          ; preds = %bb11
  store i32 %_4.i.i, ptr %v.sroa.0.094131, align 4, !alias.scope !450
  store i32 %_10.sroa.0.0.copyload.i.i.pre105, ptr %_18, align 4, !alias.scope !450
  %_13.i.i44 = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !455)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !458)
  %_9.i.i45 = load i32, ptr %_13.i.i44, align 4, !alias.scope !460, !noalias !458, !noundef !13
  %104 = getelementptr [4 x i8], ptr %v.sroa.0.094131, i64 %v.sroa.15.093132
  %unroll_end.i.i46 = getelementptr i8, ptr %104, i64 -4
  %state.sroa.13.048.i.i47 = getelementptr inbounds nuw i8, ptr %v.sroa.0.094131, i64 8
  %_1849.i.i48 = icmp ult ptr %state.sroa.13.048.i.i47, %unroll_end.i.i46
  %_3.i.i.i.i7.pre.pre.i.i = load i32, ptr %v.sroa.0.094131, align 4, !alias.scope !461, !noalias !455
  br i1 %_1849.i.i48, label %bb5.i.i70, label %bb12.preheader.i.i49

bb12.preheader.i.i49:                             ; preds = %bb5.i.i70, %bb7.i41
  %state.sroa.0.0.lcssa.i.i50 = phi ptr [ %_13.i.i44, %bb7.i41 ], [ %_16.i28.i.i76, %bb5.i.i70 ]
  %state.sroa.25.0.lcssa.i.i51 = phi i64 [ 0, %bb7.i41 ], [ %110, %bb5.i.i70 ]
  %state.sroa.13.0.lcssa.i.i52 = phi ptr [ %state.sroa.13.048.i.i47, %bb7.i41 ], [ %state.sroa.13.0.i.i79, %bb5.i.i70 ]
  %is_done55.i.i53 = icmp eq ptr %104, %state.sroa.13.0.lcssa.i.i52
  br i1 %is_done55.i.i53, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i54

bb14.i.i54:                                       ; preds = %bb12.preheader.i.i49, %bb14.i.i54
  %state.sroa.25.158.i.i55 = phi i64 [ %106, %bb14.i.i54 ], [ %state.sroa.25.0.lcssa.i.i51, %bb12.preheader.i.i49 ]
  %state.sroa.13.157.i.i56 = phi ptr [ %_16.i.i.i60, %bb14.i.i54 ], [ %state.sroa.13.0.lcssa.i.i52, %bb12.preheader.i.i49 ]
  %state.sroa.0.156.i.i57 = phi ptr [ %state.sroa.13.157.i.i56, %bb14.i.i54 ], [ %state.sroa.0.0.lcssa.i.i50, %bb12.preheader.i.i49 ]
  %_4.i.i.i.i.i.i = load i32, ptr %state.sroa.13.157.i.i56, align 4, !alias.scope !462, !noalias !469, !noundef !13
  %_0.i.i.i.i.i.i = icmp uge i32 %_3.i.i.i.i7.pre.pre.i.i, %_4.i.i.i.i.i.i
  %left.i.i.i58 = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i44, i64 %state.sroa.25.158.i.i55
  %105 = load i32, ptr %left.i.i.i58, align 4, !alias.scope !460, !noalias !476
  store i32 %105, ptr %state.sroa.0.156.i.i57, align 4, !alias.scope !460, !noalias !476
  store i32 %_4.i.i.i.i.i.i, ptr %left.i.i.i58, align 4, !alias.scope !460, !noalias !476
  %_15.i.i.i59 = zext i1 %_0.i.i.i.i.i.i to i64
  %106 = add i64 %state.sroa.25.158.i.i55, %_15.i.i.i59
  %_16.i.i.i60 = getelementptr inbounds nuw i8, ptr %state.sroa.13.157.i.i56, i64 4
  %is_done.i.i61 = icmp eq ptr %104, %_16.i.i.i60
  br i1 %is_done.i.i61, label %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i54

bb5.i.i70:                                        ; preds = %bb7.i41, %bb5.i.i70
  %state.sroa.13.052.i.i71 = phi ptr [ %state.sroa.13.0.i.i79, %bb5.i.i70 ], [ %state.sroa.13.048.i.i47, %bb7.i41 ]
  %state.sroa.25.051.i.i72 = phi i64 [ %110, %bb5.i.i70 ], [ 0, %bb7.i41 ]
  %state.sroa.0.050.i.i73 = phi ptr [ %_16.i28.i.i76, %bb5.i.i70 ], [ %_13.i.i44, %bb7.i41 ]
  %_4.i.i.i.i20.i.i = load i32, ptr %state.sroa.13.052.i.i71, align 4, !alias.scope !477, !noalias !484, !noundef !13
  %_0.i.i.i.i21.i.i = icmp uge i32 %_3.i.i.i.i7.pre.pre.i.i, %_4.i.i.i.i20.i.i
  %left.i25.i.i74 = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i44, i64 %state.sroa.25.051.i.i72
  %107 = load i32, ptr %left.i25.i.i74, align 4, !alias.scope !460, !noalias !491
  store i32 %107, ptr %state.sroa.0.050.i.i73, align 4, !alias.scope !460, !noalias !491
  store i32 %_4.i.i.i.i20.i.i, ptr %left.i25.i.i74, align 4, !alias.scope !460, !noalias !491
  %_15.i27.i.i75 = zext i1 %_0.i.i.i.i21.i.i to i64
  %108 = add i64 %state.sroa.25.051.i.i72, %_15.i27.i.i75
  %_16.i28.i.i76 = getelementptr inbounds nuw i8, ptr %state.sroa.0.050.i.i73, i64 8
  %_4.i.i.i.i32.i.i = load i32, ptr %_16.i28.i.i76, align 4, !alias.scope !492, !noalias !499, !noundef !13
  %_0.i.i.i.i33.i.i = icmp uge i32 %_3.i.i.i.i7.pre.pre.i.i, %_4.i.i.i.i32.i.i
  %left.i37.i.i77 = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i44, i64 %108
  %109 = load i32, ptr %left.i37.i.i77, align 4, !alias.scope !460, !noalias !506
  store i32 %109, ptr %state.sroa.13.052.i.i71, align 4, !alias.scope !460, !noalias !506
  store i32 %_4.i.i.i.i32.i.i, ptr %left.i37.i.i77, align 4, !alias.scope !460, !noalias !506
  %_15.i39.i.i78 = zext i1 %_0.i.i.i.i33.i.i to i64
  %110 = add i64 %108, %_15.i39.i.i78
  %state.sroa.13.0.i.i79 = getelementptr inbounds nuw i8, ptr %state.sroa.0.050.i.i73, i64 12
  %_18.i.i80 = icmp ult ptr %state.sroa.13.0.i.i79, %unroll_end.i.i46
  br i1 %_18.i.i80, label %bb5.i.i70, label %bb12.preheader.i.i49

_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i: ; preds = %bb14.i.i54, %bb12.preheader.i.i49
  %state.sroa.0.1.lcssa.i.i62 = phi ptr [ %state.sroa.0.0.lcssa.i.i50, %bb12.preheader.i.i49 ], [ %state.sroa.13.157.i.i56, %bb14.i.i54 ]
  %state.sroa.25.1.lcssa.i.i63 = phi i64 [ %state.sroa.25.0.lcssa.i.i51, %bb12.preheader.i.i49 ], [ %106, %bb14.i.i54 ]
  %_0.i.i.i.i9.i.i = icmp uge i32 %_3.i.i.i.i7.pre.pre.i.i, %_9.i.i45
  %left.i13.i.i64 = getelementptr inbounds nuw [4 x i8], ptr %_13.i.i44, i64 %state.sroa.25.1.lcssa.i.i63
  %111 = load i32, ptr %left.i13.i.i64, align 4, !alias.scope !460, !noalias !507
  store i32 %111, ptr %state.sroa.0.1.lcssa.i.i62, align 4, !alias.scope !460, !noalias !507
  store i32 %_9.i.i45, ptr %left.i13.i.i64, align 4, !alias.scope !460, !noalias !507
  %_15.i15.i.i65 = zext i1 %_0.i.i.i.i9.i.i to i64
  %112 = add i64 %state.sroa.25.1.lcssa.i.i63, %_15.i15.i.i65
  %_15.not.i66 = icmp ugt i64 %v.sroa.15.093132, %112
  br i1 %_15.not.i66, label %bb24, label %bb9.i67

bb9.i67:                                          ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i
  tail call void @llvm.trap()
  unreachable

bb24:                                             ; preds = %_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i
  %_8.i5.i68 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.094131, i64 %112
  %_10.sroa.0.0.copyload.i6.i69 = load i32, ptr %v.sroa.0.094131, align 4, !alias.scope !511
  %113 = load i32, ptr %_8.i5.i68, align 4, !alias.scope !511
  store i32 %113, ptr %v.sroa.0.094131, align 4, !alias.scope !511
  store i32 %_10.sroa.0.0.copyload.i6.i69, ptr %_8.i5.i68, align 4, !alias.scope !511
  %_26 = add nuw nsw i64 %112, 1
  %_45 = sub nuw i64 %v.sroa.15.093132, %_26
  %_49 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.094131, i64 %_26
  br label %bb1.backedge

bb1.backedge:                                     ; preds = %bb24, %_RNvMNtCsdYfpy0cm6B4_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit
  %ancestor_pivot.sroa.0.0.be = phi ptr [ %_8.i5.i, %_RNvMNtCsdYfpy0cm6B4_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit ], [ null, %bb24 ]
  %v.sroa.15.0.be = phi i64 [ %_14.i33, %_RNvMNtCsdYfpy0cm6B4_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit ], [ %_45, %bb24 ]
  %v.sroa.0.0.be = phi ptr [ %_13.i32, %_RNvMNtCsdYfpy0cm6B4_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit ], [ %_49, %bb24 ]
  %_5 = icmp ult i64 %v.sroa.15.0.be, 33
  br i1 %_5, label %bb3, label %bb5
}

; <alloc::raw_vec::RawVec<u32>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %self) unnamed_addr #5 {
start:
  %_5 = load i64, ptr %self, align 8, !range !514, !noundef !13
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i64, i64 } @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef align 8 dereferenceable(16) %self, i64 noundef %_5) #21
  %1 = extractvalue { i64, i64 } %0, 0
  %.not = icmp eq i64 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !515

bb2:                                              ; preds = %start
  %2 = extractvalue { i64, i64 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef %1, i64 %2) #22
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner11finish_growCshuLBvXhsfvS_9analytics(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) initializes((0, 16)) %_0, ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 4, -1) %cap) unnamed_addr #6 {
start:
  %_19.0 = shl i64 %cap, 2
  %_19.1 = icmp ult i64 %cap, 4611686018427387904
  %_24 = icmp ult i64 %_19.0, 9223372036854775805
  %or.cond = and i1 %_19.1, %_24
  br i1 %or.cond, label %bb12, label %bb11, !prof !516

bb11:                                             ; preds = %start
  %0 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store i64 0, ptr %0, align 8
  br label %bb5

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #21
; call __rustc::__rust_alloc
  %1 = tail call noundef align 4 ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_19.0, i64 noundef 4) #21
  br label %bb4

bb12:                                             ; preds = %start
  %_32 = load i64, ptr %self, align 8, !range !514, !noundef !13
  %2 = icmp eq i64 %_32, 0
  br i1 %2, label %bb4.i.i, label %bb15

bb15:                                             ; preds = %bb12
  %_33 = shl nuw i64 %_32, 2
  %3 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %_39 = load ptr, ptr %3, align 8, !nonnull !13, !noundef !13
  %_12.i.i = icmp ule i64 %_33, %_19.0
  tail call void @llvm.assume(i1 %_12.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCsdYfpy0cm6B4_7___rustc14___rust_realloc(ptr noundef nonnull %_39, i64 noundef range(i64 4, 0) %_33, i64 noundef 4, i64 noundef range(i64 0, 9223372036854775805) %_19.0) #21
  br label %bb4

bb4:                                              ; preds = %bb15, %bb4.i.i
  %_0.sroa.0.0.i.i.pn = phi ptr [ %1, %bb4.i.i ], [ %raw_ptr.i.i, %bb15 ]
  %4 = icmp eq ptr %_0.sroa.0.0.i.i.pn, null
  %5 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  %6 = getelementptr inbounds nuw i8, ptr %_0, i64 16
  br i1 %4, label %bb23, label %bb24

bb23:                                             ; preds = %bb4
  store i64 4, ptr %5, align 8
  store i64 %_19.0, ptr %6, align 8
  br label %bb5

bb24:                                             ; preds = %bb4
  store ptr %_0.sroa.0.0.i.i.pn, ptr %5, align 8
  store i64 %_19.0, ptr %6, align 8
  br label %bb5

bb5:                                              ; preds = %bb24, %bb23, %bb11
  %.sink = phi i64 [ 0, %bb24 ], [ 1, %bb23 ], [ 1, %bb11 ]
  store i64 %.sink, ptr %_0, align 8
  ret void
}

; <alloc::raw_vec::RawVecInner>::grow_amortized
; Function Attrs: cold nounwind
define internal fastcc { i64, i64 } @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 0, -9223372036854775808) %len) unnamed_addr #6 {
start:
  %_18 = alloca [24 x i8], align 8
  %_23.0 = add nuw i64 %len, 1
  %_14 = load i64, ptr %self, align 8, !range !514, !noundef !13
  %_12 = shl nuw i64 %_14, 1
  %cap = tail call i64 @llvm.umax.i64(i64 %_12, i64 %_23.0)
  %cap1 = tail call i64 @llvm.umax.i64(i64 %cap, i64 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %_18)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner11finish_growCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef sret([24 x i8]) align 8 captures(none) dereferenceable(24) %_18, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(16) %self, i64 noundef %cap1) #21
  %_35 = load i64, ptr %_18, align 8, !range !517, !noundef !13
  %0 = trunc nuw i64 %_35 to i1
  %1 = getelementptr inbounds nuw i8, ptr %_18, i64 8
  br i1 %0, label %bb18, label %bb19

bb6:                                              ; preds = %bb18, %bb19
  %_0.sroa.5.0 = phi i64 [ undef, %bb19 ], [ %_37.1, %bb18 ]
  %_0.sroa.0.0 = phi i64 [ -1, %bb19 ], [ %_37.0, %bb18 ]
  %2 = insertvalue { i64, i64 } poison, i64 %_0.sroa.0.0, 0
  %3 = insertvalue { i64, i64 } %2, i64 %_0.sroa.5.0, 1
  ret { i64, i64 } %3

bb18:                                             ; preds = %start
  %_37.0 = load i64, ptr %1, align 8, !range !518, !noundef !13
  %4 = getelementptr inbounds nuw i8, ptr %_18, i64 16
  %_37.1 = load i64, ptr %4, align 8
  call void @llvm.lifetime.end.p0(ptr nonnull %_18)
  br label %bb6

bb19:                                             ; preds = %start
  %_36.0 = load ptr, ptr %1, align 8, !nonnull !13, !noundef !13
  call void @llvm.lifetime.end.p0(ptr nonnull %_18)
  %5 = getelementptr inbounds nuw i8, ptr %self, i64 8
  store ptr %_36.0, ptr %5, align 8
  %6 = icmp sgt i64 %cap1, -1
  tail call void @llvm.assume(i1 %6)
  store i64 %cap1, ptr %self, align 8
  br label %bb6
}

; Function Attrs: nounwind
define dso_local void @analyze_logs(ptr nofree noundef readonly captures(address) %records_ptr, i64 noundef %count, ptr nofree noundef writeonly captures(none) %out) unnamed_addr #4 {
start:
  %_82 = alloca [0 x i8], align 1
  %latencies = alloca [24 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %latencies)
  %_24.0.i = shl i64 %count, 2
  %_24.1.i = icmp ult i64 %count, 4611686018427387904
  %_29.i = icmp ult i64 %_24.0.i, 9223372036854775805
  %or.cond.i = and i1 %_24.1.i, %_29.i
  br i1 %or.cond.i, label %bb15.i, label %bb18, !prof !516

bb15.i:                                           ; preds = %start
  %0 = icmp eq i64 %_24.0.i, 0
  br i1 %0, label %bb19, label %_RNvXs1_NtCs1kk4FBGAjRi_5alloc5allocNtB5_6GlobalNtNtCsdYfpy0cm6B4_4core5alloc9Allocator8allocate.exit.i

_RNvXs1_NtCs1kk4FBGAjRi_5alloc5allocNtB5_6GlobalNtNtCsdYfpy0cm6B4_4core5alloc9Allocator8allocate.exit.i: ; preds = %bb15.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #21, !noalias !519
; call __rustc::__rust_alloc
  %1 = tail call noundef align 4 ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_24.0.i, i64 noundef 4) #21, !noalias !519
  %2 = icmp eq ptr %1, null
  br i1 %2, label %bb18, label %bb10.i

bb10.i:                                           ; preds = %_RNvXs1_NtCs1kk4FBGAjRi_5alloc5allocNtB5_6GlobalNtNtCsdYfpy0cm6B4_4core5alloc9Allocator8allocate.exit.i
  %3 = ptrtoint ptr %1 to i64
  br label %bb19

bb18:                                             ; preds = %start, %_RNvXs1_NtCs1kk4FBGAjRi_5alloc5allocNtB5_6GlobalNtNtCsdYfpy0cm6B4_4core5alloc9Allocator8allocate.exit.i
  %_40.sroa.4.0.ph = phi i64 [ 4, %_RNvXs1_NtCs1kk4FBGAjRi_5alloc5allocNtB5_6GlobalNtNtCsdYfpy0cm6B4_4core5alloc9Allocator8allocate.exit.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef %_40.sroa.4.0.ph, i64 %_24.0.i) #22
  unreachable

bb19:                                             ; preds = %bb10.i, %bb15.i
  %_40.sroa.4.0 = phi i64 [ %count, %bb10.i ], [ 0, %bb15.i ]
  %_40.sroa.10.0 = phi i64 [ %3, %bb10.i ], [ 4, %bb15.i ]
  %4 = inttoptr i64 %_40.sroa.10.0 to ptr
  %_43 = icmp samesign ule i64 %count, %_40.sroa.4.0
  tail call void @llvm.assume(i1 %_43)
  store i64 %_40.sroa.4.0, ptr %latencies, align 8
  %5 = getelementptr inbounds nuw i8, ptr %latencies, i64 8
  store ptr %4, ptr %5, align 8
  %6 = getelementptr inbounds nuw i8, ptr %latencies, i64 16
  store i64 0, ptr %6, align 8
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %records_ptr) ]
  %_52.idx = shl nuw nsw i64 %count, 5
  %_52 = getelementptr inbounds nuw i8, ptr %records_ptr, i64 %_52.idx
  %_5921 = icmp eq i64 %count, 0
  br i1 %_5921, label %bb15, label %bb21

bb21:                                             ; preds = %bb19, %bb9
  %_8032 = phi ptr [ %_8033, %bb9 ], [ %4, %bb19 ]
  %_72 = phi i64 [ %_7230, %bb9 ], [ 0, %bb19 ]
  %api_count.sroa.0.026 = phi i32 [ %api_count.sroa.0.1, %bb9 ], [ 0, %bb19 ]
  %err_count.sroa.0.025 = phi i32 [ %spec.select, %bb9 ], [ 0, %bb19 ]
  %total_bytes.sroa.0.024 = phi i64 [ %8, %bb9 ], [ 0, %bb19 ]
  %iter.sroa.0.023 = phi ptr [ %_65, %bb9 ], [ %records_ptr, %bb19 ]
  %path_hash.sroa.0.022 = phi i32 [ %path_hash.sroa.0.1, %bb9 ], [ 0, %bb19 ]
  %_65 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i64 32
  %7 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i64 12
  %_12 = load i32, ptr %7, align 4, !noundef !13
  %_11 = zext i32 %_12 to i64
  %8 = add i64 %total_bytes.sroa.0.024, %_11
  %9 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i64 4
  %_14 = load i32, ptr %9, align 4, !noundef !13
  %_13 = icmp ugt i32 %_14, 499
  %10 = zext i1 %_13 to i32
  %spec.select = add i32 %err_count.sroa.0.025, %10
  %11 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i64 16
  %_16 = load ptr, ptr %11, align 8, !noundef !13
  %12 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i64 24
  %_17 = load i64, ptr %12, align 8, !noundef !13
  %_2.i = icmp samesign ugt i64 %_17, 4
  br i1 %_2.i, label %bb2.i10, label %bb9

bb2.i10:                                          ; preds = %bb21
  %_4.i = load i8, ptr %_16, align 1, !alias.scope !522, !noundef !13
  %13 = icmp eq i8 %_4.i, 47
  br i1 %13, label %bb4.i, label %bb9

bb4.i:                                            ; preds = %bb2.i10
  %14 = getelementptr inbounds nuw i8, ptr %_16, i64 1
  %_6.i = load i8, ptr %14, align 1, !alias.scope !522, !noundef !13
  %15 = icmp eq i8 %_6.i, 97
  br i1 %15, label %bb6.i, label %bb9

bb6.i:                                            ; preds = %bb4.i
  %16 = getelementptr inbounds nuw i8, ptr %_16, i64 2
  %_8.i = load i8, ptr %16, align 1, !alias.scope !522, !noundef !13
  %17 = icmp eq i8 %_8.i, 112
  br i1 %17, label %bb8.i, label %bb9

bb8.i:                                            ; preds = %bb6.i
  %18 = getelementptr inbounds nuw i8, ptr %_16, i64 3
  %_10.i = load i8, ptr %18, align 1, !alias.scope !522, !noundef !13
  %19 = icmp eq i8 %_10.i, 105
  br i1 %19, label %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit, label %bb9

_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit: ; preds = %bb8.i
  %20 = getelementptr inbounds nuw i8, ptr %_16, i64 4
  %_12.i = load i8, ptr %20, align 1, !alias.scope !522, !noundef !13
  %21 = icmp eq i8 %_12.i, 47
  br i1 %21, label %bb7, label %bb9

bb20:                                             ; preds = %bb9
  %_70.pre = load ptr, ptr %5, align 8
  %_83 = icmp ult i64 %_7230, 2
  br i1 %_83, label %bb26, label %bb28, !prof !525

bb9:                                              ; preds = %bb21, %bb2.i10, %bb4.i, %bb6.i, %bb8.i, %bb25, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit
  %_8033 = phi ptr [ %_80, %bb25 ], [ %_8032, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %_8032, %bb8.i ], [ %_8032, %bb6.i ], [ %_8032, %bb4.i ], [ %_8032, %bb2.i10 ], [ %_8032, %bb21 ]
  %_7230 = phi i64 [ %24, %bb25 ], [ %_72, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %_72, %bb8.i ], [ %_72, %bb6.i ], [ %_72, %bb4.i ], [ %_72, %bb2.i10 ], [ %_72, %bb21 ]
  %path_hash.sroa.0.1 = phi i32 [ %25, %bb25 ], [ %path_hash.sroa.0.022, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %path_hash.sroa.0.022, %bb8.i ], [ %path_hash.sroa.0.022, %bb6.i ], [ %path_hash.sroa.0.022, %bb4.i ], [ %path_hash.sroa.0.022, %bb2.i10 ], [ %path_hash.sroa.0.022, %bb21 ]
  %api_count.sroa.0.1 = phi i32 [ %22, %bb25 ], [ %api_count.sroa.0.026, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %api_count.sroa.0.026, %bb8.i ], [ %api_count.sroa.0.026, %bb6.i ], [ %api_count.sroa.0.026, %bb4.i ], [ %api_count.sroa.0.026, %bb2.i10 ], [ %api_count.sroa.0.026, %bb21 ]
  %_59 = icmp eq ptr %_65, %_52
  br i1 %_59, label %bb20, label %bb21

bb7:                                              ; preds = %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit
  %22 = add i32 %api_count.sroa.0.026, 1
  %23 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i64 8
  %_19 = load i32, ptr %23, align 8, !noundef !13
  %_79 = load i64, ptr %latencies, align 8, !range !514, !noundef !13
  %_73 = icmp eq i64 %_72, %_79
  br i1 %_73, label %bb22, label %bb25

bb22:                                             ; preds = %bb7
; call <alloc::raw_vec::RawVec<u32>>::grow_one
  call void @_RNvMs7_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %latencies) #21
  %_80.pre = load ptr, ptr %5, align 8
  br label %bb25

bb25:                                             ; preds = %bb7, %bb22
  %_80 = phi ptr [ %_8032, %bb7 ], [ %_80.pre, %bb22 ]
  %_77 = getelementptr inbounds nuw [4 x i8], ptr %_80, i64 %_72
  store i32 %_19, ptr %_77, align 4
  %24 = add i64 %_72, 1
  store i64 %24, ptr %6, align 8
  %_21 = load ptr, ptr %11, align 8, !noundef !13
  %_22 = load i64, ptr %12, align 8, !noundef !13
; call analytics::fnv1a_32
  %h = tail call noundef i32 @_RNvCshuLBvXhsfvS_9analytics8fnv1a_32(ptr noundef %_21, i64 noundef %_22) #21
  %_24 = mul i32 %path_hash.sroa.0.022, 31
  %25 = add i32 %h, %_24
  br label %bb9

bb28:                                             ; preds = %bb20
  %_84 = icmp ult i64 %_7230, 21
  br i1 %_84, label %bb30, label %bb31, !prof !515

bb31:                                             ; preds = %bb28
; call core::slice::sort::unstable::ipnsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  call void @_RINvNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable7ipnsortmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %_70.pre, i64 noundef %_7230, ptr noalias nofree noundef nonnull %_82) #21
  br label %bb26.thread

bb30:                                             ; preds = %bb28
; call core::slice::sort::shared::smallsort::insertion_sort_shift_left::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %_70.pre, i64 noundef %_7230, i64 noundef 1) #21
  br label %bb26.thread

bb26.thread:                                      ; preds = %bb30, %bb31
  %_9019 = icmp ult i64 %_7230, 2305843009213693952
  call void @llvm.assume(i1 %_9019)
  br label %bb11

bb26:                                             ; preds = %bb20
  %_27 = icmp eq i64 %_7230, 0
  br i1 %_27, label %bb15, label %bb11

bb11:                                             ; preds = %bb26.thread, %bb26
  %_6944 = phi i64 [ %_7230, %bb26.thread ], [ 1, %bb26 ]
  %_29 = mul i64 %_6944, 95
  %26 = udiv i64 %_29, 100
  %27 = add nsw i64 %_6944, -1
  %spec.select9 = call i64 @llvm.umin.i64(i64 %26, i64 %27)
  %_98 = icmp samesign ult i64 %spec.select9, %_6944
  br i1 %_98, label %bb33, label %panic

bb33:                                             ; preds = %bb11
  %_34 = getelementptr inbounds nuw [4 x i8], ptr %_70.pre, i64 %spec.select9
  %28 = load i32, ptr %_34, align 4, !noundef !13
  br label %bb15

panic:                                            ; preds = %bb11
; call core::panicking::panic_bounds_check
  call void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef %spec.select9, i64 noundef %_6944, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_32539715bb268721af40d0d2b3844c7e) #22
  unreachable

bb15:                                             ; preds = %bb19, %bb26, %bb33
  %api_count.sroa.0.0.lcssa59 = phi i32 [ %api_count.sroa.0.1, %bb33 ], [ %api_count.sroa.0.1, %bb26 ], [ 0, %bb19 ]
  %err_count.sroa.0.0.lcssa56 = phi i32 [ %spec.select, %bb33 ], [ %spec.select, %bb26 ], [ 0, %bb19 ]
  %total_bytes.sroa.0.0.lcssa53 = phi i64 [ %8, %bb33 ], [ %8, %bb26 ], [ 0, %bb19 ]
  %path_hash.sroa.0.0.lcssa50 = phi i32 [ %path_hash.sroa.0.1, %bb33 ], [ %path_hash.sroa.0.1, %bb26 ], [ 0, %bb19 ]
  %_7048 = phi ptr [ %_70.pre, %bb33 ], [ %_70.pre, %bb26 ], [ %4, %bb19 ]
  %p95.sroa.0.0 = phi i32 [ %28, %bb33 ], [ 0, %bb26 ], [ 0, %bb19 ]
  %_36 = trunc i64 %count to i32
  store i32 %_36, ptr %out, align 8
  %_35.sroa.4.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 4
  store i32 %api_count.sroa.0.0.lcssa59, ptr %_35.sroa.4.0.out.sroa_idx, align 4
  %_35.sroa.5.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 8
  store i32 %err_count.sroa.0.0.lcssa56, ptr %_35.sroa.5.0.out.sroa_idx, align 8
  %_35.sroa.6.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 12
  store i32 %p95.sroa.0.0, ptr %_35.sroa.6.0.out.sroa_idx, align 4
  %_35.sroa.7.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 16
  store i64 %total_bytes.sroa.0.0.lcssa53, ptr %_35.sroa.7.0.out.sroa_idx, align 8
  %_35.sroa.8.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 24
  store i32 %path_hash.sroa.0.0.lcssa50, ptr %_35.sroa.8.0.out.sroa_idx, align 8
  call void @llvm.experimental.noalias.scope.decl(metadata !526)
  call void @llvm.experimental.noalias.scope.decl(metadata !529)
  call void @llvm.experimental.noalias.scope.decl(metadata !532)
  call void @llvm.experimental.noalias.scope.decl(metadata !535)
  %_9.i.i.i.i = load i64, ptr %latencies, align 8, !range !514, !alias.scope !538, !noundef !13
  %29 = icmp eq i64 %_9.i.i.i.i, 0
  br i1 %29, label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics.exit, label %bb6.i.i.i.i

bb6.i.i.i.i:                                      ; preds = %bb15
  %_10.i.i.i.i = shl nuw i64 %_9.i.i.i.i, 2
; call __rustc::__rust_dealloc
  call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr noundef nonnull %_7048, i64 noundef range(i64 4, 0) %_10.i.i.i.i, i64 noundef 4) #21, !noalias !538
  br label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics.exit

_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics.exit: ; preds = %bb15, %bb6.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %latencies)
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #9

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #10

; core::slice::sort::shared::smallsort::panic_on_ord_violation
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort22panic_on_ord_violation() unnamed_addr #11

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #12

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #13

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #14

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCsdYfpy0cm6B4_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #15

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #4

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #16

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #17

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #13

; analytics::fnv1a_32
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCshuLBvXhsfvS_9analytics8fnv1a_32(ptr noundef, i64 noundef) unnamed_addr #18

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #19

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #20

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #20

attributes #0 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nofree nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { nofree noinline norecurse nosync nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { cold noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { cold nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #9 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #11 = { cold noinline noreturn nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #12 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #13 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #14 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #15 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #16 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsdYfpy0cm6B4_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #17 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #18 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="codec" "wasm-import-name"="fnv1a_32" }
attributes #19 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #20 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #21 = { nounwind }
attributes #22 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!3 = distinct !{!3, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!4 = !{!5}
!5 = distinct !{!5, !3, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!6 = !{!7}
!7 = distinct !{!7, !8, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!8 = distinct !{!8, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!9 = !{!10}
!10 = distinct !{!10, !8, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!11 = !{!7, !2}
!12 = !{!10, !5}
!13 = !{}
!14 = !{!15, !17}
!15 = distinct !{!15, !16, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!16 = distinct !{!16, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!17 = distinct !{!17, !18, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!18 = distinct !{!18, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!19 = !{!20, !21}
!20 = distinct !{!20, !16, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!21 = distinct !{!21, !18, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!22 = !{!23, !25}
!23 = distinct !{!23, !24, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!24 = distinct !{!24, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!25 = distinct !{!25, !26, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!26 = distinct !{!26, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!27 = !{!28, !29}
!28 = distinct !{!28, !24, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!29 = distinct !{!29, !26, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!30 = !{!31}
!31 = distinct !{!31, !32, !"_RINvNvMNtCsdYfpy0cm6B4_4core5sliceSp7reverse7revswapmECshuLBvXhsfvS_9analytics: %a.0"}
!32 = distinct !{!32, !"_RINvNvMNtCsdYfpy0cm6B4_4core5sliceSp7reverse7revswapmECshuLBvXhsfvS_9analytics"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"_RINvNvMNtCsdYfpy0cm6B4_4core5sliceSp7reverse7revswapmECshuLBvXhsfvS_9analytics: %b.0"}
!35 = !{!36}
!36 = distinct !{!36, !37, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!37 = distinct !{!37, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!38 = !{!39}
!39 = distinct !{!39, !37, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!40 = !{!41}
!41 = distinct !{!41, !42, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!42 = distinct !{!42, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!43 = !{!44}
!44 = distinct !{!44, !45, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %c"}
!45 = distinct !{!45, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!46 = !{!47}
!47 = distinct !{!47, !42, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!48 = !{!41, !36}
!49 = !{!47, !39, !44}
!50 = !{!47, !39}
!51 = !{!41, !36, !44}
!52 = !{!53, !55}
!53 = distinct !{!53, !54, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!54 = distinct !{!54, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!55 = distinct !{!55, !56, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!56 = distinct !{!56, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!57 = !{!58, !59}
!58 = distinct !{!58, !54, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!59 = distinct !{!59, !56, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!60 = !{!61}
!61 = distinct !{!61, !62, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!62 = distinct !{!62, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!63 = !{!64}
!64 = distinct !{!64, !62, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!65 = !{!66}
!66 = distinct !{!66, !67, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!67 = distinct !{!67, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!68 = !{!69}
!69 = distinct !{!69, !67, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!70 = !{!66, !61}
!71 = !{!69, !64}
!72 = !{!73, !75}
!73 = distinct !{!73, !74, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!74 = distinct !{!74, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!75 = distinct !{!75, !76, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!76 = distinct !{!76, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!77 = !{!78, !79}
!78 = distinct !{!78, !74, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!79 = distinct !{!79, !76, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!80 = !{!81, !83}
!81 = distinct !{!81, !82, !"_RNvXs5_NtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics: %self"}
!82 = distinct !{!82, !"_RNvXs5_NtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics"}
!83 = distinct !{!83, !84, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics: %_1"}
!84 = distinct !{!84, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics"}
!85 = !{!86}
!86 = distinct !{!86, !87, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!87 = distinct !{!87, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!88 = !{!89}
!89 = distinct !{!89, !90, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!90 = distinct !{!90, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!91 = !{!92}
!92 = distinct !{!92, !90, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!93 = !{!94}
!94 = distinct !{!94, !95, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!95 = distinct !{!95, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!96 = !{!97}
!97 = distinct !{!97, !95, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!98 = !{!94, !89}
!99 = !{!97, !92}
!100 = !{!101}
!101 = distinct !{!101, !102, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!102 = distinct !{!102, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!103 = !{!104}
!104 = distinct !{!104, !102, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!105 = !{!106}
!106 = distinct !{!106, !107, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!107 = distinct !{!107, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!108 = !{!109}
!109 = distinct !{!109, !107, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!110 = !{!106, !101}
!111 = !{!109, !104}
!112 = !{!113}
!113 = distinct !{!113, !114, !"_RINvNtCsdYfpy0cm6B4_4core3ptr10swap_chunkKj4_ECshuLBvXhsfvS_9analytics: %x"}
!114 = distinct !{!114, !"_RINvNtCsdYfpy0cm6B4_4core3ptr10swap_chunkKj4_ECshuLBvXhsfvS_9analytics"}
!115 = !{!116}
!116 = distinct !{!116, !114, !"_RINvNtCsdYfpy0cm6B4_4core3ptr10swap_chunkKj4_ECshuLBvXhsfvS_9analytics: %y"}
!117 = !{!118}
!118 = distinct !{!118, !119, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort18small_sort_networkmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!119 = distinct !{!119, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort18small_sort_networkmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!120 = !{!121}
!121 = distinct !{!121, !122, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!122 = distinct !{!122, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!123 = !{!124}
!124 = distinct !{!124, !122, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!125 = !{!126}
!126 = distinct !{!126, !127, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!127 = distinct !{!127, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!128 = !{!129}
!129 = distinct !{!129, !127, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!130 = !{!126, !121, !131, !118}
!131 = distinct !{!131, !132, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort14sort13_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!132 = distinct !{!132, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort14sort13_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!133 = !{!129, !124}
!134 = !{!129, !124, !131, !118}
!135 = !{!126, !121}
!136 = !{!137}
!137 = distinct !{!137, !138, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!138 = distinct !{!138, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!139 = !{!140}
!140 = distinct !{!140, !138, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!141 = !{!142}
!142 = distinct !{!142, !143, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!143 = distinct !{!143, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!144 = !{!145}
!145 = distinct !{!145, !143, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!146 = !{!142, !137, !131, !118}
!147 = !{!145, !140}
!148 = !{!145, !140, !131, !118}
!149 = !{!142, !137}
!150 = !{!151}
!151 = distinct !{!151, !152, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!152 = distinct !{!152, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!153 = !{!154}
!154 = distinct !{!154, !152, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!155 = !{!156}
!156 = distinct !{!156, !157, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!157 = distinct !{!157, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!158 = !{!159}
!159 = distinct !{!159, !157, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!160 = !{!156, !151, !131, !118}
!161 = !{!159, !154}
!162 = !{!159, !154, !131, !118}
!163 = !{!156, !151}
!164 = !{!165}
!165 = distinct !{!165, !166, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!166 = distinct !{!166, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!167 = !{!168}
!168 = distinct !{!168, !166, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!169 = !{!170}
!170 = distinct !{!170, !171, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!171 = distinct !{!171, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!172 = !{!173}
!173 = distinct !{!173, !171, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!174 = !{!170, !165, !131, !118}
!175 = !{!173, !168}
!176 = !{!173, !168, !131, !118}
!177 = !{!170, !165}
!178 = !{!179}
!179 = distinct !{!179, !180, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!180 = distinct !{!180, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!181 = !{!182}
!182 = distinct !{!182, !180, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!183 = !{!184}
!184 = distinct !{!184, !185, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!185 = distinct !{!185, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!186 = !{!187}
!187 = distinct !{!187, !185, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!188 = !{!184, !179, !131, !118}
!189 = !{!187, !182}
!190 = !{!187, !182, !131, !118}
!191 = !{!184, !179}
!192 = !{!193}
!193 = distinct !{!193, !194, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!194 = distinct !{!194, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!195 = !{!196}
!196 = distinct !{!196, !194, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!197 = !{!198}
!198 = distinct !{!198, !199, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!199 = distinct !{!199, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!200 = !{!201}
!201 = distinct !{!201, !199, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!202 = !{!198, !193, !131, !118}
!203 = !{!201, !196}
!204 = !{!201, !196, !131, !118}
!205 = !{!198, !193}
!206 = !{!207, !209, !131, !118}
!207 = distinct !{!207, !208, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!208 = distinct !{!208, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!209 = distinct !{!209, !210, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!210 = distinct !{!210, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!211 = !{!212, !213}
!212 = distinct !{!212, !208, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!213 = distinct !{!213, !210, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!214 = !{!131, !118}
!215 = !{!216}
!216 = distinct !{!216, !217, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!217 = distinct !{!217, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!218 = !{!219}
!219 = distinct !{!219, !217, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!220 = !{!221}
!221 = distinct !{!221, !222, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!222 = distinct !{!222, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!223 = !{!224}
!224 = distinct !{!224, !222, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!225 = !{!221, !216, !226, !118}
!226 = distinct !{!226, !227, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort13sort9_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!227 = distinct !{!227, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort13sort9_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!228 = !{!224, !219}
!229 = !{!224, !219, !226, !118}
!230 = !{!221, !216}
!231 = !{!232}
!232 = distinct !{!232, !233, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!233 = distinct !{!233, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!234 = !{!235}
!235 = distinct !{!235, !233, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!236 = !{!237}
!237 = distinct !{!237, !238, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!238 = distinct !{!238, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!239 = !{!240}
!240 = distinct !{!240, !238, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!241 = !{!237, !232, !226, !118}
!242 = !{!240, !235}
!243 = !{!240, !235, !226, !118}
!244 = !{!237, !232}
!245 = !{!246}
!246 = distinct !{!246, !247, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!247 = distinct !{!247, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!248 = !{!249}
!249 = distinct !{!249, !247, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!250 = !{!251}
!251 = distinct !{!251, !252, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!252 = distinct !{!252, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!253 = !{!254}
!254 = distinct !{!254, !252, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!255 = !{!251, !246, !226, !118}
!256 = !{!254, !249}
!257 = !{!254, !249, !226, !118}
!258 = !{!251, !246}
!259 = !{!260}
!260 = distinct !{!260, !261, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!261 = distinct !{!261, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!262 = !{!263}
!263 = distinct !{!263, !261, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!264 = !{!265}
!265 = distinct !{!265, !266, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!266 = distinct !{!266, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!267 = !{!268}
!268 = distinct !{!268, !266, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!269 = !{!265, !260, !226, !118}
!270 = !{!268, !263}
!271 = !{!268, !263, !226, !118}
!272 = !{!265, !260}
!273 = !{!274, !276, !226, !118}
!274 = distinct !{!274, !275, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!275 = distinct !{!275, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!276 = distinct !{!276, !277, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!277 = distinct !{!277, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!278 = !{!279, !280}
!279 = distinct !{!279, !275, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!280 = distinct !{!280, !277, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!281 = !{!226, !118}
!282 = !{!283}
!283 = distinct !{!283, !284, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!284 = distinct !{!284, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!285 = !{!286}
!286 = distinct !{!286, !284, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!287 = !{!288}
!288 = distinct !{!288, !289, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!289 = distinct !{!289, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!290 = !{!291}
!291 = distinct !{!291, !289, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!292 = !{!288, !283, !293, !118}
!293 = distinct !{!293, !294, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!294 = distinct !{!294, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!295 = !{!291, !286}
!296 = !{!291, !286, !293, !118}
!297 = !{!288, !283}
!298 = !{!293, !118}
!299 = !{!300, !302, !293, !118}
!300 = distinct !{!300, !301, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!301 = distinct !{!301, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!302 = distinct !{!302, !303, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!303 = distinct !{!303, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!304 = !{!305, !306}
!305 = distinct !{!305, !301, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!306 = distinct !{!306, !303, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!307 = !{!308, !310}
!308 = distinct !{!308, !309, !"_RNvXs5_NtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics: %self"}
!309 = distinct !{!309, !"_RNvXs5_NtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics"}
!310 = distinct !{!310, !311, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics: %_1"}
!311 = distinct !{!311, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics"}
!312 = !{!313}
!313 = distinct !{!313, !314, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!314 = distinct !{!314, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!315 = !{!313, !118}
!316 = !{!"branch_weights", i32 4001, i32 4000000}
!317 = !{!318}
!318 = distinct !{!318, !319, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!319 = distinct !{!319, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!320 = !{!321}
!321 = distinct !{!321, !319, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!322 = !{!323}
!323 = distinct !{!323, !324, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!324 = distinct !{!324, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!325 = !{!326}
!326 = distinct !{!326, !327, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %_0"}
!327 = distinct !{!327, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!328 = !{!329}
!329 = distinct !{!329, !324, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!330 = !{!323, !318, !313, !118}
!331 = !{!329, !321, !326}
!332 = !{!329, !321, !313, !118}
!333 = !{!323, !318, !326}
!334 = !{!326, !335, !313, !118}
!335 = distinct !{!335, !327, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %is_less"}
!336 = !{!337}
!337 = distinct !{!337, !338, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!338 = distinct !{!338, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!339 = !{!340}
!340 = distinct !{!340, !338, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!341 = !{!342}
!342 = distinct !{!342, !343, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!343 = distinct !{!343, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!344 = !{!345}
!345 = distinct !{!345, !346, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %_0"}
!346 = distinct !{!346, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!347 = !{!348}
!348 = distinct !{!348, !343, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!349 = !{!342, !337, !313, !118}
!350 = !{!348, !340, !345}
!351 = !{!348, !340, !313, !118}
!352 = !{!342, !337, !345}
!353 = !{!345, !354, !313, !118}
!354 = distinct !{!354, !346, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %is_less"}
!355 = !{!356}
!356 = distinct !{!356, !357, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!357 = distinct !{!357, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!358 = !{!359}
!359 = distinct !{!359, !357, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!360 = !{!361}
!361 = distinct !{!361, !362, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!362 = distinct !{!362, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!363 = !{!364}
!364 = distinct !{!364, !365, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %c"}
!365 = distinct !{!365, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!366 = !{!367}
!367 = distinct !{!367, !362, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!368 = !{!361, !356, !369}
!369 = distinct !{!369, !370, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!370 = distinct !{!370, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!371 = !{!367, !359, !364, !372}
!372 = distinct !{!372, !370, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %is_less"}
!373 = !{!367, !359, !369}
!374 = !{!361, !356, !364, !372}
!375 = !{!376, !378, !369}
!376 = distinct !{!376, !377, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!377 = distinct !{!377, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!378 = distinct !{!378, !379, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!379 = distinct !{!379, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!380 = !{!381, !382, !372}
!381 = distinct !{!381, !377, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!382 = distinct !{!382, !379, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!383 = !{!384, !386}
!384 = distinct !{!384, !385, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!385 = distinct !{!385, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!386 = distinct !{!386, !387, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9partitionmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!387 = distinct !{!387, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9partitionmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!388 = !{!389}
!389 = distinct !{!389, !390, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!390 = distinct !{!390, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!391 = !{!392}
!392 = distinct !{!392, !390, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %pivot"}
!393 = !{!389, !386}
!394 = !{!392, !386}
!395 = !{!396, !398, !389, !386}
!396 = distinct !{!396, !397, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!397 = distinct !{!397, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!398 = distinct !{!398, !399, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!399 = distinct !{!399, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!400 = !{!401, !402, !403, !405, !392}
!401 = distinct !{!401, !397, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!402 = distinct !{!402, !399, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!403 = distinct !{!403, !404, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!404 = distinct !{!404, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!405 = distinct !{!405, !404, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!406 = !{!403, !405, !392}
!407 = !{!408, !410, !389, !386}
!408 = distinct !{!408, !409, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!409 = distinct !{!409, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!410 = distinct !{!410, !411, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!411 = distinct !{!411, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!412 = !{!413, !414, !415, !417, !392}
!413 = distinct !{!413, !409, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!414 = distinct !{!414, !411, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!415 = distinct !{!415, !416, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!416 = distinct !{!416, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!417 = distinct !{!417, !416, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!418 = !{!415, !417, !392}
!419 = !{!420, !422, !389, !386}
!420 = distinct !{!420, !421, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!421 = distinct !{!421, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!422 = distinct !{!422, !423, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!423 = distinct !{!423, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!424 = !{!425, !426, !427, !429, !392}
!425 = distinct !{!425, !421, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!426 = distinct !{!426, !423, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!427 = distinct !{!427, !428, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!428 = distinct !{!428, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!429 = distinct !{!429, !428, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!430 = !{!427, !429, !392}
!431 = !{!432, !434, !392}
!432 = distinct !{!432, !433, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!433 = distinct !{!433, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!434 = distinct !{!434, !433, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!435 = !{!436, !386}
!436 = distinct !{!436, !437, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!437 = distinct !{!437, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!438 = !{!439}
!439 = distinct !{!439, !440, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!440 = distinct !{!440, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!441 = !{!442}
!442 = distinct !{!442, !440, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!443 = !{!444}
!444 = distinct !{!444, !445, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!445 = distinct !{!445, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!446 = !{!447}
!447 = distinct !{!447, !445, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!448 = !{!444, !439}
!449 = !{!447, !442}
!450 = !{!451, !453}
!451 = distinct !{!451, !452, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!452 = distinct !{!452, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!453 = distinct !{!453, !454, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9partitionmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics: %v.0"}
!454 = distinct !{!454, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9partitionmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics"}
!455 = !{!456}
!456 = distinct !{!456, !457, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics: %v.0"}
!457 = distinct !{!457, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics"}
!458 = !{!459}
!459 = distinct !{!459, !457, !"_RINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics: %pivot"}
!460 = !{!456, !453}
!461 = !{!459, !453}
!462 = !{!463, !465, !467, !456, !453}
!463 = distinct !{!463, !464, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!464 = distinct !{!464, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!465 = distinct !{!465, !466, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!466 = distinct !{!466, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!467 = distinct !{!467, !468, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %a"}
!468 = distinct !{!468, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!469 = !{!470, !471, !472, !473, !475, !459}
!470 = distinct !{!470, !464, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!471 = distinct !{!471, !466, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!472 = distinct !{!472, !468, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %b"}
!473 = distinct !{!473, !474, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!474 = distinct !{!474, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!475 = distinct !{!475, !474, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!476 = !{!473, !475, !459}
!477 = !{!478, !480, !482, !456, !453}
!478 = distinct !{!478, !479, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!479 = distinct !{!479, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!480 = distinct !{!480, !481, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!481 = distinct !{!481, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!482 = distinct !{!482, !483, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %a"}
!483 = distinct !{!483, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!484 = !{!485, !486, !487, !488, !490, !459}
!485 = distinct !{!485, !479, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!486 = distinct !{!486, !481, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!487 = distinct !{!487, !483, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %b"}
!488 = distinct !{!488, !489, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!489 = distinct !{!489, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!490 = distinct !{!490, !489, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!491 = !{!488, !490, !459}
!492 = !{!493, !495, !497, !456, !453}
!493 = distinct !{!493, !494, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!494 = distinct !{!494, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!495 = distinct !{!495, !496, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!496 = distinct !{!496, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!497 = distinct !{!497, !498, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %a"}
!498 = distinct !{!498, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!499 = !{!500, !501, !502, !503, !505, !459}
!500 = distinct !{!500, !494, !"_RNvXs10_NtNtCsdYfpy0cm6B4_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!501 = distinct !{!501, !496, !"_RNvYNvYmNtNtCsdYfpy0cm6B4_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!502 = distinct !{!502, !498, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %b"}
!503 = distinct !{!503, !504, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!504 = distinct !{!504, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!505 = distinct !{!505, !504, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!506 = !{!503, !505, !459}
!507 = !{!508, !510, !459}
!508 = distinct !{!508, !509, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!509 = distinct !{!509, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!510 = distinct !{!510, !509, !"_RNCINvNtNtNtNtCsdYfpy0cm6B4_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!511 = !{!512, !453}
!512 = distinct !{!512, !513, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!513 = distinct !{!513, !"_RNvMNtCsdYfpy0cm6B4_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!514 = !{i64 0, i64 -9223372036854775808}
!515 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!516 = !{!"branch_weights", i32 2000, i32 2002}
!517 = !{i64 0, i64 2}
!518 = !{i64 0, i64 -9223372036854775807}
!519 = !{!520}
!520 = distinct !{!520, !521, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCshuLBvXhsfvS_9analytics: %_0"}
!521 = distinct !{!521, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCshuLBvXhsfvS_9analytics"}
!522 = !{!523}
!523 = distinct !{!523, !524, !"_RNvCshuLBvXhsfvS_9analytics15starts_with_api: %path.0"}
!524 = distinct !{!524, !"_RNvCshuLBvXhsfvS_9analytics15starts_with_api"}
!525 = !{!"branch_weights", !"expected", i32 2145766520, i32 1717128}
!526 = !{!527}
!527 = distinct !{!527, !528, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics: %_1"}
!528 = distinct !{!528, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics"}
!529 = !{!530}
!530 = distinct !{!530, !531, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecmEECshuLBvXhsfvS_9analytics: %_1"}
!531 = distinct !{!531, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecmEECshuLBvXhsfvS_9analytics"}
!532 = !{!533}
!533 = distinct !{!533, !534, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics: %self"}
!534 = distinct !{!534, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics"}
!535 = !{!536}
!536 = distinct !{!536, !537, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCshuLBvXhsfvS_9analytics: %self"}
!537 = distinct !{!537, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCshuLBvXhsfvS_9analytics"}
!538 = !{!536, !533, !530, !527}
