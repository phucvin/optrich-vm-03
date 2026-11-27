; ModuleID = '03_heap_vec_and_box.45c45691b7bf2247-cgu.0'
source_filename = "03_heap_vec_and_box.45c45691b7bf2247-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_76c6faa7423bd246823e4b4c18456ea8 = private unnamed_addr constant [8 x i8] c"list_sum", align 1, !guid !1
@alloc_d81400e633117a79393065ca194d9413 = private unnamed_addr constant [7 x i8] c"vec_len", align 1, !guid !2
@alloc_492638b31118b27de5ef3711b551e430 = private unnamed_addr constant [7 x i8] c"vec_sum", align 1, !guid !3
@alloc_25af73d3f3a2c063e4198c455eb7f33d = private unnamed_addr constant [5 x i8] c"after", align 1, !guid !4

; core::ptr::drop_glue::<03_heap_vec_and_box::Node>
; Function Attrs: nounwind uwtable
define internal fastcc void @_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %_1) unnamed_addr #0 !guid !9 {
start:
  tail call void @llvm.experimental.noalias.scope.decl(metadata !10)
  %0 = load ptr, ptr %_1, align 8, !alias.scope !10, !align !13, !noundef !14
  %1 = icmp eq ptr %0, null
  br i1 %1, label %common.ret1, label %bb2.i

common.ret1:                                      ; preds = %start, %bb2.i
  ret void

bb2.i:                                            ; preds = %start
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 8 dereferenceable(16) %0) #15, !noalias !15, !inline_history !18
  tail call void @optrich_free(ptr noundef nonnull %0) #15, !noalias !19
  br label %common.ret1
}

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable
define noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef %size, i64 allocalign noundef range(i64 1, -9223372036854775807) %align) unnamed_addr #1 !guid !22 {
start:
  %_0.i = tail call noundef ptr @optrich_alloc(i64 noundef %size) #15
  ret ptr %_0.i
}

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
define void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef captures(address) %ptr, i64 noundef %size, i64 noundef range(i64 1, -9223372036854775807) %align) unnamed_addr #2 !guid !23 {
start:
  tail call void @optrich_free(ptr noundef %ptr) #15
  ret void
}

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3) uwtable
define noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc(ptr allocptr noundef %ptr, i64 noundef %size, i64 allocalign noundef range(i64 1, -9223372036854775807) %align, i64 noundef %new_size) unnamed_addr #3 !guid !24 {
start:
  %_0.i = tail call noundef ptr @optrich_realloc(ptr noundef %ptr, i64 noundef %new_size) #15
  ret ptr %_0.i
}

; __rustc::__rust_alloc_zeroed
; Function Attrs: nounwind allockind("alloc,zeroed,aligned") allocsize(0) uwtable
define noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed(i64 noundef %size, i64 allocalign noundef range(i64 1, -9223372036854775807) %align) unnamed_addr #4 !guid !25 {
start:
  %_0.i = tail call noundef ptr @optrich_alloc(i64 noundef %size) #15
  %_4 = icmp eq ptr %_0.i, null
  br i1 %_4, label %bb2, label %bb3

bb3:                                              ; preds = %start
  tail call void @llvm.memset.p0.i64(ptr nonnull align 1 %_0.i, i8 0, i64 %size, i1 false)
  br label %bb2

bb2:                                              ; preds = %bb3, %start
  ret ptr %_0.i
}

; 03_heap_vec_and_box::sum_list
; Function Attrs: nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc noundef i32 @_RNvCs5ZmNSTdJwC9_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef readonly align 8 captures(address_is_null) dereferenceable_or_null(16) %0) unnamed_addr #5 !guid !26 {
start:
  %.not3 = icmp eq ptr %0, null
  br i1 %.not3, label %bb3, label %bb2

bb2:                                              ; preds = %start, %bb2
  %cur.sroa.0.05 = phi ptr [ %3, %bb2 ], [ %0, %start ]
  %total.sroa.0.04 = phi i32 [ %2, %bb2 ], [ 0, %start ]
  %1 = getelementptr inbounds nuw i8, ptr %cur.sroa.0.05, i64 8
  %_4 = load i32, ptr %1, align 8, !noundef !14
  %2 = add i32 %_4, %total.sroa.0.04
  %3 = load ptr, ptr %cur.sroa.0.05, align 8, !align !13, !noundef !14
  %.not = icmp eq ptr %3, null
  br i1 %.not, label %bb3, label %bb2

bb3:                                              ; preds = %bb2, %start
  %total.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %2, %bb2 ]
  ret i32 %total.sroa.0.0.lcssa
}

; <alloc::raw_vec::RawVec<i32>>::grow_one
; Function Attrs: cold noinline nounwind uwtable
define void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %self) unnamed_addr #6 !guid !27 {
start:
  %self1 = load i64, ptr %self, align 8, !range !28, !noundef !14
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i64, i64 } @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef align 8 dereferenceable(16) %self, i64 noundef %self1) #15
  %1 = extractvalue { i64, i64 } %0, 0
  %.not = icmp eq i64 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !29

bb2:                                              ; preds = %start
  %2 = extractvalue { i64, i64 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef %1, i64 %2) #16
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind uwtable
define internal fastcc void @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) initializes((0, 16)) %_0, ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 4, -1) %cap) unnamed_addr #7 !guid !30 {
start:
  %_32.0 = shl i64 %cap, 2
  %_32.1 = icmp ult i64 %cap, 4611686018427387904
  %_37 = icmp ult i64 %_32.0, 9223372036854775805
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !31

bb12:                                             ; preds = %start
  %self1.i = load i64, ptr %self, align 8, !range !28, !alias.scope !32, !noalias !35, !noundef !14
  %0 = icmp eq i64 %self1.i, 0
  br i1 %0, label %bb4.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store i64 0, ptr %1, align 8
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i64 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %self3.i = load ptr, ptr %2, align 8, !alias.scope !32, !noalias !35, !nonnull !14, !noundef !14
  %cond.i.i = icmp uge i64 %_32.0, %alloc_size.i
  tail call void @llvm.assume(i1 %cond.i.i)
  %_0.i.i.i.i = tail call noalias noundef align 4 ptr @optrich_realloc(ptr noundef nonnull %self3.i, i64 noundef range(i64 0, 9223372036854775805) %_32.0) #15
  br label %bb7

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15
  %_0.i.i.i.i11 = tail call noalias noundef ptr @optrich_alloc(i64 noundef range(i64 0, 9223372036854775805) %_32.0) #15
  br label %bb7

bb7:                                              ; preds = %bb4.i.i, %bb3
  %_0.i.i.i.i.pn = phi ptr [ %_0.i.i.i.i, %bb3 ], [ %_0.i.i.i.i11, %bb4.i.i ]
  %3 = icmp eq ptr %_0.i.i.i.i.pn, null
  %4 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  %5 = getelementptr inbounds nuw i8, ptr %_0, i64 16
  br i1 %3, label %bb18, label %bb19

bb18:                                             ; preds = %bb7
  store i64 4, ptr %4, align 8
  store i64 %_32.0, ptr %5, align 8
  br label %bb8

bb19:                                             ; preds = %bb7
  store ptr %_0.i.i.i.i.pn, ptr %4, align 8
  store i64 %_32.0, ptr %5, align 8
  br label %bb8

bb8:                                              ; preds = %bb19, %bb18, %bb14
  %.sink = phi i64 [ 0, %bb19 ], [ 1, %bb18 ], [ 1, %bb14 ]
  store i64 %.sink, ptr %_0, align 8
  ret void
}

; <alloc::raw_vec::RawVecInner>::grow_amortized
; Function Attrs: cold nounwind uwtable
define internal fastcc { i64, i64 } @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 0, -9223372036854775808) %len) unnamed_addr #7 !guid !37 {
start:
  %self3 = alloca [24 x i8], align 8
  %_25.0 = add nuw i64 %len, 1
  %self5 = load i64, ptr %self, align 8, !range !28, !noundef !14
  %v16 = shl nuw i64 %self5, 1
  %cap = tail call i64 @llvm.umax.i64(i64 %v16, i64 %_25.0)
  %cap7 = tail call i64 @llvm.umax.i64(i64 %cap, i64 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef sret([24 x i8]) align 8 captures(none) dereferenceable(24) %self3, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(16) %self, i64 noundef %cap7) #15
  %_37 = load i64, ptr %self3, align 8, !range !38, !noundef !14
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
  %e.0 = load i64, ptr %1, align 8, !range !39, !noundef !14
  %4 = getelementptr inbounds nuw i8, ptr %self3, i64 16
  %e.1 = load i64, ptr %4, align 8
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  br label %bb6

bb19:                                             ; preds = %start
  %v.0 = load ptr, ptr %1, align 8, !nonnull !14, !noundef !14
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  %5 = getelementptr inbounds nuw i8, ptr %self, i64 8
  store ptr %v.0, ptr %5, align 8
  %6 = icmp sgt i64 %cap7, -1
  tail call void @llvm.assume(i1 %6)
  store i64 %cap7, ptr %self, align 8
  br label %bb6
}

; <03_heap_vec_and_box::OptrichAlloc as core::alloc::global::GlobalAlloc>::alloc
; Function Attrs: nounwind uwtable
define noundef ptr @_RNvXCs5ZmNSTdJwC9_19_03_heap_vec_and_boxNtB2_12OptrichAllocNtNtNtCscp9wYLKclqE_4core5alloc6global11GlobalAlloc5alloc(ptr noalias nofree noundef nonnull readonly captures(none) %self, i64 noundef range(i64 1, -9223372036854775807) %layout.0, i64 noundef %layout.1) unnamed_addr #0 !guid !40 {
start:
  %_0 = tail call noundef ptr @optrich_alloc(i64 noundef %layout.1) #15
  ret ptr %_0
}

; <03_heap_vec_and_box::OptrichAlloc as core::alloc::global::GlobalAlloc>::dealloc
; Function Attrs: nounwind uwtable
define void @_RNvXCs5ZmNSTdJwC9_19_03_heap_vec_and_boxNtB2_12OptrichAllocNtNtNtCscp9wYLKclqE_4core5alloc6global11GlobalAlloc7dealloc(ptr noalias nofree noundef nonnull readonly captures(none) %self, ptr noundef %ptr, i64 noundef range(i64 1, -9223372036854775807) %_layout.0, i64 noundef %_layout.1) unnamed_addr #0 !guid !41 {
start:
  tail call void @optrich_free(ptr noundef %ptr) #15
  ret void
}

; <03_heap_vec_and_box::OptrichAlloc as core::alloc::global::GlobalAlloc>::realloc
; Function Attrs: nounwind uwtable
define noundef ptr @_RNvXCs5ZmNSTdJwC9_19_03_heap_vec_and_boxNtB2_12OptrichAllocNtNtNtCscp9wYLKclqE_4core5alloc6global11GlobalAlloc7realloc(ptr noalias nofree noundef nonnull readonly captures(none) %self, ptr noundef %ptr, i64 noundef range(i64 1, -9223372036854775807) %_layout.0, i64 noundef %_layout.1, i64 noundef %new_size) unnamed_addr #0 !guid !42 {
start:
  %_0 = tail call noundef ptr @optrich_realloc(ptr noundef %ptr, i64 noundef %new_size) #15
  ret ptr %_0
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 personality ptr @rust_eh_personality !guid !43 {
start:
  %vec = alloca [24 x i8], align 8
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #15
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !44
  %_0.i.i.i.i = tail call noalias noundef ptr @optrich_alloc(i64 noundef 16) #15, !noalias !44
  %0 = icmp eq ptr %_0.i.i.i.i, null
  br i1 %0, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit, !prof !47

bb2.i:                                            ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2, %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1, %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit, %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 16) #16, !noalias !44
  unreachable

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store ptr null, ptr %_0.i.i.i.i, align 8, !noalias !44
  %1 = getelementptr inbounds nuw i8, ptr %_0.i.i.i.i, i64 8
  store i32 10, ptr %1, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !44
  %_0.i.i.i.i.1 = tail call noalias noundef ptr @optrich_alloc(i64 noundef 16) #15, !noalias !44
  %2 = icmp eq ptr %_0.i.i.i.i.1, null
  br i1 %2, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1, !prof !47

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit
  store ptr %_0.i.i.i.i, ptr %_0.i.i.i.i.1, align 8, !noalias !44
  %3 = getelementptr inbounds nuw i8, ptr %_0.i.i.i.i.1, i64 8
  store i32 20, ptr %3, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !44
  %_0.i.i.i.i.2 = tail call noalias noundef ptr @optrich_alloc(i64 noundef 16) #15, !noalias !44
  %4 = icmp eq ptr %_0.i.i.i.i.2, null
  br i1 %4, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2, !prof !47

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1
  store ptr %_0.i.i.i.i.1, ptr %_0.i.i.i.i.2, align 8, !noalias !44
  %5 = getelementptr inbounds nuw i8, ptr %_0.i.i.i.i.2, i64 8
  store i32 30, ptr %5, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !44
  %_0.i.i.i.i.3 = tail call noalias noundef ptr @optrich_alloc(i64 noundef 16) #15, !noalias !44
  %6 = icmp eq ptr %_0.i.i.i.i.3, null
  br i1 %6, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3, !prof !47

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2
  store ptr %_0.i.i.i.i.2, ptr %_0.i.i.i.i.3, align 8, !noalias !44
  %7 = getelementptr inbounds nuw i8, ptr %_0.i.i.i.i.3, i64 8
  store i32 40, ptr %7, align 8
; call 03_heap_vec_and_box::sum_list
  %list_sum = tail call fastcc noundef i32 @_RNvCs5ZmNSTdJwC9_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable_or_null(16) %_0.i.i.i.i.3) #15
  call void @llvm.lifetime.start.p0(ptr nonnull %vec)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !48
  %_0.i.i.i.i.i = tail call noalias noundef ptr @optrich_alloc(i64 noundef range(i64 0, 9223372036854775805) 8) #15, !noalias !48
  %8 = icmp eq ptr %_0.i.i.i.i.i, null
  br i1 %8, label %bb25, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2, !prof !47

bb25:                                             ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef 4, i64 8) #16
  unreachable

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3
  store i64 2, ptr %vec, align 8
  %9 = getelementptr inbounds nuw i8, ptr %vec, i64 8
  store ptr %_0.i.i.i.i.i, ptr %9, align 8
  %10 = getelementptr inbounds nuw i8, ptr %vec, i64 16
  store i32 5, ptr %_0.i.i.i.i.i, align 4, !noalias !51
  %end.i.1 = getelementptr inbounds nuw i8, ptr %_0.i.i.i.i.i, i64 4
  store i32 10, ptr %end.i.1, align 4, !noalias !54
  store i64 2, ptr %10, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !56)
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #15
  %self1.i.3.pre = load i64, ptr %vec, align 8, !range !28, !alias.scope !58
  %_14.i11.2.pre = load ptr, ptr %9, align 8, !alias.scope !56
  %end.i.2 = getelementptr inbounds nuw i8, ptr %_14.i11.2.pre, i64 8
  store i32 15, ptr %end.i.2, align 4, !noalias !56
  store i64 3, ptr %10, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !58)
  %_4.i.3 = icmp eq i64 %self1.i.3.pre, 3
  br i1 %_4.i.3, label %bb1.i12.3, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3

bb1.i12.3:                                        ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #15
  %_14.i11.3.pre = load ptr, ptr %9, align 8, !alias.scope !58
  %self1.i.4.pre = load i64, ptr %vec, align 8, !range !28, !alias.scope !60
  br label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3: ; preds = %bb1.i12.3, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2
  %self1.i.4 = phi i64 [ %self1.i.4.pre, %bb1.i12.3 ], [ %self1.i.3.pre, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2 ]
  %_14.i11.3 = phi ptr [ %_14.i11.3.pre, %bb1.i12.3 ], [ %_14.i11.2.pre, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2 ]
  %end.i.3 = getelementptr inbounds nuw i8, ptr %_14.i11.3, i64 12
  store i32 20, ptr %end.i.3, align 4, !noalias !58
  store i64 4, ptr %10, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !60)
  %_4.i.4 = icmp eq i64 %self1.i.4, 4
  br i1 %_4.i.4, label %bb1.i12.4, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4

bb1.i12.4:                                        ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #15
  %self1.i.5.pre = load i64, ptr %vec, align 8, !range !28, !alias.scope !62
  br label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4: ; preds = %bb1.i12.4, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3
  %self1.i.5 = phi i64 [ %self1.i.5.pre, %bb1.i12.4 ], [ %self1.i.4, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3 ]
  %_14.i11.4 = load ptr, ptr %9, align 8, !alias.scope !60, !nonnull !14, !noundef !14
  %end.i.4 = getelementptr inbounds nuw i8, ptr %_14.i11.4, i64 16
  store i32 25, ptr %end.i.4, align 4, !noalias !60
  store i64 5, ptr %10, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !62)
  %_4.i.5 = icmp eq i64 %self1.i.5, 5
  br i1 %_4.i.5, label %bb1.i12.5, label %bb29.preheader

bb1.i12.5:                                        ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #15
  %_14.i11.5.pre = load ptr, ptr %9, align 8, !alias.scope !62
  br label %bb29.preheader

bb29.preheader:                                   ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4, %bb1.i12.5
  %_72 = phi ptr [ %_14.i11.5.pre, %bb1.i12.5 ], [ %_14.i11.4, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4 ]
  %end.i.5 = getelementptr inbounds nuw i8, ptr %_72, i64 20
  store i32 30, ptr %end.i.5, align 4, !noalias !62
  %x = load i32, ptr %_72, align 4, !noundef !14
  %iter2.sroa.0.030.ptr.1 = getelementptr inbounds nuw i8, ptr %_72, i64 4
  %x.1 = load i32, ptr %iter2.sroa.0.030.ptr.1, align 4, !noundef !14
  %11 = add i32 %x.1, %x
  %iter2.sroa.0.030.ptr.2 = getelementptr inbounds nuw i8, ptr %_72, i64 8
  %x.2 = load i32, ptr %iter2.sroa.0.030.ptr.2, align 4, !noundef !14
  %12 = add i32 %x.2, %11
  %iter2.sroa.0.030.ptr.3 = getelementptr inbounds nuw i8, ptr %_72, i64 12
  %x.3 = load i32, ptr %iter2.sroa.0.030.ptr.3, align 4, !noundef !14
  %13 = add i32 %x.3, %12
  %iter2.sroa.0.030.ptr.4 = getelementptr inbounds nuw i8, ptr %_72, i64 16
  %x.4 = load i32, ptr %iter2.sroa.0.030.ptr.4, align 4, !noundef !14
  %14 = add i32 %x.4, %13
  %iter2.sroa.0.030.ptr.5 = getelementptr inbounds nuw i8, ptr %_72, i64 20
  %x.5 = load i32, ptr %iter2.sroa.0.030.ptr.5, align 4, !noundef !14
  %15 = add i32 %x.5, %14
  tail call void @trace_i32(ptr noundef nonnull @alloc_76c6faa7423bd246823e4b4c18456ea8, i64 noundef 8, i32 noundef %list_sum) #15
  tail call void @trace_i32(ptr noundef nonnull @alloc_d81400e633117a79393065ca194d9413, i64 noundef 7, i32 noundef 6) #15
  tail call void @trace_i32(ptr noundef nonnull @alloc_492638b31118b27de5ef3711b551e430, i64 noundef 7, i32 noundef %15) #15
  tail call void @llvm.experimental.noalias.scope.decl(metadata !64)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !67)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !70)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !73)
  %self1.i.i.i.i.i = load i64, ptr %vec, align 8, !range !28, !alias.scope !76, !noalias !79, !noundef !14
  %16 = icmp eq i64 %self1.i.i.i.i.i, 0
  br i1 %16, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb29.preheader
  tail call void @optrich_free(ptr noundef nonnull %_72) #15, !noalias !81
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_.exit: ; preds = %bb29.preheader, %bb2.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %vec)
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 8 dereferenceable(16) %_0.i.i.i.i.3) #15, !noalias !82, !inline_history !18
  tail call void @optrich_free(ptr noundef nonnull %_0.i.i.i.i.3) #15, !noalias !87, !inline_history !90
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_25af73d3f3a2c063e4198c455eb7f33d, i64 noundef 5) #15
  %_0 = add i32 %15, %list_sum
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #9

declare i32 @rust_eh_personality(...) unnamed_addr #10

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #11

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #11

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #12

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #13

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #12

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_realloc(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #14

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { nounwind allockind("realloc,aligned") allocsize(3) uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { nounwind allockind("alloc,zeroed,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #6 = { cold noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #7 = { cold nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #9 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #10 = { "target-cpu"="generic" }
attributes #11 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #12 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #13 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #14 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #15 = { nounwind }
attributes #16 = { noreturn nounwind }

!llvm.module.flags = !{!5, !6, !7}
!llvm.ident = !{!8}

!0 = !{i64 -7876336426430517599}
!1 = !{i64 -3338203224845731486}
!2 = !{i64 -6958674608088832180}
!3 = !{i64 -7223996935511993110}
!4 = !{i64 -2902127628033731296}
!5 = !{i32 8, !"PIC Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 1}
!8 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!9 = !{i64 -2195041229995841524}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!12 = distinct !{!12, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_"}
!13 = !{i64 8}
!14 = !{}
!15 = !{!16, !11}
!16 = distinct !{!16, !17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!17 = distinct !{!17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEB1c_"}
!18 = distinct !{null, null}
!19 = !{!20}
!20 = distinct !{!20, !21, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_: %self"}
!21 = distinct !{!21, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_"}
!22 = !{i64 9210126700484629963}
!23 = !{i64 -3742316939181265319}
!24 = !{i64 -7845622826544562988}
!25 = !{i64 -280163002935814266}
!26 = !{i64 -8602041155413239565}
!27 = !{i64 -1627534981183388055}
!28 = !{i64 0, i64 -9223372036854775808}
!29 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!30 = !{i64 -7846661022755655562}
!31 = !{!"branch_weights", i32 2000, i32 2002}
!32 = !{!33}
!33 = distinct !{!33, !34, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!34 = distinct !{!34, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!35 = !{!36}
!36 = distinct !{!36, !34, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_0"}
!37 = !{i64 2585723051486670256}
!38 = !{i64 0, i64 2}
!39 = !{i64 0, i64 -9223372036854775807}
!40 = !{i64 -8580485136506192988}
!41 = !{i64 -5679643158035371084}
!42 = !{i64 1297563372299256773}
!43 = !{i64 -2624081020897602054}
!44 = !{!45}
!45 = distinct !{!45, !46, !"_RNvMNtCseXacos5ZgoL_5alloc5boxedINtB2_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeE3newBG_: argument 0"}
!46 = distinct !{!46, !"_RNvMNtCseXacos5ZgoL_5alloc5boxedINtB2_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeE3newBG_"}
!47 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!48 = !{!49}
!49 = distinct !{!49, !50, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_0"}
!50 = distinct !{!50, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!51 = !{!52}
!52 = distinct !{!52, !53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!53 = distinct !{!53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!54 = !{!55}
!55 = distinct !{!55, !53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It1"}
!56 = !{!57}
!57 = distinct !{!57, !53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It2"}
!58 = !{!59}
!59 = distinct !{!59, !53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It3"}
!60 = !{!61}
!61 = distinct !{!61, !53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It4"}
!62 = !{!63}
!63 = distinct !{!63, !53, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It5"}
!64 = !{!65}
!65 = distinct !{!65, !66, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_1"}
!66 = distinct !{!66, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!67 = !{!68}
!68 = distinct !{!68, !69, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_1"}
!69 = distinct !{!69, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!70 = !{!71}
!71 = distinct !{!71, !72, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!72 = distinct !{!72, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!73 = !{!74}
!74 = distinct !{!74, !75, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!75 = distinct !{!75, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!76 = !{!77, !74, !71, !68, !65}
!77 = distinct !{!77, !78, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!78 = distinct !{!78, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!79 = !{!80}
!80 = distinct !{!80, !78, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_0"}
!81 = !{!74, !71, !68, !65}
!82 = !{!83, !85}
!83 = distinct !{!83, !84, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!84 = distinct !{!84, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEB1c_"}
!85 = distinct !{!85, !86, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!86 = distinct !{!86, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_"}
!87 = !{!88, !85}
!88 = distinct !{!88, !89, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_: %self"}
!89 = distinct !{!89, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_"}
!90 = distinct !{null}
