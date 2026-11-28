; ModuleID = '03_heap_vec_and_box.241a3e239d261da4-cgu.0'
source_filename = "03_heap_vec_and_box.241a3e239d261da4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_76c6faa7423bd246823e4b4c18456ea8 = private unnamed_addr constant [8 x i8] c"list_sum", align 1
@alloc_d81400e633117a79393065ca194d9413 = private unnamed_addr constant [7 x i8] c"vec_len", align 1
@alloc_492638b31118b27de5ef3711b551e430 = private unnamed_addr constant [7 x i8] c"vec_sum", align 1
@alloc_25af73d3f3a2c063e4198c455eb7f33d = private unnamed_addr constant [5 x i8] c"after", align 1

; core::ptr::drop_glue::<03_heap_vec_and_box::Node>
; Function Attrs: nounwind
define internal fastcc void @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %_1) unnamed_addr #0 {
start:
  tail call void @llvm.experimental.noalias.scope.decl(metadata !1)
  %0 = load ptr, ptr %_1, align 8, !alias.scope !1, !align !4, !noundef !5
  %1 = icmp eq ptr %0, null
  br i1 %1, label %common.ret1, label %bb2.i

common.ret1:                                      ; preds = %start, %bb2.i
  ret void

bb2.i:                                            ; preds = %start
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 8 dereferenceable(16) %0) #14, !noalias !6, !inline_history !9
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 16, i64 noundef 8) #14, !noalias !10
  br label %common.ret1
}

; 03_heap_vec_and_box::sum_list
; Function Attrs: nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none)
define internal fastcc noundef i32 @_RNvCs36aIja6ntoS_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef readonly align 8 captures(address_is_null) dereferenceable_or_null(16) %0) unnamed_addr #1 {
start:
  %.not3 = icmp eq ptr %0, null
  br i1 %.not3, label %bb3, label %bb2

bb2:                                              ; preds = %start, %bb2
  %cur.sroa.0.05 = phi ptr [ %3, %bb2 ], [ %0, %start ]
  %total.sroa.0.04 = phi i32 [ %2, %bb2 ], [ 0, %start ]
  %1 = getelementptr inbounds nuw i8, ptr %cur.sroa.0.05, i64 8
  %_4 = load i32, ptr %1, align 8, !noundef !5
  %2 = add i32 %_4, %total.sroa.0.04
  %3 = load ptr, ptr %cur.sroa.0.05, align 8, !align !4, !noundef !5
  %.not = icmp eq ptr %3, null
  br i1 %.not, label %bb3, label %bb2

bb3:                                              ; preds = %bb2, %start
  %total.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %2, %bb2 ]
  ret i32 %total.sroa.0.0.lcssa
}

; <alloc::raw_vec::RawVec<i32>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %self) unnamed_addr #2 {
start:
  %_5 = load i64, ptr %self, align 8, !range !13, !noundef !5
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i64, i64 } @_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef align 8 dereferenceable(16) %self, i64 noundef %_5) #14
  %1 = extractvalue { i64, i64 } %0, 0
  %.not = icmp eq i64 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !14

bb2:                                              ; preds = %start
  %2 = extractvalue { i64, i64 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef %1, i64 %2) #15
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs36aIja6ntoS_19_03_heap_vec_and_box(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) initializes((0, 16)) %_0, ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 4, -1) %cap) unnamed_addr #3 {
start:
  %_19.0 = shl i64 %cap, 2
  %_19.1 = icmp ult i64 %cap, 4611686018427387904
  %_24 = icmp ult i64 %_19.0, 9223372036854775805
  %or.cond = and i1 %_19.1, %_24
  br i1 %or.cond, label %bb12, label %bb11, !prof !15

bb11:                                             ; preds = %start
  %0 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store i64 0, ptr %0, align 8
  br label %bb5

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %1 = tail call noundef align 4 ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_19.0, i64 noundef 4) #14
  br label %bb4

bb12:                                             ; preds = %start
  %_32 = load i64, ptr %self, align 8, !range !13, !noundef !5
  %2 = icmp eq i64 %_32, 0
  br i1 %2, label %bb4.i.i, label %bb15

bb15:                                             ; preds = %bb12
  %_33 = shl nuw i64 %_32, 2
  %3 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %_39 = load ptr, ptr %3, align 8, !nonnull !5, !noundef !5
  %_12.i.i = icmp ule i64 %_33, %_19.0
  tail call void @llvm.assume(i1 %_12.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCs3BrL5760FL7_7___rustc14___rust_realloc(ptr noundef nonnull %_39, i64 noundef range(i64 4, 0) %_33, i64 noundef 4, i64 noundef range(i64 0, 9223372036854775805) %_19.0) #14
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
define internal fastcc { i64, i64 } @_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 0, -9223372036854775808) %len) unnamed_addr #3 {
start:
  %_18 = alloca [24 x i8], align 8
  %_23.0 = add nuw i64 %len, 1
  %_14 = load i64, ptr %self, align 8, !range !13, !noundef !5
  %_12 = shl nuw i64 %_14, 1
  %cap = tail call i64 @llvm.umax.i64(i64 %_12, i64 %_23.0)
  %cap1 = tail call i64 @llvm.umax.i64(i64 %cap, i64 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %_18)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef sret([24 x i8]) align 8 captures(none) dereferenceable(24) %_18, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(16) %self, i64 noundef %cap1) #14
  %_35 = load i64, ptr %_18, align 8, !range !16, !noundef !5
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
  %_37.0 = load i64, ptr %1, align 8, !range !17, !noundef !5
  %4 = getelementptr inbounds nuw i8, ptr %_18, i64 16
  %_37.1 = load i64, ptr %4, align 8
  call void @llvm.lifetime.end.p0(ptr nonnull %_18)
  br label %bb6

bb19:                                             ; preds = %start
  %_36.0 = load ptr, ptr %1, align 8, !nonnull !5, !noundef !5
  call void @llvm.lifetime.end.p0(ptr nonnull %_18)
  %5 = getelementptr inbounds nuw i8, ptr %self, i64 8
  store ptr %_36.0, ptr %5, align 8
  %6 = icmp sgt i64 %cap1, -1
  tail call void @llvm.assume(i1 %6)
  store i64 %cap1, ptr %self, align 8
  br label %bb6
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %vec = alloca [24 x i8], align 8
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #14
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %0 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #14
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit, !prof !18

bb4.i:                                            ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.2, %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.1, %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit, %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 16) #15
  unreachable

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store ptr null, ptr %0, align 8
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i32 10, ptr %2, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %3 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #14
  %4 = icmp eq ptr %3, null
  br i1 %4, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.1, !prof !18

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.1: ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit
  store ptr %0, ptr %3, align 8
  %5 = getelementptr inbounds nuw i8, ptr %3, i64 8
  store i32 20, ptr %5, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %6 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #14
  %7 = icmp eq ptr %6, null
  br i1 %7, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.2, !prof !18

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.2: ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.1
  store ptr %3, ptr %6, align 8
  %8 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store i32 30, ptr %8, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %9 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #14
  %10 = icmp eq ptr %9, null
  br i1 %10, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.3, !prof !18

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.3: ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.2
  store ptr %6, ptr %9, align 8
  %11 = getelementptr inbounds nuw i8, ptr %9, i64 8
  store i32 40, ptr %11, align 8
; call 03_heap_vec_and_box::sum_list
  %list_sum = tail call fastcc noundef i32 @_RNvCs36aIja6ntoS_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable_or_null(16) %9) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %vec)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14, !noalias !19
; call __rustc::__rust_alloc
  %12 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) 8, i64 noundef 4) #14, !noalias !19
  %13 = icmp eq ptr %12, null
  br i1 %13, label %bb19, label %bb24.2, !prof !18

bb19:                                             ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.3
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef 4, i64 8) #15
  unreachable

bb8.i.preheader:                                  ; preds = %bb24.4, %bb21.5
  %_83 = phi ptr [ %_79.5.pre, %bb21.5 ], [ %_79.4, %bb24.4 ]
  %_76.5 = getelementptr inbounds nuw i8, ptr %_83, i64 20
  store i32 30, ptr %_76.5, align 4
  %_4.i.i3 = load i32, ptr %_83, align 4, !alias.scope !22, !noundef !5
  %_37.i.1 = getelementptr inbounds nuw i8, ptr %_83, i64 4
  %_4.i.i3.1 = load i32, ptr %_37.i.1, align 4, !alias.scope !22, !noundef !5
  %_5.0.i.i.1 = add i32 %_4.i.i3.1, %_4.i.i3
  %_37.i.2 = getelementptr inbounds nuw i8, ptr %_83, i64 8
  %_4.i.i3.2 = load i32, ptr %_37.i.2, align 4, !alias.scope !22, !noundef !5
  %_5.0.i.i.2 = add i32 %_4.i.i3.2, %_5.0.i.i.1
  %_37.i.3 = getelementptr inbounds nuw i8, ptr %_83, i64 12
  %_4.i.i3.3 = load i32, ptr %_37.i.3, align 4, !alias.scope !22, !noundef !5
  %_5.0.i.i.3 = add i32 %_4.i.i3.3, %_5.0.i.i.2
  %_37.i.4 = getelementptr inbounds nuw i8, ptr %_83, i64 16
  %_4.i.i3.4 = load i32, ptr %_37.i.4, align 4, !alias.scope !22, !noundef !5
  %_5.0.i.i.4 = add i32 %_4.i.i3.4, %_5.0.i.i.3
  %_37.i.5 = getelementptr inbounds nuw i8, ptr %_83, i64 20
  %_4.i.i3.5 = load i32, ptr %_37.i.5, align 4, !alias.scope !22, !noundef !5
  %_5.0.i.i.5 = add i32 %_4.i.i3.5, %_5.0.i.i.4
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_76c6faa7423bd246823e4b4c18456ea8, i32 noundef 8, i32 noundef %list_sum) #14
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_d81400e633117a79393065ca194d9413, i32 noundef 7, i32 noundef 6) #14
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_492638b31118b27de5ef3711b551e430, i32 noundef 7, i32 noundef %_5.0.i.i.5) #14
  tail call void @llvm.experimental.noalias.scope.decl(metadata !25)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !28)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !31)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !34)
  %_9.i.i.i.i = load i64, ptr %vec, align 8, !range !13, !alias.scope !37, !noundef !5
  %14 = icmp eq i64 %_9.i.i.i.i, 0
  br i1 %14, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_.exit, label %bb6.i.i.i.i

bb6.i.i.i.i:                                      ; preds = %bb8.i.preheader
  %_10.i.i.i.i = shl nuw i64 %_9.i.i.i.i, 2
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_83, i64 noundef range(i64 4, 0) %_10.i.i.i.i, i64 noundef 4) #14, !noalias !37
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_.exit: ; preds = %bb8.i.preheader, %bb6.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %vec)
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 8 dereferenceable(16) %9) #14, !noalias !38, !inline_history !9
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %9, i64 noundef 16, i64 noundef 8) #14, !noalias !43, !inline_history !46
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_25af73d3f3a2c063e4198c455eb7f33d, i32 noundef 5) #14
  %_0 = add i32 %_5.0.i.i.5, %list_sum
  ret i32 %_0

bb24.2:                                           ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit.3
  store i64 2, ptr %vec, align 8
  %15 = getelementptr inbounds nuw i8, ptr %vec, i64 8
  store ptr %12, ptr %15, align 8
  %16 = getelementptr inbounds nuw i8, ptr %vec, i64 16
  store i32 5, ptr %12, align 4
  %_76.1 = getelementptr inbounds nuw i8, ptr %12, i64 4
  store i32 10, ptr %_76.1, align 4
  store i64 2, ptr %16, align 8
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %vec) #14
  %_78.3.pre = load i64, ptr %vec, align 8, !range !13
  %_79.2.pre = load ptr, ptr %15, align 8
  %_76.2 = getelementptr inbounds nuw i8, ptr %_79.2.pre, i64 8
  store i32 15, ptr %_76.2, align 4
  store i64 3, ptr %16, align 8
  %_72.3 = icmp eq i64 %_78.3.pre, 3
  br i1 %_72.3, label %bb21.3, label %bb24.3

bb21.3:                                           ; preds = %bb24.2
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %vec) #14
  %_79.3.pre = load ptr, ptr %15, align 8
  %_78.4.pre = load i64, ptr %vec, align 8, !range !13
  br label %bb24.3

bb24.3:                                           ; preds = %bb21.3, %bb24.2
  %_78.4 = phi i64 [ %_78.4.pre, %bb21.3 ], [ %_78.3.pre, %bb24.2 ]
  %_79.3 = phi ptr [ %_79.3.pre, %bb21.3 ], [ %_79.2.pre, %bb24.2 ]
  %_76.3 = getelementptr inbounds nuw i8, ptr %_79.3, i64 12
  store i32 20, ptr %_76.3, align 4
  store i64 4, ptr %16, align 8
  %_72.4 = icmp eq i64 %_78.4, 4
  br i1 %_72.4, label %bb21.4, label %bb24.4

bb21.4:                                           ; preds = %bb24.3
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %vec) #14
  %_78.5.pre = load i64, ptr %vec, align 8, !range !13
  br label %bb24.4

bb24.4:                                           ; preds = %bb21.4, %bb24.3
  %_78.5 = phi i64 [ %_78.5.pre, %bb21.4 ], [ %_78.4, %bb24.3 ]
  %_79.4 = load ptr, ptr %15, align 8, !nonnull !5, !noundef !5
  %_76.4 = getelementptr inbounds nuw i8, ptr %_79.4, i64 16
  store i32 25, ptr %_76.4, align 4
  store i64 5, ptr %16, align 8
  %_72.5 = icmp eq i64 %_78.5, 5
  br i1 %_72.5, label %bb21.5, label %bb8.i.preheader

bb21.5:                                           ; preds = %bb24.4
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs36aIja6ntoS_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %vec) #14
  %_79.5.pre = load ptr, ptr %15, align 8
  br label %bb8.i.preheader
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #5

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #6

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #7

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #8

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #9

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #10

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #9

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #11

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #13

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { cold noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { cold nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #6 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #8 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #9 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #10 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #12 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #14 = { nounwind }
attributes #15 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!3 = distinct !{!3, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_"}
!4 = !{i64 8}
!5 = !{}
!6 = !{!7, !2}
!7 = distinct !{!7, !8, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!8 = distinct !{!8, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEB1c_"}
!9 = distinct !{null, null}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_: %self"}
!12 = distinct !{!12, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_"}
!13 = !{i64 0, i64 -9223372036854775808}
!14 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!15 = !{!"branch_weights", i32 2000, i32 2002}
!16 = !{i64 0, i64 2}
!17 = !{i64 0, i64 -9223372036854775807}
!18 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!19 = !{!20}
!20 = distinct !{!20, !21, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs36aIja6ntoS_19_03_heap_vec_and_box: %_0"}
!21 = distinct !{!21, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs36aIja6ntoS_19_03_heap_vec_and_box"}
!22 = !{!23}
!23 = distinct !{!23, !24, !"_RNCINvXsc_NtNtNtCs3BrL5760FL7_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Cs36aIja6ntoS_19_03_heap_vec_and_box: %b"}
!24 = distinct !{!24, !"_RNCINvXsc_NtNtNtCs3BrL5760FL7_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Cs36aIja6ntoS_19_03_heap_vec_and_box"}
!25 = !{!26}
!26 = distinct !{!26, !27, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VeclEECs36aIja6ntoS_19_03_heap_vec_and_box: %_1"}
!27 = distinct !{!27, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VeclEECs36aIja6ntoS_19_03_heap_vec_and_box"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVeclEECs36aIja6ntoS_19_03_heap_vec_and_box: %_1"}
!30 = distinct !{!30, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVeclEECs36aIja6ntoS_19_03_heap_vec_and_box"}
!31 = !{!32}
!32 = distinct !{!32, !33, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCs36aIja6ntoS_19_03_heap_vec_and_box: %self"}
!33 = distinct !{!33, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCs36aIja6ntoS_19_03_heap_vec_and_box"}
!34 = !{!35}
!35 = distinct !{!35, !36, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs36aIja6ntoS_19_03_heap_vec_and_box: %self"}
!36 = distinct !{!36, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs36aIja6ntoS_19_03_heap_vec_and_box"}
!37 = !{!35, !32, !29, !26}
!38 = !{!39, !41}
!39 = distinct !{!39, !40, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!40 = distinct !{!40, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEB1c_"}
!41 = distinct !{!41, !42, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!42 = distinct !{!42, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeEEEB1y_"}
!43 = !{!44, !41}
!44 = distinct !{!44, !45, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_: %self"}
!45 = distinct !{!45, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCs36aIja6ntoS_19_03_heap_vec_and_box4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_"}
!46 = distinct !{null}
