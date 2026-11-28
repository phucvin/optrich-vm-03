; ModuleID = '04_enums_niches_and_ptrtoint.b893b9485890e22b-cgu.0'
source_filename = "04_enums_niches_and_ptrtoint.b893b9485890e22b-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_861a4644224d38473dffb2b66d8b6c62 = private unnamed_addr constant [51 x i8] c"examples/llvm_rust/04_enums_niches_and_ptrtoint.rs\00", align 1, !guid !0
@alloc_6fc1678161ea951c50783c6757b8965c = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_861a4644224d38473dffb2b66d8b6c62, [16 x i8] c"2\00\00\00\00\00\00\00$\00\00\00&\00\00\00" }>, align 8, !guid !1
@alloc_125af81ac88d8b2d4254bab0c6fa4f63 = private unnamed_addr constant [3 x i8] c"tag", align 1, !guid !2
@alloc_e6d9f61038fd23990e7d2c096d49ff53 = private unnamed_addr constant [6 x i8] c"ptr_eq", align 1, !guid !3
@alloc_560378e2fec5a3cd7b956944922e95fe = private unnamed_addr constant [4 x i8] c"some", align 1, !guid !4
@alloc_890cb1a408d0b866810322ffa0505985 = private unnamed_addr constant [4 x i8] c"none", align 1, !guid !5
@alloc_ad5f8ebc99ee30fb8d6947864ce258c0 = private unnamed_addr constant [2 x i8] c"ok", align 1, !guid !6
@alloc_753aceb6ee79a10c747ccb31227ed98f = private unnamed_addr constant [3 x i8] c"err", align 1, !guid !7
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !8

; 04_enums_niches_and_ptrtoint::checked_div
; Function Attrs: noinline nounwind uwtable
define { i32, i32 } @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint11checked_div(i32 noundef %a, i32 noundef %b) unnamed_addr #0 !guid !13 {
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
  tail call void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_6fc1678161ea951c50783c6757b8965c) #9
  unreachable
}

; 04_enums_niches_and_ptrtoint::read_opt_ref
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define noundef i32 @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint12read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address_is_null) dereferenceable_or_null(8) %0) unnamed_addr #1 !guid !14 {
start:
  %.not = icmp eq ptr %0, null
  br i1 %.not, label %bb4, label %bb3

bb3:                                              ; preds = %start
  %1 = load i32, ptr %0, align 8, !noundef !15
  br label %bb4

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.0.0 = phi i32 [ %1, %bb3 ], [ -1, %start ]
  ret i32 %_0.sroa.0.0
}

; 04_enums_niches_and_ptrtoint::tag_ptr
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef i64 @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint7tag_ptr(ptr noundef %p, i64 noundef %tag) unnamed_addr #2 !guid !16 {
start:
  %_3 = ptrtoint ptr %p to i64
  %_4 = and i64 %tag, 3
  %_0 = or i64 %_4, %_3
  ret i64 %_0
}

; 04_enums_niches_and_ptrtoint::untag_ptr
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef ptr @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint9untag_ptr(i64 noundef %tagged) unnamed_addr #2 !guid !17 {
start:
  %_2 = and i64 %tagged, -4
  %_0 = inttoptr i64 %_2 to ptr
  ret ptr %_0
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #3 personality ptr @rust_eh_personality !guid !18 {
start:
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #10
; call __rustc::__rust_alloc
  %0 = tail call noundef align 8 dereferenceable_or_null(8) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 8, i64 noundef 8) #10
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit, !prof !19

bb2.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 8) #9
  unreachable

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store i64 12884901965, ptr %0, align 8
; call 04_enums_niches_and_ptrtoint::tag_ptr
  %tagged = tail call noundef i64 @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint7tag_ptr(ptr noundef nonnull %0, i64 noundef 2) #10
; call 04_enums_niches_and_ptrtoint::untag_ptr
  %ptr2 = tail call noundef ptr @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint9untag_ptr(i64 noundef %tagged) #10
; call 04_enums_niches_and_ptrtoint::read_opt_ref
  %some_v = tail call noundef i32 @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint12read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable_or_null(8) %ptr2) #10
; call 04_enums_niches_and_ptrtoint::read_opt_ref
  %none_v = tail call noundef i32 @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint12read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable_or_null(8) null) #10
; call 04_enums_niches_and_ptrtoint::checked_div
  %2 = tail call { i32, i32 } @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint11checked_div(i32 noundef 84, i32 noundef 2) #10
; call 04_enums_niches_and_ptrtoint::checked_div
  %3 = tail call { i32, i32 } @_RNvCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint11checked_div(i32 noundef 10, i32 noundef 0) #10
  %4 = extractvalue { i32, i32 } %3, 1
  %5 = extractvalue { i32, i32 } %2, 1
  %_9 = icmp eq ptr %ptr2, %0
  %same = zext i1 %_9 to i32
  %6 = trunc i64 %tagged to i32
  %recovered_tag = and i32 %6, 3
  tail call void @trace_i32(ptr noundef nonnull @alloc_125af81ac88d8b2d4254bab0c6fa4f63, i64 noundef 3, i32 noundef %recovered_tag) #10
  tail call void @trace_i32(ptr noundef nonnull @alloc_e6d9f61038fd23990e7d2c096d49ff53, i64 noundef 6, i32 noundef %same) #10
  tail call void @trace_i32(ptr noundef nonnull @alloc_560378e2fec5a3cd7b956944922e95fe, i64 noundef 4, i32 noundef %some_v) #10
  tail call void @trace_i32(ptr noundef nonnull @alloc_890cb1a408d0b866810322ffa0505985, i64 noundef 4, i32 noundef %none_v) #10
  tail call void @trace_i32(ptr noundef nonnull @alloc_ad5f8ebc99ee30fb8d6947864ce258c0, i64 noundef 2, i32 noundef %5) #10
  tail call void @trace_i32(ptr noundef nonnull @alloc_753aceb6ee79a10c747ccb31227ed98f, i64 noundef 3, i32 noundef %4) #10
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 8, i64 noundef 8) #10, !noalias !20
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #10
  %_28 = add i32 %recovered_tag, %some_v
  %_0 = add i32 %_28, %5
  ret i32 %_0
}

; core::panicking::panic_const::panic_const_div_overflow
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

declare i32 @rust_eh_personality(...) unnamed_addr #5

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #3

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #6

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #7

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #8

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #3

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { "target-cpu"="generic" }
attributes #6 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #7 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #8 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #9 = { noreturn nounwind }
attributes #10 = { nounwind }

!llvm.module.flags = !{!9, !10, !11}
!llvm.ident = !{!12}

!0 = !{i64 -6117009739540152496}
!1 = !{i64 -8125742956957674118}
!2 = !{i64 3017329714513178002}
!3 = !{i64 6564997704506312878}
!4 = !{i64 5122485909199155540}
!5 = !{i64 -8387331970360999027}
!6 = !{i64 -6012196107111219535}
!7 = !{i64 2520155580400738881}
!8 = !{i64 1560668592663074013}
!9 = !{i32 8, !"PIC Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 1}
!12 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!13 = !{i64 884391641178608502}
!14 = !{i64 -8186492691369844050}
!15 = !{}
!16 = !{i64 -8322122489656546883}
!17 = !{i64 -3144041901626135656}
!18 = !{i64 -2624081020897602054}
!19 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!20 = !{!21, !23}
!21 = distinct !{!21, !22, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint4CellENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_: %self"}
!22 = distinct !{!22, !"_RNvXs8_NtCseXacos5ZgoL_5alloc5boxedINtB5_3BoxNtCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint4CellENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBJ_"}
!23 = distinct !{!23, !24, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint4CellEEB1c_: %_1"}
!24 = distinct !{!24, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc5boxed3BoxNtCsfQuXfss3e2d_28_04_enums_niches_and_ptrtoint4CellEEB1c_"}
