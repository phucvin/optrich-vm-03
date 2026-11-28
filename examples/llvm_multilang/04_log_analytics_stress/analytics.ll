; ModuleID = 'analytics.20aee5a748892232-cgu.0'
source_filename = "analytics.20aee5a748892232-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_dc0abd0ae268541ab80c7e8d938104eb = private unnamed_addr constant [61 x i8] c"examples/llvm_multilang/04_log_analytics_stress/analytics.rs\00", align 1, !guid !0
@alloc_ffa2dc4f3be7c2f17eb861f2981eb3da = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_dc0abd0ae268541ab80c7e8d938104eb, [16 x i8] c"<\00\00\00\00\00\00\00I\00\00\00\12\00\00\00" }>, align 8, !guid !1

; core::slice::sort::unstable::ipnsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: noinline nounwind uwtable
define void @_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable7ipnsortmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 %v.0, i64 noundef range(i64 0, 2305843009213693952) %v.1, ptr noalias nofree noundef nonnull %is_less) unnamed_addr #0 !guid !6 {
start:
  %_4.i = icmp samesign ult i64 %v.1, 2
  br i1 %_4.i, label %bb7, label %bb2.i

bb2.i:                                            ; preds = %start
  %_28.i = getelementptr inbounds nuw i8, ptr %v.0, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !7)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !10)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !12)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !15)
  %_3.i.i = load i32, ptr %_28.i, align 4, !alias.scope !17, !noalias !18, !noundef !19
  %_4.i.i = load i32, ptr %v.0, align 4, !alias.scope !18, !noalias !17, !noundef !19
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_10.i18.not = icmp eq i64 %v.1, 2
  br i1 %_0.i.i, label %bb4.i.preheader, label %bb11.i.preheader

bb11.i.preheader:                                 ; preds = %bb2.i
  br i1 %_10.i18.not, label %_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit, label %bb12.i

bb4.i.preheader:                                  ; preds = %bb2.i
  br i1 %_10.i18.not, label %_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit, label %bb5.i

bb12.i:                                           ; preds = %bb11.i.preheader, %bb15.i
  %_4.i.i3 = phi i32 [ %_3.i.i2, %bb15.i ], [ %_3.i.i, %bb11.i.preheader ]
  %run_len.sroa.0.0.i16 = phi i64 [ %0, %bb15.i ], [ 2, %bb11.i.preheader ]
  %_40.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %run_len.sroa.0.0.i16
  %_3.i.i2 = load i32, ptr %_40.i, align 4, !alias.scope !20, !noalias !25, !noundef !19
  %_0.i.i4 = icmp ult i32 %_3.i.i2, %_4.i.i3
  br i1 %_0.i.i4, label %_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit, label %bb15.i

bb15.i:                                           ; preds = %bb12.i
  %0 = add nuw nsw i64 %run_len.sroa.0.0.i16, 1
  %exitcond.not = icmp eq i64 %0, %v.1
  br i1 %exitcond.not, label %bb2, label %bb12.i

bb5.i:                                            ; preds = %bb4.i.preheader, %bb7.i
  %_4.i.i6 = phi i32 [ %_3.i.i5, %bb7.i ], [ %_3.i.i, %bb4.i.preheader ]
  %run_len.sroa.0.1.i19 = phi i64 [ %1, %bb7.i ], [ 2, %bb4.i.preheader ]
  %_34.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %run_len.sroa.0.1.i19
  %_3.i.i5 = load i32, ptr %_34.i, align 4, !alias.scope !28, !noalias !33, !noundef !19
  %_0.i.i7 = icmp ult i32 %_3.i.i5, %_4.i.i6
  br i1 %_0.i.i7, label %bb7.i, label %_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit

bb7.i:                                            ; preds = %bb5.i
  %1 = add nuw nsw i64 %run_len.sroa.0.1.i19, 1
  %exitcond24.not = icmp eq i64 %1, %v.1
  br i1 %exitcond24.not, label %bb2, label %bb5.i

_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit: ; preds = %bb12.i, %bb5.i, %bb11.i.preheader, %bb4.i.preheader
  %_0.sroa.0.0.i = phi i64 [ 2, %bb11.i.preheader ], [ 2, %bb4.i.preheader ], [ %run_len.sroa.0.1.i19, %bb5.i ], [ %run_len.sroa.0.0.i16, %bb12.i ]
  %_8 = icmp samesign ule i64 %_0.sroa.0.0.i, %v.1
  tail call void @llvm.assume(i1 %_8)
  %_9 = icmp eq i64 %_0.sroa.0.0.i, %v.1
  br i1 %_9, label %bb2, label %bb10

bb2:                                              ; preds = %bb15.i, %bb7.i, %_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit
  br i1 %_0.i.i, label %bb3, label %bb7

bb10:                                             ; preds = %_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort6shared17find_existing_runmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit
  %self = or i64 %v.1, 1
  %2 = tail call range(i64 3, 64) i64 @llvm.ctlz.i64(i64 %self, i1 true)
  %_19 = trunc nuw nsw i64 %2 to i32
  %log = shl nuw nsw i32 %_19, 1
  %limit = xor i32 %log, 126
; call core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 %v.0, i64 noundef %v.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable_or_null(4) null, i32 noundef %limit, ptr noalias nofree noundef nonnull %is_less) #20
  br label %bb7

bb7:                                              ; preds = %bb6.i.i, %start, %bb2, %bb10
  ret void

bb3:                                              ; preds = %bb2
  %half_len1.i = lshr i64 %v.1, 1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !36)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !39)
  %end.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %v.1
  br label %bb6.i.i

bb6.i.i:                                          ; preds = %bb6.i.i, %bb3
  %i.sroa.0.018.i.i = phi i64 [ %6, %bb6.i.i ], [ 0, %bb3 ]
  %3 = xor i64 %i.sroa.0.018.i.i, -1
  %x.i.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %i.sroa.0.018.i.i
  %y.i.i = getelementptr [4 x i8], ptr %end.i, i64 %3
  %4 = load i32, ptr %x.i.i, align 4, !alias.scope !41, !noalias !39, !noundef !19
  %5 = load i32, ptr %y.i.i, align 4, !alias.scope !44, !noalias !36
  store i32 %5, ptr %x.i.i, align 4, !alias.scope !41, !noalias !39
  store i32 %4, ptr %y.i.i, align 4, !alias.scope !44, !noalias !36
  %6 = add nuw nsw i64 %i.sroa.0.018.i.i, 1
  %exitcond.not.i.i = icmp eq i64 %6, %half_len1.i
  br i1 %exitcond.not.i.i, label %bb7, label %bb6.i.i
}

; core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nofree nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none) uwtable
define internal fastcc noundef nonnull ptr @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noundef nonnull %0, ptr noundef nonnull %1, ptr noundef nonnull %2, i64 noundef range(i64 0, 288230376151711744) %n) unnamed_addr #1 !guid !45 {
start:
  %_6 = icmp samesign ugt i64 %n, 7
  br i1 %_6, label %bb1, label %bb6

bb1:                                              ; preds = %start
  %n84 = lshr i64 %n, 3
  %count = shl nuw nsw i64 %n84, 2
  %_10 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %count
  %count1 = mul nuw nsw i64 %n84, 7
  %_13 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %count1
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %3 = tail call fastcc noundef ptr @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noundef %0, ptr noundef %_10, ptr noundef %_13, i64 noundef %n84) #20
  %_16 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %count
  %_18 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %count1
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %4 = tail call fastcc noundef ptr @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noundef %1, ptr noundef %_16, ptr noundef %_18, i64 noundef %n84) #20
  %_20 = getelementptr inbounds nuw [4 x i8], ptr %2, i64 %count
  %_22 = getelementptr inbounds nuw [4 x i8], ptr %2, i64 %count1
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %5 = tail call fastcc noundef ptr @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noundef %2, ptr noundef %_20, ptr noundef %_22, i64 noundef %n84) #20
  br label %bb6

bb6:                                              ; preds = %start, %bb1
  %c.sroa.0.0 = phi ptr [ %5, %bb1 ], [ %2, %start ]
  %b.sroa.0.0 = phi ptr [ %4, %bb1 ], [ %1, %start ]
  %a.sroa.0.0 = phi ptr [ %3, %bb1 ], [ %0, %start ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !46)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !49)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !51), !noalias !54
  tail call void @llvm.experimental.noalias.scope.decl(metadata !57), !noalias !54
  %_3.i.i = load i32, ptr %a.sroa.0.0, align 4, !alias.scope !59, !noalias !60, !noundef !19
  %_4.i.i = load i32, ptr %b.sroa.0.0, align 4, !alias.scope !61, !noalias !62, !noundef !19
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_4.i.i6 = load i32, ptr %c.sroa.0.0, align 4, !alias.scope !63, !noalias !68, !noundef !19
  %_0.i.i7 = icmp ult i32 %_3.i.i, %_4.i.i6
  %6 = xor i1 %_0.i.i, %_0.i.i7
  %_0.i.i10 = icmp ult i32 %_4.i.i, %_4.i.i6
  %_12.i = xor i1 %_0.i.i, %_0.i.i10
  %c.b.i = select i1 %_12.i, ptr %c.sroa.0.0, ptr %b.sroa.0.0
  %_0.sroa.0.0.i = select i1 %6, ptr %a.sroa.0.0, ptr %c.b.i
  ret ptr %_0.sroa.0.0.i
}

; core::slice::sort::unstable::heapsort::heapsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nofree noinline norecurse nosync nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) uwtable
define void @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort8heapsortmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 captures(none) %v.0, i64 noundef range(i64 0, 2305843009213693952) %v.1, ptr noalias nofree nonnull readnone captures(none) %is_less) unnamed_addr #2 !guid !71 {
start:
  %_75 = lshr i64 %v.1, 1
  %_6 = add nuw nsw i64 %_75, %v.1
  %_17.not14 = icmp eq i64 %_6, 0
  br i1 %_17.not14, label %bb7, label %bb6

bb7:                                              ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit, %start
  ret void

bb6:                                              ; preds = %start, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit
  %iter.sroa.2.015 = phi i64 [ %_20, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit ], [ %_6, %start ]
  %_20 = add nsw i64 %iter.sroa.2.015, -1
  %_12.not = icmp ult i64 %_20, %v.1
  br i1 %_12.not, label %bb12, label %bb2

bb2:                                              ; preds = %bb6
  %0 = sub nuw nsw i64 %_20, %v.1
  br label %bb14

bb12:                                             ; preds = %bb6
  %_9.i6 = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %_20
  %tmp.sroa.0.0.copyload.i.i = load i32, ptr %v.0, align 4, !alias.scope !72
  %1 = load i32, ptr %_9.i6, align 4, !alias.scope !72
  store i32 %1, ptr %v.0, align 4, !alias.scope !72
  store i32 %tmp.sroa.0.0.copyload.i.i, ptr %_9.i6, align 4, !alias.scope !72
  br label %bb14

bb14:                                             ; preds = %bb12, %bb2
  %sift_idx.sroa.0.0 = phi i64 [ %0, %bb2 ], [ 0, %bb12 ]
  %index = tail call i64 @llvm.umin.i64(i64 %_20, i64 %v.1)
  %_4.i = icmp ule i64 %sift_idx.sroa.0.0, %index
  tail call void @llvm.assume(i1 %_4.i)
  %_9.i10 = shl nuw nsw i64 %sift_idx.sroa.0.0, 1
  %2 = or disjoint i64 %_9.i10, 1
  %_11.not.i11 = icmp samesign ult i64 %2, %index
  br i1 %_11.not.i11, label %bb3.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit

bb3.i:                                            ; preds = %bb14, %bb15.i
  %3 = phi i64 [ %5, %bb15.i ], [ %2, %bb14 ]
  %_9.i13 = phi i64 [ %_9.i, %bb15.i ], [ %_9.i10, %bb14 ]
  %node.sroa.0.0.i12 = phi i64 [ %child.sroa.0.0.i, %bb15.i ], [ %sift_idx.sroa.0.0, %bb14 ]
  %_14.i = add nuw nsw i64 %_9.i13, 2
  %_13.i = icmp samesign ult i64 %_14.i, %index
  br i1 %_13.i, label %bb4.i, label %bb7.i

bb4.i:                                            ; preds = %bb3.i
  %_20.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %3
  %_23.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %_14.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !75)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !78)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !80)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !83)
  %_3.i.i = load i32, ptr %_20.i, align 4, !alias.scope !85, !noalias !86, !noundef !19
  %_4.i.i = load i32, ptr %_23.i, align 4, !alias.scope !86, !noalias !85, !noundef !19
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %_16.i = zext i1 %_0.i.i to i64
  %4 = add nuw nsw i64 %3, %_16.i
  br label %bb7.i

bb7.i:                                            ; preds = %bb4.i, %bb3.i
  %child.sroa.0.0.i = phi i64 [ %4, %bb4.i ], [ %3, %bb3.i ]
  %_29.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %node.sroa.0.0.i12
  %_32.i = getelementptr inbounds nuw [4 x i8], ptr %v.0, i64 %child.sroa.0.0.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !87)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !90)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !92)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !95)
  %_3.i.i7 = load i32, ptr %_29.i, align 4, !alias.scope !97, !noalias !98, !noundef !19
  %_4.i.i8 = load i32, ptr %_32.i, align 4, !alias.scope !98, !noalias !97, !noundef !19
  %_0.i.i9 = icmp ult i32 %_3.i.i7, %_4.i.i8
  br i1 %_0.i.i9, label %bb15.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit

bb15.i:                                           ; preds = %bb7.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !99)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !102)
  store i32 %_4.i.i8, ptr %_29.i, align 4, !alias.scope !99, !noalias !102
  store i32 %_3.i.i7, ptr %_32.i, align 4, !alias.scope !102, !noalias !99
  %_9.i = shl nuw nsw i64 %child.sroa.0.0.i, 1
  %5 = or disjoint i64 %_9.i, 1
  %_11.not.i = icmp samesign ult i64 %5, %index
  br i1 %_11.not.i, label %bb3.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort9sift_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit: ; preds = %bb7.i, %bb15.i, %bb14
  %_17.not = icmp eq i64 %_20, 0
  br i1 %_17.not, label %bb7, label %bb6
}

; core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
; Function Attrs: nounwind uwtable
define internal fastcc void @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 %0, i64 noundef range(i64 0, 2305843009213693952) %1, ptr noalias nofree noundef readonly align 4 captures(address) dereferenceable_or_null(4) %2, i32 noundef range(i32 0, 127) %3, ptr noalias nofree noundef nonnull %is_less) unnamed_addr #3 personality ptr @rust_eh_personality !guid !104 {
start:
  %stack_array.i = alloca [128 x i8], align 4
  %_585 = icmp samesign ult i64 %1, 33
  br i1 %_585, label %bb3, label %bb5.preheader

bb5.preheader:                                    ; preds = %start
  %4 = icmp eq i32 %3, 0
  br i1 %4, label %bb6, label %bb7

bb5:                                              ; preds = %bb1.backedge
  %5 = icmp eq i32 %87, 0
  br i1 %5, label %bb6, label %bb7

bb3:                                              ; preds = %bb1.backedge, %start
  %v.sroa.15.0.lcssa = phi i64 [ %1, %start ], [ %v.sroa.15.0.be, %bb1.backedge ]
  %v.sroa.0.0.lcssa = phi ptr [ %0, %start ], [ %v.sroa.0.0.be, %bb1.backedge ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !105)
  %_4.i = icmp samesign ult i64 %v.sroa.15.0.lcssa, 2
  br i1 %_4.i, label %bb22, label %bb4.i

bb4.i:                                            ; preds = %bb3
  call void @llvm.lifetime.start.p0(ptr nonnull %stack_array.i), !noalias !105
  %len_div_26.i = lshr i64 %v.sroa.15.0.lcssa, 1
  %no_merge.i = icmp samesign ult i64 %v.sroa.15.0.lcssa, 18
  %v.1.len_div_26.i = select i1 %no_merge.i, i64 %v.sroa.15.0.lcssa, i64 %len_div_26.i
  %data.i = getelementptr [4 x i8], ptr %v.sroa.0.0.lcssa, i64 %len_div_26.i
  %len.i = sub nuw nsw i64 %v.sroa.15.0.lcssa, %len_div_26.i
  br label %bb8.i

bb8.i:                                            ; preds = %bb19.i, %bb4.i
  %region.sroa.8.0.i = phi i64 [ %v.1.len_div_26.i, %bb4.i ], [ %len.i, %bb19.i ]
  %region.sroa.0.0.i = phi ptr [ %v.sroa.0.0.lcssa, %bb4.i ], [ %data.i, %bb19.i ]
  %_13.i = icmp ugt i64 %region.sroa.8.0.i, 12
  br i1 %_13.i, label %bb9.i, label %bb11.i

bb11.i:                                           ; preds = %bb8.i
  %_18.i = icmp samesign ugt i64 %region.sroa.8.0.i, 8
  br i1 %_18.i, label %bb12.i, label %bb16.i

bb9.i:                                            ; preds = %bb8.i
  %v_b.i.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !108)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !111)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !113)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !116)
  %_3.i.i.i.i.i = load i32, ptr %v_b.i.i.i, align 4, !alias.scope !118, !noalias !121, !noundef !19
  %_4.i.i.i.i.i = load i32, ptr %region.sroa.0.0.i, align 4, !alias.scope !122, !noalias !123, !noundef !19
  %value.i.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i.i.i, i32 %_4.i.i.i.i.i)
  %6 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i.i, i32 %_4.i.i.i.i.i)
  %v_a.i.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 4
  %v_b.i1.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 40
  tail call void @llvm.experimental.noalias.scope.decl(metadata !124)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !127)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !129)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !132)
  %_3.i.i.i2.i.i = load i32, ptr %v_b.i1.i.i, align 4, !alias.scope !134, !noalias !135, !noundef !19
  %_4.i.i.i3.i.i = load i32, ptr %v_a.i.i.i, align 4, !alias.scope !136, !noalias !137, !noundef !19
  %value.i4.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i2.i.i, i32 %_4.i.i.i3.i.i)
  %7 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i2.i.i, i32 %_4.i.i.i3.i.i)
  %v_a.i5.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 8
  %v_b.i6.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 36
  tail call void @llvm.experimental.noalias.scope.decl(metadata !138)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !141)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !143)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !146)
  %_3.i.i.i7.i.i = load i32, ptr %v_b.i6.i.i, align 4, !alias.scope !148, !noalias !149, !noundef !19
  %_4.i.i.i8.i.i = load i32, ptr %v_a.i5.i.i, align 4, !alias.scope !150, !noalias !151, !noundef !19
  %value.i9.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i7.i.i, i32 %_4.i.i.i8.i.i)
  %8 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i7.i.i, i32 %_4.i.i.i8.i.i)
  %v_a.i10.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 12
  %v_b.i11.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 28
  tail call void @llvm.experimental.noalias.scope.decl(metadata !152)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !155)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !157)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !160)
  %_3.i.i.i12.i.i = load i32, ptr %v_b.i11.i.i, align 4, !alias.scope !162, !noalias !163, !noundef !19
  %_4.i.i.i13.i.i = load i32, ptr %v_a.i10.i.i, align 4, !alias.scope !164, !noalias !165, !noundef !19
  %value.i14.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i12.i.i, i32 %_4.i.i.i13.i.i)
  %9 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i12.i.i, i32 %_4.i.i.i13.i.i)
  %v_a.i15.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 20
  %v_b.i16.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 44
  tail call void @llvm.experimental.noalias.scope.decl(metadata !166)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !169)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !171)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !174)
  %_3.i.i.i17.i.i = load i32, ptr %v_b.i16.i.i, align 4, !alias.scope !176, !noalias !177, !noundef !19
  %_4.i.i.i18.i.i = load i32, ptr %v_a.i15.i.i, align 4, !alias.scope !178, !noalias !179, !noundef !19
  %value.i19.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i17.i.i, i32 %_4.i.i.i18.i.i)
  %10 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i17.i.i, i32 %_4.i.i.i18.i.i)
  %v_a.i20.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 24
  %v_b.i21.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !180)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !183)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !185)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !188)
  %_3.i.i.i22.i.i = load i32, ptr %v_b.i21.i.i, align 4, !alias.scope !190, !noalias !191, !noundef !19
  %_4.i.i.i23.i.i = load i32, ptr %v_a.i20.i.i, align 4, !alias.scope !192, !noalias !193, !noundef !19
  %value.i24.i.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i22.i.i, i32 %_4.i.i.i23.i.i)
  %11 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i22.i.i, i32 %_4.i.i.i23.i.i)
  %value.i29.i.i = tail call i32 @llvm.umax.i32(i32 %11, i32 %7)
  %12 = tail call i32 @llvm.umin.i32(i32 %11, i32 %7)
  %value.i34.i.i = tail call i32 @llvm.umax.i32(i32 %9, i32 %8)
  %13 = tail call i32 @llvm.umin.i32(i32 %9, i32 %8)
  %v_a.i35.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 16
  %_4.i.i.i38.i.i = load i32, ptr %v_a.i35.i.i, align 4, !alias.scope !194, !noalias !199, !noundef !19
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
  store i32 %value.i99.i.i, ptr %v_b.i.i.i, align 4, !alias.scope !202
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
  store i32 %32, ptr %region.sroa.0.0.i, align 4, !alias.scope !202
  %value.i134.i.i = tail call i32 @llvm.umax.i32(i32 %value.i104.i.i, i32 %value.i59.i.i)
  %33 = tail call i32 @llvm.umin.i32(i32 %value.i104.i.i, i32 %value.i59.i.i)
  %value.i139.i.i = tail call i32 @llvm.umax.i32(i32 %31, i32 %30)
  %34 = tail call i32 @llvm.umin.i32(i32 %31, i32 %30)
  %value.i144.i.i = tail call i32 @llvm.umax.i32(i32 %value.i109.i.i, i32 %value.i114.i.i)
  %35 = tail call i32 @llvm.umin.i32(i32 %value.i109.i.i, i32 %value.i114.i.i)
  %value.i149.i.i = tail call i32 @llvm.umax.i32(i32 %value.i119.i.i, i32 %value.i124.i.i)
  %36 = tail call i32 @llvm.umin.i32(i32 %value.i119.i.i, i32 %value.i124.i.i)
  store i32 %value.i149.i.i, ptr %v_b.i16.i.i, align 4, !alias.scope !202
  %value.i154.i.i = tail call i32 @llvm.umax.i32(i32 %28, i32 %value.i129.i.i)
  %37 = tail call i32 @llvm.umin.i32(i32 %28, i32 %value.i129.i.i)
  %value.i159.i.i = tail call i32 @llvm.umax.i32(i32 %29, i32 %33)
  %38 = tail call i32 @llvm.umin.i32(i32 %29, i32 %33)
  %value.i164.i.i = tail call i32 @llvm.umax.i32(i32 %34, i32 %value.i134.i.i)
  %39 = tail call i32 @llvm.umin.i32(i32 %34, i32 %value.i134.i.i)
  %value.i169.i.i = tail call i32 @llvm.umax.i32(i32 %36, i32 %value.i139.i.i)
  %40 = tail call i32 @llvm.umin.i32(i32 %36, i32 %value.i139.i.i)
  store i32 %value.i169.i.i, ptr %v_b.i1.i.i, align 4, !alias.scope !202
  %value.i174.i.i = tail call i32 @llvm.umax.i32(i32 %38, i32 %37)
  %41 = tail call i32 @llvm.umin.i32(i32 %38, i32 %37)
  store i32 %41, ptr %v_a.i.i.i, align 4, !alias.scope !202
  %value.i179.i.i = tail call i32 @llvm.umax.i32(i32 %value.i159.i.i, i32 %value.i154.i.i)
  %42 = tail call i32 @llvm.umin.i32(i32 %value.i159.i.i, i32 %value.i154.i.i)
  %value.i184.i.i = tail call i32 @llvm.umax.i32(i32 %35, i32 %39)
  %43 = tail call i32 @llvm.umin.i32(i32 %35, i32 %39)
  %value.i189.i.i = tail call i32 @llvm.umax.i32(i32 %value.i144.i.i, i32 %value.i164.i.i)
  %44 = tail call i32 @llvm.umin.i32(i32 %value.i144.i.i, i32 %value.i164.i.i)
  %value.i194.i.i = tail call i32 @llvm.umax.i32(i32 %42, i32 %value.i174.i.i)
  %45 = tail call i32 @llvm.umin.i32(i32 %42, i32 %value.i174.i.i)
  store i32 %45, ptr %v_a.i5.i.i, align 4, !alias.scope !202
  %value.i199.i.i = tail call i32 @llvm.umax.i32(i32 %43, i32 %value.i179.i.i)
  %46 = tail call i32 @llvm.umin.i32(i32 %43, i32 %value.i179.i.i)
  %value.i204.i.i = tail call i32 @llvm.umax.i32(i32 %value.i184.i.i, i32 %44)
  %47 = tail call i32 @llvm.umin.i32(i32 %value.i184.i.i, i32 %44)
  store i32 %value.i204.i.i, ptr %v_b.i11.i.i, align 4, !alias.scope !202
  %value.i209.i.i = tail call i32 @llvm.umax.i32(i32 %40, i32 %value.i189.i.i)
  %48 = tail call i32 @llvm.umin.i32(i32 %40, i32 %value.i189.i.i)
  store i32 %48, ptr %v_b.i21.i.i, align 4, !alias.scope !202
  store i32 %value.i209.i.i, ptr %v_b.i6.i.i, align 4, !alias.scope !202
  %value.i214.i.i = tail call i32 @llvm.umax.i32(i32 %46, i32 %value.i194.i.i)
  %49 = tail call i32 @llvm.umin.i32(i32 %46, i32 %value.i194.i.i)
  store i32 %49, ptr %v_a.i10.i.i, align 4, !alias.scope !202
  store i32 %value.i214.i.i, ptr %v_a.i35.i.i, align 4, !alias.scope !202
  %value.i219.i.i = tail call i32 @llvm.umax.i32(i32 %47, i32 %value.i199.i.i)
  %50 = tail call i32 @llvm.umin.i32(i32 %47, i32 %value.i199.i.i)
  store i32 %50, ptr %v_a.i15.i.i, align 4, !alias.scope !202
  store i32 %value.i219.i.i, ptr %v_a.i20.i.i, align 4, !alias.scope !202
  br label %bb16.i

bb12.i:                                           ; preds = %bb11.i
  %v_b.i.i7.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 12
  tail call void @llvm.experimental.noalias.scope.decl(metadata !203)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !206)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !208)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !211)
  %_3.i.i.i.i8.i = load i32, ptr %v_b.i.i7.i, align 4, !alias.scope !213, !noalias !216, !noundef !19
  %_4.i.i.i.i9.i = load i32, ptr %region.sroa.0.0.i, align 4, !alias.scope !217, !noalias !218, !noundef !19
  %value.i.i10.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i.i8.i, i32 %_4.i.i.i.i9.i)
  %51 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i8.i, i32 %_4.i.i.i.i9.i)
  %v_a.i.i11.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 4
  %v_b.i1.i12.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 28
  tail call void @llvm.experimental.noalias.scope.decl(metadata !219)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !222)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !224)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !227)
  %_3.i.i.i2.i13.i = load i32, ptr %v_b.i1.i12.i, align 4, !alias.scope !229, !noalias !230, !noundef !19
  %_4.i.i.i3.i14.i = load i32, ptr %v_a.i.i11.i, align 4, !alias.scope !231, !noalias !232, !noundef !19
  %value.i4.i15.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i2.i13.i, i32 %_4.i.i.i3.i14.i)
  %52 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i2.i13.i, i32 %_4.i.i.i3.i14.i)
  %v_a.i5.i16.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 8
  %v_b.i6.i17.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 20
  tail call void @llvm.experimental.noalias.scope.decl(metadata !233)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !236)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !238)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !241)
  %_3.i.i.i7.i18.i = load i32, ptr %v_b.i6.i17.i, align 4, !alias.scope !243, !noalias !244, !noundef !19
  %_4.i.i.i8.i19.i = load i32, ptr %v_a.i5.i16.i, align 4, !alias.scope !245, !noalias !246, !noundef !19
  %value.i9.i20.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i7.i18.i, i32 %_4.i.i.i8.i19.i)
  %53 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i7.i18.i, i32 %_4.i.i.i8.i19.i)
  %v_a.i10.i21.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 16
  %v_b.i11.i22.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !247)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !250)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !252)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !255)
  %_3.i.i.i12.i23.i = load i32, ptr %v_b.i11.i22.i, align 4, !alias.scope !257, !noalias !258, !noundef !19
  %_4.i.i.i13.i24.i = load i32, ptr %v_a.i10.i21.i, align 4, !alias.scope !259, !noalias !260, !noundef !19
  %value.i14.i25.i = tail call i32 @llvm.umax.i32(i32 %_3.i.i.i12.i23.i, i32 %_4.i.i.i13.i24.i)
  %54 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i12.i23.i, i32 %_4.i.i.i13.i24.i)
  %value.i19.i26.i = tail call i32 @llvm.umax.i32(i32 %value.i4.i15.i, i32 %51)
  %55 = tail call i32 @llvm.umin.i32(i32 %value.i4.i15.i, i32 %51)
  %value.i24.i27.i = tail call i32 @llvm.umax.i32(i32 %54, i32 %53)
  %56 = tail call i32 @llvm.umin.i32(i32 %54, i32 %53)
  %value.i29.i28.i = tail call i32 @llvm.umax.i32(i32 %value.i14.i25.i, i32 %value.i.i10.i)
  %57 = tail call i32 @llvm.umin.i32(i32 %value.i14.i25.i, i32 %value.i.i10.i)
  %v_b.i31.i.i = getelementptr inbounds nuw i8, ptr %region.sroa.0.0.i, i64 24
  %_3.i.i.i32.i.i = load i32, ptr %v_b.i31.i.i, align 4, !alias.scope !261, !noalias !266, !noundef !19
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
  store i32 %66, ptr %region.sroa.0.0.i, align 4, !alias.scope !269
  %value.i79.i38.i = tail call i32 @llvm.umax.i32(i32 %value.i59.i34.i, i32 %value.i39.i30.i)
  %67 = tail call i32 @llvm.umin.i32(i32 %value.i59.i34.i, i32 %value.i39.i30.i)
  %value.i84.i39.i = tail call i32 @llvm.umax.i32(i32 %65, i32 %64)
  %68 = tail call i32 @llvm.umin.i32(i32 %65, i32 %64)
  %value.i89.i40.i = tail call i32 @llvm.umax.i32(i32 %value.i54.i33.i, i32 %value.i64.i35.i)
  %69 = tail call i32 @llvm.umin.i32(i32 %value.i54.i33.i, i32 %value.i64.i35.i)
  store i32 %value.i89.i40.i, ptr %v_b.i11.i22.i, align 4, !alias.scope !269
  %value.i94.i41.i = tail call i32 @llvm.umax.i32(i32 %68, i32 %67)
  %70 = tail call i32 @llvm.umin.i32(i32 %68, i32 %67)
  %value.i99.i42.i = tail call i32 @llvm.umax.i32(i32 %value.i84.i39.i, i32 %value.i79.i38.i)
  %71 = tail call i32 @llvm.umin.i32(i32 %value.i84.i39.i, i32 %value.i79.i38.i)
  %value.i104.i43.i = tail call i32 @llvm.umax.i32(i32 %value.i69.i36.i, i32 %69)
  %72 = tail call i32 @llvm.umin.i32(i32 %value.i69.i36.i, i32 %69)
  store i32 %value.i104.i43.i, ptr %v_b.i1.i12.i, align 4, !alias.scope !269
  %value.i109.i44.i = tail call i32 @llvm.umax.i32(i32 %70, i32 %value.i74.i37.i)
  %73 = tail call i32 @llvm.umin.i32(i32 %70, i32 %value.i74.i37.i)
  store i32 %73, ptr %v_a.i.i11.i, align 4, !alias.scope !269
  store i32 %value.i109.i44.i, ptr %v_a.i5.i16.i, align 4, !alias.scope !269
  %value.i114.i45.i = tail call i32 @llvm.umax.i32(i32 %71, i32 %value.i94.i41.i)
  %74 = tail call i32 @llvm.umin.i32(i32 %71, i32 %value.i94.i41.i)
  store i32 %74, ptr %v_b.i.i7.i, align 4, !alias.scope !269
  store i32 %value.i114.i45.i, ptr %v_a.i10.i21.i, align 4, !alias.scope !269
  %value.i119.i46.i = tail call i32 @llvm.umax.i32(i32 %72, i32 %value.i99.i42.i)
  %75 = tail call i32 @llvm.umin.i32(i32 %72, i32 %value.i99.i42.i)
  store i32 %75, ptr %v_b.i6.i17.i, align 4, !alias.scope !269
  store i32 %value.i119.i46.i, ptr %v_b.i31.i.i, align 4, !alias.scope !269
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
  %_10.not1.i.i = icmp samesign eq i64 %presorted_len.sroa.0.0.i, %region.sroa.8.0.i
  br i1 %_10.not1.i.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, label %bb5.preheader.i.i

bb5.preheader.i.i:                                ; preds = %bb3.i.i
  %76 = getelementptr inbounds nuw [4 x i8], ptr %region.sroa.0.0.i, i64 %presorted_len.sroa.0.0.i
  br label %bb5.i.i

bb5.i.i:                                          ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i.i, %bb5.preheader.i.i
  %tail.sroa.0.02.i.i = phi ptr [ %_14.i.i, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i.i ], [ %76, %bb5.preheader.i.i ]
  %77 = getelementptr inbounds i8, ptr %tail.sroa.0.02.i.i, i64 -4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !270)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !273)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !275)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !278)
  %_3.i.i.i.i47.i = load i32, ptr %tail.sroa.0.02.i.i, align 4, !alias.scope !280, !noalias !283, !noundef !19
  %_4.i.i.i.i48.i = load i32, ptr %77, align 4, !alias.scope !284, !noalias !285, !noundef !19
  %_0.i.i.i.i.i = icmp ult i32 %_3.i.i.i.i47.i, %_4.i.i.i.i48.i
  br i1 %_0.i.i.i.i.i, label %bb4.i.i.i.preheader, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i.i

bb4.i.i.i.preheader:                              ; preds = %bb5.i.i
  store i32 %_4.i.i.i.i48.i, ptr %tail.sroa.0.02.i.i, align 4, !alias.scope !286
  %_18.i.i.i131 = icmp eq ptr %77, %region.sroa.0.0.i
  br i1 %_18.i.i.i131, label %bb10.i.i.i, label %bb6.i.i.i

bb4.i.i.i:                                        ; preds = %bb6.i.i.i
  store i32 %_4.i.i2.i.i.i, ptr %sift.sroa.0.0.i.i.i132, align 4, !alias.scope !286
  %_18.i.i.i = icmp eq ptr %78, %region.sroa.0.0.i
  br i1 %_18.i.i.i, label %bb10.i.i.i, label %bb6.i.i.i

bb6.i.i.i:                                        ; preds = %bb4.i.i.i.preheader, %bb4.i.i.i
  %sift.sroa.0.0.i.i.i132 = phi ptr [ %78, %bb4.i.i.i ], [ %77, %bb4.i.i.i.preheader ]
  %78 = getelementptr inbounds i8, ptr %sift.sroa.0.0.i.i.i132, i64 -4
  %_4.i.i2.i.i.i = load i32, ptr %78, align 4, !alias.scope !287, !noalias !292, !noundef !19
  %_0.i.i3.i.i.i = icmp ult i32 %_3.i.i.i.i47.i, %_4.i.i2.i.i.i
  br i1 %_0.i.i3.i.i.i, label %bb4.i.i.i, label %bb10.i.i.i

bb10.i.i.i:                                       ; preds = %bb4.i.i.i, %bb6.i.i.i, %bb4.i.i.i.preheader
  %sift.sroa.0.0.i.lcssa.i.i = phi ptr [ %region.sroa.0.0.i, %bb4.i.i.i.preheader ], [ %region.sroa.0.0.i, %bb4.i.i.i ], [ %sift.sroa.0.0.i.i.i132, %bb6.i.i.i ]
  store i32 %_3.i.i.i.i47.i, ptr %sift.sroa.0.0.i.lcssa.i.i, align 4, !alias.scope !286, !noalias !295
  br label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i.i

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i.i: ; preds = %bb10.i.i.i, %bb5.i.i
  %_14.i.i = getelementptr inbounds nuw i8, ptr %tail.sroa.0.02.i.i, i64 4
  %_10.not.i.i = icmp eq ptr %_14.i.i, %v_end.i.i
  br i1 %_10.not.i.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, label %bb5.i.i

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i: ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i.i, %bb3.i.i
  br i1 %no_merge.i, label %bb24.sink.split.i, label %bb19.i

bb19.i:                                           ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i
  %_25.not.i = icmp eq ptr %region.sroa.0.0.i, %v.sroa.0.0.lcssa
  br i1 %_25.not.i, label %bb8.i, label %bb33.i

bb33.i:                                           ; preds = %bb19.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !300)
  %count1.i.i = add nsw i64 %v.sroa.15.0.lcssa, -1
  %79 = getelementptr inbounds nuw [4 x i8], ptr %stack_array.i, i64 %count1.i.i
  %80 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.0.lcssa, i64 %count1.i.i
  %81 = getelementptr i8, ptr %data.i, i64 -4
  br label %bb15.i.i

bb16.i.i:                                         ; preds = %bb15.i.i
  %left_end.i.i = getelementptr i8, ptr %_14.i.i.i, i64 4
  %right_end.i.i = getelementptr i8, ptr %_12.i.i.i, i64 4
  %_43.i.i = and i64 %v.sroa.15.0.lcssa, 1
  %_22.i.i = icmp eq i64 %_43.i.i, 0
  br i1 %_22.i.i, label %bb9.i.i, label %bb5.i49.i

bb15.i.i:                                         ; preds = %bb15.i.i, %bb33.i
  %dst.sroa.0.030.i.i = phi ptr [ %_16.i.i.i, %bb15.i.i ], [ %stack_array.i, %bb33.i ]
  %iter.sroa.0.029.i.i = phi i64 [ %_39.i.i, %bb15.i.i ], [ 0, %bb33.i ]
  %left.sroa.0.028.i.i = phi ptr [ %_14.i19.i.i, %bb15.i.i ], [ %v.sroa.0.0.lcssa, %bb33.i ]
  %right.sroa.0.027.i.i = phi ptr [ %_12.i18.i.i, %bb15.i.i ], [ %data.i, %bb33.i ]
  %left_rev.sroa.0.026.i.i = phi ptr [ %_14.i.i.i, %bb15.i.i ], [ %81, %bb33.i ]
  %right_rev.sroa.0.025.i.i = phi ptr [ %_12.i.i.i, %bb15.i.i ], [ %80, %bb33.i ]
  %dst_rev.sroa.0.024.i.i = phi ptr [ %84, %bb15.i.i ], [ %79, %bb33.i ]
  %_39.i.i = add nuw nsw i64 %iter.sroa.0.029.i.i, 1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !303)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !306)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !308), !noalias !311
  tail call void @llvm.experimental.noalias.scope.decl(metadata !314), !noalias !311
  %_3.i.i.i.i = load i32, ptr %right.sroa.0.027.i.i, align 4, !alias.scope !316, !noalias !317, !noundef !19
  %_4.i.i.i.i = load i32, ptr %left.sroa.0.028.i.i, align 4, !alias.scope !318, !noalias !319, !noundef !19
  %_0.i.i.i.i = icmp ult i32 %_3.i.i.i.i, %_4.i.i.i.i
  %is_l.i17.i.i = xor i1 %_0.i.i.i.i, true
  %82 = tail call i32 @llvm.umin.i32(i32 %_3.i.i.i.i, i32 %_4.i.i.i.i)
  store i32 %82, ptr %dst.sroa.0.030.i.i, align 4, !noalias !320
  %count.i.i.i = zext i1 %_0.i.i.i.i to i64
  %_12.i18.i.i = getelementptr inbounds nuw [4 x i8], ptr %right.sroa.0.027.i.i, i64 %count.i.i.i
  %count2.i.i.i = zext i1 %is_l.i17.i.i to i64
  %_14.i19.i.i = getelementptr inbounds nuw [4 x i8], ptr %left.sroa.0.028.i.i, i64 %count2.i.i.i
  %_16.i.i.i = getelementptr inbounds nuw i8, ptr %dst.sroa.0.030.i.i, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !322)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !325)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !327), !noalias !330
  tail call void @llvm.experimental.noalias.scope.decl(metadata !333), !noalias !330
  %_3.i.i20.i.i = load i32, ptr %right_rev.sroa.0.025.i.i, align 4, !alias.scope !335, !noalias !336, !noundef !19
  %_4.i.i21.i.i = load i32, ptr %left_rev.sroa.0.026.i.i, align 4, !alias.scope !337, !noalias !338, !noundef !19
  %_0.i.i22.i.i = icmp ult i32 %_3.i.i20.i.i, %_4.i.i21.i.i
  %is_l.i.i.i = xor i1 %_0.i.i22.i.i, true
  %83 = tail call i32 @llvm.umax.i32(i32 %_3.i.i20.i.i, i32 %_4.i.i21.i.i)
  store i32 %83, ptr %dst_rev.sroa.0.024.i.i, align 4, !noalias !339
  %count.neg.i.i.i = sext i1 %is_l.i.i.i to i64
  %_12.i.i.i = getelementptr [4 x i8], ptr %right_rev.sroa.0.025.i.i, i64 %count.neg.i.i.i
  %count3.neg.i.i.i = sext i1 %_0.i.i22.i.i to i64
  %_14.i.i.i = getelementptr [4 x i8], ptr %left_rev.sroa.0.026.i.i, i64 %count3.neg.i.i.i
  %84 = getelementptr inbounds i8, ptr %dst_rev.sroa.0.024.i.i, i64 -4
  %exitcond.not.i.i = icmp eq i64 %_39.i.i, %len_div_26.i
  br i1 %exitcond.not.i.i, label %bb16.i.i, label %bb15.i.i

bb5.i49.i:                                        ; preds = %bb16.i.i
  %left_nonempty.i.i = icmp ult ptr %_14.i19.i.i, %left_end.i.i
  %left.sroa.0.0.right.sroa.0.0.i.i = select i1 %left_nonempty.i.i, ptr %_14.i19.i.i, ptr %_12.i18.i.i
  %85 = load i32, ptr %left.sroa.0.0.right.sroa.0.0.i.i, align 4, !alias.scope !341
  store i32 %85, ptr %_16.i.i.i, align 4, !noalias !341
  %count2.i.i = zext i1 %left_nonempty.i.i to i64
  %_26.i.i = getelementptr inbounds nuw [4 x i8], ptr %_14.i19.i.i, i64 %count2.i.i
  %_30.i.i = xor i1 %left_nonempty.i.i, true
  %count3.i.i = zext i1 %_30.i.i to i64
  %_28.i.i = getelementptr inbounds nuw [4 x i8], ptr %_12.i18.i.i, i64 %count3.i.i
  br label %bb9.i.i

bb9.i.i:                                          ; preds = %bb5.i49.i, %bb16.i.i
  %right.sroa.0.1.i.i = phi ptr [ %_12.i18.i.i, %bb16.i.i ], [ %_28.i.i, %bb5.i49.i ]
  %left.sroa.0.1.i.i = phi ptr [ %_14.i19.i.i, %bb16.i.i ], [ %_26.i.i, %bb5.i49.i ]
  %_31.i.i = icmp ne ptr %left.sroa.0.1.i.i, %left_end.i.i
  %_32.i.i = icmp ne ptr %right.sroa.0.1.i.i, %right_end.i.i
  %or.cond.i.i = select i1 %_31.i.i, i1 true, i1 %_32.i.i, !prof !342
  br i1 %or.cond.i.i, label %bb13.i.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, !prof !342

bb13.i.i:                                         ; preds = %bb9.i.i
; call core::slice::sort::shared::smallsort::panic_on_ord_violation
  tail call void @_RNvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort22panic_on_ord_violation() #21, !noalias !300
  unreachable

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i: ; preds = %bb9.i.i
  %86 = shl nuw nsw i64 %v.sroa.15.0.lcssa, 2
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 4 %v.sroa.0.0.lcssa, ptr nonnull align 4 %stack_array.i, i64 %86, i1 false)
  br label %bb24.sink.split.i

bb24.sink.split.i:                                ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i
  call void @llvm.lifetime.end.p0(ptr nonnull %stack_array.i), !noalias !105
  br label %bb22

bb6:                                              ; preds = %bb5, %bb5.preheader
  %v.sroa.0.089.lcssa = phi ptr [ %0, %bb5.preheader ], [ %v.sroa.0.0.be, %bb5 ]
  %v.sroa.15.088.lcssa = phi i64 [ %1, %bb5.preheader ], [ %v.sroa.15.0.be, %bb5 ]
; call core::slice::sort::unstable::heapsort::heapsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call void @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable8heapsort8heapsortmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 %v.sroa.0.089.lcssa, i64 noundef %v.sroa.15.088.lcssa, ptr noalias nofree nonnull poison) #20
  br label %bb22

bb7:                                              ; preds = %bb5.preheader, %bb5
  %limit.sroa.0.086129 = phi i32 [ %87, %bb5 ], [ %3, %bb5.preheader ]
  %ancestor_pivot.sroa.0.087128 = phi ptr [ %ancestor_pivot.sroa.0.0.be, %bb5 ], [ %2, %bb5.preheader ]
  %v.sroa.15.088127 = phi i64 [ %v.sroa.15.0.be, %bb5 ], [ %1, %bb5.preheader ]
  %v.sroa.0.089126 = phi ptr [ %v.sroa.0.0.be, %bb5 ], [ %0, %bb5.preheader ]
  %87 = add nsw i32 %limit.sroa.0.086129, -1
  %len_div_84.i = lshr i64 %v.sroa.15.088127, 3
  %b.idx.i = shl nuw nsw i64 %len_div_84.i, 4
  %b.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 %b.idx.i
  %c.idx.i = mul nuw nsw i64 %len_div_84.i, 28
  %c.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 %c.idx.i
  %_12.i = icmp samesign ult i64 %v.sroa.15.088127, 64
  br i1 %_12.i, label %bb3.i, label %bb5.i

bb5.i:                                            ; preds = %bb7
; call core::slice::sort::shared::pivot::median3_rec::<u32, <u32 as core::cmp::PartialOrd>::lt>
  %self.i = tail call fastcc noundef ptr @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot11median3_recmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noundef nonnull readonly align 4 %v.sroa.0.089126, ptr noundef readonly %b.i, ptr noundef readonly %c.i, i64 noundef %len_div_84.i) #20
  br label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit

bb3.i:                                            ; preds = %bb7
  tail call void @llvm.experimental.noalias.scope.decl(metadata !343)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !346)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !348), !noalias !351
  tail call void @llvm.experimental.noalias.scope.decl(metadata !354), !noalias !351
  %_3.i.i.i = load i32, ptr %v.sroa.0.089126, align 4, !alias.scope !356, !noalias !359, !noundef !19
  %_4.i.i.i = load i32, ptr %b.i, align 4, !alias.scope !361, !noalias !362, !noundef !19
  %_0.i.i.i = icmp ult i32 %_3.i.i.i, %_4.i.i.i
  %_4.i.i6.i = load i32, ptr %c.i, align 4, !alias.scope !363, !noalias !368, !noundef !19
  %_0.i.i7.i = icmp ult i32 %_3.i.i.i, %_4.i.i6.i
  %88 = xor i1 %_0.i.i.i, %_0.i.i7.i
  %_0.i.i10.i = icmp ult i32 %_4.i.i.i, %_4.i.i6.i
  %_12.i.i = xor i1 %_0.i.i.i, %_0.i.i10.i
  %c.b.i.i = select i1 %_12.i.i, ptr %c.i, ptr %b.i
  %_0.sroa.0.0.i.i = select i1 %88, ptr %v.sroa.0.089126, ptr %c.b.i.i
  br label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit: ; preds = %bb5.i, %bb3.i
  %_0.sroa.0.0.i.sink.i = phi ptr [ %_0.sroa.0.0.i.i, %bb3.i ], [ %self.i, %bb5.i ]
  %89 = ptrtoint ptr %_0.sroa.0.0.i.sink.i to i64
  %90 = ptrtoint ptr %v.sroa.0.089126 to i64
  %91 = sub nuw i64 %89, %90
  %index.sroa.0.0.i = lshr exact i64 %91, 2
  %cond.i = icmp samesign ult i64 %index.sroa.0.0.i, %v.sroa.15.088127
  tail call void @llvm.assume(i1 %cond.i)
  %.not = icmp eq ptr %ancestor_pivot.sroa.0.087128, null
  br i1 %.not, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.bb7.i_crit_edge, label %bb11

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.bb7.i_crit_edge: ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit
  %tmp.sroa.0.0.copyload.i.i.i.pre = load i32, ptr %v.sroa.0.089126, align 4, !alias.scope !371
  %_9.i.i.phi.trans.insert = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 %91
  %.pre = load i32, ptr %_9.i.i.phi.trans.insert, align 4, !alias.scope !371
  br label %bb7.i

bb22:                                             ; preds = %bb24.sink.split.i, %bb3, %bb6
  ret void

bb7.i:                                            ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.bb7.i_crit_edge, %bb11
  %92 = phi i32 [ %.pre, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.bb7.i_crit_edge ], [ %_4.i.i, %bb11 ]
  %tmp.sroa.0.0.copyload.i.i.i = phi i32 [ %tmp.sroa.0.0.copyload.i.i.i.pre, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.bb7.i_crit_edge ], [ %tmp.sroa.0.0.copyload.i.i.i.pre100, %bb11 ]
  %_9.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 %91
  store i32 %92, ptr %v.sroa.0.089126, align 4, !alias.scope !371
  store i32 %tmp.sroa.0.0.copyload.i.i.i, ptr %_9.i.i, align 4, !alias.scope !371
  %data.i.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !376)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !379)
  %value.i.i = load i32, ptr %data.i.i.i, align 4, !alias.scope !381, !noalias !379, !noundef !19
  %93 = getelementptr [4 x i8], ptr %v.sroa.0.089126, i64 %v.sroa.15.088127
  %unroll_end.i.i = getelementptr i8, ptr %93, i64 -4
  %state.sroa.11.031.i.i = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 8
  %_1932.i.i = icmp ult ptr %state.sroa.11.031.i.i, %unroll_end.i.i
  %_4.i.i.i.pre.i.i = load i32, ptr %v.sroa.0.089126, align 4, !alias.scope !382, !noalias !376
  br i1 %_1932.i.i, label %bb5.i.i24, label %bb12.preheader.i.i

bb12.preheader.i.i:                               ; preds = %bb5.i.i24, %bb7.i
  %state.sroa.0.0.lcssa.i.i = phi ptr [ %data.i.i.i, %bb7.i ], [ %_16.i13.i.i, %bb5.i.i24 ]
  %state.sroa.21.0.lcssa.i.i = phi i64 [ 0, %bb7.i ], [ %99, %bb5.i.i24 ]
  %state.sroa.11.0.lcssa.i.i = phi ptr [ %state.sroa.11.031.i.i, %bb7.i ], [ %state.sroa.11.0.i.i, %bb5.i.i24 ]
  %is_done.i10.i = icmp eq ptr %state.sroa.11.0.lcssa.i.i, %93
  br i1 %is_done.i10.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, label %bb12.cont.i.i

bb12.cont.i.i:                                    ; preds = %bb12.preheader.i.i, %bb12.cont.i.i
  %state.sroa.21.1.i13.i = phi i64 [ %95, %bb12.cont.i.i ], [ %state.sroa.21.0.lcssa.i.i, %bb12.preheader.i.i ]
  %state.sroa.11.1.i12.i = phi ptr [ %state.sroa.11.1.sroa.gep.i.i, %bb12.cont.i.i ], [ %state.sroa.11.0.lcssa.i.i, %bb12.preheader.i.i ]
  %state.sroa.0.1.i11.i = phi ptr [ %state.sroa.11.1.i12.i, %bb12.cont.i.i ], [ %state.sroa.0.0.lcssa.i.i, %bb12.preheader.i.i ]
  %_3.i.i.i.else.val.i.i = load i32, ptr %state.sroa.11.1.i12.i, align 4, !alias.scope !383, !noalias !388, !noundef !19
  %_0.i.i.i.i.i22 = icmp ult i32 %_3.i.i.i.else.val.i.i, %_4.i.i.i.pre.i.i
  %left.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i64 %state.sroa.21.1.i13.i
  %94 = load i32, ptr %left.i.i.i, align 4, !alias.scope !381, !noalias !394
  store i32 %94, ptr %state.sroa.0.1.i11.i, align 4, !alias.scope !381, !noalias !394
  store i32 %_3.i.i.i.else.val.i.i, ptr %left.i.i.i, align 4, !alias.scope !381, !noalias !394
  %_15.i.i.i = zext i1 %_0.i.i.i.i.i22 to i64
  %95 = add i64 %state.sroa.21.1.i13.i, %_15.i.i.i
  %state.sroa.11.1.sroa.gep.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.11.1.i12.i, i64 4
  %is_done.i.i = icmp eq ptr %state.sroa.11.1.sroa.gep.i.i, %93
  br i1 %is_done.i.i, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, label %bb12.cont.i.i

bb5.i.i24:                                        ; preds = %bb7.i, %bb5.i.i24
  %state.sroa.11.035.i.i = phi ptr [ %state.sroa.11.0.i.i, %bb5.i.i24 ], [ %state.sroa.11.031.i.i, %bb7.i ]
  %state.sroa.21.034.i.i = phi i64 [ %99, %bb5.i.i24 ], [ 0, %bb7.i ]
  %state.sroa.0.033.i.i = phi ptr [ %_16.i13.i.i, %bb5.i.i24 ], [ %data.i.i.i, %bb7.i ]
  %_3.i.i.i4.i.i = load i32, ptr %state.sroa.11.035.i.i, align 4, !alias.scope !395, !noalias !400, !noundef !19
  %_0.i.i.i6.i.i = icmp ult i32 %_3.i.i.i4.i.i, %_4.i.i.i.pre.i.i
  %left.i10.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i64 %state.sroa.21.034.i.i
  %96 = load i32, ptr %left.i10.i.i, align 4, !alias.scope !381, !noalias !406
  store i32 %96, ptr %state.sroa.0.033.i.i, align 4, !alias.scope !381, !noalias !406
  store i32 %_3.i.i.i4.i.i, ptr %left.i10.i.i, align 4, !alias.scope !381, !noalias !406
  %_15.i12.i.i = zext i1 %_0.i.i.i6.i.i to i64
  %97 = add i64 %state.sroa.21.034.i.i, %_15.i12.i.i
  %_16.i13.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.0.033.i.i, i64 8
  %_3.i.i.i16.i.i = load i32, ptr %_16.i13.i.i, align 4, !alias.scope !407, !noalias !412, !noundef !19
  %_0.i.i.i18.i.i = icmp ult i32 %_3.i.i.i16.i.i, %_4.i.i.i.pre.i.i
  %left.i22.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i64 %97
  %98 = load i32, ptr %left.i22.i.i, align 4, !alias.scope !381, !noalias !418
  store i32 %98, ptr %state.sroa.11.035.i.i, align 4, !alias.scope !381, !noalias !418
  store i32 %_3.i.i.i16.i.i, ptr %left.i22.i.i, align 4, !alias.scope !381, !noalias !418
  %_15.i24.i.i = zext i1 %_0.i.i.i18.i.i to i64
  %99 = add i64 %97, %_15.i24.i.i
  %state.sroa.11.0.i.i = getelementptr inbounds nuw i8, ptr %state.sroa.0.033.i.i, i64 12
  %_19.i.i = icmp ult ptr %state.sroa.11.0.i.i, %unroll_end.i.i
  br i1 %_19.i.i, label %bb5.i.i24, label %bb12.preheader.i.i

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i: ; preds = %bb12.cont.i.i, %bb12.preheader.i.i
  %state.sroa.0.1.i.lcssa.i = phi ptr [ %state.sroa.0.0.lcssa.i.i, %bb12.preheader.i.i ], [ %state.sroa.11.1.i12.i, %bb12.cont.i.i ]
  %state.sroa.21.1.i.lcssa.i = phi i64 [ %state.sroa.21.0.lcssa.i.i, %bb12.preheader.i.i ], [ %95, %bb12.cont.i.i ]
  %_0.i.i.i44.i.i = icmp ult i32 %value.i.i, %_4.i.i.i.pre.i.i
  %left.i45.i.i = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i, i64 %state.sroa.21.1.i.lcssa.i
  %100 = load i32, ptr %left.i45.i.i, align 4, !alias.scope !381, !noalias !394
  store i32 %100, ptr %state.sroa.0.1.i.lcssa.i, align 4, !alias.scope !381, !noalias !394
  store i32 %value.i.i, ptr %left.i45.i.i, align 4, !alias.scope !381, !noalias !394
  %_15.i50.i.i = zext i1 %_0.i.i.i44.i.i to i64
  %101 = add i64 %state.sroa.21.1.i.lcssa.i, %_15.i50.i.i
  %_15.not.i = icmp ult i64 %101, %v.sroa.15.088127
  br i1 %_15.not.i, label %_RNvMNtCscp9wYLKclqE_4core5sliceSm12split_at_mutCs2NYfQ5BdjBC_9analytics.exit, label %bb9.i23

bb9.i23:                                          ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i
  tail call void @llvm.trap()
  unreachable

_RNvMNtCscp9wYLKclqE_4core5sliceSm12split_at_mutCs2NYfQ5BdjBC_9analytics.exit: ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i
  %_9.i5.i = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.089126, i64 %101
  %tmp.sroa.0.0.copyload.i.i6.i = load i32, ptr %v.sroa.0.089126, align 4, !alias.scope !419
  %102 = load i32, ptr %_9.i5.i, align 4, !alias.scope !419
  store i32 %102, ptr %v.sroa.0.089126, align 4, !alias.scope !419
  store i32 %tmp.sroa.0.0.copyload.i.i6.i, ptr %_9.i5.i, align 4, !alias.scope !419
  %data.i.i27 = getelementptr inbounds nuw i8, ptr %_9.i5.i, i64 4
  %103 = xor i64 %101, -1
  %len.i.i28 = add i64 %v.sroa.15.088127, %103
; call core::slice::sort::unstable::quicksort::quicksort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  tail call fastcc void @_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 %v.sroa.0.089126, i64 noundef %101, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable_or_null(4) %ancestor_pivot.sroa.0.087128, i32 noundef %87, ptr noalias nofree noundef nonnull %is_less) #20
  br label %bb1.backedge

bb11:                                             ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit
  %_18 = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 %91
  tail call void @llvm.experimental.noalias.scope.decl(metadata !422)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !425)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !427)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !430)
  %_3.i.i = load i32, ptr %ancestor_pivot.sroa.0.087128, align 4, !alias.scope !432, !noalias !433, !noundef !19
  %_4.i.i = load i32, ptr %_18, align 4, !alias.scope !433, !noalias !432, !noundef !19
  %_0.i.i = icmp ult i32 %_3.i.i, %_4.i.i
  %tmp.sroa.0.0.copyload.i.i.i.pre100 = load i32, ptr %v.sroa.0.089126, align 4
  br i1 %_0.i.i, label %bb7.i, label %bb7.i36

bb7.i36:                                          ; preds = %bb11
  store i32 %_4.i.i, ptr %v.sroa.0.089126, align 4, !alias.scope !434
  store i32 %tmp.sroa.0.0.copyload.i.i.i.pre100, ptr %_18, align 4, !alias.scope !434
  %data.i.i.i39 = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !439)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !442)
  %value.i.i40 = load i32, ptr %data.i.i.i39, align 4, !alias.scope !444, !noalias !442, !noundef !19
  %104 = getelementptr [4 x i8], ptr %v.sroa.0.089126, i64 %v.sroa.15.088127
  %unroll_end.i.i41 = getelementptr i8, ptr %104, i64 -4
  %state.sroa.11.031.i.i42 = getelementptr inbounds nuw i8, ptr %v.sroa.0.089126, i64 8
  %_1932.i.i43 = icmp ult ptr %state.sroa.11.031.i.i42, %unroll_end.i.i41
  %_3.i.i.i.i.pre.i.i = load i32, ptr %v.sroa.0.089126, align 4, !alias.scope !445, !noalias !439
  br i1 %_1932.i.i43, label %bb5.i.i65, label %bb12.preheader.i.i44

bb12.preheader.i.i44:                             ; preds = %bb5.i.i65, %bb7.i36
  %state.sroa.0.0.lcssa.i.i45 = phi ptr [ %data.i.i.i39, %bb7.i36 ], [ %_16.i13.i.i71, %bb5.i.i65 ]
  %state.sroa.21.0.lcssa.i.i46 = phi i64 [ 0, %bb7.i36 ], [ %110, %bb5.i.i65 ]
  %state.sroa.11.0.lcssa.i.i47 = phi ptr [ %state.sroa.11.031.i.i42, %bb7.i36 ], [ %state.sroa.11.0.i.i74, %bb5.i.i65 ]
  %is_done.i10.i48 = icmp eq ptr %state.sroa.11.0.lcssa.i.i47, %104
  br i1 %is_done.i10.i48, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics.exit.i, label %bb12.cont.i.i49

bb12.cont.i.i49:                                  ; preds = %bb12.preheader.i.i44, %bb12.cont.i.i49
  %state.sroa.21.1.i13.i50 = phi i64 [ %106, %bb12.cont.i.i49 ], [ %state.sroa.21.0.lcssa.i.i46, %bb12.preheader.i.i44 ]
  %state.sroa.11.1.i12.i51 = phi ptr [ %state.sroa.11.1.sroa.gep.i.i55, %bb12.cont.i.i49 ], [ %state.sroa.11.0.lcssa.i.i47, %bb12.preheader.i.i44 ]
  %state.sroa.0.1.i11.i52 = phi ptr [ %state.sroa.11.1.i12.i51, %bb12.cont.i.i49 ], [ %state.sroa.0.0.lcssa.i.i45, %bb12.preheader.i.i44 ]
  %_4.i.i.i.i.else.val.i.i = load i32, ptr %state.sroa.11.1.i12.i51, align 4, !alias.scope !446, !noalias !453, !noundef !19
  %_0.i.i.i.i.i.i = icmp uge i32 %_3.i.i.i.i.pre.i.i, %_4.i.i.i.i.else.val.i.i
  %left.i.i.i53 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i39, i64 %state.sroa.21.1.i13.i50
  %105 = load i32, ptr %left.i.i.i53, align 4, !alias.scope !444, !noalias !460
  store i32 %105, ptr %state.sroa.0.1.i11.i52, align 4, !alias.scope !444, !noalias !460
  store i32 %_4.i.i.i.i.else.val.i.i, ptr %left.i.i.i53, align 4, !alias.scope !444, !noalias !460
  %_15.i.i.i54 = zext i1 %_0.i.i.i.i.i.i to i64
  %106 = add i64 %state.sroa.21.1.i13.i50, %_15.i.i.i54
  %state.sroa.11.1.sroa.gep.i.i55 = getelementptr inbounds nuw i8, ptr %state.sroa.11.1.i12.i51, i64 4
  %is_done.i.i56 = icmp eq ptr %state.sroa.11.1.sroa.gep.i.i55, %104
  br i1 %is_done.i.i56, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics.exit.i, label %bb12.cont.i.i49

bb5.i.i65:                                        ; preds = %bb7.i36, %bb5.i.i65
  %state.sroa.11.035.i.i66 = phi ptr [ %state.sroa.11.0.i.i74, %bb5.i.i65 ], [ %state.sroa.11.031.i.i42, %bb7.i36 ]
  %state.sroa.21.034.i.i67 = phi i64 [ %110, %bb5.i.i65 ], [ 0, %bb7.i36 ]
  %state.sroa.0.033.i.i68 = phi ptr [ %_16.i13.i.i71, %bb5.i.i65 ], [ %data.i.i.i39, %bb7.i36 ]
  %_4.i.i.i.i5.i.i = load i32, ptr %state.sroa.11.035.i.i66, align 4, !alias.scope !461, !noalias !468, !noundef !19
  %_0.i.i.i.i6.i.i = icmp uge i32 %_3.i.i.i.i.pre.i.i, %_4.i.i.i.i5.i.i
  %left.i10.i.i69 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i39, i64 %state.sroa.21.034.i.i67
  %107 = load i32, ptr %left.i10.i.i69, align 4, !alias.scope !444, !noalias !475
  store i32 %107, ptr %state.sroa.0.033.i.i68, align 4, !alias.scope !444, !noalias !475
  store i32 %_4.i.i.i.i5.i.i, ptr %left.i10.i.i69, align 4, !alias.scope !444, !noalias !475
  %_15.i12.i.i70 = zext i1 %_0.i.i.i.i6.i.i to i64
  %108 = add i64 %state.sroa.21.034.i.i67, %_15.i12.i.i70
  %_16.i13.i.i71 = getelementptr inbounds nuw i8, ptr %state.sroa.0.033.i.i68, i64 8
  %_4.i.i.i.i17.i.i = load i32, ptr %_16.i13.i.i71, align 4, !alias.scope !476, !noalias !483, !noundef !19
  %_0.i.i.i.i18.i.i = icmp uge i32 %_3.i.i.i.i.pre.i.i, %_4.i.i.i.i17.i.i
  %left.i22.i.i72 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i39, i64 %108
  %109 = load i32, ptr %left.i22.i.i72, align 4, !alias.scope !444, !noalias !490
  store i32 %109, ptr %state.sroa.11.035.i.i66, align 4, !alias.scope !444, !noalias !490
  store i32 %_4.i.i.i.i17.i.i, ptr %left.i22.i.i72, align 4, !alias.scope !444, !noalias !490
  %_15.i24.i.i73 = zext i1 %_0.i.i.i.i18.i.i to i64
  %110 = add i64 %108, %_15.i24.i.i73
  %state.sroa.11.0.i.i74 = getelementptr inbounds nuw i8, ptr %state.sroa.0.033.i.i68, i64 12
  %_19.i.i75 = icmp ult ptr %state.sroa.11.0.i.i74, %unroll_end.i.i41
  br i1 %_19.i.i75, label %bb5.i.i65, label %bb12.preheader.i.i44

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics.exit.i: ; preds = %bb12.cont.i.i49, %bb12.preheader.i.i44
  %state.sroa.0.1.i.lcssa.i57 = phi ptr [ %state.sroa.0.0.lcssa.i.i45, %bb12.preheader.i.i44 ], [ %state.sroa.11.1.i12.i51, %bb12.cont.i.i49 ]
  %state.sroa.21.1.i.lcssa.i58 = phi i64 [ %state.sroa.21.0.lcssa.i.i46, %bb12.preheader.i.i44 ], [ %106, %bb12.cont.i.i49 ]
  %_0.i.i.i.i44.i.i = icmp uge i32 %_3.i.i.i.i.pre.i.i, %value.i.i40
  %left.i45.i.i59 = getelementptr inbounds nuw [4 x i8], ptr %data.i.i.i39, i64 %state.sroa.21.1.i.lcssa.i58
  %111 = load i32, ptr %left.i45.i.i59, align 4, !alias.scope !444, !noalias !460
  store i32 %111, ptr %state.sroa.0.1.i.lcssa.i57, align 4, !alias.scope !444, !noalias !460
  store i32 %value.i.i40, ptr %left.i45.i.i59, align 4, !alias.scope !444, !noalias !460
  %_15.i50.i.i60 = zext i1 %_0.i.i.i.i44.i.i to i64
  %112 = add i64 %state.sroa.21.1.i.lcssa.i58, %_15.i50.i.i60
  %_15.not.i61 = icmp ult i64 %112, %v.sroa.15.088127
  br i1 %_15.not.i61, label %bb24, label %bb9.i62

bb9.i62:                                          ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics.exit.i
  tail call void @llvm.trap()
  unreachable

bb24:                                             ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics.exit.i
  %_9.i5.i63 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.089126, i64 %112
  %tmp.sroa.0.0.copyload.i.i6.i64 = load i32, ptr %v.sroa.0.089126, align 4, !alias.scope !491
  %113 = load i32, ptr %_9.i5.i63, align 4, !alias.scope !491
  store i32 %113, ptr %v.sroa.0.089126, align 4, !alias.scope !491
  store i32 %tmp.sroa.0.0.copyload.i.i6.i64, ptr %_9.i5.i63, align 4, !alias.scope !491
  %index = add nuw nsw i64 %112, 1
  %new_len = sub nuw i64 %v.sroa.15.088127, %index
  %_49 = getelementptr inbounds nuw [4 x i8], ptr %v.sroa.0.089126, i64 %index
  br label %bb1.backedge

bb1.backedge:                                     ; preds = %bb24, %_RNvMNtCscp9wYLKclqE_4core5sliceSm12split_at_mutCs2NYfQ5BdjBC_9analytics.exit
  %ancestor_pivot.sroa.0.0.be = phi ptr [ %_9.i5.i, %_RNvMNtCscp9wYLKclqE_4core5sliceSm12split_at_mutCs2NYfQ5BdjBC_9analytics.exit ], [ null, %bb24 ]
  %v.sroa.15.0.be = phi i64 [ %len.i.i28, %_RNvMNtCscp9wYLKclqE_4core5sliceSm12split_at_mutCs2NYfQ5BdjBC_9analytics.exit ], [ %new_len, %bb24 ]
  %v.sroa.0.0.be = phi ptr [ %data.i.i27, %_RNvMNtCscp9wYLKclqE_4core5sliceSm12split_at_mutCs2NYfQ5BdjBC_9analytics.exit ], [ %_49, %bb24 ]
  %_5 = icmp ult i64 %v.sroa.15.0.be, 33
  br i1 %_5, label %bb3, label %bb5
}

; <alloc::raw_vec::RawVec<u32>>::grow_one
; Function Attrs: cold noinline nounwind uwtable
define void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %self) unnamed_addr #4 !guid !494 {
start:
  %self1 = load i64, ptr %self, align 8, !range !495, !noundef !19
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i64, i64 } @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef align 8 dereferenceable(16) %self, i64 noundef %self1) #20
  %1 = extractvalue { i64, i64 } %0, 0
  %.not = icmp eq i64 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !496

bb2:                                              ; preds = %start
  %2 = extractvalue { i64, i64 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef %1, i64 %2) #21
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind uwtable
define internal fastcc void @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs2NYfQ5BdjBC_9analytics(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) initializes((0, 16)) %_0, ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 4, -1) %cap) unnamed_addr #5 !guid !497 {
start:
  %_32.0 = shl i64 %cap, 2
  %_32.1 = icmp ult i64 %cap, 4611686018427387904
  %_37 = icmp ult i64 %_32.0, 9223372036854775805
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !498

bb12:                                             ; preds = %start
  %self1.i = load i64, ptr %self, align 8, !range !495, !alias.scope !499, !noalias !502, !noundef !19
  %0 = icmp eq i64 %self1.i, 0
  br i1 %0, label %bb4.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store i64 0, ptr %1, align 8
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i64 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %self3.i = load ptr, ptr %2, align 8, !alias.scope !499, !noalias !502, !nonnull !19, !noundef !19
  %cond.i.i = icmp uge i64 %_32.0, %alloc_size.i
  tail call void @llvm.assume(i1 %cond.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc(ptr noundef nonnull %self3.i, i64 noundef %alloc_size.i, i64 noundef 4, i64 noundef range(i64 0, 9223372036854775805) %_32.0) #20
  br label %bb7

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_32.0, i64 noundef 4) #20
  br label %bb7

bb7:                                              ; preds = %bb4.i.i, %bb3
  %raw_ptr.i.i.pn = phi ptr [ %raw_ptr.i.i, %bb3 ], [ %3, %bb4.i.i ]
  %4 = icmp eq ptr %raw_ptr.i.i.pn, null
  %5 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  %6 = getelementptr inbounds nuw i8, ptr %_0, i64 16
  br i1 %4, label %bb18, label %bb19

bb18:                                             ; preds = %bb7
  store i64 4, ptr %5, align 8
  store i64 %_32.0, ptr %6, align 8
  br label %bb8

bb19:                                             ; preds = %bb7
  store ptr %raw_ptr.i.i.pn, ptr %5, align 8
  store i64 %_32.0, ptr %6, align 8
  br label %bb8

bb8:                                              ; preds = %bb19, %bb18, %bb14
  %.sink = phi i64 [ 0, %bb19 ], [ 1, %bb18 ], [ 1, %bb14 ]
  store i64 %.sink, ptr %_0, align 8
  ret void
}

; <alloc::raw_vec::RawVecInner>::grow_amortized
; Function Attrs: cold nounwind uwtable
define internal fastcc { i64, i64 } @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 0, -9223372036854775808) %len) unnamed_addr #5 !guid !504 {
start:
  %self3 = alloca [24 x i8], align 8
  %_25.0 = add nuw i64 %len, 1
  %self5 = load i64, ptr %self, align 8, !range !495, !noundef !19
  %v16 = shl nuw i64 %self5, 1
  %cap = tail call i64 @llvm.umax.i64(i64 %v16, i64 %_25.0)
  %cap7 = tail call i64 @llvm.umax.i64(i64 %cap, i64 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef sret([24 x i8]) align 8 captures(none) dereferenceable(24) %self3, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(16) %self, i64 noundef %cap7) #20
  %_37 = load i64, ptr %self3, align 8, !range !505, !noundef !19
  %0 = trunc nuw i64 %_37 to i1
  %1 = getelementptr inbounds nuw i8, ptr %self3, i64 8
  br i1 %0, label %bb18, label %bb19

bb6:                                              ; preds = %bb18, %bb19
  %_0.sroa.5.0 = phi i64 [ undef, %bb19 ], [ %e.1, %bb18 ]
  %_0.sroa.0.0 = phi i64 [ -1, %bb19 ], [ %e.0, %bb18 ]
  %2 = insertvalue { i64, i64 } poison, i64 %_0.sroa.0.0, 0
  %3 = insertvalue { i64, i64 } %2, i64 %_0.sroa.5.0, 1
  ret { i64, i64 } %3

bb18:                                             ; preds = %start
  %e.0 = load i64, ptr %1, align 8, !range !506, !noundef !19
  %4 = getelementptr inbounds nuw i8, ptr %self3, i64 16
  %e.1 = load i64, ptr %4, align 8
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  br label %bb6

bb19:                                             ; preds = %start
  %v.0 = load ptr, ptr %1, align 8, !nonnull !19, !noundef !19
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  %5 = getelementptr inbounds nuw i8, ptr %self, i64 8
  store ptr %v.0, ptr %5, align 8
  %6 = icmp sgt i64 %cap7, -1
  tail call void @llvm.assume(i1 %6)
  store i64 %cap7, ptr %self, align 8
  br label %bb6
}

; Function Attrs: nounwind uwtable
define void @analyze_logs(ptr nofree noundef readonly captures(address) %records_ptr, i64 noundef %count, ptr nofree noundef writeonly captures(none) %out) unnamed_addr #3 personality ptr @rust_eh_personality !guid !507 {
start:
  %_75 = alloca [0 x i8], align 1
  %latencies = alloca [24 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %latencies)
  %_33.0.i = shl i64 %count, 2
  %_33.1.i = icmp ult i64 %count, 4611686018427387904
  %_38.i = icmp ult i64 %_33.0.i, 9223372036854775805
  %or.cond.i = and i1 %_33.1.i, %_38.i
  br i1 %or.cond.i, label %bb18.i, label %bb18, !prof !498

bb18.i:                                           ; preds = %start
  %0 = icmp eq i64 %_33.0.i, 0
  br i1 %0, label %bb19, label %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator8allocate.exit.i

_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator8allocate.exit.i: ; preds = %bb18.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20, !noalias !508
; call __rustc::__rust_alloc
  %1 = tail call noundef align 4 ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_33.0.i, i64 noundef 4) #20, !noalias !508
  %2 = icmp eq ptr %1, null
  br i1 %2, label %bb18, label %bb10.i

bb10.i:                                           ; preds = %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator8allocate.exit.i
  %3 = ptrtoint ptr %1 to i64
  br label %bb19

bb18:                                             ; preds = %start, %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator8allocate.exit.i
  %_41.sroa.4.0.ph = phi i64 [ 4, %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator8allocate.exit.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef %_41.sroa.4.0.ph, i64 %_33.0.i) #21
  unreachable

bb19:                                             ; preds = %bb10.i, %bb18.i
  %_41.sroa.4.0 = phi i64 [ %count, %bb10.i ], [ 0, %bb18.i ]
  %_41.sroa.10.0 = phi i64 [ %3, %bb10.i ], [ 4, %bb18.i ]
  %4 = inttoptr i64 %_41.sroa.10.0 to ptr
  %_44 = icmp samesign ule i64 %count, %_41.sroa.4.0
  tail call void @llvm.assume(i1 %_44)
  store i64 %_41.sroa.4.0, ptr %latencies, align 8
  %5 = getelementptr inbounds nuw i8, ptr %latencies, i64 8
  store ptr %4, ptr %5, align 8
  %6 = getelementptr inbounds nuw i8, ptr %latencies, i64 16
  store i64 0, ptr %6, align 8
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %records_ptr) ]
  %_53.idx = shl nuw nsw i64 %count, 5
  %_53 = getelementptr inbounds nuw i8, ptr %records_ptr, i64 %_53.idx
  %_6022 = icmp eq i64 %count, 0
  br i1 %_6022, label %bb15, label %bb21

bb21:                                             ; preds = %bb19, %bb9
  %_14.i33 = phi ptr [ %_14.i34, %bb9 ], [ %4, %bb19 ]
  %len.i = phi i64 [ %len.i31, %bb9 ], [ 0, %bb19 ]
  %api_count.sroa.0.027 = phi i32 [ %api_count.sroa.0.1, %bb9 ], [ 0, %bb19 ]
  %err_count.sroa.0.026 = phi i32 [ %spec.select, %bb9 ], [ 0, %bb19 ]
  %total_bytes.sroa.0.025 = phi i64 [ %8, %bb9 ], [ 0, %bb19 ]
  %iter.sroa.0.024 = phi ptr [ %_66, %bb9 ], [ %records_ptr, %bb19 ]
  %path_hash.sroa.0.023 = phi i32 [ %path_hash.sroa.0.1, %bb9 ], [ 0, %bb19 ]
  %_66 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.024, i64 32
  %7 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.024, i64 12
  %_12 = load i32, ptr %7, align 4, !noundef !19
  %_11 = zext i32 %_12 to i64
  %8 = add i64 %total_bytes.sroa.0.025, %_11
  %9 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.024, i64 4
  %_14 = load i32, ptr %9, align 4, !noundef !19
  %_13 = icmp ugt i32 %_14, 499
  %10 = zext i1 %_13 to i32
  %spec.select = add i32 %err_count.sroa.0.026, %10
  %11 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.024, i64 16
  %_16 = load ptr, ptr %11, align 8, !noundef !19
  %12 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.024, i64 24
  %_17 = load i64, ptr %12, align 8, !noundef !19
  %_2.i = icmp samesign ugt i64 %_17, 4
  br i1 %_2.i, label %bb2.i10, label %bb9

bb2.i10:                                          ; preds = %bb21
  %_4.i = load i8, ptr %_16, align 1, !alias.scope !511, !noundef !19
  %13 = icmp eq i8 %_4.i, 47
  br i1 %13, label %bb4.i, label %bb9

bb4.i:                                            ; preds = %bb2.i10
  %14 = getelementptr inbounds nuw i8, ptr %_16, i64 1
  %_6.i = load i8, ptr %14, align 1, !alias.scope !511, !noundef !19
  %15 = icmp eq i8 %_6.i, 97
  br i1 %15, label %bb6.i, label %bb9

bb6.i:                                            ; preds = %bb4.i
  %16 = getelementptr inbounds nuw i8, ptr %_16, i64 2
  %_8.i = load i8, ptr %16, align 1, !alias.scope !511, !noundef !19
  %17 = icmp eq i8 %_8.i, 112
  br i1 %17, label %bb8.i, label %bb9

bb8.i:                                            ; preds = %bb6.i
  %18 = getelementptr inbounds nuw i8, ptr %_16, i64 3
  %_10.i = load i8, ptr %18, align 1, !alias.scope !511, !noundef !19
  %19 = icmp eq i8 %_10.i, 105
  br i1 %19, label %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit, label %bb9

_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit: ; preds = %bb8.i
  %20 = getelementptr inbounds nuw i8, ptr %_16, i64 4
  %_12.i = load i8, ptr %20, align 1, !alias.scope !511, !noundef !19
  %21 = icmp eq i8 %_12.i, 47
  br i1 %21, label %bb7, label %bb9

bb20:                                             ; preds = %bb9
  %_71.pre = load ptr, ptr %5, align 8
  %_76 = icmp ult i64 %len.i31, 2
  br i1 %_76, label %bb23, label %bb25, !prof !514

bb9:                                              ; preds = %bb21, %bb2.i10, %bb4.i, %bb6.i, %bb8.i, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit, %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit
  %_14.i34 = phi ptr [ %_14.i, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit ], [ %_14.i33, %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit ], [ %_14.i33, %bb8.i ], [ %_14.i33, %bb6.i ], [ %_14.i33, %bb4.i ], [ %_14.i33, %bb2.i10 ], [ %_14.i33, %bb21 ]
  %len.i31 = phi i64 [ %24, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit ], [ %len.i, %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit ], [ %len.i, %bb8.i ], [ %len.i, %bb6.i ], [ %len.i, %bb4.i ], [ %len.i, %bb2.i10 ], [ %len.i, %bb21 ]
  %path_hash.sroa.0.1 = phi i32 [ %25, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit ], [ %path_hash.sroa.0.023, %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit ], [ %path_hash.sroa.0.023, %bb8.i ], [ %path_hash.sroa.0.023, %bb6.i ], [ %path_hash.sroa.0.023, %bb4.i ], [ %path_hash.sroa.0.023, %bb2.i10 ], [ %path_hash.sroa.0.023, %bb21 ]
  %api_count.sroa.0.1 = phi i32 [ %22, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit ], [ %api_count.sroa.0.027, %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit ], [ %api_count.sroa.0.027, %bb8.i ], [ %api_count.sroa.0.027, %bb6.i ], [ %api_count.sroa.0.027, %bb4.i ], [ %api_count.sroa.0.027, %bb2.i10 ], [ %api_count.sroa.0.027, %bb21 ]
  %_60 = icmp eq ptr %_66, %_53
  br i1 %_60, label %bb20, label %bb21

bb7:                                              ; preds = %_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api.exit
  %22 = add i32 %api_count.sroa.0.027, 1
  %23 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.024, i64 8
  %_20 = load i32, ptr %23, align 8, !noundef !19
  tail call void @llvm.experimental.noalias.scope.decl(metadata !515)
  %self1.i = load i64, ptr %latencies, align 8, !range !495, !alias.scope !515, !noundef !19
  %_4.i11 = icmp eq i64 %len.i, %self1.i
  br i1 %_4.i11, label %bb1.i, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit

bb1.i:                                            ; preds = %bb7
; call <alloc::raw_vec::RawVec<u32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %latencies) #20
  %_14.i.pre = load ptr, ptr %5, align 8, !alias.scope !515
  br label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics.exit: ; preds = %bb7, %bb1.i
  %_14.i = phi ptr [ %_14.i33, %bb7 ], [ %_14.i.pre, %bb1.i ]
  %end.i = getelementptr inbounds nuw [4 x i8], ptr %_14.i, i64 %len.i
  store i32 %_20, ptr %end.i, align 4, !noalias !515
  %24 = add i64 %len.i, 1
  store i64 %24, ptr %6, align 8, !alias.scope !515
  %_22 = load ptr, ptr %11, align 8, !noundef !19
  %_23 = load i64, ptr %12, align 8, !noundef !19
  %h = tail call noundef i32 @fnv1a_32(ptr noundef %_22, i64 noundef %_23) #20
  %_25 = mul i32 %path_hash.sroa.0.023, 31
  %25 = add i32 %h, %_25
  br label %bb9

bb25:                                             ; preds = %bb20
  %_77 = icmp ult i64 %len.i31, 21
  br i1 %_77, label %bb5.preheader.i, label %bb23.thread62, !prof !496

bb23.thread62:                                    ; preds = %bb25
; call core::slice::sort::unstable::ipnsort::<u32, <u32 as core::cmp::PartialOrd>::lt>
  call void @_RINvNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable7ipnsortmNvYmNtNtB8_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics(ptr noalias nofree noundef nonnull align 4 %_71.pre, i64 noundef %len.i31, ptr noalias nofree noundef nonnull %_75) #20
  %_8368 = icmp ult i64 %len.i31, 2305843009213693952
  call void @llvm.assume(i1 %_8368)
  br label %bb11

bb5.preheader.i:                                  ; preds = %bb25
  %v_end.i = getelementptr inbounds nuw [4 x i8], ptr %_71.pre, i64 %len.i31
  %26 = getelementptr inbounds nuw i8, ptr %_71.pre, i64 4
  br label %bb5.i

bb5.i:                                            ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i, %bb5.preheader.i
  %tail.sroa.0.02.i = phi ptr [ %_14.i13, %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i ], [ %26, %bb5.preheader.i ]
  %27 = getelementptr inbounds i8, ptr %tail.sroa.0.02.i, i64 -4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !518)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !521)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !523)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !526)
  %_3.i.i.i.i = load i32, ptr %tail.sroa.0.02.i, align 4, !alias.scope !528, !noalias !531, !noundef !19
  %_4.i.i.i.i = load i32, ptr %27, align 4, !alias.scope !532, !noalias !533, !noundef !19
  %_0.i.i.i.i = icmp ult i32 %_3.i.i.i.i, %_4.i.i.i.i
  br i1 %_0.i.i.i.i, label %bb4.i.i.preheader, label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i

bb4.i.i.preheader:                                ; preds = %bb5.i
  store i32 %_4.i.i.i.i, ptr %tail.sroa.0.02.i, align 4, !alias.scope !534
  %_18.i.i75 = icmp eq ptr %27, %_71.pre
  br i1 %_18.i.i75, label %bb10.i.i, label %bb6.i.i

bb4.i.i:                                          ; preds = %bb6.i.i
  store i32 %_4.i.i2.i.i, ptr %sift.sroa.0.0.i.i76, align 4, !alias.scope !534
  %_18.i.i = icmp eq ptr %28, %_71.pre
  br i1 %_18.i.i, label %bb10.i.i, label %bb6.i.i

bb6.i.i:                                          ; preds = %bb4.i.i.preheader, %bb4.i.i
  %sift.sroa.0.0.i.i76 = phi ptr [ %28, %bb4.i.i ], [ %27, %bb4.i.i.preheader ]
  %28 = getelementptr inbounds i8, ptr %sift.sroa.0.0.i.i76, i64 -4
  %_4.i.i2.i.i = load i32, ptr %28, align 4, !alias.scope !535, !noalias !540, !noundef !19
  %_0.i.i3.i.i = icmp ult i32 %_3.i.i.i.i, %_4.i.i2.i.i
  br i1 %_0.i.i3.i.i, label %bb4.i.i, label %bb10.i.i

bb10.i.i:                                         ; preds = %bb4.i.i, %bb6.i.i, %bb4.i.i.preheader
  %sift.sroa.0.0.i.lcssa.i = phi ptr [ %_71.pre, %bb4.i.i.preheader ], [ %_71.pre, %bb4.i.i ], [ %sift.sroa.0.0.i.i76, %bb6.i.i ]
  store i32 %_3.i.i.i.i, ptr %sift.sroa.0.0.i.lcssa.i, align 4, !alias.scope !534, !noalias !543
  br label %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i

_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i: ; preds = %bb10.i.i, %bb5.i
  %_14.i13 = getelementptr inbounds nuw i8, ptr %tail.sroa.0.02.i, i64 4
  %_10.not.i = icmp eq ptr %_14.i13, %v_end.i
  br i1 %_10.not.i, label %bb23thread-pre-split.loopexit, label %bb5.i

bb23thread-pre-split.loopexit:                    ; preds = %_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort11insert_tailmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics.exit.i
  %_82.pr.pre = load i64, ptr %6, align 8
  br label %bb23

bb23:                                             ; preds = %bb23thread-pre-split.loopexit, %bb20
  %_82 = phi i64 [ %_82.pr.pre, %bb23thread-pre-split.loopexit ], [ %len.i31, %bb20 ]
  %_83 = icmp ult i64 %_82, 2305843009213693952
  tail call void @llvm.assume(i1 %_83)
  %_28 = icmp eq i64 %_82, 0
  br i1 %_28, label %bb15, label %bb11

bb11:                                             ; preds = %bb23.thread62, %bb23
  %_8274 = phi i64 [ %len.i31, %bb23.thread62 ], [ %_82, %bb23 ]
  %_30 = mul i64 %_8274, 95
  %29 = udiv i64 %_30, 100
  %30 = add nsw i64 %_8274, -1
  %spec.select9 = call i64 @llvm.umin.i64(i64 %29, i64 %30)
  %_91 = icmp samesign ult i64 %spec.select9, %_8274
  br i1 %_91, label %bb30, label %panic

bb30:                                             ; preds = %bb11
  %_90 = load ptr, ptr %5, align 8, !nonnull !19, !noundef !19
  %_35 = getelementptr inbounds nuw [4 x i8], ptr %_90, i64 %spec.select9
  %31 = load i32, ptr %_35, align 4, !noundef !19
  br label %bb15

panic:                                            ; preds = %bb11
; call core::panicking::panic_bounds_check
  call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef %spec.select9, i64 noundef %_8274, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_ffa2dc4f3be7c2f17eb861f2981eb3da) #21
  unreachable

bb15:                                             ; preds = %bb19, %bb23, %bb30
  %path_hash.sroa.0.0.lcssa4761 = phi i32 [ %path_hash.sroa.0.1, %bb30 ], [ %path_hash.sroa.0.1, %bb23 ], [ 0, %bb19 ]
  %total_bytes.sroa.0.0.lcssa4860 = phi i64 [ %8, %bb30 ], [ %8, %bb23 ], [ 0, %bb19 ]
  %err_count.sroa.0.0.lcssa4959 = phi i32 [ %spec.select, %bb30 ], [ %spec.select, %bb23 ], [ 0, %bb19 ]
  %api_count.sroa.0.0.lcssa5058 = phi i32 [ %api_count.sroa.0.1, %bb30 ], [ %api_count.sroa.0.1, %bb23 ], [ 0, %bb19 ]
  %p95.sroa.0.0 = phi i32 [ %31, %bb30 ], [ 0, %bb23 ], [ 0, %bb19 ]
  %_37 = trunc i64 %count to i32
  store i32 %_37, ptr %out, align 8
  %_36.sroa.4.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 4
  store i32 %api_count.sroa.0.0.lcssa5058, ptr %_36.sroa.4.0.out.sroa_idx, align 4
  %_36.sroa.5.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 8
  store i32 %err_count.sroa.0.0.lcssa4959, ptr %_36.sroa.5.0.out.sroa_idx, align 8
  %_36.sroa.6.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 12
  store i32 %p95.sroa.0.0, ptr %_36.sroa.6.0.out.sroa_idx, align 4
  %_36.sroa.7.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 16
  store i64 %total_bytes.sroa.0.0.lcssa4860, ptr %_36.sroa.7.0.out.sroa_idx, align 8
  %_36.sroa.8.0.out.sroa_idx = getelementptr inbounds nuw i8, ptr %out, i64 24
  store i32 %path_hash.sroa.0.0.lcssa4761, ptr %_36.sroa.8.0.out.sroa_idx, align 8
  call void @llvm.experimental.noalias.scope.decl(metadata !548)
  call void @llvm.experimental.noalias.scope.decl(metadata !551)
  call void @llvm.experimental.noalias.scope.decl(metadata !554)
  call void @llvm.experimental.noalias.scope.decl(metadata !557)
  %self1.i.i.i.i.i = load i64, ptr %latencies, align 8, !range !495, !alias.scope !560, !noalias !563, !noundef !19
  %32 = icmp eq i64 %self1.i.i.i.i.i, 0
  br i1 %32, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECs2NYfQ5BdjBC_9analytics.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb15
  %alloc_size.i.i.i.i.i = shl nuw i64 %self1.i.i.i.i.i, 2
  %self3.i.i.i.i.i = load ptr, ptr %5, align 8, !alias.scope !560, !noalias !563, !nonnull !19, !noundef !19
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %self3.i.i.i.i.i, i64 noundef %alloc_size.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775807) 4) #20, !noalias !565
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECs2NYfQ5BdjBC_9analytics.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECs2NYfQ5BdjBC_9analytics.exit: ; preds = %bb15, %bb2.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %latencies)
  ret void
}

declare i32 @rust_eh_personality(...) unnamed_addr #6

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
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort22panic_on_ord_violation() unnamed_addr #11

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize uwtable
declare void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #12

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #13

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #14

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #15

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #3

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #16

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #17

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #13

; Function Attrs: nounwind uwtable
declare noundef i32 @fnv1a_32(ptr noundef, i64 noundef) unnamed_addr #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #18

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #19

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #19

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nofree nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nofree noinline norecurse nosync nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { cold noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { cold nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #6 = { "target-cpu"="generic" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #9 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #11 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #12 = { cold minsize noinline noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #13 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #14 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #15 = { nounwind allockind("realloc,aligned") allocsize(3) uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #16 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #17 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #18 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #19 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #20 = { nounwind }
attributes #21 = { noreturn nounwind }

!llvm.module.flags = !{!2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i64 -1547681618878165871}
!1 = !{i64 -2155968283202895073}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 1}
!5 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!6 = !{i64 -3719992502694502877}
!7 = !{!8}
!8 = distinct !{!8, !9, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!9 = distinct !{!9, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!10 = !{!11}
!11 = distinct !{!11, !9, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!12 = !{!13}
!13 = distinct !{!13, !14, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!14 = distinct !{!14, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!15 = !{!16}
!16 = distinct !{!16, !14, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!17 = !{!13, !8}
!18 = !{!16, !11}
!19 = !{}
!20 = !{!21, !23}
!21 = distinct !{!21, !22, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!22 = distinct !{!22, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!23 = distinct !{!23, !24, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!24 = distinct !{!24, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!25 = !{!26, !27}
!26 = distinct !{!26, !22, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!27 = distinct !{!27, !24, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!28 = !{!29, !31}
!29 = distinct !{!29, !30, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!30 = distinct !{!30, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!31 = distinct !{!31, !32, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!32 = distinct !{!32, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!33 = !{!34, !35}
!34 = distinct !{!34, !30, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!35 = distinct !{!35, !32, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!36 = !{!37}
!37 = distinct !{!37, !38, !"_RINvNvMNtCscp9wYLKclqE_4core5sliceSp7reverse7revswapmECs2NYfQ5BdjBC_9analytics: %a.0"}
!38 = distinct !{!38, !"_RINvNvMNtCscp9wYLKclqE_4core5sliceSp7reverse7revswapmECs2NYfQ5BdjBC_9analytics"}
!39 = !{!40}
!40 = distinct !{!40, !38, !"_RINvNvMNtCscp9wYLKclqE_4core5sliceSp7reverse7revswapmECs2NYfQ5BdjBC_9analytics: %b.0"}
!41 = !{!37, !42}
!42 = distinct !{!42, !43, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm7reverseCs2NYfQ5BdjBC_9analytics: %self.0"}
!43 = distinct !{!43, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm7reverseCs2NYfQ5BdjBC_9analytics"}
!44 = !{!40, !42}
!45 = !{i64 2997457925745601755}
!46 = !{!47}
!47 = distinct !{!47, !48, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!48 = distinct !{!48, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!49 = !{!50}
!50 = distinct !{!50, !48, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!51 = !{!52}
!52 = distinct !{!52, !53, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!53 = distinct !{!53, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!54 = !{!55}
!55 = distinct !{!55, !56, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %c"}
!56 = distinct !{!56, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!57 = !{!58}
!58 = distinct !{!58, !53, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!59 = !{!52, !47}
!60 = !{!58, !50, !55}
!61 = !{!58, !50}
!62 = !{!52, !47, !55}
!63 = !{!64, !66}
!64 = distinct !{!64, !65, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!65 = distinct !{!65, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!66 = distinct !{!66, !67, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!67 = distinct !{!67, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!68 = !{!69, !70}
!69 = distinct !{!69, !65, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!70 = distinct !{!70, !67, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!71 = !{i64 7506178530095378571}
!72 = !{!73}
!73 = distinct !{!73, !74, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics: %self.0"}
!74 = distinct !{!74, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics"}
!75 = !{!76}
!76 = distinct !{!76, !77, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!77 = distinct !{!77, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!78 = !{!79}
!79 = distinct !{!79, !77, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!80 = !{!81}
!81 = distinct !{!81, !82, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!82 = distinct !{!82, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!83 = !{!84}
!84 = distinct !{!84, !82, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!85 = !{!81, !76}
!86 = !{!84, !79}
!87 = !{!88}
!88 = distinct !{!88, !89, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!89 = distinct !{!89, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!90 = !{!91}
!91 = distinct !{!91, !89, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!92 = !{!93}
!93 = distinct !{!93, !94, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!94 = distinct !{!94, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!95 = !{!96}
!96 = distinct !{!96, !94, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!97 = !{!93, !88}
!98 = !{!96, !91}
!99 = !{!100}
!100 = distinct !{!100, !101, !"_RINvNtCscp9wYLKclqE_4core3ptr10swap_chunkKj4_ECs2NYfQ5BdjBC_9analytics: %x"}
!101 = distinct !{!101, !"_RINvNtCscp9wYLKclqE_4core3ptr10swap_chunkKj4_ECs2NYfQ5BdjBC_9analytics"}
!102 = !{!103}
!103 = distinct !{!103, !101, !"_RINvNtCscp9wYLKclqE_4core3ptr10swap_chunkKj4_ECs2NYfQ5BdjBC_9analytics: %y"}
!104 = !{i64 -2306797611876227635}
!105 = !{!106}
!106 = distinct !{!106, !107, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort18small_sort_networkmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!107 = distinct !{!107, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort18small_sort_networkmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!108 = !{!109}
!109 = distinct !{!109, !110, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!110 = distinct !{!110, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!111 = !{!112}
!112 = distinct !{!112, !110, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!113 = !{!114}
!114 = distinct !{!114, !115, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!115 = distinct !{!115, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!116 = !{!117}
!117 = distinct !{!117, !115, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!118 = !{!114, !109, !119, !106}
!119 = distinct !{!119, !120, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort14sort13_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!120 = distinct !{!120, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort14sort13_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!121 = !{!117, !112}
!122 = !{!117, !112, !119, !106}
!123 = !{!114, !109}
!124 = !{!125}
!125 = distinct !{!125, !126, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!126 = distinct !{!126, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!127 = !{!128}
!128 = distinct !{!128, !126, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!129 = !{!130}
!130 = distinct !{!130, !131, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!131 = distinct !{!131, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!132 = !{!133}
!133 = distinct !{!133, !131, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!134 = !{!130, !125, !119, !106}
!135 = !{!133, !128}
!136 = !{!133, !128, !119, !106}
!137 = !{!130, !125}
!138 = !{!139}
!139 = distinct !{!139, !140, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!140 = distinct !{!140, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!141 = !{!142}
!142 = distinct !{!142, !140, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!143 = !{!144}
!144 = distinct !{!144, !145, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!145 = distinct !{!145, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!146 = !{!147}
!147 = distinct !{!147, !145, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!148 = !{!144, !139, !119, !106}
!149 = !{!147, !142}
!150 = !{!147, !142, !119, !106}
!151 = !{!144, !139}
!152 = !{!153}
!153 = distinct !{!153, !154, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!154 = distinct !{!154, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!155 = !{!156}
!156 = distinct !{!156, !154, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!157 = !{!158}
!158 = distinct !{!158, !159, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!159 = distinct !{!159, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!160 = !{!161}
!161 = distinct !{!161, !159, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!162 = !{!158, !153, !119, !106}
!163 = !{!161, !156}
!164 = !{!161, !156, !119, !106}
!165 = !{!158, !153}
!166 = !{!167}
!167 = distinct !{!167, !168, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!168 = distinct !{!168, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!169 = !{!170}
!170 = distinct !{!170, !168, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!171 = !{!172}
!172 = distinct !{!172, !173, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!173 = distinct !{!173, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!174 = !{!175}
!175 = distinct !{!175, !173, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!176 = !{!172, !167, !119, !106}
!177 = !{!175, !170}
!178 = !{!175, !170, !119, !106}
!179 = !{!172, !167}
!180 = !{!181}
!181 = distinct !{!181, !182, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!182 = distinct !{!182, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!183 = !{!184}
!184 = distinct !{!184, !182, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!185 = !{!186}
!186 = distinct !{!186, !187, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!187 = distinct !{!187, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!188 = !{!189}
!189 = distinct !{!189, !187, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!190 = !{!186, !181, !119, !106}
!191 = !{!189, !184}
!192 = !{!189, !184, !119, !106}
!193 = !{!186, !181}
!194 = !{!195, !197, !119, !106}
!195 = distinct !{!195, !196, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!196 = distinct !{!196, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!197 = distinct !{!197, !198, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!198 = distinct !{!198, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!199 = !{!200, !201}
!200 = distinct !{!200, !196, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!201 = distinct !{!201, !198, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!202 = !{!119, !106}
!203 = !{!204}
!204 = distinct !{!204, !205, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!205 = distinct !{!205, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!206 = !{!207}
!207 = distinct !{!207, !205, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!208 = !{!209}
!209 = distinct !{!209, !210, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!210 = distinct !{!210, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!211 = !{!212}
!212 = distinct !{!212, !210, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!213 = !{!209, !204, !214, !106}
!214 = distinct !{!214, !215, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort13sort9_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!215 = distinct !{!215, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort13sort9_optimalmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!216 = !{!212, !207}
!217 = !{!212, !207, !214, !106}
!218 = !{!209, !204}
!219 = !{!220}
!220 = distinct !{!220, !221, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!221 = distinct !{!221, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!222 = !{!223}
!223 = distinct !{!223, !221, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!224 = !{!225}
!225 = distinct !{!225, !226, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!226 = distinct !{!226, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!227 = !{!228}
!228 = distinct !{!228, !226, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!229 = !{!225, !220, !214, !106}
!230 = !{!228, !223}
!231 = !{!228, !223, !214, !106}
!232 = !{!225, !220}
!233 = !{!234}
!234 = distinct !{!234, !235, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!235 = distinct !{!235, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!236 = !{!237}
!237 = distinct !{!237, !235, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!238 = !{!239}
!239 = distinct !{!239, !240, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!240 = distinct !{!240, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!241 = !{!242}
!242 = distinct !{!242, !240, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!243 = !{!239, !234, !214, !106}
!244 = !{!242, !237}
!245 = !{!242, !237, !214, !106}
!246 = !{!239, !234}
!247 = !{!248}
!248 = distinct !{!248, !249, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!249 = distinct !{!249, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!250 = !{!251}
!251 = distinct !{!251, !249, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!252 = !{!253}
!253 = distinct !{!253, !254, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!254 = distinct !{!254, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!255 = !{!256}
!256 = distinct !{!256, !254, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!257 = !{!253, !248, !214, !106}
!258 = !{!256, !251}
!259 = !{!256, !251, !214, !106}
!260 = !{!253, !248}
!261 = !{!262, !264, !214, !106}
!262 = distinct !{!262, !263, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!263 = distinct !{!263, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!264 = distinct !{!264, !265, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!265 = distinct !{!265, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!266 = !{!267, !268}
!267 = distinct !{!267, !263, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!268 = distinct !{!268, !265, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!269 = !{!214, !106}
!270 = !{!271}
!271 = distinct !{!271, !272, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!272 = distinct !{!272, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!273 = !{!274}
!274 = distinct !{!274, !272, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!275 = !{!276}
!276 = distinct !{!276, !277, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!277 = distinct !{!277, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!278 = !{!279}
!279 = distinct !{!279, !277, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!280 = !{!276, !271, !281, !106}
!281 = distinct !{!281, !282, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!282 = distinct !{!282, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!283 = !{!279, !274}
!284 = !{!279, !274, !281, !106}
!285 = !{!276, !271}
!286 = !{!281, !106}
!287 = !{!288, !290, !281, !106}
!288 = distinct !{!288, !289, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!289 = distinct !{!289, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!290 = distinct !{!290, !291, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!291 = distinct !{!291, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!292 = !{!293, !294}
!293 = distinct !{!293, !289, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!294 = distinct !{!294, !291, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!295 = !{!296, !298}
!296 = distinct !{!296, !297, !"_RNvXs5_NtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCs2NYfQ5BdjBC_9analytics: %self"}
!297 = distinct !{!297, !"_RNvXs5_NtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCs2NYfQ5BdjBC_9analytics"}
!298 = distinct !{!298, !299, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECs2NYfQ5BdjBC_9analytics: %_1"}
!299 = distinct !{!299, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECs2NYfQ5BdjBC_9analytics"}
!300 = !{!301}
!301 = distinct !{!301, !302, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!302 = distinct !{!302, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort19bidirectional_mergemNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!303 = !{!304}
!304 = distinct !{!304, !305, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!305 = distinct !{!305, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!306 = !{!307}
!307 = distinct !{!307, !305, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!308 = !{!309}
!309 = distinct !{!309, !310, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!310 = distinct !{!310, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!311 = !{!312}
!312 = distinct !{!312, !313, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %_0"}
!313 = distinct !{!313, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!314 = !{!315}
!315 = distinct !{!315, !310, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!316 = !{!309, !304, !301, !106}
!317 = !{!315, !307, !312}
!318 = !{!315, !307, !301, !106}
!319 = !{!309, !304, !312}
!320 = !{!312, !321, !301, !106}
!321 = distinct !{!321, !313, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort8merge_upmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %is_less"}
!322 = !{!323}
!323 = distinct !{!323, !324, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!324 = distinct !{!324, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!325 = !{!326}
!326 = distinct !{!326, !324, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!327 = !{!328}
!328 = distinct !{!328, !329, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!329 = distinct !{!329, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!330 = !{!331}
!331 = distinct !{!331, !332, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %_0"}
!332 = distinct !{!332, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!333 = !{!334}
!334 = distinct !{!334, !329, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!335 = !{!328, !323, !301, !106}
!336 = !{!334, !326, !331}
!337 = !{!334, !326, !301, !106}
!338 = !{!328, !323, !331}
!339 = !{!331, !340, !301, !106}
!340 = distinct !{!340, !332, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort10merge_downmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %is_less"}
!341 = !{!301, !106}
!342 = !{!"branch_weights", i32 4001, i32 4000000}
!343 = !{!344}
!344 = distinct !{!344, !345, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!345 = distinct !{!345, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!346 = !{!347}
!347 = distinct !{!347, !345, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!348 = !{!349}
!349 = distinct !{!349, !350, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!350 = distinct !{!350, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!351 = !{!352}
!352 = distinct !{!352, !353, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %c"}
!353 = distinct !{!353, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot7median3mNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!354 = !{!355}
!355 = distinct !{!355, !350, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!356 = !{!349, !344, !357}
!357 = distinct !{!357, !358, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!358 = distinct !{!358, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!359 = !{!355, !347, !352, !360}
!360 = distinct !{!360, !358, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared5pivot12choose_pivotmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %is_less"}
!361 = !{!355, !347, !357}
!362 = !{!349, !344, !352, !360}
!363 = !{!364, !366, !357}
!364 = distinct !{!364, !365, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!365 = distinct !{!365, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!366 = distinct !{!366, !367, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!367 = distinct !{!367, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!368 = !{!369, !370, !360}
!369 = distinct !{!369, !365, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!370 = distinct !{!370, !367, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!371 = !{!372, !374}
!372 = distinct !{!372, !373, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics: %self.0"}
!373 = distinct !{!373, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics"}
!374 = distinct !{!374, !375, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9partitionmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!375 = distinct !{!375, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9partitionmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!376 = !{!377}
!377 = distinct !{!377, !378, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!378 = distinct !{!378, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!379 = !{!380}
!380 = distinct !{!380, !378, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %pivot"}
!381 = !{!377, !374}
!382 = !{!380, !374}
!383 = !{!384, !386, !377, !374}
!384 = distinct !{!384, !385, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!385 = distinct !{!385, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!386 = distinct !{!386, !387, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!387 = distinct !{!387, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!388 = !{!389, !390, !391, !393, !380}
!389 = distinct !{!389, !385, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!390 = distinct !{!390, !387, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!391 = distinct !{!391, !392, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %_1"}
!392 = distinct !{!392, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics"}
!393 = distinct !{!393, !392, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %state"}
!394 = !{!391, !393, !380}
!395 = !{!396, !398, !377, !374}
!396 = distinct !{!396, !397, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!397 = distinct !{!397, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!398 = distinct !{!398, !399, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!399 = distinct !{!399, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!400 = !{!401, !402, !403, !405, !380}
!401 = distinct !{!401, !397, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!402 = distinct !{!402, !399, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!403 = distinct !{!403, !404, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %_1"}
!404 = distinct !{!404, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics"}
!405 = distinct !{!405, !404, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %state"}
!406 = !{!403, !405, !380}
!407 = !{!408, !410, !377, !374}
!408 = distinct !{!408, !409, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!409 = distinct !{!409, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!410 = distinct !{!410, !411, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!411 = distinct !{!411, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!412 = !{!413, !414, !415, !417, !380}
!413 = distinct !{!413, !409, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!414 = distinct !{!414, !411, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!415 = distinct !{!415, !416, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %_1"}
!416 = distinct !{!416, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics"}
!417 = distinct !{!417, !416, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %state"}
!418 = !{!415, !417, !380}
!419 = !{!420, !374}
!420 = distinct !{!420, !421, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics: %self.0"}
!421 = distinct !{!421, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics"}
!422 = !{!423}
!423 = distinct !{!423, !424, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!424 = distinct !{!424, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!425 = !{!426}
!426 = distinct !{!426, !424, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!427 = !{!428}
!428 = distinct !{!428, !429, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!429 = distinct !{!429, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!430 = !{!431}
!431 = distinct !{!431, !429, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!432 = !{!428, !423}
!433 = !{!431, !426}
!434 = !{!435, !437}
!435 = distinct !{!435, !436, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics: %self.0"}
!436 = distinct !{!436, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics"}
!437 = distinct !{!437, !438, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9partitionmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics: %v.0"}
!438 = distinct !{!438, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9partitionmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics"}
!439 = !{!440}
!440 = distinct !{!440, !441, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics: %v.0"}
!441 = distinct !{!441, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics"}
!442 = !{!443}
!443 = distinct !{!443, !441, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB2_9quicksortmNvYmNtNtBa_3cmp10PartialOrd2ltE0ECs2NYfQ5BdjBC_9analytics: %pivot"}
!444 = !{!440, !437}
!445 = !{!443, !437}
!446 = !{!447, !449, !451, !440, !437}
!447 = distinct !{!447, !448, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!448 = distinct !{!448, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!449 = distinct !{!449, !450, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!450 = distinct !{!450, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!451 = distinct !{!451, !452, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %a"}
!452 = distinct !{!452, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics"}
!453 = !{!454, !455, !456, !457, !459, !443}
!454 = distinct !{!454, !448, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!455 = distinct !{!455, !450, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!456 = distinct !{!456, !452, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %b"}
!457 = distinct !{!457, !458, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics: %_1"}
!458 = distinct !{!458, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics"}
!459 = distinct !{!459, !458, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics: %state"}
!460 = !{!457, !459, !443}
!461 = !{!462, !464, !466, !440, !437}
!462 = distinct !{!462, !463, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!463 = distinct !{!463, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!464 = distinct !{!464, !465, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!465 = distinct !{!465, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!466 = distinct !{!466, !467, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %a"}
!467 = distinct !{!467, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics"}
!468 = !{!469, !470, !471, !472, !474, !443}
!469 = distinct !{!469, !463, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!470 = distinct !{!470, !465, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!471 = distinct !{!471, !467, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %b"}
!472 = distinct !{!472, !473, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics: %_1"}
!473 = distinct !{!473, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics"}
!474 = distinct !{!474, !473, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics: %state"}
!475 = !{!472, !474, !443}
!476 = !{!477, !479, !481, !440, !437}
!477 = distinct !{!477, !478, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!478 = distinct !{!478, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!479 = distinct !{!479, !480, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!480 = distinct !{!480, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!481 = distinct !{!481, !482, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %a"}
!482 = distinct !{!482, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics"}
!483 = !{!484, !485, !486, !487, !489, !443}
!484 = distinct !{!484, !478, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!485 = distinct !{!485, !480, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!486 = distinct !{!486, !482, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0Cs2NYfQ5BdjBC_9analytics: %b"}
!487 = distinct !{!487, !488, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics: %_1"}
!488 = distinct !{!488, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics"}
!489 = distinct !{!489, !488, !"_RNCINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort8unstable9quicksort34partition_lomuto_branchless_cyclicmNCINvB4_9quicksortmNvYmNtNtBc_3cmp10PartialOrd2ltE0E0Cs2NYfQ5BdjBC_9analytics: %state"}
!490 = !{!487, !489, !443}
!491 = !{!492, !437}
!492 = distinct !{!492, !493, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics: %self.0"}
!493 = distinct !{!493, !"_RNvMNtCscp9wYLKclqE_4core5sliceSm14swap_uncheckedCs2NYfQ5BdjBC_9analytics"}
!494 = !{i64 -2620443091622106289}
!495 = !{i64 0, i64 -9223372036854775808}
!496 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!497 = !{i64 5685136448154601502}
!498 = !{!"branch_weights", i32 2000, i32 2002}
!499 = !{!500}
!500 = distinct !{!500, !501, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs2NYfQ5BdjBC_9analytics: %self"}
!501 = distinct !{!501, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs2NYfQ5BdjBC_9analytics"}
!502 = !{!503}
!503 = distinct !{!503, !501, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs2NYfQ5BdjBC_9analytics: %_0"}
!504 = !{i64 6906024941654992443}
!505 = !{i64 0, i64 2}
!506 = !{i64 0, i64 -9223372036854775807}
!507 = !{i64 -2306820899810107729}
!508 = !{!509}
!509 = distinct !{!509, !510, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs2NYfQ5BdjBC_9analytics: %_0"}
!510 = distinct !{!510, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs2NYfQ5BdjBC_9analytics"}
!511 = !{!512}
!512 = distinct !{!512, !513, !"_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api: %path.0"}
!513 = distinct !{!513, !"_RNvCs2NYfQ5BdjBC_9analytics15starts_with_api"}
!514 = !{!"branch_weights", !"expected", i32 2145766520, i32 1717128}
!515 = !{!516}
!516 = distinct !{!516, !517, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics: %self"}
!517 = distinct !{!517, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCs2NYfQ5BdjBC_9analytics"}
!518 = !{!519}
!519 = distinct !{!519, !520, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!520 = distinct !{!520, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!521 = !{!522}
!522 = distinct !{!522, !520, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!523 = !{!524}
!524 = distinct !{!524, !525, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!525 = distinct !{!525, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!526 = !{!527}
!527 = distinct !{!527, !525, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!528 = !{!524, !519, !529}
!529 = distinct !{!529, !530, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics: %v.0"}
!530 = distinct !{!530, !"_RINvNtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsort25insertion_sort_shift_leftmNvYmNtNtBa_3cmp10PartialOrd2ltECs2NYfQ5BdjBC_9analytics"}
!531 = !{!527, !522}
!532 = !{!527, !522, !529}
!533 = !{!524, !519}
!534 = !{!529}
!535 = !{!536, !538, !529}
!536 = distinct !{!536, !537, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %other"}
!537 = distinct !{!537, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt"}
!538 = distinct !{!538, !539, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 1"}
!539 = distinct !{!539, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics"}
!540 = !{!541, !542}
!541 = distinct !{!541, !537, !"_RNvXs10_NtNtCscp9wYLKclqE_4core3cmp5implsmNtB8_10PartialOrd2lt: %self"}
!542 = distinct !{!542, !539, !"_RNvYNvYmNtNtCscp9wYLKclqE_4core3cmp10PartialOrd2ltINtNtNtBa_3ops8function5FnMutTRmB1g_EE8call_mutCs2NYfQ5BdjBC_9analytics: argument 0"}
!543 = !{!544, !546}
!544 = distinct !{!544, !545, !"_RNvXs5_NtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCs2NYfQ5BdjBC_9analytics: %self"}
!545 = distinct !{!545, !"_RNvXs5_NtNtNtNtCscp9wYLKclqE_4core5slice4sort6shared9smallsortINtB5_10CopyOnDropmENtNtNtBd_3ops4drop4Drop4dropCs2NYfQ5BdjBC_9analytics"}
!546 = distinct !{!546, !547, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECs2NYfQ5BdjBC_9analytics: %_1"}
!547 = distinct !{!547, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtNtNtNtB4_5slice4sort6shared9smallsort10CopyOnDropmEECs2NYfQ5BdjBC_9analytics"}
!548 = !{!549}
!549 = distinct !{!549, !550, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECs2NYfQ5BdjBC_9analytics: %_1"}
!550 = distinct !{!550, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECs2NYfQ5BdjBC_9analytics"}
!551 = !{!552}
!552 = distinct !{!552, !553, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecmEECs2NYfQ5BdjBC_9analytics: %_1"}
!553 = distinct !{!553, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecmEECs2NYfQ5BdjBC_9analytics"}
!554 = !{!555}
!555 = distinct !{!555, !556, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCs2NYfQ5BdjBC_9analytics: %self"}
!556 = distinct !{!556, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCs2NYfQ5BdjBC_9analytics"}
!557 = !{!558}
!558 = distinct !{!558, !559, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs2NYfQ5BdjBC_9analytics: %self"}
!559 = distinct !{!559, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs2NYfQ5BdjBC_9analytics"}
!560 = !{!561, !558, !555, !552, !549}
!561 = distinct !{!561, !562, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs2NYfQ5BdjBC_9analytics: %self"}
!562 = distinct !{!562, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs2NYfQ5BdjBC_9analytics"}
!563 = !{!564}
!564 = distinct !{!564, !562, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs2NYfQ5BdjBC_9analytics: %_0"}
!565 = !{!558, !555, !552, !549}
