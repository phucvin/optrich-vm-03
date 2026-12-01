; ModuleID = 'analytics.cbca2a2ee9865606-cgu.0'
source_filename = "analytics.cbca2a2ee9865606-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_dc0abd0ae268541ab80c7e8d938104eb = private unnamed_addr constant [61 x i8] c"examples/llvm_multilang/04_log_analytics_stress/analytics.rs\00", align 1
@alloc_44dc6cdd5c17990b6bcdda2304db7401 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_dc0abd0ae268541ab80c7e8d938104eb, [12 x i8] c"<\00\00\00J\00\00\00\12\00\00\00" }>, align 4

; core::slice::sort::unstable::ipnsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: noinline nounwind
define dso_local void @_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable7ipnsortmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.0, i32 noundef range(i32 0, 536870912) %v.1, ptr noalias nofree noundef nonnull %is_less) unnamed_addr #0 {
start:
  %_4.i = icmp samesign ult i32 %v.1, 2
  br i1 %_4.i, label %bb7, label %bb2.i

bb2.i:                                            ; preds = %start
  %_28.i = getelementptr inbounds nuw i8, ptr %v.0, i32 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !1)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !4)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !6)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !9)
  %_3.i.i = load i32, ptr %_28.i, align 4, !alias.scope !11, !noalias !12, !noundef !13
  %_4.i.i = load i32, ptr %v.0, align 4, !alias.scope !12, !noalias !11, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_10.i18.not = icmp eq i32 %v.1, 2
  br i1 %_0.i.i, label %bb4.i.preheader, label %bb11.i.preheader

bb11.i.preheader:                                 ; preds = %bb2.i
  br i1 %_10.i18.not, label %bb2, label %bb12.i

bb4.i.preheader:                                  ; preds = %bb2.i
  br i1 %_10.i18.not, label %bb2, label %bb5.i

bb12.i:                                           ; preds = %bb11.i.preheader, %bb15.i
  %_4.i.i3 = phi i32 [ %_3.i.i2, %bb15.i ], [ %_3.i.i, %bb11.i.preheader ]
  %run_len.sroa.0.0.i16 = phi i32 [ %0, %bb15.i ], [ 2, %bb11.i.preheader ]
  %_40.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %run_len.sroa.0.0.i16
  %_3.i.i2 = load i32, ptr %_40.i, align 4, !alias.scope !14, !noalias !19, !noundef !13
  %_0.i.i4 = icmp ult i32 %_3.i.i2, %_4.i.i3
  br i1 %_0.i.i4, label %_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit, label %bb15.i

bb15.i:                                           ; preds = %bb12.i
  %0 = add nuw nsw i32 %run_len.sroa.0.0.i16, 1
  %exitcond.not = icmp eq i32 %0, %v.1
  br i1 %exitcond.not, label %bb2, label %bb12.i

bb5.i:                                            ; preds = %bb4.i.preheader, %bb7.i
  %_4.i.i6 = phi i32 [ %_3.i.i5, %bb7.i ], [ %_3.i.i, %bb4.i.preheader ]
  %run_len.sroa.0.1.i19 = phi i32 [ %1, %bb7.i ], [ 2, %bb4.i.preheader ]
  %_34.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %run_len.sroa.0.1.i19
  %_3.i.i5 = load i32, ptr %_34.i, align 4, !alias.scope !22, !noalias !27, !noundef !13
  %_0.i.i7 = icmp ult i32 %_3.i.i5, %_4.i.i6
  br i1 %_0.i.i7, label %bb7.i, label %_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb7.i:                                            ; preds = %bb5.i
  %1 = add nuw nsw i32 %run_len.sroa.0.1.i19, 1
  %exitcond24.not = icmp eq i32 %1, %v.1
  br i1 %exitcond24.not, label %bb2, label %bb5.i

_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb12.i, %bb5.i
  %_0.sroa.0.0.i = phi i32 [ %run_len.sroa.0.1.i19, %bb5.i ], [ %run_len.sroa.0.0.i16, %bb12.i ]
  %_8 = icmp samesign uge i32 %v.1, %_0.sroa.0.0.i
  tail call void @llvm.assume(i1 %_8)
  %_9 = icmp eq i32 %v.1, %_0.sroa.0.0.i
  br i1 %_9, label %bb2, label %bb10

bb2:                                              ; preds = %bb15.i, %bb7.i, %bb4.i.preheader, %bb11.i.preheader, %_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  br i1 %_0.i.i, label %bb3, label %bb7

bb10:                                             ; preds = %_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %self = or i32 %v.1, 1
  %_19 = tail call range(i32 3, 32) i32 @llvm.ctlz.i32(i32 %self, i1 true)
  %log = shl nuw nsw i32 %_19, 1
  %limit = xor i32 %log, 62
; call core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.0, i32 noundef %v.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable_or_null(4) null, i32 noundef %limit, ptr noalias nofree noundef nonnull %is_less) #20
  br label %bb7

bb7.loopexit.unr-lcssa:                           ; preds = %bb6.i.i
  %2 = and i32 %v.1, 2
  %lcmp.mod.not = icmp eq i32 %2, 0
  br i1 %lcmp.mod.not, label %bb7, label %bb6.i.i.epil.preheader

bb6.i.i.epil.preheader:                           ; preds = %bb7.loopexit.unr-lcssa, %bb3
  %i.sroa.0.018.i.i.epil.init = phi i32 [ 0, %bb3 ], [ %14, %bb7.loopexit.unr-lcssa ]
  %lcmp.mod43 = trunc i32 %half_len1.i to i1
  tail call void @llvm.assume(i1 %lcmp.mod43)
  %3 = xor i32 %i.sroa.0.018.i.i.epil.init, -1
  %x.i.i.epil = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %i.sroa.0.018.i.i.epil.init
  %y.i.i.epil = getelementptr [4 x i8], ptr %end.i, i32 %3
  %4 = load i32, ptr %x.i.i.epil, align 4, !alias.scope !30, !noalias !35, !noundef !13
  %5 = load i32, ptr %y.i.i.epil, align 4, !alias.scope !37, !noalias !38
  store i32 %5, ptr %x.i.i.epil, align 4, !alias.scope !30, !noalias !35
  store i32 %4, ptr %y.i.i.epil, align 4, !alias.scope !37, !noalias !38
  br label %bb7

bb7:                                              ; preds = %bb6.i.i.epil.preheader, %bb7.loopexit.unr-lcssa, %start, %bb2, %bb10
  ret void

bb3:                                              ; preds = %bb2
  %half_len1.i = lshr i32 %v.1, 1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !38)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !35)
  %end.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %v.1
  %6 = icmp eq i32 %half_len1.i, 1
  br i1 %6, label %bb6.i.i.epil.preheader, label %bb3.new

bb3.new:                                          ; preds = %bb3
  %unroll_iter = and i32 %half_len1.i, 268435454
  br label %bb6.i.i

bb6.i.i:                                          ; preds = %bb6.i.i, %bb3.new
  %i.sroa.0.018.i.i = phi i32 [ 0, %bb3.new ], [ %14, %bb6.i.i ]
  %niter = phi i32 [ 0, %bb3.new ], [ %niter.next.1, %bb6.i.i ]
  %7 = xor i32 %i.sroa.0.018.i.i, -1
  %x.i.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %i.sroa.0.018.i.i
  %y.i.i = getelementptr [4 x i8], ptr %end.i, i32 %7
  %8 = load i32, ptr %x.i.i, align 4, !alias.scope !30, !noalias !35, !noundef !13
  %9 = load i32, ptr %y.i.i, align 4, !alias.scope !37, !noalias !38
  store i32 %9, ptr %x.i.i, align 4, !alias.scope !30, !noalias !35
  store i32 %8, ptr %y.i.i, align 4, !alias.scope !37, !noalias !38
  %10 = xor i32 %i.sroa.0.018.i.i, -2
  %11 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %i.sroa.0.018.i.i
  %x.i.i.1 = getelementptr inbounds nuw i8, ptr %11, i32 4
  %y.i.i.1 = getelementptr [4 x i8], ptr %end.i, i32 %10
  %12 = load i32, ptr %x.i.i.1, align 4, !alias.scope !30, !noalias !35, !noundef !13
  %13 = load i32, ptr %y.i.i.1, align 4, !alias.scope !37, !noalias !38
  store i32 %13, ptr %x.i.i.1, align 4, !alias.scope !30, !noalias !35
  store i32 %12, ptr %y.i.i.1, align 4, !alias.scope !37, !noalias !38
  %14 = add nuw nsw i32 %i.sroa.0.018.i.i, 2
  %niter.next.1 = add i32 %niter, 2
  %niter.ncmp.1 = icmp eq i32 %niter.next.1, %unroll_iter
  br i1 %niter.ncmp.1, label %bb7.loopexit.unr-lcssa, label %bb6.i.i
}

; core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nofree nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none)
define internal fastcc noundef nonnull ptr @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef nonnull %0, ptr noundef nonnull %1, ptr noundef nonnull %2, i32 noundef range(i32 0, 67108864) %n) unnamed_addr #1 {
start:
  %_6 = icmp samesign ugt i32 %n, 7
  br i1 %_6, label %bb1, label %bb6

bb1:                                              ; preds = %start
  %n84 = lshr i32 %n, 3
  %count = shl nuw nsw i32 %n84, 2
  %_10 = getelementptr inbounds nuw [4 x i8], ptr %0, i32 %count
  %count1 = mul nuw nsw i32 %n84, 7
  %_13 = getelementptr inbounds nuw [4 x i8], ptr %0, i32 %count1
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %3 = tail call fastcc noundef ptr @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef %0, ptr noundef %_10, ptr noundef %_13, i32 noundef %n84) #20
  %_16 = getelementptr inbounds nuw [4 x i8], ptr %1, i32 %count
  %_18 = getelementptr inbounds nuw [4 x i8], ptr %1, i32 %count1
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %4 = tail call fastcc noundef ptr @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef %1, ptr noundef %_16, ptr noundef %_18, i32 noundef %n84) #20
  %_20 = getelementptr inbounds nuw [4 x i8], ptr %2, i32 %count
  %_22 = getelementptr inbounds nuw [4 x i8], ptr %2, i32 %count1
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %5 = tail call fastcc noundef ptr @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef %2, ptr noundef %_20, ptr noundef %_22, i32 noundef %n84) #20
  br label %bb6

bb6:                                              ; preds = %start, %bb1
  %c.sroa.0.0 = phi ptr [ %5, %bb1 ], [ %2, %start ]
  %b.sroa.0.0 = phi ptr [ %4, %bb1 ], [ %1, %start ]
  %a.sroa.0.0 = phi ptr [ %3, %bb1 ], [ %0, %start ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !39)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !42)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !44), !noalias !47
  tail call void @llvm.experimental.noalias.scope.decl(metadata !50), !noalias !47
  %_3.i.i = load i32, ptr %a.sroa.0.0, align 4, !alias.scope !52, !noalias !53, !noundef !13
  %_4.i.i = load i32, ptr %b.sroa.0.0, align 4, !alias.scope !54, !noalias !55, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_4.i.i6 = load i32, ptr %c.sroa.0.0, align 4, !alias.scope !56, !noalias !61, !noundef !13
  %_0.i.i7 = icmp ult i32 %_3.i.i, %_4.i.i6
  %6 = xor i1 %_0.i.i, %_0.i.i7
  %_0.i.i10 = icmp ult i32 %_4.i.i, %_4.i.i6
  %_12.i = xor i1 %_0.i.i, %_0.i.i10
  %c.b.i = select i1 %_12.i, ptr %c.sroa.0.0, ptr %b.sroa.0.0
  %_0.sroa.0.0.i = select i1 %6, ptr %a.sroa.0.0, ptr %c.b.i
  ret ptr %_0.sroa.0.0.i
}

; core::slice::sort::shared::smallsort::insertion_sort_shift_left::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define internal fastcc void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 captures(address) %v.0, i32 noundef range(i32 1, 32) %v.1, i32 noundef range(i32 1, 14) %offset) unnamed_addr #2 {
start:
  %_5 = icmp samesign ugt i32 %offset, %v.1
  br i1 %_5, label %bb2, label %bb3

bb2:                                              ; preds = %start
  tail call void @llvm.trap()
  unreachable

bb3:                                              ; preds = %start
  %v_end = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %v.1
  %_10.not1 = icmp samesign eq i32 %v.1, %offset
  br i1 %_10.not1, label %bb7, label %bb5.preheader

bb5.preheader:                                    ; preds = %bb3
  %0 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %offset
  br label %bb5

bb7:                                              ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit, %bb3
  ret void

bb5:                                              ; preds = %bb5.preheader, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %tail.sroa.0.02 = phi ptr [ %_14, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit ], [ %0, %bb5.preheader ]
  %1 = getelementptr inbounds i8, ptr %tail.sroa.0.02, i32 -4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !64)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !67)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !69)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !72)
  %_3.i.i.i = load i32, ptr %tail.sroa.0.02, align 4, !alias.scope !74, !noalias !75, !noundef !13
  %_4.i.i.i = load i32, ptr %1, align 4, !alias.scope !75, !noalias !74, !noundef !13
  %_0.i.i.i = icmp ult i32 %_3.i.i.i, %_4.i.i.i
  br i1 %_0.i.i.i, label %bb4.i.preheader, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb4.i.preheader:                                  ; preds = %bb5
  store i32 %_4.i.i.i, ptr %tail.sroa.0.02, align 4
  %_18.i1 = icmp eq ptr %v.0, %1
  br i1 %_18.i1, label %bb10.i, label %bb6.i

bb4.i:                                            ; preds = %bb6.i
  store i32 %_4.i.i2.i, ptr %sift.sroa.0.0.i2, align 4
  %_18.i = icmp eq ptr %v.0, %2
  br i1 %_18.i, label %bb10.i, label %bb6.i

bb6.i:                                            ; preds = %bb4.i.preheader, %bb4.i
  %sift.sroa.0.0.i2 = phi ptr [ %2, %bb4.i ], [ %1, %bb4.i.preheader ]
  %2 = getelementptr inbounds i8, ptr %sift.sroa.0.0.i2, i32 -4
  %_4.i.i2.i = load i32, ptr %2, align 4, !alias.scope !76, !noalias !81, !noundef !13
  %_0.i.i3.i = icmp ult i32 %_3.i.i.i, %_4.i.i2.i
  br i1 %_0.i.i3.i, label %bb4.i, label %bb10.i

bb10.i:                                           ; preds = %bb4.i, %bb6.i, %bb4.i.preheader
  %sift.sroa.0.0.i.lcssa = phi ptr [ %v.0, %bb4.i.preheader ], [ %v.0, %bb4.i ], [ %sift.sroa.0.0.i2, %bb6.i ]
  store i32 %_3.i.i.i, ptr %sift.sroa.0.0.i.lcssa, align 4, !noalias !84
  br label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb5, %bb10.i
  %_14 = getelementptr inbounds nuw i8, ptr %tail.sroa.0.02, i32 4
  %_10.not = icmp eq ptr %v_end, %_14
  br i1 %_10.not, label %bb7, label %bb5
}

; core::slice::sort::unstable::heapsort::heapsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nofree noinline norecurse nosync nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define dso_local void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort8heapsortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 captures(none) %v.0, i32 noundef range(i32 0, 536870912) %v.1, ptr noalias nofree nonnull readnone captures(none) %is_less) unnamed_addr #3 {
start:
  %_75 = lshr i32 %v.1, 1
  %_6 = add nuw nsw i32 %_75, %v.1
  %_17.not14 = icmp eq i32 %_6, 0
  br i1 %_17.not14, label %bb7, label %bb6

bb7:                                              ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit, %start
  ret void

bb6:                                              ; preds = %start, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %iter.sroa.2.015 = phi i32 [ %_20, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit ], [ %_6, %start ]
  %_20 = add nsw i32 %iter.sroa.2.015, -1
  %_12.not = icmp ugt i32 %v.1, %_20
  br i1 %_12.not, label %bb11, label %bb2

bb2:                                              ; preds = %bb6
  %0 = sub nuw nsw i32 %_20, %v.1
  br label %bb14

bb11:                                             ; preds = %bb6
  %_9.i6 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %_20
  %tmp.sroa.0.0.copyload.i.i = load i32, ptr %v.0, align 4, !alias.scope !89
  %1 = load i32, ptr %_9.i6, align 4, !alias.scope !89
  store i32 %1, ptr %v.0, align 4, !alias.scope !89
  store i32 %tmp.sroa.0.0.copyload.i.i, ptr %_9.i6, align 4, !alias.scope !89
  br label %bb14

bb14:                                             ; preds = %bb11, %bb2
  %sift_idx.sroa.0.0 = phi i32 [ %0, %bb2 ], [ 0, %bb11 ]
  %index = tail call i32 @llvm.umin.i32(i32 %_20, i32 %v.1)
  %_4.i = icmp ule i32 %sift_idx.sroa.0.0, %index
  tail call void @llvm.assume(i1 %_4.i)
  %_9.i10 = shl nuw nsw i32 %sift_idx.sroa.0.0, 1
  %2 = or disjoint i32 %_9.i10, 1
  %_11.not.i11 = icmp samesign ugt i32 %index, %2
  br i1 %_11.not.i11, label %bb3.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb3.i:                                            ; preds = %bb14, %bb15.i
  %3 = phi i32 [ %5, %bb15.i ], [ %2, %bb14 ]
  %_9.i13 = phi i32 [ %_9.i, %bb15.i ], [ %_9.i10, %bb14 ]
  %node.sroa.0.0.i12 = phi i32 [ %child.sroa.0.0.i, %bb15.i ], [ %sift_idx.sroa.0.0, %bb14 ]
  %_14.i = add nuw nsw i32 %_9.i13, 2
  %_13.i = icmp samesign ugt i32 %index, %_14.i
  br i1 %_13.i, label %bb4.i, label %bb7.i

bb4.i:                                            ; preds = %bb3.i
  %_20.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %3
  %_23.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %_14.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !92)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !95)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !97)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !100)
  %_3.i.i = load i32, ptr %_20.i, align 4, !alias.scope !102, !noalias !103, !noundef !13
  %_4.i.i = load i32, ptr %_23.i, align 4, !alias.scope !103, !noalias !102, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_16.i = zext i1 %_0.i.i to i32
  %4 = add nuw nsw i32 %3, %_16.i
  br label %bb7.i

bb7.i:                                            ; preds = %bb4.i, %bb3.i
  %child.sroa.0.0.i = phi i32 [ %4, %bb4.i ], [ %3, %bb3.i ]
  %_29.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %node.sroa.0.0.i12
  %_32.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i32 %child.sroa.0.0.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !104)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !107)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !109)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !112)
  %_3.i.i7 = load i32, ptr %_29.i, align 4, !alias.scope !114, !noalias !115, !noundef !13
  %_4.i.i8 = load i32, ptr %_32.i, align 4, !alias.scope !115, !noalias !114, !noundef !13
  %_0.i.i9 = icmp ult i32 %_3.i.i7, %_4.i.i8
  br i1 %_0.i.i9, label %bb15.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb15.i:                                           ; preds = %bb7.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !116)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !119)
  store i32 %_4.i.i8, ptr %_29.i, align 4, !alias.scope !116, !noalias !119
  store i32 %_3.i.i7, ptr %_32.i, align 4, !alias.scope !119, !noalias !116
  %_9.i = shl nuw nsw i32 %child.sroa.0.0.i, 1
  %5 = or disjoint i32 %_9.i, 1
  %_11.not.i = icmp samesign ugt i32 %index, %5
  br i1 %_11.not.i, label %bb3.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb7.i, %bb15.i, %bb14
  %_17.not = icmp eq i32 %_20, 0
  br i1 %_17.not, label %bb7, label %bb6
}

; core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nounwind
define internal fastcc void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %0, i32 noundef range(i32 0, 536870912) %1, ptr noalias nofree noundef readonly align 4 captures(address) dereferenceable_or_null(4) %2, i32 noundef range(i32 0, 63) %3, ptr noalias nofree noundef nonnull %is_less) unnamed_addr #4 {
start:
  %stack_array.i = alloca [128 x i8], align 4
  %_588 = icmp samesign ult i32 %1, 33
  br i1 %_588, label %bb3, label %bb5.preheader

bb5.preheader:                                    ; preds = %start
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %bb6, label %bb7

bb5:                                              ; preds = %bb1.backedge
  %5 = icmp eq i32 %87, 0
  br i1 %5, label %bb6, label %bb7

bb3:                                              ; preds = %bb1.backedge, %start
  %v.sroa.15.0.lcssa = phi i32 [ %1, %start ], [ %v.sroa.15.0.be, %bb1.backedge ]
  %v.sroa.0.0.lcssa = phi ptr [ %0, %start ], [ %v.sroa.0.0.be, %bb1.backedge ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !121)
  %_4.i = icmp samesign ult i32 %v.sroa.15.0.lcssa, 2
  br i1 %_4.i, label %bb22, label %bb4.i

bb4.i:                                            ; preds = %bb3
  call void @llvm.lifetime.start.p0(ptr nonnull %stack_array.i), !noalias !121
  %len_div_26.i = lshr i32 %v.sroa.15.0.lcssa, 1
  %no_merge.i = icmp samesign ult i32 %v.sroa.15.0.lcssa, 18
  %v.1.len_div_26.i = select i1 %no_merge.i, i32 %v.sroa.15.0.lcssa, i32 %len_div_26.i
  %data.i = getelementptr [4 x i8], ptr %v.sroa.0.0.lcssa, i32 %len_div_26.i
  %len.i = sub nuw nsw i32 %v.sroa.15.0.lcssa, %len_div_26.i
  br label %bb8.i

bb8.i:                                            ; preds = %bb19.i, %bb4.i
  %region.sroa.8.0.i = phi i32 [ %v.1.len_div_26.i, %bb4.i ], [ %len.i, %bb19.i ]
  %region.sroa.0.0.i = phi ptr [ %v.sroa.0.0.lcssa, %bb4.i ], [ %data.i, %bb19.i ]
  %_13.i = icmp ugt i32 %region.sroa.8.0.i, 12
  br i1 %_13.i, label %bb9.i, label %bb11.i

bb11.i:                                           ; preds = %bb8.i
  %_18.i = icmp samesign ugt i32 %region.sroa.8.0.i, 8
  br i1 %_18.i, label %bb12.i, label %bb16.i

bb9.i:                                            ; preds = %bb8.i
  %v_b.i.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !124)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !127)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !129)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !132)
  %_3.i.i.i.i.i = load i32, ptr %v_b.i.i.i, align 4, !alias.scope !134, !noalias !137, !noundef !13
  %_4.i.i.i.i.i = load i32, ptr %region.sroa.0.0.i, align 4, !alias.scope !138, !noalias !139, !noundef !13
  %value.i.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i.i.i, i32 %_4.i.i.i.i.i)
  %6 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i.i, i32 %_4.i.i.i.i.i)
  %v_a.i.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 4
  %v_b.i1.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 40
  tail call void @llvm.experimental.noalias.scope.decl(metadata !140)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !143)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !145)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !148)
  %_3.i.i.i2.i.i = load i32, ptr %v_b.i1.i.i, align 4, !alias.scope !150, !noalias !151, !noundef !13
  %_4.i.i.i3.i.i = load i32, ptr %v_a.i.i.i, align 4, !alias.scope !152, !noalias !153, !noundef !13
  %value.i4.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i2.i.i, i32 %_4.i.i.i3.i.i)
  %7 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i2.i.i, i32 %_4.i.i.i3.i.i)
  %v_a.i5.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 8
  %v_b.i6.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 36
  tail call void @llvm.experimental.noalias.scope.decl(metadata !154)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !157)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !159)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !162)
  %_3.i.i.i7.i.i = load i32, ptr %v_b.i6.i.i, align 4, !alias.scope !164, !noalias !165, !noundef !13
  %_4.i.i.i8.i.i = load i32, ptr %v_a.i5.i.i, align 4, !alias.scope !166, !noalias !167, !noundef !13
  %value.i9.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i7.i.i, i32 %_4.i.i.i8.i.i)
  %8 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i7.i.i, i32 %_4.i.i.i8.i.i)
  %v_a.i10.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 12
  %v_b.i11.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 28
  tail call void @llvm.experimental.noalias.scope.decl(metadata !168)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !171)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !173)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !176)
  %_3.i.i.i12.i.i = load i32, ptr %v_b.i11.i.i, align 4, !alias.scope !178, !noalias !179, !noundef !13
  %_4.i.i.i13.i.i = load i32, ptr %v_a.i10.i.i, align 4, !alias.scope !180, !noalias !181, !noundef !13
  %value.i14.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i12.i.i, i32 %_4.i.i.i13.i.i)
  %9 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i12.i.i, i32 %_4.i.i.i13.i.i)
  %v_a.i15.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 20
  %v_b.i16.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 44
  tail call void @llvm.experimental.noalias.scope.decl(metadata !182)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !185)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !187)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !190)
  %_3.i.i.i17.i.i = load i32, ptr %v_b.i16.i.i, align 4, !alias.scope !192, !noalias !193, !noundef !13
  %_4.i.i.i18.i.i = load i32, ptr %v_a.i15.i.i, align 4, !alias.scope !194, !noalias !195, !noundef !13
  %value.i19.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i17.i.i, i32 %_4.i.i.i18.i.i)
  %10 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i17.i.i, i32 %_4.i.i.i18.i.i)
  %v_a.i20.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 24
  %v_b.i21.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !196)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !199)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !201)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !204)
  %_3.i.i.i22.i.i = load i32, ptr %v_b.i21.i.i, align 4, !alias.scope !206, !noalias !207, !noundef !13
  %_4.i.i.i23.i.i = load i32, ptr %v_a.i20.i.i, align 4, !alias.scope !208, !noalias !209, !noundef !13
  %value.i24.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i22.i.i, i32 %_4.i.i.i23.i.i)
  %11 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i22.i.i, i32 %_4.i.i.i23.i.i)
  %value.i29.i.i = tail call i32 @llvm.umax.i32(i32 %11, i32 %7)
  %12 = tail call i32 @llvm.umin.i32(i32 %11, i32 %7)
  %value.i34.i.i = tail call i32 @llvm.umax.i32(i32 %9, i32 %8)
  %13 = tail call i32 @llvm.umin.i32(i32 %9, i32 %8)
  %v_a.i35.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 16
  %_4.i.i.i38.i.i = load i32, ptr %v_a.i35.i.i, align 4, !alias.scope !210, !noalias !215, !noundef !13
  %value.i39.i.i = tail call i32 @llvm.umax.i32(i32 %value.i19.i.i, i32 %_4.i.i.i38.i.i)
  %14 = tail call i32 @llvm.umin.i32(i32 %value.i19.i.i, i32 %_4.i.i.i38.i.i)
  %value.i44.i.i = tail call i32 @llvm.umax.i32(i32 %value.i9.i.i, i32 %value.i14.i.i)
  %15 = tail call i32 @llvm.umin.i32(i32 %value.i9.i.i, i32 %value.i14.i.i)
  %value.i49.i.i = tail call i32 @llvm.umax.i32(i32 %value.i4.i.i, i32 %value.i24.i.i)
  %16 = tail call i32 @llvm.umin.i32(i32 %value.i4.i.i, i32 %value.i24.i.i)
  %value.i54.i.i = tail call i32 @llvm.umax.i32(i32 %14, i32 %6)
  %17 = tail call i32 @llvm.umin.i32(i32 %14, i32 %6)
  %value.i59.i.i = tail call i32 @llvm.umax.i32(i32 %13, i32 %12)
  %18 = tail call i32 @llvm.umin.i32(i32 %13, i32 %12)
  %value.i64.i.i = tail call i32 @llvm.umax.i32(i32 %value.i29.i.i, i32 %value.i34.i.i)
  %19 = tail call i32 @llvm.umin.i32(i32 %value.i29.i.i, i32 %value.i34.i.i)
  %value.i69.i.i = tail call i32 @llvm.umax.i32(i32 %16, i32 %15)
  %20 = tail call i32 @llvm.umin.i32(i32 %16, i32 %15)
  %value.i74.i.i = tail call i32 @llvm.umax.i32(i32 %value.i49.i.i, i32 %value.i44.i.i)
  %21 = tail call i32 @llvm.umin.i32(i32 %value.i49.i.i, i32 %value.i44.i.i)
  %value.i79.i.i = tail call i32 @llvm.umax.i32(i32 %value.i.i.i, i32 %value.i39.i.i)
  %22 = tail call i32 @llvm.umin.i32(i32 %value.i.i.i, i32 %value.i39.i.i)
  %value.i84.i.i = tail call i32 @llvm.umax.i32(i32 %value.i64.i.i, i32 %value.i54.i.i)
  %23 = tail call i32 @llvm.umin.i32(i32 %value.i64.i.i, i32 %value.i54.i.i)
  %value.i89.i.i = tail call i32 @llvm.umax.i32(i32 %21, i32 %10)
  %24 = tail call i32 @llvm.umin.i32(i32 %21, i32 %10)
  %value.i94.i.i = tail call i32 @llvm.umax.i32(i32 %22, i32 %value.i69.i.i)
  %25 = tail call i32 @llvm.umin.i32(i32 %22, i32 %value.i69.i.i)
  %value.i99.i.i = tail call i32 @llvm.umax.i32(i32 %value.i79.i.i, i32 %value.i74.i.i)
  %26 = tail call i32 @llvm.umin.i32(i32 %value.i79.i.i, i32 %value.i74.i.i)
  store i32 %value.i99.i.i, ptr %v_b.i.i.i, align 4, !alias.scope !218
  %value.i104.i.i = tail call i32 @llvm.umax.i32(i32 %24, i32 %17)
  %27 = tail call i32 @llvm.umin.i32(i32 %24, i32 %17)
  %value.i109.i.i = tail call i32 @llvm.umax.i32(i32 %25, i32 %19)
  %28 = tail call i32 @llvm.umin.i32(i32 %25, i32 %19)
  %value.i114.i.i = tail call i32 @llvm.umax.i32(i32 %20, i32 %23)
  %29 = tail call i32 @llvm.umin.i32(i32 %20, i32 %23)
  %value.i119.i.i = tail call i32 @llvm.umax.i32(i32 %value.i94.i.i, i32 %value.i84.i.i)
  %30 = tail call i32 @llvm.umin.i32(i32 %value.i94.i.i, i32 %value.i84.i.i)
  %value.i124.i.i = tail call i32 @llvm.umax.i32(i32 %26, i32 %value.i89.i.i)
  %31 = tail call i32 @llvm.umin.i32(i32 %26, i32 %value.i89.i.i)
  %value.i129.i.i = tail call i32 @llvm.umax.i32(i32 %18, i32 %27)
  %32 = tail call i32 @llvm.umin.i32(i32 %18, i32 %27)
  store i32 %32, ptr %region.sroa.0.0.i, align 4, !alias.scope !218
  %value.i134.i.i = tail call i32 @llvm.umax.i32(i32 %value.i104.i.i, i32 %value.i59.i.i)
  %33 = tail call i32 @llvm.umin.i32(i32 %value.i104.i.i, i32 %value.i59.i.i)
  %value.i139.i.i = tail call i32 @llvm.umax.i32(i32 %31, i32 %30)
  %34 = tail call i32 @llvm.umin.i32(i32 %31, i32 %30)
  %value.i144.i.i = tail call i32 @llvm.umax.i32(i32 %value.i109.i.i, i32 %value.i114.i.i)
  %35 = tail call i32 @llvm.umin.i32(i32 %value.i109.i.i, i32 %value.i114.i.i)
  %value.i149.i.i = tail call i32 @llvm.umax.i32(i32 %value.i119.i.i, i32 %value.i124.i.i)
  %36 = tail call i32 @llvm.umin.i32(i32 %value.i119.i.i, i32 %value.i124.i.i)
  store i32 %value.i149.i.i, ptr %v_b.i16.i.i, align 4, !alias.scope !218
  %value.i154.i.i = tail call i32 @llvm.umax.i32(i32 %28, i32 %value.i129.i.i)
  %37 = tail call i32 @llvm.umin.i32(i32 %28, i32 %value.i129.i.i)
  %value.i159.i.i = tail call i32 @llvm.umax.i32(i32 %29, i32 %33)
  %38 = tail call i32 @llvm.umin.i32(i32 %29, i32 %33)
  %value.i164.i.i = tail call i32 @llvm.umax.i32(i32 %34, i32 %value.i134.i.i)
  %39 = tail call i32 @llvm.umin.i32(i32 %34, i32 %value.i134.i.i)
  %value.i169.i.i = tail call i32 @llvm.umax.i32(i32 %36, i32 %value.i139.i.i)
  %40 = tail call i32 @llvm.umin.i32(i32 %36, i32 %value.i139.i.i)
  store i32 %value.i169.i.i, ptr %v_b.i1.i.i, align 4, !alias.scope !218
  %value.i174.i.i = tail call i32 @llvm.umax.i32(i32 %38, i32 %37)
  %41 = tail call i32 @llvm.umin.i32(i32 %38, i32 %37)
  store i32 %41, ptr %v_a.i.i.i, align 4, !alias.scope !218
  %value.i179.i.i = tail call i32 @llvm.umax.i32(i32 %value.i159.i.i, i32 %value.i154.i.i)
  %42 = tail call i32 @llvm.umin.i32(i32 %value.i159.i.i, i32 %value.i154.i.i)
  %value.i184.i.i = tail call i32 @llvm.umax.i32(i32 %35, i32 %39)
  %43 = tail call i32 @llvm.umin.i32(i32 %35, i32 %39)
  %value.i189.i.i = tail call i32 @llvm.umax.i32(i32 %value.i144.i.i, i32 %value.i164.i.i)
  %44 = tail call i32 @llvm.umin.i32(i32 %value.i144.i.i, i32 %value.i164.i.i)
  %value.i194.i.i = tail call i32 @llvm.umax.i32(i32 %42, i32 %value.i174.i.i)
  %45 = tail call i32 @llvm.umin.i32(i32 %42, i32 %value.i174.i.i)
  store i32 %45, ptr %v_a.i5.i.i, align 4, !alias.scope !218
  %value.i199.i.i = tail call i32 @llvm.umax.i32(i32 %43, i32 %value.i179.i.i)
  %46 = tail call i32 @llvm.umin.i32(i32 %43, i32 %value.i179.i.i)
  %value.i204.i.i = tail call i32 @llvm.umax.i32(i32 %value.i184.i.i, i32 %44)
  %47 = tail call i32 @llvm.umin.i32(i32 %value.i184.i.i, i32 %44)
  store i32 %value.i204.i.i, ptr %v_b.i11.i.i, align 4, !alias.scope !218
  %value.i209.i.i = tail call i32 @llvm.umax.i32(i32 %40, i32 %value.i189.i.i)
  %48 = tail call i32 @llvm.umin.i32(i32 %40, i32 %value.i189.i.i)
  store i32 %48, ptr %v_b.i21.i.i, align 4, !alias.scope !218
  store i32 %value.i209.i.i, ptr %v_b.i6.i.i, align 4, !alias.scope !218
  %value.i214.i.i = tail call i32 @llvm.umax.i32(i32 %46, i32 %value.i194.i.i)
  %49 = tail call i32 @llvm.umin.i32(i32 %46, i32 %value.i194.i.i)
  store i32 %49, ptr %v_a.i10.i.i, align 4, !alias.scope !218
  store i32 %value.i214.i.i, ptr %v_a.i35.i.i, align 4, !alias.scope !218
  %value.i219.i.i = tail call i32 @llvm.umax.i32(i32 %47, i32 %value.i199.i.i)
  %50 = tail call i32 @llvm.umin.i32(i32 %47, i32 %value.i199.i.i)
  store i32 %50, ptr %v_a.i15.i.i, align 4, !alias.scope !218
  store i32 %value.i219.i.i, ptr %v_a.i20.i.i, align 4, !alias.scope !218
  br label %bb16.i

bb12.i:                                           ; preds = %bb11.i
  %v_b.i.i7.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 12
  tail call void @llvm.experimental.noalias.scope.decl(metadata !219)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !222)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !224)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !227)
  %_3.i.i.i.i8.i = load i32, ptr %v_b.i.i7.i, align 4, !alias.scope !229, !noalias !232, !noundef !13
  %_4.i.i.i.i9.i = load i32, ptr %region.sroa.0.0.i, align 4, !alias.scope !233, !noalias !234, !noundef !13
  %value.i.i10.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i.i8.i, i32 %_4.i.i.i.i9.i)
  %51 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i8.i, i32 %_4.i.i.i.i9.i)
  %v_a.i.i11.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 4
  %v_b.i1.i12.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 28
  tail call void @llvm.experimental.noalias.scope.decl(metadata !235)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !238)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !240)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !243)
  %_3.i.i.i2.i13.i = load i32, ptr %v_b.i1.i12.i, align 4, !alias.scope !245, !noalias !246, !noundef !13
  %_4.i.i.i3.i14.i = load i32, ptr %v_a.i.i11.i, align 4, !alias.scope !247, !noalias !248, !noundef !13
  %value.i4.i15.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i2.i13.i, i32 %_4.i.i.i3.i14.i)
  %52 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i2.i13.i, i32 %_4.i.i.i3.i14.i)
  %v_a.i5.i16.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 8
  %v_b.i6.i17.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 20
  tail call void @llvm.experimental.noalias.scope.decl(metadata !249)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !252)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !254)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !257)
  %_3.i.i.i7.i18.i = load i32, ptr %v_b.i6.i17.i, align 4, !alias.scope !259, !noalias !260, !noundef !13
  %_4.i.i.i8.i19.i = load i32, ptr %v_a.i5.i16.i, align 4, !alias.scope !261, !noalias !262, !noundef !13
  %value.i9.i20.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i7.i18.i, i32 %_4.i.i.i8.i19.i)
  %53 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i7.i18.i, i32 %_4.i.i.i8.i19.i)
  %v_a.i10.i21.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 16
  %v_b.i11.i22.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !263)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !266)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !268)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !271)
  %_3.i.i.i12.i23.i = load i32, ptr %v_b.i11.i22.i, align 4, !alias.scope !273, !noalias !274, !noundef !13
  %_4.i.i.i13.i24.i = load i32, ptr %v_a.i10.i21.i, align 4, !alias.scope !275, !noalias !276, !noundef !13
  %value.i14.i25.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i12.i23.i, i32 %_4.i.i.i13.i24.i)
  %54 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i12.i23.i, i32 %_4.i.i.i13.i24.i)
  %value.i19.i26.i = tail call i32 @llvm.umax.i32(i32 %value.i4.i15.i, i32 %51)
  %55 = tail call i32 @llvm.umin.i32(i32 %value.i4.i15.i, i32 %51)
  %value.i24.i27.i = tail call i32 @llvm.umax.i32(i32 %54, i32 %53)
  %56 = tail call i32 @llvm.umin.i32(i32 %54, i32 %53)
  %value.i29.i28.i = tail call i32 @llvm.umax.i32(i32 %value.i14.i25.i, i32 %value.i.i10.i)
  %57 = tail call i32 @llvm.umin.i32(i32 %value.i14.i25.i, i32 %value.i.i10.i)
  %v_b.i31.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i32 24
  %_3.i.i.i32.i.i = load i32, ptr %v_b.i31.i.i, align 4, !alias.scope !277, !noalias !282, !noundef !13
  %value.i34.i29.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i32.i.i, i32 %value.i9.i20.i)
  %58 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i32.i.i, i32 %value.i9.i20.i)
  %value.i39.i30.i = tail call i32 @llvm.umax.i32(i32 %56, i32 %55)
  %59 = tail call i32 @llvm.umin.i32(i32 %56, i32 %55)
  %value.i44.i31.i = tail call i32 @llvm.umax.i32(i32 %57, i32 %52)
  %60 = tail call i32 @llvm.umin.i32(i32 %57, i32 %52)
  %value.i49.i32.i = tail call i32 @llvm.umax.i32(i32 %58, i32 %value.i24.i27.i)
  %61 = tail call i32 @llvm.umin.i32(i32 %58, i32 %value.i24.i27.i)
  %value.i54.i33.i = tail call i32 @llvm.umax.i32(i32 %value.i29.i28.i, i32 %value.i19.i26.i)
  %62 = tail call i32 @llvm.umin.i32(i32 %value.i29.i28.i, i32 %value.i19.i26.i)
  %value.i59.i34.i = tail call i32 @llvm.umax.i32(i32 %61, i32 %60)
  %63 = tail call i32 @llvm.umin.i32(i32 %61, i32 %60)
  %value.i64.i35.i = tail call i32 @llvm.umax.i32(i32 %value.i34.i29.i, i32 %value.i44.i31.i)
  %64 = tail call i32 @llvm.umin.i32(i32 %value.i34.i29.i, i32 %value.i44.i31.i)
  %value.i69.i36.i = tail call i32 @llvm.umax.i32(i32 %62, i32 %value.i49.i32.i)
  %65 = tail call i32 @llvm.umin.i32(i32 %62, i32 %value.i49.i32.i)
  %value.i74.i37.i = tail call i32 @llvm.umax.i32(i32 %63, i32 %59)
  %66 = tail call i32 @llvm.umin.i32(i32 %63, i32 %59)
  store i32 %66, ptr %region.sroa.0.0.i, align 4, !alias.scope !285
  %value.i79.i38.i = tail call i32 @llvm.umax.i32(i32 %value.i59.i34.i, i32 %value.i39.i30.i)
  %67 = tail call i32 @llvm.umin.i32(i32 %value.i59.i34.i, i32 %value.i39.i30.i)
  %value.i84.i39.i = tail call i32 @llvm.umax.i32(i32 %65, i32 %64)
  %68 = tail call i32 @llvm.umin.i32(i32 %65, i32 %64)
  %value.i89.i40.i = tail call i32 @llvm.umax.i32(i32 %value.i54.i33.i, i32 %value.i64.i35.i)
  %69 = tail call i32 @llvm.umin.i32(i32 %value.i54.i33.i, i32 %value.i64.i35.i)
  store i32 %value.i89.i40.i, ptr %v_b.i11.i22.i, align 4, !alias.scope !285
  %value.i94.i41.i = tail call i32 @llvm.umax.i32(i32 %68, i32 %67)
  %70 = tail call i32 @llvm.umin.i32(i32 %68, i32 %67)
  %value.i99.i42.i = tail call i32 @llvm.umax.i32(i32 %value.i84.i39.i, i32 %value.i79.i38.i)
  %71 = tail call i32 @llvm.umin.i32(i32 %value.i84.i39.i, i32 %value.i79.i38.i)
  %value.i104.i43.i = tail call i32 @llvm.umax.i32(i32 %value.i69.i36.i, i32 %69)
  %72 = tail call i32 @llvm.umin.i32(i32 %value.i69.i36.i, i32 %69)
  store i32 %value.i104.i43.i, ptr %v_b.i1.i12.i, align 4, !alias.scope !285
  %value.i109.i44.i = tail call i32 @llvm.umax.i32(i32 %70, i32 %value.i74.i37.i)
  %73 = tail call i32 @llvm.umin.i32(i32 %70, i32 %value.i74.i37.i)
  store i32 %73, ptr %v_a.i.i11.i, align 4, !alias.scope !285
  store i32 %value.i109.i44.i, ptr %v_a.i5.i16.i, align 4, !alias.scope !285
  %value.i114.i45.i = tail call i32 @llvm.umax.i32(i32 %71, i32 %value.i94.i41.i)
  %74 = tail call i32 @llvm.umin.i32(i32 %71, i32 %value.i94.i41.i)
  store i32 %74, ptr %v_b.i.i7.i, align 4, !alias.scope !285
  store i32 %value.i114.i45.i, ptr %v_a.i10.i21.i, align 4, !alias.scope !285
  %value.i119.i46.i = tail call i32 @llvm.umax.i32(i32 %72, i32 %value.i99.i42.i)
  %75 = tail call i32 @llvm.umin.i32(i32 %72, i32 %value.i99.i42.i)
  store i32 %75, ptr %v_b.i6.i17.i, align 4, !alias.scope !285
  store i32 %value.i119.i46.i, ptr %v_b.i31.i.i, align 4, !alias.scope !285
  br label %bb16.i

bb16.i:                                           ; preds = %bb12.i, %bb9.i, %bb11.i
  %presorted_len.sroa.0.0.i = phi i32 [ 13, %bb9.i ], [ 9, %bb12.i ], [ 1, %bb11.i ]
  %_5.i.i = icmp samesign ugt i32 %presorted_len.sroa.0.0.i, %region.sroa.8.0.i
  br i1 %_5.i.i, label %bb2.i.i, label %bb3.i.i

bb2.i.i:                                          ; preds = %bb16.i
  tail call void @llvm.trap()
  unreachable

bb3.i.i:                                          ; preds = %bb16.i
  %v_end.i.i = getelementptr inbounds nuw [4 x i8], ptr %region.sroa.0.0.i, i32 %region.sroa.8.0.i
  %_10.not1.i.i = icmp samesign eq i32 %region.sroa.8.0.i, %presorted_len.sroa.0.0.i
  br i1 %_10.not1.i.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb5.preheader.i.i

bb5.preheader.i.i:                                ; preds = %bb3.i.i
  %76 = getelementptr inbounds nuw [4 x i8], ptr %region.sroa.0.0.i, i32 %presorted_len.sroa.0.0.i
  br label %bb5.i.i

bb5.i.i:                                          ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i, %bb5.preheader.i.i
  %tail.sroa.0.02.i.i = phi ptr [ %_14.i.i, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i ], [ %76, %bb5.preheader.i.i ]
  %77 = getelementptr inbounds i8, ptr %tail.sroa.0.02.i.i, i32 -4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !286)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !289)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !291)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !294)
  %_3.i.i.i.i47.i = load i32, ptr %tail.sroa.0.02.i.i, align 4, !alias.scope !296, !noalias !299, !noundef !13
  %_4.i.i.i.i48.i = load i32, ptr %77, align 4, !alias.scope !300, !noalias !301, !noundef !13
  %_0.i.i.i.i.i = icmp ult i32 %_3.i.i.i.i47.i, %_4.i.i.i.i48.i
  br i1 %_0.i.i.i.i.i, label %bb4.i.i.i.preheader, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i

bb4.i.i.i.preheader:                              ; preds = %bb5.i.i
  store i32 %_4.i.i.i.i48.i, ptr %tail.sroa.0.02.i.i, align 4, !alias.scope !302
  %_18.i.i.i134 = icmp eq ptr %region.sroa.0.0.i, %77
  br i1 %_18.i.i.i134, label %bb10.i.i.i, label %bb6.i.i.i

bb4.i.i.i:                                        ; preds = %bb6.i.i.i
  store i32 %_4.i.i2.i.i.i, ptr %sift.sroa.0.0.i.i.i135, align 4, !alias.scope !302
  %_18.i.i.i = icmp eq ptr %region.sroa.0.0.i, %78
  br i1 %_18.i.i.i, label %bb10.i.i.i, label %bb6.i.i.i

bb6.i.i.i:                                        ; preds = %bb4.i.i.i.preheader, %bb4.i.i.i
  %sift.sroa.0.0.i.i.i135 = phi ptr [ %78, %bb4.i.i.i ], [ %77, %bb4.i.i.i.preheader ]
  %78 = getelementptr inbounds i8, ptr %sift.sroa.0.0.i.i.i135, i32 -4
  %_4.i.i2.i.i.i = load i32, ptr %78, align 4, !alias.scope !303, !noalias !308, !noundef !13
  %_0.i.i3.i.i.i = icmp ult i32 %_3.i.i.i.i47.i, %_4.i.i2.i.i.i
  br i1 %_0.i.i3.i.i.i, label %bb4.i.i.i, label %bb10.i.i.i

bb10.i.i.i:                                       ; preds = %bb4.i.i.i, %bb6.i.i.i, %bb4.i.i.i.preheader
  %sift.sroa.0.0.i.lcssa.i.i = phi ptr [ %region.sroa.0.0.i, %bb4.i.i.i.preheader ], [ %region.sroa.0.0.i, %bb4.i.i.i ], [ %sift.sroa.0.0.i.i.i135, %bb6.i.i.i ]
  store i32 %_3.i.i.i.i47.i, ptr %sift.sroa.0.0.i.lcssa.i.i, align 4, !alias.scope !302, !noalias !311
  br label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i: ; preds = %bb10.i.i.i, %bb5.i.i
  %_14.i.i = getelementptr inbounds nuw i8, ptr %tail.sroa.0.02.i.i, i32 4
  %_10.not.i.i = icmp eq ptr %v_end.i.i, %_14.i.i
  br i1 %_10.not.i.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb5.i.i

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i: ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i.i, %bb3.i.i
  br i1 %no_merge.i, label %bb24.sink.split.i, label %bb19.i

bb19.i:                                           ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  %_25.not.i = icmp eq ptr %region.sroa.0.0.i, %v.sroa.0.0.lcssa
  br i1 %_25.not.i, label %bb8.i, label %bb33.i

bb33.i:                                           ; preds = %bb19.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !316)
  %count1.i.i = add nsw i32 %v.sroa.15.0.lcssa, -1
  %79 = getelementptr inbounds nuw [4 x i8], ptr %stack_array.i, i32 %count1.i.i
  %80 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.0.lcssa, i32 %count1.i.i
  %81 = getelementptr i8, ptr %data.i, i32 -4
  br label %bb15.i.i

bb16.i.i:                                         ; preds = %bb15.i.i
  %left_end.i.i = getelementptr i8, ptr %_14.i.i.i, i32 4
  %right_end.i.i = getelementptr i8, ptr %_12.i.i.i, i32 4
  %_43.i.i = and i32 %v.sroa.15.0.lcssa, 1
  %_22.i.i = icmp eq i32 %_43.i.i, 0
  br i1 %_22.i.i, label %bb9.i.i, label %bb5.i49.i

bb15.i.i:                                         ; preds = %bb15.i.i, %bb33.i
  %dst.sroa.0.030.i.i = phi ptr [ %_16.i.i.i, %bb15.i.i ], [ %stack_array.i, %bb33.i ]
  %iter.sroa.0.029.i.i = phi i32 [ %_39.i.i, %bb15.i.i ], [ 0, %bb33.i ]
  %left.sroa.0.028.i.i = phi ptr [ %_14.i19.i.i, %bb15.i.i ], [ %v.sroa.0.0.lcssa, %bb33.i ]
  %right.sroa.0.027.i.i = phi ptr [ %_12.i18.i.i, %bb15.i.i ], [ %data.i, %bb33.i ]
  %left_rev.sroa.0.026.i.i = phi ptr [ %_14.i.i.i, %bb15.i.i ], [ %81, %bb33.i ]
  %right_rev.sroa.0.025.i.i = phi ptr [ %_12.i.i.i, %bb15.i.i ], [ %80, %bb33.i ]
  %dst_rev.sroa.0.024.i.i = phi ptr [ %84, %bb15.i.i ], [ %79, %bb33.i ]
  %_39.i.i = add nuw nsw i32 %iter.sroa.0.029.i.i, 1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !319)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !322)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !324), !noalias !327
  tail call void @llvm.experimental.noalias.scope.decl(metadata !330), !noalias !327
  %_3.i.i.i.i = load i32, ptr %right.sroa.0.027.i.i, align 4, !alias.scope !332, !noalias !333, !noundef !13
  %_4.i.i.i.i = load i32, ptr %left.sroa.0.028.i.i, align 4, !alias.scope !334, !noalias !335, !noundef !13
  %_0.i.i.i.i = icmp ult i32 %_3.i.i.i.i, %_4.i.i.i.i
  %is_l.i17.i.i = xor i1 %_0.i.i.i.i, true
  %82 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i, i32 %_4.i.i.i.i)
  store i32 %82, ptr %dst.sroa.0.030.i.i, align 4, !noalias !336
  %count.i.i.i = zext i1 %_0.i.i.i.i to i32
  %_12.i18.i.i = getelementptr inbounds nuw [4 x i8], ptr %right.sroa.0.027.i.i, i32 %count.i.i.i
  %count2.i.i.i = zext i1 %is_l.i17.i.i to i32
  %_14.i19.i.i = getelementptr inbounds nuw [4 x i8], ptr %left.sroa.0.028.i.i, i32 %count2.i.i.i
  %_16.i.i.i = getelementptr inbounds nuw i8, ptr %dst.sroa.0.030.i.i, i32 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !338)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !341)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !343), !noalias !346
  tail call void @llvm.experimental.noalias.scope.decl(metadata !349), !noalias !346
  %_3.i.i20.i.i = load i32, ptr %right_rev.sroa.0.025.i.i, align 4, !alias.scope !351, !noalias !352, !noundef !13
  %_4.i.i21.i.i = load i32, ptr %left_rev.sroa.0.026.i.i, align 4, !alias.scope !353, !noalias !354, !noundef !13
  %_0.i.i22.i.i = icmp ult i32 %_3.i.i20.i.i, %_4.i.i21.i.i
  %is_l.i.i.i = xor i1 %_0.i.i22.i.i, true
  %83 = tail call i32 @llvm.umax.i32(i32 %_3.i.i20.i.i, i32 %_4.i.i21.i.i)
  store i32 %83, ptr %dst_rev.sroa.0.024.i.i, align 4, !noalias !355
  %count.neg.i.i.i = sext i1 %is_l.i.i.i to i32
  %_12.i.i.i = getelementptr [4 x i8], ptr %right_rev.sroa.0.025.i.i, i32 %count.neg.i.i.i
  %count3.neg.i.i.i = sext i1 %_0.i.i22.i.i to i32
  %_14.i.i.i = getelementptr [4 x i8], ptr %left_rev.sroa.0.026.i.i, i32 %count3.neg.i.i.i
  %84 = getelementptr inbounds i8, ptr %dst_rev.sroa.0.024.i.i, i32 -4
  %exitcond.not.i.i = icmp eq i32 %_39.i.i, %len_div_26.i
  br i1 %exitcond.not.i.i, label %bb16.i.i, label %bb15.i.i

bb5.i49.i:                                        ; preds = %bb16.i.i
  %left_nonempty.i.i = icmp ult ptr %_14.i19.i.i, %left_end.i.i
  %left.sroa.0.0.right.sroa.0.0.i.i = select i1 %left_nonempty.i.i, ptr %_14.i19.i.i, ptr %_12.i18.i.i
  %85 = load i32, ptr %left.sroa.0.0.right.sroa.0.0.i.i, align 4, !alias.scope !357
  store i32 %85, ptr %_16.i.i.i, align 4, !noalias !357
  %count2.i.i = zext i1 %left_nonempty.i.i to i32
  %_26.i.i = getelementptr inbounds nuw [4 x i8], ptr %_14.i19.i.i, i32 %count2.i.i
  %_30.i.i = xor i1 %left_nonempty.i.i, true
  %count3.i.i = zext i1 %_30.i.i to i32
  %_28.i.i = getelementptr inbounds nuw [4 x i8], ptr %_12.i18.i.i, i32 %count3.i.i
  br label %bb9.i.i

bb9.i.i:                                          ; preds = %bb5.i49.i, %bb16.i.i
  %right.sroa.0.1.i.i = phi ptr [ %_12.i18.i.i, %bb16.i.i ], [ %_28.i.i, %bb5.i49.i ]
  %left.sroa.0.1.i.i = phi ptr [ %_14.i19.i.i, %bb16.i.i ], [ %_26.i.i, %bb5.i49.i ]
  %_31.i.i = icmp ne ptr %left_end.i.i, %left.sroa.0.1.i.i
  %_32.i.i = icmp ne ptr %right_end.i.i, %right.sroa.0.1.i.i
  %or.cond.i.i = select i1 %_31.i.i, i1 true, i1 %_32.i.i, !prof !358
  br i1 %or.cond.i.i, label %bb13.i.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, !prof !358

bb13.i.i:                                         ; preds = %bb9.i.i
; call core::slice::sort::shared::smallsort::panic_on_ord_violation
  tail call void @_RNvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort22panic_on_ord_violation() #21, !noalias !316
  unreachable

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i: ; preds = %bb9.i.i
  %86 = shl nuw nsw i32 %v.sroa.15.0.lcssa, 2
  call void @llvm.memcpy.p0.p0.i32(ptr nonnull align 4 %v.sroa.0.0.lcssa, ptr nonnull align 4 %stack_array.i, i32 %86, i1 false)
  br label %bb24.sink.split.i

bb24.sink.split.i:                                ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  call void @llvm.lifetime.end.p0(ptr nonnull %stack_array.i), !noalias !121
  br label %bb22

bb6:                                              ; preds = %bb5, %bb5.preheader
  %v.sroa.0.092.lcssa = phi ptr [ %0, %bb5.preheader ], [ %v.sroa.0.0.be, %bb5 ]
  %v.sroa.15.091.lcssa = phi i32 [ %1, %bb5.preheader ], [ %v.sroa.15.0.be, %bb5 ]
; call core::slice::sort::unstable::heapsort::heapsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable8heapsort8heapsortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.sroa.0.092.lcssa, i32 noundef %v.sroa.15.091.lcssa, ptr noalias nofree nonnull poison) #20
  br label %bb22

bb7:                                              ; preds = %bb5.preheader, %bb5
  %limit.sroa.0.089132 = phi i32 [ %87, %bb5 ], [ %3, %bb5.preheader ]
  %ancestor_pivot.sroa.0.090131 = phi ptr [ %ancestor_pivot.sroa.0.0.be, %bb5 ], [ %2, %bb5.preheader ]
  %v.sroa.15.091130 = phi i32 [ %v.sroa.15.0.be, %bb5 ], [ %1, %bb5.preheader ]
  %v.sroa.0.092129 = phi ptr [ %v.sroa.0.0.be, %bb5 ], [ %0, %bb5.preheader ]
  %87 = add nsw i32 %limit.sroa.0.089132, -1
  %len_div_84.i = lshr i32 %v.sroa.15.091130, 3
  %b.idx.i = shl nuw nsw i32 %len_div_84.i, 4
  %b.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 %b.idx.i
  %c.idx.i = mul nuw nsw i32 %len_div_84.i, 28
  %c.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 %c.idx.i
  %_12.i = icmp samesign ult i32 %v.sroa.15.091130, 64
  br i1 %_12.i, label %bb3.i, label %bb5.i

bb5.i:                                            ; preds = %bb7
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %self.i = tail call fastcc noundef ptr @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noundef nonnull readonly align 4 %v.sroa.0.092129, ptr noundef readonly %b.i, ptr noundef readonly %c.i, i32 noundef %len_div_84.i) #20
  br label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

bb3.i:                                            ; preds = %bb7
  tail call void @llvm.experimental.noalias.scope.decl(metadata !359)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !362)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !364), !noalias !367
  tail call void @llvm.experimental.noalias.scope.decl(metadata !370), !noalias !367
  %_3.i.i.i = load i32, ptr %v.sroa.0.092129, align 4, !alias.scope !372, !noalias !375, !noundef !13
  %_4.i.i.i = load i32, ptr %b.i, align 4, !alias.scope !377, !noalias !378, !noundef !13
  %_0.i.i.i = icmp ult i32 %_3.i.i.i, %_4.i.i.i
  %_4.i.i6.i = load i32, ptr %c.i, align 4, !alias.scope !379, !noalias !384, !noundef !13
  %_0.i.i7.i = icmp ult i32 %_3.i.i.i, %_4.i.i6.i
  %88 = xor i1 %_0.i.i.i, %_0.i.i7.i
  %_0.i.i10.i = icmp ult i32 %_4.i.i.i, %_4.i.i6.i
  %_12.i.i = xor i1 %_0.i.i.i, %_0.i.i10.i
  %c.b.i.i = select i1 %_12.i.i, ptr %c.i, ptr %b.i
  %_0.sroa.0.0.i.i = select i1 %88, ptr %v.sroa.0.092129, ptr %c.b.i.i
  br label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit: ; preds = %bb5.i, %bb3.i
  %_0.sroa.0.0.i.sink.i = phi ptr [ %_0.sroa.0.0.i.i, %bb3.i ], [ %self.i, %bb5.i ]
  %89 = ptrtoint ptr %_0.sroa.0.0.i.sink.i to i32
  %90 = ptrtoint ptr %v.sroa.0.092129 to i32
  %91 = sub nuw i32 %89, %90
  %index.sroa.0.0.i = lshr exact i32 %91, 2
  %cond.i = icmp samesign ugt i32 %v.sroa.15.091130, %index.sroa.0.0.i
  tail call void @llvm.assume(i1 %cond.i)
  %.not = icmp eq ptr %ancestor_pivot.sroa.0.090131, null
  br i1 %.not, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge, label %bb11

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge: ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %tmp.sroa.0.0.copyload.i.i.i.pre = load i32, ptr %v.sroa.0.092129, align 4, !alias.scope !387
  %_9.i.i.phi.trans.insert = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 %91
  %.pre = load i32, ptr %_9.i.i.phi.trans.insert, align 4, !alias.scope !387
  br label %bb7.i

bb22:                                             ; preds = %bb24.sink.split.i, %bb3, %bb6
  ret void

bb7.i:                                            ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge, %bb11
  %92 = phi i32 [ %.pre, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge ], [ %_4.i.i, %bb11 ]
  %tmp.sroa.0.0.copyload.i.i.i = phi i32 [ %tmp.sroa.0.0.copyload.i.i.i.pre, %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.bb7.i_crit_edge ], [ %tmp.sroa.0.0.copyload.i.i.i.pre103, %bb11 ]
  %_9.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 %91
  store i32 %92, ptr %v.sroa.0.092129, align 4, !alias.scope !387
  store i32 %tmp.sroa.0.0.copyload.i.i.i, ptr %_9.i.i, align 4, !alias.scope !387
  %data.i.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !392)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !395)
  %value.i.i = load i32, ptr %data.i.i.i, align 4, !alias.scope !397, !noalias !395, !noundef !13
  %93 = getelementptr [4 x i8], ptr %v.sroa.0.092129, i32 %v.sroa.15.091130
  %unroll_end.i.i = getelementptr i8, ptr %93, i32 -4
  %state.sroa.13.049.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 8
  %_1950.i.i = icmp ult ptr %state.sroa.13.049.i.i, %unroll_end.i.i
  %_4.i.i.i9.pre.pre.i.i = load i32, ptr %v.sroa.0.092129, align 4, !alias.scope !398, !noalias !392
  br i1 %_1950.i.i, label %bb5.i.i26, label %bb12.preheader.i.i

bb12.preheader.i.i:                               ; preds = %bb5.i.i26, %bb7.i
  %state.sroa.0.0.lcssa.i.i = phi ptr [ %data.i.i.i, %bb7.i ], [ %_16.i29.i.i, %bb5.i.i26 ]
  %state.sroa.25.0.lcssa.i.i = phi i32 [ 0, %bb7.i ], [ %99, %bb5.i.i26 ]
  %state.sroa.13.0.lcssa.i.i = phi ptr [ %state.sroa.13.049.i.i, %bb7.i ], [ %state.sroa.13.0.i.i, %bb5.i.i26 ]
  %is_done56.i.i = icmp eq ptr %93, %state.sroa.13.0.lcssa.i.i
  br i1 %is_done56.i.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i

bb14.i.i:                                         ; preds = %bb12.preheader.i.i, %bb14.i.i
  %state.sroa.25.159.i.i = phi i32 [ %95, %bb14.i.i ], [ %state.sroa.25.0.lcssa.i.i, %bb12.preheader.i.i ]
  %state.sroa.13.158.i.i = phi ptr [ %_16.i.i.i24, %bb14.i.i ], [ %state.sroa.13.0.lcssa.i.i, %bb12.preheader.i.i ]
  %state.sroa.0.157.i.i = phi ptr [ %state.sroa.13.158.i.i, %bb14.i.i ], [ %state.sroa.0.0.lcssa.i.i, %bb12.preheader.i.i ]
  %_3.i.i.i.i.i22 = load i32, ptr %state.sroa.13.158.i.i, align 4, !alias.scope !399, !noalias !404, !noundef !13
  %_0.i.i.i.i.i23 = icmp ult i32 %_3.i.i.i.i.i22, %_4.i.i.i9.pre.pre.i.i
  %left.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i32 %state.sroa.25.159.i.i
  %94 = load i32, ptr %left.i.i.i, align 4, !alias.scope !397, !noalias !410
  store i32 %94, ptr %state.sroa.0.157.i.i, align 4, !alias.scope !397, !noalias !410
  store i32 %_3.i.i.i.i.i22, ptr %left.i.i.i, align 4, !alias.scope !397, !noalias !410
  %_15.i.i.i = zext i1 %_0.i.i.i.i.i23 to i32
  %95 = add i32 %state.sroa.25.159.i.i, %_15.i.i.i
  %_16.i.i.i24 = getelementptr inbounds nuw i8, ptr %state.sroa.13.158.i.i, i32 4
  %is_done.i.i = icmp eq ptr %93, %_16.i.i.i24
  br i1 %is_done.i.i, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i

bb5.i.i26:                                        ; preds = %bb7.i, %bb5.i.i26
  %state.sroa.13.053.i.i = phi ptr [ %state.sroa.13.0.i.i, %bb5.i.i26 ], [ %state.sroa.13.049.i.i, %bb7.i ]
  %state.sroa.25.052.i.i = phi i32 [ %99, %bb5.i.i26 ], [ 0, %bb7.i ]
  %state.sroa.0.051.i.i = phi ptr [ %_16.i29.i.i, %bb5.i.i26 ], [ %data.i.i.i, %bb7.i ]
  %_3.i.i.i20.i.i = load i32, ptr %state.sroa.13.053.i.i, align 4, !alias.scope !411, !noalias !416, !noundef !13
  %_0.i.i.i22.i.i = icmp ult i32 %_3.i.i.i20.i.i, %_4.i.i.i9.pre.pre.i.i
  %left.i26.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i32 %state.sroa.25.052.i.i
  %96 = load i32, ptr %left.i26.i.i, align 4, !alias.scope !397, !noalias !422
  store i32 %96, ptr %state.sroa.0.051.i.i, align 4, !alias.scope !397, !noalias !422
  store i32 %_3.i.i.i20.i.i, ptr %left.i26.i.i, align 4, !alias.scope !397, !noalias !422
  %_15.i28.i.i = zext i1 %_0.i.i.i22.i.i to i32
  %97 = add i32 %state.sroa.25.052.i.i, %_15.i28.i.i
  %_16.i29.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.0.051.i.i, i32 8
  %_3.i.i.i32.i.i27 = load i32, ptr %_16.i29.i.i, align 4, !alias.scope !423, !noalias !428, !noundef !13
  %_0.i.i.i34.i.i = icmp ult i32 %_3.i.i.i32.i.i27, %_4.i.i.i9.pre.pre.i.i
  %left.i38.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i32 %97
  %98 = load i32, ptr %left.i38.i.i, align 4, !alias.scope !397, !noalias !434
  store i32 %98, ptr %state.sroa.13.053.i.i, align 4, !alias.scope !397, !noalias !434
  store i32 %_3.i.i.i32.i.i27, ptr %left.i38.i.i, align 4, !alias.scope !397, !noalias !434
  %_15.i40.i.i = zext i1 %_0.i.i.i34.i.i to i32
  %99 = add i32 %97, %_15.i40.i.i
  %state.sroa.13.0.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.0.051.i.i, i32 12
  %_19.i.i = icmp ult ptr %state.sroa.13.0.i.i, %unroll_end.i.i
  br i1 %_19.i.i, label %bb5.i.i26, label %bb12.preheader.i.i

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i: ; preds = %bb14.i.i, %bb12.preheader.i.i
  %state.sroa.0.1.lcssa.i.i = phi ptr [ %state.sroa.0.0.lcssa.i.i, %bb12.preheader.i.i ], [ %state.sroa.13.158.i.i, %bb14.i.i ]
  %state.sroa.25.1.lcssa.i.i = phi i32 [ %state.sroa.25.0.lcssa.i.i, %bb12.preheader.i.i ], [ %95, %bb14.i.i ]
  %_0.i.i.i10.i.i = icmp ult i32 %value.i.i, %_4.i.i.i9.pre.pre.i.i
  %left.i14.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i32 %state.sroa.25.1.lcssa.i.i
  %100 = load i32, ptr %left.i14.i.i, align 4, !alias.scope !397, !noalias !435
  store i32 %100, ptr %state.sroa.0.1.lcssa.i.i, align 4, !alias.scope !397, !noalias !435
  store i32 %value.i.i, ptr %left.i14.i.i, align 4, !alias.scope !397, !noalias !435
  %_15.i16.i.i = zext i1 %_0.i.i.i10.i.i to i32
  %101 = add i32 %state.sroa.25.1.lcssa.i.i, %_15.i16.i.i
  %_15.not.i = icmp ugt i32 %v.sroa.15.091130, %101
  br i1 %_15.not.i, label %_RNvMNtCsif6UbKzGJsO_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit, label %bb9.i25

bb9.i25:                                          ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  tail call void @llvm.trap()
  unreachable

_RNvMNtCsif6UbKzGJsO_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit: ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit.i
  %_9.i5.i = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.092129, i32 %101
  %tmp.sroa.0.0.copyload.i.i6.i = load i32, ptr %v.sroa.0.092129, align 4, !alias.scope !439
  %102 = load i32, ptr %_9.i5.i, align 4, !alias.scope !439
  store i32 %102, ptr %v.sroa.0.092129, align 4, !alias.scope !439
  store i32 %tmp.sroa.0.0.copyload.i.i6.i, ptr %_9.i5.i, align 4, !alias.scope !439
  %data.i.i30 = getelementptr inbounds nuw i8, ptr %_9.i5.i, i32 4
  %103 = xor i32 %101, -1
  %len.i.i31 = add i32 %v.sroa.15.091130, %103
; call core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %v.sroa.0.092129, i32 noundef %101, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable_or_null(4) %ancestor_pivot.sroa.0.090131, i32 noundef %87, ptr noalias nofree noundef nonnull %is_less) #20
  br label %bb1.backedge

bb11:                                             ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics.exit
  %_18 = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 %91
  tail call void @llvm.experimental.noalias.scope.decl(metadata !442)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !445)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !447)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !450)
  %_3.i.i = load i32, ptr %ancestor_pivot.sroa.0.090131, align 4, !alias.scope !452, !noalias !453, !noundef !13
  %_4.i.i = load i32, ptr %_18, align 4, !alias.scope !453, !noalias !452, !noundef !13
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %tmp.sroa.0.0.copyload.i.i.i.pre103 = load i32, ptr %v.sroa.0.092129, align 4
  br i1 %_0.i.i, label %bb7.i, label %bb7.i39

bb7.i39:                                          ; preds = %bb11
  store i32 %_4.i.i, ptr %v.sroa.0.092129, align 4, !alias.scope !454
  store i32 %tmp.sroa.0.0.copyload.i.i.i.pre103, ptr %_18, align 4, !alias.scope !454
  %data.i.i.i42 = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !459)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !462)
  %value.i.i43 = load i32, ptr %data.i.i.i42, align 4, !alias.scope !464, !noalias !462, !noundef !13
  %104 = getelementptr [4 x i8], ptr %v.sroa.0.092129, i32 %v.sroa.15.091130
  %unroll_end.i.i44 = getelementptr i8, ptr %104, i32 -4
  %state.sroa.13.049.i.i45 = getelementptr inbounds nuw i8, ptr %v.sroa.0.092129, i32 8
  %_1950.i.i46 = icmp ult ptr %state.sroa.13.049.i.i45, %unroll_end.i.i44
  %_3.i.i.i.i8.pre.pre.i.i = load i32, ptr %v.sroa.0.092129, align 4, !alias.scope !465, !noalias !459
  br i1 %_1950.i.i46, label %bb5.i.i68, label %bb12.preheader.i.i47

bb12.preheader.i.i47:                             ; preds = %bb5.i.i68, %bb7.i39
  %state.sroa.0.0.lcssa.i.i48 = phi ptr [ %data.i.i.i42, %bb7.i39 ], [ %_16.i29.i.i74, %bb5.i.i68 ]
  %state.sroa.25.0.lcssa.i.i49 = phi i32 [ 0, %bb7.i39 ], [ %110, %bb5.i.i68 ]
  %state.sroa.13.0.lcssa.i.i50 = phi ptr [ %state.sroa.13.049.i.i45, %bb7.i39 ], [ %state.sroa.13.0.i.i77, %bb5.i.i68 ]
  %is_done56.i.i51 = icmp eq ptr %104, %state.sroa.13.0.lcssa.i.i50
  br i1 %is_done56.i.i51, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i52

bb14.i.i52:                                       ; preds = %bb12.preheader.i.i47, %bb14.i.i52
  %state.sroa.25.159.i.i53 = phi i32 [ %106, %bb14.i.i52 ], [ %state.sroa.25.0.lcssa.i.i49, %bb12.preheader.i.i47 ]
  %state.sroa.13.158.i.i54 = phi ptr [ %_16.i.i.i58, %bb14.i.i52 ], [ %state.sroa.13.0.lcssa.i.i50, %bb12.preheader.i.i47 ]
  %state.sroa.0.157.i.i55 = phi ptr [ %state.sroa.13.158.i.i54, %bb14.i.i52 ], [ %state.sroa.0.0.lcssa.i.i48, %bb12.preheader.i.i47 ]
  %_4.i.i.i.i.i.i = load i32, ptr %state.sroa.13.158.i.i54, align 4, !alias.scope !466, !noalias !473, !noundef !13
  %_0.i.i.i.i.i.i = icmp uge i32 %_3.i.i.i.i8.pre.pre.i.i, %_4.i.i.i.i.i.i
  %left.i.i.i56 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i42, i32 %state.sroa.25.159.i.i53
  %105 = load i32, ptr %left.i.i.i56, align 4, !alias.scope !464, !noalias !480
  store i32 %105, ptr %state.sroa.0.157.i.i55, align 4, !alias.scope !464, !noalias !480
  store i32 %_4.i.i.i.i.i.i, ptr %left.i.i.i56, align 4, !alias.scope !464, !noalias !480
  %_15.i.i.i57 = zext i1 %_0.i.i.i.i.i.i to i32
  %106 = add i32 %state.sroa.25.159.i.i53, %_15.i.i.i57
  %_16.i.i.i58 = getelementptr inbounds nuw i8, ptr %state.sroa.13.158.i.i54, i32 4
  %is_done.i.i59 = icmp eq ptr %104, %_16.i.i.i58
  br i1 %is_done.i.i59, label %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i, label %bb14.i.i52

bb5.i.i68:                                        ; preds = %bb7.i39, %bb5.i.i68
  %state.sroa.13.053.i.i69 = phi ptr [ %state.sroa.13.0.i.i77, %bb5.i.i68 ], [ %state.sroa.13.049.i.i45, %bb7.i39 ]
  %state.sroa.25.052.i.i70 = phi i32 [ %110, %bb5.i.i68 ], [ 0, %bb7.i39 ]
  %state.sroa.0.051.i.i71 = phi ptr [ %_16.i29.i.i74, %bb5.i.i68 ], [ %data.i.i.i42, %bb7.i39 ]
  %_4.i.i.i.i21.i.i = load i32, ptr %state.sroa.13.053.i.i69, align 4, !alias.scope !481, !noalias !488, !noundef !13
  %_0.i.i.i.i22.i.i = icmp uge i32 %_3.i.i.i.i8.pre.pre.i.i, %_4.i.i.i.i21.i.i
  %left.i26.i.i72 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i42, i32 %state.sroa.25.052.i.i70
  %107 = load i32, ptr %left.i26.i.i72, align 4, !alias.scope !464, !noalias !495
  store i32 %107, ptr %state.sroa.0.051.i.i71, align 4, !alias.scope !464, !noalias !495
  store i32 %_4.i.i.i.i21.i.i, ptr %left.i26.i.i72, align 4, !alias.scope !464, !noalias !495
  %_15.i28.i.i73 = zext i1 %_0.i.i.i.i22.i.i to i32
  %108 = add i32 %state.sroa.25.052.i.i70, %_15.i28.i.i73
  %_16.i29.i.i74 = getelementptr inbounds nuw i8, ptr %state.sroa.0.051.i.i71, i32 8
  %_4.i.i.i.i33.i.i = load i32, ptr %_16.i29.i.i74, align 4, !alias.scope !496, !noalias !503, !noundef !13
  %_0.i.i.i.i34.i.i = icmp uge i32 %_3.i.i.i.i8.pre.pre.i.i, %_4.i.i.i.i33.i.i
  %left.i38.i.i75 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i42, i32 %108
  %109 = load i32, ptr %left.i38.i.i75, align 4, !alias.scope !464, !noalias !510
  store i32 %109, ptr %state.sroa.13.053.i.i69, align 4, !alias.scope !464, !noalias !510
  store i32 %_4.i.i.i.i33.i.i, ptr %left.i38.i.i75, align 4, !alias.scope !464, !noalias !510
  %_15.i40.i.i76 = zext i1 %_0.i.i.i.i34.i.i to i32
  %110 = add i32 %108, %_15.i40.i.i76
  %state.sroa.13.0.i.i77 = getelementptr inbounds nuw i8, ptr %state.sroa.0.051.i.i71, i32 12
  %_19.i.i78 = icmp ult ptr %state.sroa.13.0.i.i77, %unroll_end.i.i44
  br i1 %_19.i.i78, label %bb5.i.i68, label %bb12.preheader.i.i47

_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i: ; preds = %bb14.i.i52, %bb12.preheader.i.i47
  %state.sroa.0.1.lcssa.i.i60 = phi ptr [ %state.sroa.0.0.lcssa.i.i48, %bb12.preheader.i.i47 ], [ %state.sroa.13.158.i.i54, %bb14.i.i52 ]
  %state.sroa.25.1.lcssa.i.i61 = phi i32 [ %state.sroa.25.0.lcssa.i.i49, %bb12.preheader.i.i47 ], [ %106, %bb14.i.i52 ]
  %_0.i.i.i.i10.i.i = icmp uge i32 %_3.i.i.i.i8.pre.pre.i.i, %value.i.i43
  %left.i14.i.i62 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i42, i32 %state.sroa.25.1.lcssa.i.i61
  %111 = load i32, ptr %left.i14.i.i62, align 4, !alias.scope !464, !noalias !511
  store i32 %111, ptr %state.sroa.0.1.lcssa.i.i60, align 4, !alias.scope !464, !noalias !511
  store i32 %value.i.i43, ptr %left.i14.i.i62, align 4, !alias.scope !464, !noalias !511
  %_15.i16.i.i63 = zext i1 %_0.i.i.i.i10.i.i to i32
  %112 = add i32 %state.sroa.25.1.lcssa.i.i61, %_15.i16.i.i63
  %_15.not.i64 = icmp ugt i32 %v.sroa.15.091130, %112
  br i1 %_15.not.i64, label %bb24, label %bb9.i65

bb9.i65:                                          ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i
  tail call void @llvm.trap()
  unreachable

bb24:                                             ; preds = %_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics.exit.i
  %_9.i5.i66 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.092129, i32 %112
  %tmp.sroa.0.0.copyload.i.i6.i67 = load i32, ptr %v.sroa.0.092129, align 4, !alias.scope !515
  %113 = load i32, ptr %_9.i5.i66, align 4, !alias.scope !515
  store i32 %113, ptr %v.sroa.0.092129, align 4, !alias.scope !515
  store i32 %tmp.sroa.0.0.copyload.i.i6.i67, ptr %_9.i5.i66, align 4, !alias.scope !515
  %index = add nuw nsw i32 %112, 1
  %new_len = sub nuw i32 %v.sroa.15.091130, %index
  %_49 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.092129, i32 %index
  br label %bb1.backedge

bb1.backedge:                                     ; preds = %bb24, %_RNvMNtCsif6UbKzGJsO_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit
  %ancestor_pivot.sroa.0.0.be = phi ptr [ %_9.i5.i, %_RNvMNtCsif6UbKzGJsO_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit ], [ null, %bb24 ]
  %v.sroa.15.0.be = phi i32 [ %len.i.i31, %_RNvMNtCsif6UbKzGJsO_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit ], [ %new_len, %bb24 ]
  %v.sroa.0.0.be = phi ptr [ %data.i.i30, %_RNvMNtCsif6UbKzGJsO_4core5sliceSm12split_at_mutCshuLBvXhsfvS_9analytics.exit ], [ %_49, %bb24 ]
  %_5 = icmp ult i32 %v.sroa.15.0.be, 33
  br i1 %_5, label %bb3, label %bb5
}

; <alloc::raw_vec::RawVec<u32>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef align 4 captures(none) dereferenceable(8) %self) unnamed_addr #5 {
start:
  %self1 = load i32, ptr %self, align 4, !range !518, !noundef !13
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i32, i32 } @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef align 4 dereferenceable(8) %self, i32 noundef %self1) #20
  %1 = extractvalue { i32, i32 } %0, 0
  %.not = icmp eq i32 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !519

bb2:                                              ; preds = %start
  %2 = extractvalue { i32, i32 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %1, i32 %2) #21
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCshuLBvXhsfvS_9analytics(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([12 x i8]) align 4 captures(none) dereferenceable(12) initializes((0, 8)) %_0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 4, -1) %cap) unnamed_addr #6 {
start:
  %_32.0 = shl i32 %cap, 2
  %_32.1 = icmp ult i32 %cap, 1073741824
  %_37 = icmp ult i32 %_32.0, 2147483645
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !520

bb12:                                             ; preds = %start
  %self1.i = load i32, ptr %self, align 4, !range !518, !alias.scope !521, !noalias !524, !noundef !13
  %0 = icmp eq i32 %self1.i, 0
  br i1 %0, label %bb4.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  store i32 0, ptr %1, align 4
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i32 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_15.i = load ptr, ptr %2, align 4, !alias.scope !521, !noalias !524, !nonnull !13, !noundef !13
  %cond.i.i = icmp ule i32 %alloc_size.i, %_32.0
  tail call void @llvm.assume(i1 %cond.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr noundef nonnull %_15.i, i32 noundef %alloc_size.i, i32 noundef 4, i32 noundef range(i32 0, 2147483645) %_32.0) #20
  br label %bb7

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) %_32.0, i32 noundef 4) #20
  br label %bb7

bb7:                                              ; preds = %bb4.i.i, %bb3
  %raw_ptr.i.i.pn = phi ptr [ %raw_ptr.i.i, %bb3 ], [ %3, %bb4.i.i ]
  %4 = icmp eq ptr %raw_ptr.i.i.pn, null
  %5 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  %6 = getelementptr inbounds nuw i8, ptr %_0, i32 8
  br i1 %4, label %bb18, label %bb19

bb18:                                             ; preds = %bb7
  store i32 4, ptr %5, align 4
  store i32 %_32.0, ptr %6, align 4
  br label %bb8

bb19:                                             ; preds = %bb7
  store ptr %raw_ptr.i.i.pn, ptr %5, align 4
  store i32 %_32.0, ptr %6, align 4
  br label %bb8

bb8:                                              ; preds = %bb19, %bb18, %bb14
  %.sink = phi i32 [ 0, %bb19 ], [ 1, %bb18 ], [ 1, %bb14 ]
  store i32 %.sink, ptr %_0, align 4
  ret void
}

; <alloc::raw_vec::RawVecInner>::grow_amortized
; Function Attrs: cold nounwind
define internal fastcc { i32, i32 } @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 0, -2147483648) %len) unnamed_addr #6 {
start:
  %self3 = alloca [12 x i8], align 4
  %_25.0 = add nuw i32 %len, 1
  %self5 = load i32, ptr %self, align 4, !range !518, !noundef !13
  %v16 = shl nuw i32 %self5, 1
  %cap = tail call i32 @llvm.umax.i32(i32 %v16, i32 %_25.0)
  %cap7 = tail call i32 @llvm.umax.i32(i32 %cap, i32 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef sret([12 x i8]) align 4 captures(none) dereferenceable(12) %self3, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(8) %self, i32 noundef %cap7) #20
  %_37 = load i32, ptr %self3, align 4, !range !526, !noundef !13
  %0 = trunc nuw i32 %_37 to i1
  %1 = getelementptr inbounds nuw i8, ptr %self3, i32 4
  br i1 %0, label %bb18, label %bb19

bb6:                                              ; preds = %bb18, %bb19
  %_0.sroa.5.0 = phi i32 [ undef, %bb19 ], [ %e.1, %bb18 ]
  %_0.sroa.0.0 = phi i32 [ -1, %bb19 ], [ %e.0, %bb18 ]
  %2 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.0, 0
  %3 = insertvalue { i32, i32 } %2, i32 %_0.sroa.5.0, 1
  ret { i32, i32 } %3

bb18:                                             ; preds = %start
  %e.0 = load i32, ptr %1, align 4, !range !527, !noundef !13
  %4 = getelementptr inbounds nuw i8, ptr %self3, i32 8
  %e.1 = load i32, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  br label %bb6

bb19:                                             ; preds = %start
  %v.0 = load ptr, ptr %1, align 4, !nonnull !13, !noundef !13
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  %5 = getelementptr inbounds nuw i8, ptr %self, i32 4
  store ptr %v.0, ptr %5, align 4
  %6 = icmp sgt i32 %cap7, -1
  tail call void @llvm.assume(i1 %6)
  store i32 %cap7, ptr %self, align 4
  br label %bb6
}

; Function Attrs: nounwind
define dso_local void @analyze_logs(ptr nofree noundef readonly captures(address) %records_ptr, i32 noundef %count, ptr nofree noundef writeonly captures(none) %out) unnamed_addr #4 {
start:
  %_82 = alloca [0 x i8], align 1
  %latencies = alloca [12 x i8], align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %latencies)
  %_32.0.i = shl i32 %count, 2
  %_32.1.i = icmp ult i32 %count, 1073741824
  %_37.i = icmp ult i32 %_32.0.i, 2147483645
  %or.cond.i = and i1 %_32.1.i, %_37.i
  br i1 %or.cond.i, label %bb15.i, label %bb18, !prof !520

bb15.i:                                           ; preds = %start
  %0 = icmp eq i32 %_32.0.i, 0
  br i1 %0, label %bb19, label %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i

_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i: ; preds = %bb15.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20, !noalias !528
; call __rustc::__rust_alloc
  %1 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) %_32.0.i, i32 noundef 4) #20, !noalias !528
  %2 = icmp eq ptr %1, null
  br i1 %2, label %bb18, label %bb10.i

bb10.i:                                           ; preds = %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i
  %3 = ptrtoint ptr %1 to i32
  br label %bb19

bb18:                                             ; preds = %start, %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i
  %_40.sroa.4.0.ph = phi i32 [ 4, %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %_40.sroa.4.0.ph, i32 %_32.0.i) #21
  unreachable

bb19:                                             ; preds = %bb10.i, %bb15.i
  %_40.sroa.4.0 = phi i32 [ %count, %bb10.i ], [ 0, %bb15.i ]
  %_40.sroa.10.0 = phi i32 [ %3, %bb10.i ], [ 4, %bb15.i ]
  %4 = inttoptr i32 %_40.sroa.10.0 to ptr
  %_43 = icmp samesign ule i32 %count, %_40.sroa.4.0
  tail call void @llvm.assume(i1 %_43)
  store i32 %_40.sroa.4.0, ptr %latencies, align 4
  %5 = getelementptr inbounds nuw i8, ptr %latencies, i32 4
  store ptr %4, ptr %5, align 4
  %6 = getelementptr inbounds nuw i8, ptr %latencies, i32 8
  store i32 0, ptr %6, align 4
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %records_ptr) ]
  %_52.idx = mul nuw nsw i32 %count, 24
  %_52 = getelementptr inbounds nuw i8, ptr %records_ptr, i32 %_52.idx
  %_5921 = icmp eq i32 %count, 0
  br i1 %_5921, label %bb15, label %bb21

bb21:                                             ; preds = %bb19, %bb9
  %_8032 = phi ptr [ %_8033, %bb9 ], [ %4, %bb19 ]
  %_72 = phi i32 [ %_7230, %bb9 ], [ 0, %bb19 ]
  %api_count.sroa.0.026 = phi i32 [ %api_count.sroa.0.1, %bb9 ], [ 0, %bb19 ]
  %err_count.sroa.0.025 = phi i32 [ %spec.select, %bb9 ], [ 0, %bb19 ]
  %total_bytes.sroa.0.024 = phi i64 [ %8, %bb9 ], [ 0, %bb19 ]
  %iter.sroa.0.023 = phi ptr [ %_65, %bb9 ], [ %records_ptr, %bb19 ]
  %path_hash.sroa.0.022 = phi i32 [ %path_hash.sroa.0.1, %bb9 ], [ 0, %bb19 ]
  %_65 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i32 24
  %7 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i32 12
  %_12 = load i32, ptr %7, align 4, !noundef !13
  %_11 = zext i32 %_12 to i64
  %8 = add i64 %total_bytes.sroa.0.024, %_11
  %9 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i32 4
  %_14 = load i32, ptr %9, align 4, !noundef !13
  %_13 = icmp ugt i32 %_14, 499
  %10 = zext i1 %_13 to i32
  %spec.select = add i32 %err_count.sroa.0.025, %10
  %11 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i32 16
  %_16 = load ptr, ptr %11, align 4, !noundef !13
  %12 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i32 20
  %_17 = load i32, ptr %12, align 4, !noundef !13
  %_2.i = icmp samesign ugt i32 %_17, 4
  br i1 %_2.i, label %bb2.i10, label %bb9

bb2.i10:                                          ; preds = %bb21
  %_4.i = load i8, ptr %_16, align 1, !alias.scope !531, !noundef !13
  %13 = icmp eq i8 %_4.i, 47
  br i1 %13, label %bb4.i, label %bb9

bb4.i:                                            ; preds = %bb2.i10
  %14 = getelementptr inbounds nuw i8, ptr %_16, i32 1
  %_6.i = load i8, ptr %14, align 1, !alias.scope !531, !noundef !13
  %15 = icmp eq i8 %_6.i, 97
  br i1 %15, label %bb6.i, label %bb9

bb6.i:                                            ; preds = %bb4.i
  %16 = getelementptr inbounds nuw i8, ptr %_16, i32 2
  %_8.i = load i8, ptr %16, align 1, !alias.scope !531, !noundef !13
  %17 = icmp eq i8 %_8.i, 112
  br i1 %17, label %bb8.i, label %bb9

bb8.i:                                            ; preds = %bb6.i
  %18 = getelementptr inbounds nuw i8, ptr %_16, i32 3
  %_10.i = load i8, ptr %18, align 1, !alias.scope !531, !noundef !13
  %19 = icmp eq i8 %_10.i, 105
  br i1 %19, label %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit, label %bb9

_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit: ; preds = %bb8.i
  %20 = getelementptr inbounds nuw i8, ptr %_16, i32 4
  %_12.i = load i8, ptr %20, align 1, !alias.scope !531, !noundef !13
  %21 = icmp eq i8 %_12.i, 47
  br i1 %21, label %bb7, label %bb9

bb20:                                             ; preds = %bb9
  %_70.pre = load ptr, ptr %5, align 4
  %_83 = icmp ult i32 %_7230, 2
  br i1 %_83, label %bb26, label %bb28, !prof !534

bb9:                                              ; preds = %bb21, %bb2.i10, %bb4.i, %bb6.i, %bb8.i, %bb25, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit
  %_8033 = phi ptr [ %_80, %bb25 ], [ %_8032, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %_8032, %bb8.i ], [ %_8032, %bb6.i ], [ %_8032, %bb4.i ], [ %_8032, %bb2.i10 ], [ %_8032, %bb21 ]
  %_7230 = phi i32 [ %24, %bb25 ], [ %_72, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %_72, %bb8.i ], [ %_72, %bb6.i ], [ %_72, %bb4.i ], [ %_72, %bb2.i10 ], [ %_72, %bb21 ]
  %path_hash.sroa.0.1 = phi i32 [ %25, %bb25 ], [ %path_hash.sroa.0.022, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %path_hash.sroa.0.022, %bb8.i ], [ %path_hash.sroa.0.022, %bb6.i ], [ %path_hash.sroa.0.022, %bb4.i ], [ %path_hash.sroa.0.022, %bb2.i10 ], [ %path_hash.sroa.0.022, %bb21 ]
  %api_count.sroa.0.1 = phi i32 [ %22, %bb25 ], [ %api_count.sroa.0.026, %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit ], [ %api_count.sroa.0.026, %bb8.i ], [ %api_count.sroa.0.026, %bb6.i ], [ %api_count.sroa.0.026, %bb4.i ], [ %api_count.sroa.0.026, %bb2.i10 ], [ %api_count.sroa.0.026, %bb21 ]
  %_59 = icmp eq ptr %_65, %_52
  br i1 %_59, label %bb20, label %bb21

bb7:                                              ; preds = %_RNvCshuLBvXhsfvS_9analytics15starts_with_api.exit
  %22 = add i32 %api_count.sroa.0.026, 1
  %23 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.023, i32 8
  %_19 = load i32, ptr %23, align 4, !noundef !13
  %_79 = load i32, ptr %latencies, align 4, !range !518, !noundef !13
  %_73 = icmp eq i32 %_72, %_79
  br i1 %_73, label %bb22, label %bb25

bb22:                                             ; preds = %bb7
; call <alloc::raw_vec::RawVec<u32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %latencies) #20
  %_80.pre = load ptr, ptr %5, align 4
  br label %bb25

bb25:                                             ; preds = %bb7, %bb22
  %_80 = phi ptr [ %_8032, %bb7 ], [ %_80.pre, %bb22 ]
  %_77 = getelementptr inbounds nuw [4 x i8], ptr %_80, i32 %_72
  store i32 %_19, ptr %_77, align 4
  %24 = add i32 %_72, 1
  store i32 %24, ptr %6, align 4
  %_21 = load ptr, ptr %11, align 4, !noundef !13
  %_22 = load i32, ptr %12, align 4, !noundef !13
; call analytics::fnv1a_32
  %h = tail call noundef i32 @_RNvCshuLBvXhsfvS_9analytics8fnv1a_32(ptr noundef %_21, i32 noundef %_22) #20
  %_24 = mul i32 %path_hash.sroa.0.022, 31
  %25 = add i32 %h, %_24
  br label %bb9

bb28:                                             ; preds = %bb20
  %_84 = icmp ult i32 %_7230, 21
  br i1 %_84, label %bb30, label %bb31, !prof !519

bb31:                                             ; preds = %bb28
; call core::slice::sort::unstable::ipnsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  call void @_RINvNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable7ipnsortmNvYmNtNtB8_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %_70.pre, i32 noundef %_7230, ptr noalias nofree noundef nonnull %_82) #20
  br label %bb26.thread

bb30:                                             ; preds = %bb28
; call core::slice::sort::shared::smallsort::insertion_sort_shift_left::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics(ptr noalias nofree noundef nonnull align 4 %_70.pre, i32 noundef %_7230, i32 noundef 1) #20
  br label %bb26.thread

bb26.thread:                                      ; preds = %bb30, %bb31
  %_9019 = icmp ult i32 %_7230, 536870912
  call void @llvm.assume(i1 %_9019)
  br label %bb11

bb26:                                             ; preds = %bb20
  %_27 = icmp eq i32 %_7230, 0
  br i1 %_27, label %bb15, label %bb11

bb11:                                             ; preds = %bb26.thread, %bb26
  %_6944 = phi i32 [ %_7230, %bb26.thread ], [ 1, %bb26 ]
  %_29 = mul i32 %_6944, 95
  %26 = udiv i32 %_29, 100
  %27 = add nsw i32 %_6944, -1
  %spec.select9 = call i32 @llvm.umin.i32(i32 %26, i32 %27)
  %_98 = icmp samesign ult i32 %spec.select9, %_6944
  br i1 %_98, label %bb33, label %panic

bb33:                                             ; preds = %bb11
  %_34 = getelementptr inbounds nuw [4 x i8], ptr %_70.pre, i32 %spec.select9
  %28 = load i32, ptr %_34, align 4, !noundef !13
  br label %bb15

panic:                                            ; preds = %bb11
; call core::panicking::panic_bounds_check
  call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %spec.select9, i32 noundef %_6944, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_44dc6cdd5c17990b6bcdda2304db7401) #21
  unreachable

bb15:                                             ; preds = %bb19, %bb26, %bb33
  %api_count.sroa.0.0.lcssa59 = phi i32 [ %api_count.sroa.0.1, %bb33 ], [ %api_count.sroa.0.1, %bb26 ], [ 0, %bb19 ]
  %err_count.sroa.0.0.lcssa56 = phi i32 [ %spec.select, %bb33 ], [ %spec.select, %bb26 ], [ 0, %bb19 ]
  %total_bytes.sroa.0.0.lcssa53 = phi i64 [ %8, %bb33 ], [ %8, %bb26 ], [ 0, %bb19 ]
  %path_hash.sroa.0.0.lcssa50 = phi i32 [ %path_hash.sroa.0.1, %bb33 ], [ %path_hash.sroa.0.1, %bb26 ], [ 0, %bb19 ]
  %_7048 = phi ptr [ %_70.pre, %bb33 ], [ %_70.pre, %bb26 ], [ %4, %bb19 ]
  %p95.sroa.0.0 = phi i32 [ %28, %bb33 ], [ 0, %bb26 ], [ 0, %bb19 ]
  store i32 %count, ptr %out, align 8
  %_35.sroa.4.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i32 4
  store i32 %api_count.sroa.0.0.lcssa59, ptr %_35.sroa.4.0.out.sroa_idx, align 4
  %_35.sroa.5.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i32 8
  store i32 %err_count.sroa.0.0.lcssa56, ptr %_35.sroa.5.0.out.sroa_idx, align 8
  %_35.sroa.6.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i32 12
  store i32 %p95.sroa.0.0, ptr %_35.sroa.6.0.out.sroa_idx, align 4
  %_35.sroa.7.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i32 16
  store i64 %total_bytes.sroa.0.0.lcssa53, ptr %_35.sroa.7.0.out.sroa_idx, align 8
  %_35.sroa.8.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i32 24
  store i32 %path_hash.sroa.0.0.lcssa50, ptr %_35.sroa.8.0.out.sroa_idx, align 8
  call void @llvm.experimental.noalias.scope.decl(metadata !535)
  call void @llvm.experimental.noalias.scope.decl(metadata !538)
  call void @llvm.experimental.noalias.scope.decl(metadata !541)
  call void @llvm.experimental.noalias.scope.decl(metadata !544)
  %self1.i.i.i.i.i = load i32, ptr %latencies, align 4, !range !518, !alias.scope !547, !noalias !550, !noundef !13
  %29 = icmp eq i32 %self1.i.i.i.i.i, 0
  br i1 %29, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb15
  %alloc_size.i.i.i.i.i = shl nuw i32 %self1.i.i.i.i.i, 2
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_7048, i32 noundef %alloc_size.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #20, !noalias !552
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics.exit: ; preds = %bb15, %bb2.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %latencies)
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i32(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i32, i1 immarg) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #9

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #10

; core::slice::sort::shared::smallsort::panic_on_ord_violation
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort22panic_on_ord_violation() unnamed_addr #11

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #12

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #13

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #14

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i32 noundef, i32 allocalign noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #15

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #4

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef, i32 allocalign noundef range(i32 1, -2147483647)) unnamed_addr #16

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef range(i32 0, -2147483647), i32) unnamed_addr #17

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #13

; analytics::fnv1a_32
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCshuLBvXhsfvS_9analytics8fnv1a_32(ptr noundef, i32 noundef) unnamed_addr #18

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #19

attributes #0 = { noinline nounwind "target-cpu"="generic" }
attributes #1 = { nofree nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none) "target-cpu"="generic" }
attributes #2 = { nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="generic" }
attributes #3 = { nofree noinline norecurse nosync nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="generic" }
attributes #4 = { nounwind "target-cpu"="generic" }
attributes #5 = { cold noinline nounwind "target-cpu"="generic" }
attributes #6 = { cold nounwind "target-cpu"="generic" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #9 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #11 = { cold noinline noreturn nounwind "target-cpu"="generic" }
attributes #12 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" }
attributes #13 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #14 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #15 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #16 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" }
attributes #17 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" }
attributes #18 = { nounwind "target-cpu"="generic" "wasm-import-module"="codec" "wasm-import-name"="fnv1a_32" }
attributes #19 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #20 = { nounwind }
attributes #21 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!3 = distinct !{!3, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!4 = !{!5}
!5 = distinct !{!5, !3, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!6 = !{!7}
!7 = distinct !{!7, !8, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!8 = distinct !{!8, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!9 = !{!10}
!10 = distinct !{!10, !8, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!11 = !{!7, !2}
!12 = !{!10, !5}
!13 = !{}
!14 = !{!15, !17}
!15 = distinct !{!15, !16, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!16 = distinct !{!16, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!17 = distinct !{!17, !18, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!18 = distinct !{!18, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!19 = !{!20, !21}
!20 = distinct !{!20, !16, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!21 = distinct !{!21, !18, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!22 = !{!23, !25}
!23 = distinct !{!23, !24, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!24 = distinct !{!24, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!25 = distinct !{!25, !26, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!26 = distinct !{!26, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!27 = !{!28, !29}
!28 = distinct !{!28, !24, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!29 = distinct !{!29, !26, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!30 = !{!31, !33}
!31 = distinct !{!31, !32, !"_RINvNvMNtCsif6UbKzGJsO_4core5sliceSp7reverse7revswapmECshuLBvXhsfvS_9analytics: %a.0"}
!32 = distinct !{!32, !"_RINvNvMNtCsif6UbKzGJsO_4core5sliceSp7reverse7revswapmECshuLBvXhsfvS_9analytics"}
!33 = distinct !{!33, !34, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm7reverseCshuLBvXhsfvS_9analytics: %self.0"}
!34 = distinct !{!34, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm7reverseCshuLBvXhsfvS_9analytics"}
!35 = !{!36}
!36 = distinct !{!36, !32, !"_RINvNvMNtCsif6UbKzGJsO_4core5sliceSp7reverse7revswapmECshuLBvXhsfvS_9analytics: %b.0"}
!37 = !{!36, !33}
!38 = !{!31}
!39 = !{!40}
!40 = distinct !{!40, !41, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!41 = distinct !{!41, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!42 = !{!43}
!43 = distinct !{!43, !41, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!44 = !{!45}
!45 = distinct !{!45, !46, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!46 = distinct !{!46, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!47 = !{!48}
!48 = distinct !{!48, !49, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %c"}
!49 = distinct !{!49, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!50 = !{!51}
!51 = distinct !{!51, !46, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!52 = !{!45, !40}
!53 = !{!51, !43, !48}
!54 = !{!51, !43}
!55 = !{!45, !40, !48}
!56 = !{!57, !59}
!57 = distinct !{!57, !58, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!58 = distinct !{!58, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!59 = distinct !{!59, !60, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!60 = distinct !{!60, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!61 = !{!62, !63}
!62 = distinct !{!62, !58, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!63 = distinct !{!63, !60, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!64 = !{!65}
!65 = distinct !{!65, !66, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!66 = distinct !{!66, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!67 = !{!68}
!68 = distinct !{!68, !66, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!69 = !{!70}
!70 = distinct !{!70, !71, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!71 = distinct !{!71, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!72 = !{!73}
!73 = distinct !{!73, !71, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!74 = !{!70, !65}
!75 = !{!73, !68}
!76 = !{!77, !79}
!77 = distinct !{!77, !78, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!78 = distinct !{!78, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!79 = distinct !{!79, !80, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!80 = distinct !{!80, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!81 = !{!82, !83}
!82 = distinct !{!82, !78, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!83 = distinct !{!83, !80, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!84 = !{!85, !87}
!85 = distinct !{!85, !86, !"_RNvXs5_NtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics: %self"}
!86 = distinct !{!86, !"_RNvXs5_NtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics"}
!87 = distinct !{!87, !88, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics: %_1"}
!88 = distinct !{!88, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics"}
!89 = !{!90}
!90 = distinct !{!90, !91, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!91 = distinct !{!91, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!92 = !{!93}
!93 = distinct !{!93, !94, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!94 = distinct !{!94, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!95 = !{!96}
!96 = distinct !{!96, !94, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!97 = !{!98}
!98 = distinct !{!98, !99, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!99 = distinct !{!99, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!100 = !{!101}
!101 = distinct !{!101, !99, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!102 = !{!98, !93}
!103 = !{!101, !96}
!104 = !{!105}
!105 = distinct !{!105, !106, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!106 = distinct !{!106, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!107 = !{!108}
!108 = distinct !{!108, !106, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!109 = !{!110}
!110 = distinct !{!110, !111, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!111 = distinct !{!111, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!112 = !{!113}
!113 = distinct !{!113, !111, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!114 = !{!110, !105}
!115 = !{!113, !108}
!116 = !{!117}
!117 = distinct !{!117, !118, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECshuLBvXhsfvS_9analytics: %x"}
!118 = distinct !{!118, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECshuLBvXhsfvS_9analytics"}
!119 = !{!120}
!120 = distinct !{!120, !118, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECshuLBvXhsfvS_9analytics: %y"}
!121 = !{!122}
!122 = distinct !{!122, !123, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort18small_sort_networkmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!123 = distinct !{!123, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort18small_sort_networkmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!124 = !{!125}
!125 = distinct !{!125, !126, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!126 = distinct !{!126, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!127 = !{!128}
!128 = distinct !{!128, !126, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!129 = !{!130}
!130 = distinct !{!130, !131, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!131 = distinct !{!131, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!132 = !{!133}
!133 = distinct !{!133, !131, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!134 = !{!130, !125, !135, !122}
!135 = distinct !{!135, !136, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort14sort13_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!136 = distinct !{!136, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort14sort13_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!137 = !{!133, !128}
!138 = !{!133, !128, !135, !122}
!139 = !{!130, !125}
!140 = !{!141}
!141 = distinct !{!141, !142, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!142 = distinct !{!142, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!143 = !{!144}
!144 = distinct !{!144, !142, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!145 = !{!146}
!146 = distinct !{!146, !147, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!147 = distinct !{!147, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!148 = !{!149}
!149 = distinct !{!149, !147, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!150 = !{!146, !141, !135, !122}
!151 = !{!149, !144}
!152 = !{!149, !144, !135, !122}
!153 = !{!146, !141}
!154 = !{!155}
!155 = distinct !{!155, !156, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!156 = distinct !{!156, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!157 = !{!158}
!158 = distinct !{!158, !156, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!159 = !{!160}
!160 = distinct !{!160, !161, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!161 = distinct !{!161, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!162 = !{!163}
!163 = distinct !{!163, !161, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!164 = !{!160, !155, !135, !122}
!165 = !{!163, !158}
!166 = !{!163, !158, !135, !122}
!167 = !{!160, !155}
!168 = !{!169}
!169 = distinct !{!169, !170, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!170 = distinct !{!170, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!171 = !{!172}
!172 = distinct !{!172, !170, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!173 = !{!174}
!174 = distinct !{!174, !175, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!175 = distinct !{!175, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!176 = !{!177}
!177 = distinct !{!177, !175, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!178 = !{!174, !169, !135, !122}
!179 = !{!177, !172}
!180 = !{!177, !172, !135, !122}
!181 = !{!174, !169}
!182 = !{!183}
!183 = distinct !{!183, !184, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!184 = distinct !{!184, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!185 = !{!186}
!186 = distinct !{!186, !184, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!187 = !{!188}
!188 = distinct !{!188, !189, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!189 = distinct !{!189, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!190 = !{!191}
!191 = distinct !{!191, !189, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!192 = !{!188, !183, !135, !122}
!193 = !{!191, !186}
!194 = !{!191, !186, !135, !122}
!195 = !{!188, !183}
!196 = !{!197}
!197 = distinct !{!197, !198, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!198 = distinct !{!198, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!199 = !{!200}
!200 = distinct !{!200, !198, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!201 = !{!202}
!202 = distinct !{!202, !203, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!203 = distinct !{!203, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!204 = !{!205}
!205 = distinct !{!205, !203, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!206 = !{!202, !197, !135, !122}
!207 = !{!205, !200}
!208 = !{!205, !200, !135, !122}
!209 = !{!202, !197}
!210 = !{!211, !213, !135, !122}
!211 = distinct !{!211, !212, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!212 = distinct !{!212, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!213 = distinct !{!213, !214, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!214 = distinct !{!214, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!215 = !{!216, !217}
!216 = distinct !{!216, !212, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!217 = distinct !{!217, !214, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!218 = !{!135, !122}
!219 = !{!220}
!220 = distinct !{!220, !221, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!221 = distinct !{!221, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!222 = !{!223}
!223 = distinct !{!223, !221, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!224 = !{!225}
!225 = distinct !{!225, !226, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!226 = distinct !{!226, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!227 = !{!228}
!228 = distinct !{!228, !226, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!229 = !{!225, !220, !230, !122}
!230 = distinct !{!230, !231, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort13sort9_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!231 = distinct !{!231, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort13sort9_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!232 = !{!228, !223}
!233 = !{!228, !223, !230, !122}
!234 = !{!225, !220}
!235 = !{!236}
!236 = distinct !{!236, !237, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!237 = distinct !{!237, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!238 = !{!239}
!239 = distinct !{!239, !237, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!240 = !{!241}
!241 = distinct !{!241, !242, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!242 = distinct !{!242, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!243 = !{!244}
!244 = distinct !{!244, !242, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!245 = !{!241, !236, !230, !122}
!246 = !{!244, !239}
!247 = !{!244, !239, !230, !122}
!248 = !{!241, !236}
!249 = !{!250}
!250 = distinct !{!250, !251, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!251 = distinct !{!251, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!252 = !{!253}
!253 = distinct !{!253, !251, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!254 = !{!255}
!255 = distinct !{!255, !256, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!256 = distinct !{!256, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!257 = !{!258}
!258 = distinct !{!258, !256, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!259 = !{!255, !250, !230, !122}
!260 = !{!258, !253}
!261 = !{!258, !253, !230, !122}
!262 = !{!255, !250}
!263 = !{!264}
!264 = distinct !{!264, !265, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!265 = distinct !{!265, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!266 = !{!267}
!267 = distinct !{!267, !265, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!268 = !{!269}
!269 = distinct !{!269, !270, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!270 = distinct !{!270, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!271 = !{!272}
!272 = distinct !{!272, !270, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!273 = !{!269, !264, !230, !122}
!274 = !{!272, !267}
!275 = !{!272, !267, !230, !122}
!276 = !{!269, !264}
!277 = !{!278, !280, !230, !122}
!278 = distinct !{!278, !279, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!279 = distinct !{!279, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!280 = distinct !{!280, !281, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!281 = distinct !{!281, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!282 = !{!283, !284}
!283 = distinct !{!283, !279, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!284 = distinct !{!284, !281, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!285 = !{!230, !122}
!286 = !{!287}
!287 = distinct !{!287, !288, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!288 = distinct !{!288, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!289 = !{!290}
!290 = distinct !{!290, !288, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!291 = !{!292}
!292 = distinct !{!292, !293, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!293 = distinct !{!293, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!294 = !{!295}
!295 = distinct !{!295, !293, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!296 = !{!292, !287, !297, !122}
!297 = distinct !{!297, !298, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!298 = distinct !{!298, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!299 = !{!295, !290}
!300 = !{!295, !290, !297, !122}
!301 = !{!292, !287}
!302 = !{!297, !122}
!303 = !{!304, !306, !297, !122}
!304 = distinct !{!304, !305, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!305 = distinct !{!305, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!306 = distinct !{!306, !307, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!307 = distinct !{!307, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!308 = !{!309, !310}
!309 = distinct !{!309, !305, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!310 = distinct !{!310, !307, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!311 = !{!312, !314}
!312 = distinct !{!312, !313, !"_RNvXs5_NtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics: %self"}
!313 = distinct !{!313, !"_RNvXs5_NtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics"}
!314 = distinct !{!314, !315, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics: %_1"}
!315 = distinct !{!315, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECshuLBvXhsfvS_9analytics"}
!316 = !{!317}
!317 = distinct !{!317, !318, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!318 = distinct !{!318, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!319 = !{!320}
!320 = distinct !{!320, !321, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!321 = distinct !{!321, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!322 = !{!323}
!323 = distinct !{!323, !321, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!324 = !{!325}
!325 = distinct !{!325, !326, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!326 = distinct !{!326, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!327 = !{!328}
!328 = distinct !{!328, !329, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %_0"}
!329 = distinct !{!329, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!330 = !{!331}
!331 = distinct !{!331, !326, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!332 = !{!325, !320, !317, !122}
!333 = !{!331, !323, !328}
!334 = !{!331, !323, !317, !122}
!335 = !{!325, !320, !328}
!336 = !{!328, !337, !317, !122}
!337 = distinct !{!337, !329, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %is_less"}
!338 = !{!339}
!339 = distinct !{!339, !340, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!340 = distinct !{!340, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!341 = !{!342}
!342 = distinct !{!342, !340, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!343 = !{!344}
!344 = distinct !{!344, !345, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!345 = distinct !{!345, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!346 = !{!347}
!347 = distinct !{!347, !348, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %_0"}
!348 = distinct !{!348, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!349 = !{!350}
!350 = distinct !{!350, !345, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!351 = !{!344, !339, !317, !122}
!352 = !{!350, !342, !347}
!353 = !{!350, !342, !317, !122}
!354 = !{!344, !339, !347}
!355 = !{!347, !356, !317, !122}
!356 = distinct !{!356, !348, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %is_less"}
!357 = !{!317, !122}
!358 = !{!"branch_weights", i32 4001, i32 4000000}
!359 = !{!360}
!360 = distinct !{!360, !361, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!361 = distinct !{!361, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!362 = !{!363}
!363 = distinct !{!363, !361, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!364 = !{!365}
!365 = distinct !{!365, !366, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!366 = distinct !{!366, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!367 = !{!368}
!368 = distinct !{!368, !369, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %c"}
!369 = distinct !{!369, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!370 = !{!371}
!371 = distinct !{!371, !366, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!372 = !{!365, !360, !373}
!373 = distinct !{!373, !374, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!374 = distinct !{!374, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!375 = !{!371, !363, !368, !376}
!376 = distinct !{!376, !374, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %is_less"}
!377 = !{!371, !363, !373}
!378 = !{!365, !360, !368, !376}
!379 = !{!380, !382, !373}
!380 = distinct !{!380, !381, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!381 = distinct !{!381, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!382 = distinct !{!382, !383, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!383 = distinct !{!383, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!384 = !{!385, !386, !376}
!385 = distinct !{!385, !381, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!386 = distinct !{!386, !383, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!387 = !{!388, !390}
!388 = distinct !{!388, !389, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!389 = distinct !{!389, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!390 = distinct !{!390, !391, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9partitionmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!391 = distinct !{!391, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9partitionmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!392 = !{!393}
!393 = distinct !{!393, !394, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %v.0"}
!394 = distinct !{!394, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics"}
!395 = !{!396}
!396 = distinct !{!396, !394, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECshuLBvXhsfvS_9analytics: %pivot"}
!397 = !{!393, !390}
!398 = !{!396, !390}
!399 = !{!400, !402, !393, !390}
!400 = distinct !{!400, !401, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!401 = distinct !{!401, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!402 = distinct !{!402, !403, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!403 = distinct !{!403, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!404 = !{!405, !406, !407, !409, !396}
!405 = distinct !{!405, !401, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!406 = distinct !{!406, !403, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!407 = distinct !{!407, !408, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!408 = distinct !{!408, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!409 = distinct !{!409, !408, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!410 = !{!407, !409, !396}
!411 = !{!412, !414, !393, !390}
!412 = distinct !{!412, !413, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!413 = distinct !{!413, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!414 = distinct !{!414, !415, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!415 = distinct !{!415, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!416 = !{!417, !418, !419, !421, !396}
!417 = distinct !{!417, !413, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!418 = distinct !{!418, !415, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!419 = distinct !{!419, !420, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!420 = distinct !{!420, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!421 = distinct !{!421, !420, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!422 = !{!419, !421, !396}
!423 = !{!424, !426, !393, !390}
!424 = distinct !{!424, !425, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!425 = distinct !{!425, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!426 = distinct !{!426, !427, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!427 = distinct !{!427, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!428 = !{!429, !430, !431, !433, !396}
!429 = distinct !{!429, !425, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!430 = distinct !{!430, !427, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!431 = distinct !{!431, !432, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!432 = distinct !{!432, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!433 = distinct !{!433, !432, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!434 = !{!431, !433, !396}
!435 = !{!436, !438, !396}
!436 = distinct !{!436, !437, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %_1"}
!437 = distinct !{!437, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!438 = distinct !{!438, !437, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %state"}
!439 = !{!440, !390}
!440 = distinct !{!440, !441, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!441 = distinct !{!441, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!442 = !{!443}
!443 = distinct !{!443, !444, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!444 = distinct !{!444, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!445 = !{!446}
!446 = distinct !{!446, !444, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!447 = !{!448}
!448 = distinct !{!448, !449, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!449 = distinct !{!449, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!450 = !{!451}
!451 = distinct !{!451, !449, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!452 = !{!448, !443}
!453 = !{!451, !446}
!454 = !{!455, !457}
!455 = distinct !{!455, !456, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!456 = distinct !{!456, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!457 = distinct !{!457, !458, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9partitionmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics: %v.0"}
!458 = distinct !{!458, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9partitionmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics"}
!459 = !{!460}
!460 = distinct !{!460, !461, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics: %v.0"}
!461 = distinct !{!461, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics"}
!462 = !{!463}
!463 = distinct !{!463, !461, !"_RINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECshuLBvXhsfvS_9analytics: %pivot"}
!464 = !{!460, !457}
!465 = !{!463, !457}
!466 = !{!467, !469, !471, !460, !457}
!467 = distinct !{!467, !468, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!468 = distinct !{!468, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!469 = distinct !{!469, !470, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!470 = distinct !{!470, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!471 = distinct !{!471, !472, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %a"}
!472 = distinct !{!472, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!473 = !{!474, !475, !476, !477, !479, !463}
!474 = distinct !{!474, !468, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!475 = distinct !{!475, !470, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!476 = distinct !{!476, !472, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %b"}
!477 = distinct !{!477, !478, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!478 = distinct !{!478, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!479 = distinct !{!479, !478, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!480 = !{!477, !479, !463}
!481 = !{!482, !484, !486, !460, !457}
!482 = distinct !{!482, !483, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!483 = distinct !{!483, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!484 = distinct !{!484, !485, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!485 = distinct !{!485, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!486 = distinct !{!486, !487, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %a"}
!487 = distinct !{!487, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!488 = !{!489, !490, !491, !492, !494, !463}
!489 = distinct !{!489, !483, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!490 = distinct !{!490, !485, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!491 = distinct !{!491, !487, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %b"}
!492 = distinct !{!492, !493, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!493 = distinct !{!493, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!494 = distinct !{!494, !493, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!495 = !{!492, !494, !463}
!496 = !{!497, !499, !501, !460, !457}
!497 = distinct !{!497, !498, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!498 = distinct !{!498, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!499 = distinct !{!499, !500, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 1"}
!500 = distinct !{!500, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics"}
!501 = distinct !{!501, !502, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %a"}
!502 = distinct !{!502, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics"}
!503 = !{!504, !505, !506, !507, !509, !463}
!504 = distinct !{!504, !498, !"_RNvXs10_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!505 = distinct !{!505, !500, !"_RNvYNvYmNtNtCsif6UbKzGJsO_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCshuLBvXhsfvS_9analytics: argument 0"}
!506 = distinct !{!506, !502, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0CshuLBvXhsfvS_9analytics: %b"}
!507 = distinct !{!507, !508, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!508 = distinct !{!508, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!509 = distinct !{!509, !508, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!510 = !{!507, !509, !463}
!511 = !{!512, !514, !463}
!512 = distinct !{!512, !513, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %_1"}
!513 = distinct !{!513, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics"}
!514 = distinct !{!514, !513, !"_RNCINvNtNtNtNtCsif6UbKzGJsO_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0CshuLBvXhsfvS_9analytics: %state"}
!515 = !{!516, !457}
!516 = distinct !{!516, !517, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics: %self.0"}
!517 = distinct !{!517, !"_RNvMNtCsif6UbKzGJsO_4core5sliceSm14swap_uncheckedCshuLBvXhsfvS_9analytics"}
!518 = !{i32 0, i32 -2147483648}
!519 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!520 = !{!"branch_weights", i32 2000, i32 2002}
!521 = !{!522}
!522 = distinct !{!522, !523, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCshuLBvXhsfvS_9analytics: %self"}
!523 = distinct !{!523, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCshuLBvXhsfvS_9analytics"}
!524 = !{!525}
!525 = distinct !{!525, !523, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCshuLBvXhsfvS_9analytics: %_0"}
!526 = !{i32 0, i32 2}
!527 = !{i32 0, i32 -2147483647}
!528 = !{!529}
!529 = distinct !{!529, !530, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCshuLBvXhsfvS_9analytics: %_0"}
!530 = distinct !{!530, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCshuLBvXhsfvS_9analytics"}
!531 = !{!532}
!532 = distinct !{!532, !533, !"_RNvCshuLBvXhsfvS_9analytics15starts_with_api: %path.0"}
!533 = distinct !{!533, !"_RNvCshuLBvXhsfvS_9analytics15starts_with_api"}
!534 = !{!"branch_weights", !"expected", i32 2145766520, i32 1717128}
!535 = !{!536}
!536 = distinct !{!536, !537, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics: %_1"}
!537 = distinct !{!537, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECshuLBvXhsfvS_9analytics"}
!538 = !{!539}
!539 = distinct !{!539, !540, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecmEECshuLBvXhsfvS_9analytics: %_1"}
!540 = distinct !{!540, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecmEECshuLBvXhsfvS_9analytics"}
!541 = !{!542}
!542 = distinct !{!542, !543, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics: %self"}
!543 = distinct !{!543, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCshuLBvXhsfvS_9analytics"}
!544 = !{!545}
!545 = distinct !{!545, !546, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCshuLBvXhsfvS_9analytics: %self"}
!546 = distinct !{!546, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCshuLBvXhsfvS_9analytics"}
!547 = !{!548, !545, !542, !539, !536}
!548 = distinct !{!548, !549, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCshuLBvXhsfvS_9analytics: %self"}
!549 = distinct !{!549, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCshuLBvXhsfvS_9analytics"}
!550 = !{!551}
!551 = distinct !{!551, !549, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCshuLBvXhsfvS_9analytics: %_0"}
!552 = !{!545, !542, !539, !536}
