; ModuleID = '04_enums_niches_and_ptrtoint.6b1b0b3fde1cffec-cgu.0'
source_filename = "04_enums_niches_and_ptrtoint.6b1b0b3fde1cffec-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_861a4644224d38473dffb2b66d8b6c62 = private unnamed_addr constant [51 x i8] c"examples/llvm_rust/04_enums_niches_and_ptrtoint.rs\00", align 1
@alloc_6fc1678161ea951c50783c6757b8965c = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_861a4644224d38473dffb2b66d8b6c62, [16 x i8] c"2\00\00\00\00\00\00\00$\00\00\00&\00\00\00" }>, align 8
@alloc_125af81ac88d8b2d4254bab0c6fa4f63 = private unnamed_addr constant [3 x i8] c"tag", align 1
@alloc_e6d9f61038fd23990e7d2c096d49ff53 = private unnamed_addr constant [6 x i8] c"ptr_eq", align 1
@alloc_560378e2fec5a3cd7b956944922e95fe = private unnamed_addr constant [4 x i8] c"some", align 1
@alloc_890cb1a408d0b866810322ffa0505985 = private unnamed_addr constant [4 x i8] c"none", align 1
@alloc_ad5f8ebc99ee30fb8d6947864ce258c0 = private unnamed_addr constant [2 x i8] c"ok", align 1
@alloc_753aceb6ee79a10c747ccb31227ed98f = private unnamed_addr constant [3 x i8] c"err", align 1
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1

; 04_enums_niches_and_ptrtoint::checked_div
; Function Attrs: noinline nounwind
define dso_local { i32, i32 } @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint11checked_div(i32 noundef %a, i32 noundef %b) unnamed_addr #0 {
start:
  %0 = icmp eq i32 %b, 0
  br i1 %0, label %bb4, label %bb2

bb2:                                              ; preds = %start
  %_4 = icmp eq i32 %b, -1
  %_5 = icmp eq i32 %a, -2147483648
  %_6 = and i1 %_5, %_4
  br i1 %_6, label %panic, label %bb3

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.3.0 = phi i32 [ %_3, %bb3 ], [ -99, %start ]
  %_0.sroa.0.0 = phi i32 [ 0, %bb3 ], [ 1, %start ]
  %1 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.0, 0
  %2 = insertvalue { i32, i32 } %1, i32 %_0.sroa.3.0, 1
  ret { i32, i32 } %2

bb3:                                              ; preds = %bb2
  %_3 = sdiv i32 %a, %b
  br label %bb4

panic:                                            ; preds = %bb2
; call core::panicking::panic_const::panic_const_div_overflow
  tail call void @_RNvNtNtCs3BrL5760FL7_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_6fc1678161ea951c50783c6757b8965c) #10
  unreachable
}

; 04_enums_niches_and_ptrtoint::read_opt_ref
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read)
define dso_local noundef i32 @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint12read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address_is_null) dereferenceable_or_null(8) %0) unnamed_addr #1 {
start:
  %.not = icmp eq ptr %0, null
  br i1 %.not, label %bb4, label %bb3

bb3:                                              ; preds = %start
  %1 = load i32, ptr %0, align 8, !noundef !1
  br label %bb4

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.0.0 = phi i32 [ %1, %bb3 ], [ -1, %start ]
  ret i32 %_0.sroa.0.0
}

; 04_enums_niches_and_ptrtoint::tag_ptr
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none)
define dso_local noundef i64 @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint7tag_ptr(ptr noundef %p, i64 noundef %tag) unnamed_addr #2 {
start:
  %_3 = ptrtoint ptr %p to i64
  %_4 = and i64 %tag, 3
  %_0 = or i64 %_4, %_3
  ret i64 %_0
}

; 04_enums_niches_and_ptrtoint::untag_ptr
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none)
define dso_local noundef ptr @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint9untag_ptr(i64 noundef %tagged) unnamed_addr #2 {
start:
  %_2 = and i64 %tagged, -4
  %_0 = inttoptr i64 %_2 to ptr
  ret ptr %_0
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #3 {
start:
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #11
; call __rustc::__rust_alloc
  %0 = tail call noundef align 8 dereferenceable_or_null(8) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 8, i64 noundef 8) #11
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit, !prof !2

bb4.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 8) #10
  unreachable

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store i64 12884901965, ptr %0, align 8
; call 04_enums_niches_and_ptrtoint::tag_ptr
  %tagged = tail call noundef i64 @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint7tag_ptr(ptr noundef nonnull %0, i64 noundef 2) #11
; call 04_enums_niches_and_ptrtoint::untag_ptr
  %ptr2 = tail call noundef ptr @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint9untag_ptr(i64 noundef %tagged) #11
; call 04_enums_niches_and_ptrtoint::read_opt_ref
  %some_v = tail call noundef i32 @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint12read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable_or_null(8) %ptr2) #11
; call 04_enums_niches_and_ptrtoint::read_opt_ref
  %none_v = tail call noundef i32 @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint12read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable_or_null(8) null) #11
; call 04_enums_niches_and_ptrtoint::checked_div
  %2 = tail call { i32, i32 } @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint11checked_div(i32 noundef 84, i32 noundef 2) #11
; call 04_enums_niches_and_ptrtoint::checked_div
  %3 = tail call { i32, i32 } @_RNvCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint11checked_div(i32 noundef 10, i32 noundef 0) #11
  %4 = extractvalue { i32, i32 } %3, 1
  %5 = extractvalue { i32, i32 } %2, 1
  %_9 = icmp eq ptr %0, %ptr2
  %same = zext i1 %_9 to i32
  %6 = trunc i64 %tagged to i32
  %recovered_tag = and i32 %6, 3
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_125af81ac88d8b2d4254bab0c6fa4f63, i32 noundef 3, i32 noundef %recovered_tag) #11
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_e6d9f61038fd23990e7d2c096d49ff53, i32 noundef 6, i32 noundef %same) #11
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_560378e2fec5a3cd7b956944922e95fe, i32 noundef 4, i32 noundef %some_v) #11
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_890cb1a408d0b866810322ffa0505985, i32 noundef 4, i32 noundef %none_v) #11
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_ad5f8ebc99ee30fb8d6947864ce258c0, i32 noundef 2, i32 noundef %5) #11
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_753aceb6ee79a10c747ccb31227ed98f, i32 noundef 3, i32 noundef %4) #11
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 8, i64 noundef 8) #11, !noalias !3
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i32 noundef 10) #11
  %_28 = add i32 %recovered_tag, %some_v
  %_0 = add i32 %_28, %5
  ret i32 %_0
}

; core::panicking::panic_const::panic_const_div_overflow
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCs3BrL5760FL7_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #3

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #5

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #6

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #7

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #8

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #9

attributes #0 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { cold noinline noreturn nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #8 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #9 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #10 = { noreturn nounwind }
attributes #11 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
!2 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!3 = !{!4, !6}
!4 = distinct !{!4, !5, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint4CellENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_: %self"}
!5 = distinct !{!5, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint4CellENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_"}
!6 = distinct !{!6, !7, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint4CellEEB1c_: %_1"}
!7 = distinct !{!7, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCs9c7uoyvtsUy_28_04_enums_niches_and_ptrtoint4CellEEB1c_"}
