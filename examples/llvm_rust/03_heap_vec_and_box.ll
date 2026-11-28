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
  tail call fastcc void @_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 8 dereferenceable(16) %0) #13, !noalias !15, !inline_history !18
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 16, i64 noundef 8) #13, !noalias !19
  br label %common.ret1
}

; 03_heap_vec_and_box::sum_list
; Function Attrs: nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc noundef i32 @_RNvCs5ZmNSTdJwC9_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef readonly align 8 captures(address_is_null) dereferenceable_or_null(16) %0) unnamed_addr #1 !guid !22 {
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
define void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %self) unnamed_addr #2 !guid !23 {
start:
  %self1 = load i64, ptr %self, align 8, !range !24, !noundef !14
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i64, i64 } @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef align 8 dereferenceable(16) %self, i64 noundef %self1) #13
  %1 = extractvalue { i64, i64 } %0, 0
  %.not = icmp eq i64 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !25

bb2:                                              ; preds = %start
  %2 = extractvalue { i64, i64 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef %1, i64 %2) #14
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind uwtable
define internal fastcc void @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) initializes((0, 16)) %_0, ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 4, -1) %cap) unnamed_addr #3 !guid !26 {
start:
  %_32.0 = shl i64 %cap, 2
  %_32.1 = icmp ult i64 %cap, 4611686018427387904
  %_37 = icmp ult i64 %_32.0, 9223372036854775805
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !27

bb12:                                             ; preds = %start
  %self1.i = load i64, ptr %self, align 8, !range !24, !alias.scope !28, !noalias !31, !noundef !14
  %0 = icmp eq i64 %self1.i, 0
  br i1 %0, label %bb4.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store i64 0, ptr %1, align 8
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i64 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %self3.i = load ptr, ptr %2, align 8, !alias.scope !28, !noalias !31, !nonnull !14, !noundef !14
  %cond.i.i = icmp uge i64 %_32.0, %alloc_size.i
  tail call void @llvm.assume(i1 %cond.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc(ptr noundef nonnull %self3.i, i64 noundef %alloc_size.i, i64 noundef 4, i64 noundef range(i64 0, 9223372036854775805) %_32.0) #13
  br label %bb7

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_32.0, i64 noundef 4) #13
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
define internal fastcc { i64, i64 } @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 0, -9223372036854775808) %len) unnamed_addr #3 !guid !33 {
start:
  %self3 = alloca [24 x i8], align 8
  %_25.0 = add nuw i64 %len, 1
  %self5 = load i64, ptr %self, align 8, !range !24, !noundef !14
  %v16 = shl nuw i64 %self5, 1
  %cap = tail call i64 @llvm.umax.i64(i64 %v16, i64 %_25.0)
  %cap7 = tail call i64 @llvm.umax.i64(i64 %cap, i64 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef sret([24 x i8]) align 8 captures(none) dereferenceable(24) %self3, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(16) %self, i64 noundef %cap7) #13
  %_37 = load i64, ptr %self3, align 8, !range !34, !noundef !14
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
  %e.0 = load i64, ptr %1, align 8, !range !35, !noundef !14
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

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 personality ptr @rust_eh_personality !guid !36 {
start:
  %vec = alloca [24 x i8], align 8
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #13
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !37
; call __rustc::__rust_alloc
  %0 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #13, !noalias !37
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit, !prof !40

bb2.i:                                            ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2, %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1, %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit, %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 16) #14, !noalias !37
  unreachable

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store ptr null, ptr %0, align 8, !noalias !37
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i32 10, ptr %2, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !37
; call __rustc::__rust_alloc
  %3 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #13, !noalias !37
  %4 = icmp eq ptr %3, null
  br i1 %4, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1, !prof !40

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit
  store ptr %0, ptr %3, align 8, !noalias !37
  %5 = getelementptr inbounds nuw i8, ptr %3, i64 8
  store i32 20, ptr %5, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !37
; call __rustc::__rust_alloc
  %6 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #13, !noalias !37
  %7 = icmp eq ptr %6, null
  br i1 %7, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2, !prof !40

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.1
  store ptr %3, ptr %6, align 8, !noalias !37
  %8 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store i32 30, ptr %8, align 8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !37
; call __rustc::__rust_alloc
  %9 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #13, !noalias !37
  %10 = icmp eq ptr %9, null
  br i1 %10, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3, !prof !40

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.2
  store ptr %6, ptr %9, align 8, !noalias !37
  %11 = getelementptr inbounds nuw i8, ptr %9, i64 8
  store i32 40, ptr %11, align 8
; call 03_heap_vec_and_box::sum_list
  %list_sum = tail call fastcc noundef i32 @_RNvCs5ZmNSTdJwC9_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable_or_null(16) %9) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %vec)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !41
; call __rustc::__rust_alloc
  %12 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) 8, i64 noundef 4) #13, !noalias !41
  %13 = icmp eq ptr %12, null
  br i1 %13, label %bb20, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2, !prof !40

bb20:                                             ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef 4, i64 8) #14
  unreachable

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2: ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit.3
  store i64 2, ptr %vec, align 8
  %14 = getelementptr inbounds nuw i8, ptr %vec, i64 8
  store ptr %12, ptr %14, align 8
  %15 = getelementptr inbounds nuw i8, ptr %vec, i64 16
  store i32 5, ptr %12, align 4, !noalias !44
  %end.i.1 = getelementptr inbounds nuw i8, ptr %12, i64 4
  store i32 10, ptr %end.i.1, align 4, !noalias !47
  store i64 2, ptr %15, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !49)
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #13
  %self1.i.3.pre = load i64, ptr %vec, align 8, !range !24, !alias.scope !51
  %_14.i8.2.pre = load ptr, ptr %14, align 8, !alias.scope !49
  %end.i.2 = getelementptr inbounds nuw i8, ptr %_14.i8.2.pre, i64 8
  store i32 15, ptr %end.i.2, align 4, !noalias !49
  store i64 3, ptr %15, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !51)
  %_4.i.3 = icmp eq i64 %self1.i.3.pre, 3
  br i1 %_4.i.3, label %bb1.i9.3, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3

bb1.i9.3:                                         ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #13
  %_14.i8.3.pre = load ptr, ptr %14, align 8, !alias.scope !51
  %self1.i.4.pre = load i64, ptr %vec, align 8, !range !24, !alias.scope !53
  br label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3: ; preds = %bb1.i9.3, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2
  %self1.i.4 = phi i64 [ %self1.i.4.pre, %bb1.i9.3 ], [ %self1.i.3.pre, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2 ]
  %_14.i8.3 = phi ptr [ %_14.i8.3.pre, %bb1.i9.3 ], [ %_14.i8.2.pre, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.2 ]
  %end.i.3 = getelementptr inbounds nuw i8, ptr %_14.i8.3, i64 12
  store i32 20, ptr %end.i.3, align 4, !noalias !51
  store i64 4, ptr %15, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !53)
  %_4.i.4 = icmp eq i64 %self1.i.4, 4
  br i1 %_4.i.4, label %bb1.i9.4, label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4

bb1.i9.4:                                         ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #13
  %self1.i.5.pre = load i64, ptr %vec, align 8, !range !24, !alias.scope !55
  br label %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4

_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4: ; preds = %bb1.i9.4, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3
  %self1.i.5 = phi i64 [ %self1.i.5.pre, %bb1.i9.4 ], [ %self1.i.4, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.3 ]
  %_14.i8.4 = load ptr, ptr %14, align 8, !alias.scope !53, !nonnull !14, !noundef !14
  %end.i.4 = getelementptr inbounds nuw i8, ptr %_14.i8.4, i64 16
  store i32 25, ptr %end.i.4, align 4, !noalias !53
  store i64 5, ptr %15, align 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !55)
  %_4.i.5 = icmp eq i64 %self1.i.5, 5
  br i1 %_4.i.5, label %bb1.i9.5, label %bb8.i.preheader

bb1.i9.5:                                         ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCs5ZmNSTdJwC9_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 8 dereferenceable(24) %vec) #13
  %_14.i8.5.pre = load ptr, ptr %14, align 8, !alias.scope !55
  br label %bb8.i.preheader

bb8.i.preheader:                                  ; preds = %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4, %bb1.i9.5
  %_62 = phi ptr [ %_14.i8.5.pre, %bb1.i9.5 ], [ %_14.i8.4, %_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box.exit.4 ]
  %end.i.5 = getelementptr inbounds nuw i8, ptr %_62, i64 20
  store i32 30, ptr %end.i.5, align 4, !noalias !55
  %other.i.i = load i32, ptr %_62, align 4, !alias.scope !57, !noundef !14
  %_45.i.1 = getelementptr inbounds nuw i8, ptr %_62, i64 4
  %other.i.i.1 = load i32, ptr %_45.i.1, align 4, !alias.scope !57, !noundef !14
  %_5.0.i.i.1 = add i32 %other.i.i.1, %other.i.i
  %_45.i.2 = getelementptr inbounds nuw i8, ptr %_62, i64 8
  %other.i.i.2 = load i32, ptr %_45.i.2, align 4, !alias.scope !57, !noundef !14
  %_5.0.i.i.2 = add i32 %other.i.i.2, %_5.0.i.i.1
  %_45.i.3 = getelementptr inbounds nuw i8, ptr %_62, i64 12
  %other.i.i.3 = load i32, ptr %_45.i.3, align 4, !alias.scope !57, !noundef !14
  %_5.0.i.i.3 = add i32 %other.i.i.3, %_5.0.i.i.2
  %_45.i.4 = getelementptr inbounds nuw i8, ptr %_62, i64 16
  %other.i.i.4 = load i32, ptr %_45.i.4, align 4, !alias.scope !57, !noundef !14
  %_5.0.i.i.4 = add i32 %other.i.i.4, %_5.0.i.i.3
  %_45.i.5 = getelementptr inbounds nuw i8, ptr %_62, i64 20
  %other.i.i.5 = load i32, ptr %_45.i.5, align 4, !alias.scope !57, !noundef !14
  %_5.0.i.i.5 = add i32 %other.i.i.5, %_5.0.i.i.4
  tail call void @trace_i32(ptr noundef nonnull @alloc_76c6faa7423bd246823e4b4c18456ea8, i64 noundef 8, i32 noundef %list_sum) #13
  tail call void @trace_i32(ptr noundef nonnull @alloc_d81400e633117a79393065ca194d9413, i64 noundef 7, i32 noundef 6) #13
  tail call void @trace_i32(ptr noundef nonnull @alloc_492638b31118b27de5ef3711b551e430, i64 noundef 7, i32 noundef %_5.0.i.i.5) #13
  tail call void @llvm.experimental.noalias.scope.decl(metadata !60)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !63)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !66)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !69)
  %self1.i.i.i.i.i = load i64, ptr %vec, align 8, !range !24, !alias.scope !72, !noalias !75, !noundef !14
  %16 = icmp eq i64 %self1.i.i.i.i.i, 0
  br i1 %16, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb8.i.preheader
  %alloc_size.i.i.i.i.i = shl nuw i64 %self1.i.i.i.i.i, 2
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %_62, i64 noundef %alloc_size.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775807) 4) #13, !noalias !77
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_.exit: ; preds = %bb8.i.preheader, %bb2.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %vec)
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 8 dereferenceable(16) %9) #13, !noalias !78, !inline_history !18
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %9, i64 noundef 16, i64 noundef 8) #13, !noalias !83, !inline_history !86
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_25af73d3f3a2c063e4198c455eb7f33d, i64 noundef 5) #13
  %_0 = add i32 %_5.0.i.i.5, %list_sum
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #4

declare i32 @rust_eh_personality(...) unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #6

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #7

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #8

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #9

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #10

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #11

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #10

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #12

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { cold noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { cold nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #5 = { "target-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #7 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #8 = { nounwind allockind("realloc,aligned") allocsize(3) uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #9 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #10 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #11 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #13 = { nounwind }
attributes #14 = { noreturn nounwind }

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
!22 = !{i64 -8602041155413239565}
!23 = !{i64 -1627534981183388055}
!24 = !{i64 0, i64 -9223372036854775808}
!25 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!26 = !{i64 -7846661022755655562}
!27 = !{!"branch_weights", i32 2000, i32 2002}
!28 = !{!29}
!29 = distinct !{!29, !30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!30 = distinct !{!30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_0"}
!33 = !{i64 2585723051486670256}
!34 = !{i64 0, i64 2}
!35 = !{i64 0, i64 -9223372036854775807}
!36 = !{i64 -2624081020897602054}
!37 = !{!38}
!38 = distinct !{!38, !39, !"_RNvMNtCseXacos5ZgoL_5alloc5boxedINtB2_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeE3newBG_: argument 0"}
!39 = distinct !{!39, !"_RNvMNtCseXacos5ZgoL_5alloc5boxedINtB2_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeE3newBG_"}
!40 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!41 = !{!42}
!42 = distinct !{!42, !43, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_0"}
!43 = distinct !{!43, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!44 = !{!45}
!45 = distinct !{!45, !46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!46 = distinct !{!46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!47 = !{!48}
!48 = distinct !{!48, !46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It1"}
!49 = !{!50}
!50 = distinct !{!50, !46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It2"}
!51 = !{!52}
!52 = distinct !{!52, !46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It3"}
!53 = !{!54}
!54 = distinct !{!54, !46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It4"}
!55 = !{!56}
!56 = distinct !{!56, !46, !"_RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VeclE8push_mutCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self:It5"}
!57 = !{!58}
!58 = distinct !{!58, !59, !"_RNCINvXsc_NtNtNtCscp9wYLKclqE_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Cs5ZmNSTdJwC9_19_03_heap_vec_and_box: %b"}
!59 = distinct !{!59, !"_RNCINvXsc_NtNtNtCscp9wYLKclqE_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Cs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!60 = !{!61}
!61 = distinct !{!61, !62, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_1"}
!62 = distinct !{!62, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!63 = !{!64}
!64 = distinct !{!64, !65, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_1"}
!65 = distinct !{!65, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!66 = !{!67}
!67 = distinct !{!67, !68, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!68 = distinct !{!68, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!69 = !{!70}
!70 = distinct !{!70, !71, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!71 = distinct !{!71, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!72 = !{!73, !70, !67, !64, !61}
!73 = distinct !{!73, !74, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %self"}
!74 = distinct !{!74, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box"}
!75 = !{!76}
!76 = distinct !{!76, !74, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCs5ZmNSTdJwC9_19_03_heap_vec_and_box: %_0"}
!77 = !{!70, !67, !64, !61}
!78 = !{!79, !81}
!79 = distinct !{!79, !80, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!80 = distinct !{!80, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEB1c_"}
!81 = distinct !{!81, !82, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!82 = distinct !{!82, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeEEEB1y_"}
!83 = !{!84, !81}
!84 = distinct !{!84, !85, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_: %self"}
!85 = distinct !{!85, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCs5ZmNSTdJwC9_19_03_heap_vec_and_box4NodeENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_"}
!86 = distinct !{null}
