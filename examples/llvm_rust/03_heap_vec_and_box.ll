; ModuleID = '03_heap_vec_and_box.f2c2b0904ff5a6b7-cgu.0'
source_filename = "03_heap_vec_and_box.f2c2b0904ff5a6b7-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_76c6faa7423bd246823e4b4c18456ea8 = private unnamed_addr constant [8 x i8] c"list_sum", align 1
@alloc_d81400e633117a79393065ca194d9413 = private unnamed_addr constant [7 x i8] c"vec_len", align 1
@alloc_492638b31118b27de5ef3711b551e430 = private unnamed_addr constant [7 x i8] c"vec_sum", align 1
@alloc_25af73d3f3a2c063e4198c455eb7f33d = private unnamed_addr constant [5 x i8] c"after", align 1

; core::ptr::drop_glue::<03_heap_vec_and_box::Node>
; Function Attrs: nounwind
define internal fastcc void @_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef nonnull readonly align 4 captures(none) dereferenceable(8) %_1) unnamed_addr #0 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %_1, i32 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !1)
  %1 = load ptr, ptr %0, align 4, !alias.scope !1, !align !4, !noundef !5
  %2 = icmp eq ptr %1, null
  br i1 %2, label %common.ret1, label %bb2.i

common.ret1:                                      ; preds = %start, %bb2.i
  ret void

bb2.i:                                            ; preds = %start
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 4 dereferenceable(8) %1) #14, !noalias !6, !inline_history !9
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %1, i32 noundef 8, i32 noundef 4) #14, !noalias !10
  br label %common.ret1
}

; 03_heap_vec_and_box::sum_list
; Function Attrs: nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none)
define internal fastcc noundef i32 @_RNvCskQcVoK71MIB_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef readonly align 4 captures(address_is_null) dereferenceable_or_null(8) %0) unnamed_addr #1 {
start:
  %.not3 = icmp eq ptr %0, null
  br i1 %.not3, label %bb3, label %bb2

bb2:                                              ; preds = %start, %bb2
  %cur.sroa.0.05 = phi ptr [ %3, %bb2 ], [ %0, %start ]
  %total.sroa.0.04 = phi i32 [ %1, %bb2 ], [ 0, %start ]
  %_4 = load i32, ptr %cur.sroa.0.05, align 4, !noundef !5
  %1 = add i32 %_4, %total.sroa.0.04
  %2 = getelementptr inbounds nuw i8, ptr %cur.sroa.0.05, i32 4
  %3 = load ptr, ptr %2, align 4, !align !4, !noundef !5
  %.not = icmp eq ptr %3, null
  br i1 %.not, label %bb3, label %bb2

bb3:                                              ; preds = %bb2, %start
  %total.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %1, %bb2 ]
  ret i32 %total.sroa.0.0.lcssa
}

; <alloc::raw_vec::RawVec<i32>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef align 4 captures(none) dereferenceable(8) %self) unnamed_addr #2 {
start:
  %self1 = load i32, ptr %self, align 4, !range !13, !noundef !5
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i32, i32 } @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef align 4 dereferenceable(8) %self, i32 noundef %self1) #14
  %1 = extractvalue { i32, i32 } %0, 0
  %.not = icmp eq i32 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !14

bb2:                                              ; preds = %start
  %2 = extractvalue { i32, i32 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %1, i32 %2) #15
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCskQcVoK71MIB_19_03_heap_vec_and_box(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([12 x i8]) align 4 captures(none) dereferenceable(12) initializes((0, 8)) %_0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 4, -1) %cap) unnamed_addr #3 {
start:
  %_32.0 = shl i32 %cap, 2
  %_32.1 = icmp ult i32 %cap, 1073741824
  %_37 = icmp ult i32 %_32.0, 2147483645
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !15

bb12:                                             ; preds = %start
  %self1.i = load i32, ptr %self, align 4, !range !13, !alias.scope !16, !noalias !19, !noundef !5
  %0 = icmp eq i32 %self1.i, 0
  br i1 %0, label %bb4.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  store i32 0, ptr %1, align 4
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i32 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_15.i = load ptr, ptr %2, align 4, !alias.scope !16, !noalias !19, !nonnull !5, !noundef !5
  %cond.i.i = icmp ule i32 %alloc_size.i, %_32.0
  tail call void @llvm.assume(i1 %cond.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr noundef nonnull %_15.i, i32 noundef %alloc_size.i, i32 noundef 4, i32 noundef range(i32 0, 2147483645) %_32.0) #14
  br label %bb7

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) %_32.0, i32 noundef 4) #14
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
define internal fastcc { i32, i32 } @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 0, -2147483648) %len) unnamed_addr #3 {
start:
  %self3 = alloca [12 x i8], align 4
  %_25.0 = add nuw i32 %len, 1
  %self5 = load i32, ptr %self, align 4, !range !13, !noundef !5
  %v16 = shl nuw i32 %self5, 1
  %cap = tail call i32 @llvm.umax.i32(i32 %v16, i32 %_25.0)
  %cap7 = tail call i32 @llvm.umax.i32(i32 %cap, i32 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef sret([12 x i8]) align 4 captures(none) dereferenceable(12) %self3, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(8) %self, i32 noundef %cap7) #14
  %_37 = load i32, ptr %self3, align 4, !range !21, !noundef !5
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
  %e.0 = load i32, ptr %1, align 4, !range !22, !noundef !5
  %4 = getelementptr inbounds nuw i8, ptr %self3, i32 8
  %e.1 = load i32, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  br label %bb6

bb19:                                             ; preds = %start
  %v.0 = load ptr, ptr %1, align 4, !nonnull !5, !noundef !5
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  %5 = getelementptr inbounds nuw i8, ptr %self, i32 4
  store ptr %v.0, ptr %5, align 4
  %6 = icmp sgt i32 %cap7, -1
  tail call void @llvm.assume(i1 %6)
  store i32 %cap7, ptr %self, align 4
  br label %bb6
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %vec = alloca [12 x i8], align 4
; call host::ffi::trace_mem_stats
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #14
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %0 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 8, i32 noundef 4) #14
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb4.i, label %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit, !prof !23

bb4.i:                                            ; preds = %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.2, %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.1, %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit, %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef 4, i32 noundef 8) #15
  unreachable

_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store i32 10, ptr %0, align 4
  %2 = getelementptr inbounds nuw i8, ptr %0, i32 4
  store ptr null, ptr %2, align 4
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 8, i32 noundef 4) #14
  %4 = icmp eq ptr %3, null
  br i1 %4, label %bb4.i, label %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.1, !prof !23

_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.1: ; preds = %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit
  store i32 20, ptr %3, align 4
  %5 = getelementptr inbounds nuw i8, ptr %3, i32 4
  store ptr %0, ptr %5, align 4
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %6 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 8, i32 noundef 4) #14
  %7 = icmp eq ptr %6, null
  br i1 %7, label %bb4.i, label %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.2, !prof !23

_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.2: ; preds = %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.1
  store i32 30, ptr %6, align 4
  %8 = getelementptr inbounds nuw i8, ptr %6, i32 4
  store ptr %3, ptr %8, align 4
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14
; call __rustc::__rust_alloc
  %9 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 8, i32 noundef 4) #14
  %10 = icmp eq ptr %9, null
  br i1 %10, label %bb4.i, label %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.3, !prof !23

_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.3: ; preds = %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.2
  store i32 40, ptr %9, align 4
  %11 = getelementptr inbounds nuw i8, ptr %9, i32 4
  store ptr %6, ptr %11, align 4
; call 03_heap_vec_and_box::sum_list
  %list_sum = tail call fastcc noundef i32 @_RNvCskQcVoK71MIB_19_03_heap_vec_and_box8sum_list(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable_or_null(8) %9) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %vec)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #14, !noalias !24
; call __rustc::__rust_alloc
  %12 = tail call noundef align 4 dereferenceable_or_null(8) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) 8, i32 noundef 4) #14, !noalias !24
  %13 = icmp eq ptr %12, null
  br i1 %13, label %bb20, label %bb25.2, !prof !23

bb20:                                             ; preds = %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.3
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef 4, i32 8) #15
  unreachable

bb8.i.preheader:                                  ; preds = %bb25.4, %bb22.5
  %_72 = phi ptr [ %_68.5.pre, %bb22.5 ], [ %_68.4, %bb25.4 ]
  %_65.5 = getelementptr inbounds nuw i8, ptr %_72, i32 20
  store i32 30, ptr %_65.5, align 4
  store i32 6, ptr %16, align 4
  %other.i.i = load i32, ptr %_72, align 4, !alias.scope !27, !noundef !5
  %_40.i.1 = getelementptr inbounds nuw i8, ptr %_72, i32 4
  %other.i.i.1 = load i32, ptr %_40.i.1, align 4, !alias.scope !27, !noundef !5
  %_5.0.i.i.1 = add i32 %other.i.i.1, %other.i.i
  %_40.i.2 = getelementptr inbounds nuw i8, ptr %_72, i32 8
  %other.i.i.2 = load i32, ptr %_40.i.2, align 4, !alias.scope !27, !noundef !5
  %_5.0.i.i.2 = add i32 %other.i.i.2, %_5.0.i.i.1
  %_40.i.3 = getelementptr inbounds nuw i8, ptr %_72, i32 12
  %other.i.i.3 = load i32, ptr %_40.i.3, align 4, !alias.scope !27, !noundef !5
  %_5.0.i.i.3 = add i32 %other.i.i.3, %_5.0.i.i.2
  %_40.i.4 = getelementptr inbounds nuw i8, ptr %_72, i32 16
  %other.i.i.4 = load i32, ptr %_40.i.4, align 4, !alias.scope !27, !noundef !5
  %_5.0.i.i.4 = add i32 %other.i.i.4, %_5.0.i.i.3
  %_40.i.5 = getelementptr inbounds nuw i8, ptr %_72, i32 20
  %other.i.i.5 = load i32, ptr %_40.i.5, align 4, !alias.scope !27, !noundef !5
  %_5.0.i.i.5 = add i32 %other.i.i.5, %_5.0.i.i.4
; call host::ffi::trace_i32
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_76c6faa7423bd246823e4b4c18456ea8, i32 noundef 8, i32 noundef %list_sum) #14
; call host::ffi::trace_i32
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_d81400e633117a79393065ca194d9413, i32 noundef 7, i32 noundef 6) #14
; call host::ffi::trace_i32
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_492638b31118b27de5ef3711b551e430, i32 noundef 7, i32 noundef %_5.0.i.i.5) #14
  tail call void @llvm.experimental.noalias.scope.decl(metadata !30)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !33)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !36)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !39)
  %self1.i.i.i.i.i = load i32, ptr %vec, align 4, !range !13, !alias.scope !42, !noalias !45, !noundef !5
  %14 = icmp eq i32 %self1.i.i.i.i.i, 0
  br i1 %14, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb8.i.preheader
  %alloc_size.i.i.i.i.i = shl nuw i32 %self1.i.i.i.i.i, 2
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_72, i32 noundef %alloc_size.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #14, !noalias !47
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_.exit: ; preds = %bb8.i.preheader, %bb2.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %vec)
; call core::ptr::drop_glue::<03_heap_vec_and_box::Node>
  tail call fastcc void @_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEBD_(ptr noalias nofree noundef align 4 dereferenceable(8) %9) #14, !noalias !48, !inline_history !9
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %9, i32 noundef 8, i32 noundef 4) #14, !noalias !53, !inline_history !56
; call host::ffi::trace_mem_stats
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_25af73d3f3a2c063e4198c455eb7f33d, i32 noundef 5) #14
  %_0 = add i32 %_5.0.i.i.5, %list_sum
  ret i32 %_0

bb25.2:                                           ; preds = %_RNvNtCs8wZRT1VDkY0_5alloc5boxed14box_new_uninit.exit.3
  store i32 2, ptr %vec, align 4
  %15 = getelementptr inbounds nuw i8, ptr %vec, i32 4
  store ptr %12, ptr %15, align 4
  %16 = getelementptr inbounds nuw i8, ptr %vec, i32 8
  store i32 5, ptr %12, align 4
  %_65.1 = getelementptr inbounds nuw i8, ptr %12, i32 4
  store i32 10, ptr %_65.1, align 4
  store i32 2, ptr %16, align 4
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %vec) #14
  %_67.3.pre = load i32, ptr %vec, align 4, !range !13
  %_68.2.pre = load ptr, ptr %15, align 4
  %_65.2 = getelementptr inbounds nuw i8, ptr %_68.2.pre, i32 8
  store i32 15, ptr %_65.2, align 4
  store i32 3, ptr %16, align 4
  %_61.3 = icmp eq i32 %_67.3.pre, 3
  br i1 %_61.3, label %bb22.3, label %bb25.3

bb22.3:                                           ; preds = %bb25.2
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %vec) #14
  %_68.3.pre = load ptr, ptr %15, align 4
  %_67.4.pre = load i32, ptr %vec, align 4, !range !13
  br label %bb25.3

bb25.3:                                           ; preds = %bb22.3, %bb25.2
  %_67.4 = phi i32 [ %_67.4.pre, %bb22.3 ], [ %_67.3.pre, %bb25.2 ]
  %_68.3 = phi ptr [ %_68.3.pre, %bb22.3 ], [ %_68.2.pre, %bb25.2 ]
  %_65.3 = getelementptr inbounds nuw i8, ptr %_68.3, i32 12
  store i32 20, ptr %_65.3, align 4
  store i32 4, ptr %16, align 4
  %_61.4 = icmp eq i32 %_67.4, 4
  br i1 %_61.4, label %bb22.4, label %bb25.4

bb22.4:                                           ; preds = %bb25.3
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %vec) #14
  %_68.4.pre = load ptr, ptr %15, align 4
  %_67.5.pre = load i32, ptr %vec, align 4, !range !13
  br label %bb25.4

bb25.4:                                           ; preds = %bb22.4, %bb25.3
  %_67.5 = phi i32 [ %_67.5.pre, %bb22.4 ], [ %_67.4, %bb25.3 ]
  %_68.4 = phi ptr [ %_68.4.pre, %bb22.4 ], [ %_68.3, %bb25.3 ]
  %_65.4 = getelementptr inbounds nuw i8, ptr %_68.4, i32 16
  store i32 25, ptr %_65.4, align 4
  store i32 5, ptr %16, align 4
  %_61.5 = icmp eq i32 %_67.5, 5
  br i1 %_61.5, label %bb22.5, label %bb8.i.preheader

bb22.5:                                           ; preds = %bb25.4
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCskQcVoK71MIB_19_03_heap_vec_and_box(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %vec) #14
  %_68.5.pre = load ptr, ptr %15, align 4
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
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #6

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i32 noundef, i32 allocalign noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #7

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef, i32 allocalign noundef range(i32 1, -2147483647)) unnamed_addr #8

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef range(i32 0, -2147483647), i32) unnamed_addr #9

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #10

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #9

; host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #11

; host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #13

attributes #0 = { nounwind "target-cpu"="generic" }
attributes #1 = { nofree noinline norecurse nosync nounwind memory(read, inaccessiblemem: none, target_mem: none) "target-cpu"="generic" }
attributes #2 = { cold noinline nounwind "target-cpu"="generic" }
attributes #3 = { cold nounwind "target-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #6 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #7 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #8 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" }
attributes #9 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" }
attributes #10 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #12 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #14 = { nounwind }
attributes #15 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!3 = distinct !{!3, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_"}
!4 = !{i64 4}
!5 = !{}
!6 = !{!7, !2}
!7 = distinct !{!7, !8, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!8 = distinct !{!8, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEB1c_"}
!9 = distinct !{null, null}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RNvXsh_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropBJ_: %self"}
!12 = distinct !{!12, !"_RNvXsh_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropBJ_"}
!13 = !{i32 0, i32 -2147483648}
!14 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!15 = !{!"branch_weights", i32 2000, i32 2002}
!16 = !{!17}
!17 = distinct !{!17, !18, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCskQcVoK71MIB_19_03_heap_vec_and_box: %self"}
!18 = distinct !{!18, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCskQcVoK71MIB_19_03_heap_vec_and_box"}
!19 = !{!20}
!20 = distinct !{!20, !18, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCskQcVoK71MIB_19_03_heap_vec_and_box: %_0"}
!21 = !{i32 0, i32 2}
!22 = !{i32 0, i32 -2147483647}
!23 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!24 = !{!25}
!25 = distinct !{!25, !26, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCskQcVoK71MIB_19_03_heap_vec_and_box: %_0"}
!26 = distinct !{!26, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCskQcVoK71MIB_19_03_heap_vec_and_box"}
!27 = !{!28}
!28 = distinct !{!28, !29, !"_RNCINvXsc_NtNtNtCsif6UbKzGJsO_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0CskQcVoK71MIB_19_03_heap_vec_and_box: %b"}
!29 = distinct !{!29, !"_RNCINvXsc_NtNtNtCsif6UbKzGJsO_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0CskQcVoK71MIB_19_03_heap_vec_and_box"}
!30 = !{!31}
!31 = distinct !{!31, !32, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECskQcVoK71MIB_19_03_heap_vec_and_box: %_1"}
!32 = distinct !{!32, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECskQcVoK71MIB_19_03_heap_vec_and_box"}
!33 = !{!34}
!34 = distinct !{!34, !35, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVeclEECskQcVoK71MIB_19_03_heap_vec_and_box: %_1"}
!35 = distinct !{!35, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVeclEECskQcVoK71MIB_19_03_heap_vec_and_box"}
!36 = !{!37}
!37 = distinct !{!37, !38, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCskQcVoK71MIB_19_03_heap_vec_and_box: %self"}
!38 = distinct !{!38, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCskQcVoK71MIB_19_03_heap_vec_and_box"}
!39 = !{!40}
!40 = distinct !{!40, !41, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCskQcVoK71MIB_19_03_heap_vec_and_box: %self"}
!41 = distinct !{!41, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCskQcVoK71MIB_19_03_heap_vec_and_box"}
!42 = !{!43, !40, !37, !34, !31}
!43 = distinct !{!43, !44, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCskQcVoK71MIB_19_03_heap_vec_and_box: %self"}
!44 = distinct !{!44, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCskQcVoK71MIB_19_03_heap_vec_and_box"}
!45 = !{!46}
!46 = distinct !{!46, !44, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCskQcVoK71MIB_19_03_heap_vec_and_box: %_0"}
!47 = !{!40, !37, !34, !31}
!48 = !{!49, !51}
!49 = distinct !{!49, !50, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEB1c_: %_1"}
!50 = distinct !{!50, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEB1c_"}
!51 = distinct !{!51, !52, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_: %_1"}
!52 = distinct !{!52, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionINtNtCs8wZRT1VDkY0_5alloc5boxed3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeEEEB1y_"}
!53 = !{!54, !51}
!54 = distinct !{!54, !55, !"_RNvXsh_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropBJ_: %self"}
!55 = distinct !{!55, !"_RNvXsh_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxNtCskQcVoK71MIB_19_03_heap_vec_and_box4NodeENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropBJ_"}
!56 = distinct !{null}
