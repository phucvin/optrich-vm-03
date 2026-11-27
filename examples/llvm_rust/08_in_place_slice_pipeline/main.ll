; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_eb42bb155e522775dbe309aa775d10d8 = private unnamed_addr constant [12 x i8] c"producer_buf", align 1, !guid !0
@alloc_dd3ee3922e9285d39b00560adbf9c1bf = private unnamed_addr constant [3 x i8] c"sum", align 1, !guid !1
@alloc_d45056b07a161b34063088d19b2fbf6a = private unnamed_addr constant [6 x i8] c"digest", align 1, !guid !2

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 personality ptr @rust_eh_personality !guid !7 {
start:
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #6
; call __rustc::__rust_alloc
  %0 = tail call noundef align 4 dereferenceable_or_null(16) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 4) #6
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb2.i, label %bb5.i, !prof !8

bb2.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef 4, i64 noundef 16) #7
  unreachable

bb5.i:                                            ; preds = %start
  store i32 1, ptr %0, align 4
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 4
  store i32 2, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i32 3, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 12
  store i32 4, ptr %4, align 4
  tail call void @trace_handle(ptr noundef nonnull @alloc_eb42bb155e522775dbe309aa775d10d8, i64 noundef 12, ptr noundef nonnull %0) #6
; call transform::normalize_and_scale
  tail call void @_RNvCsa8GSJe5yY59_9transform19normalize_and_scale(ptr noalias nofree noundef nonnull align 4 %0, i64 noundef 4, i32 noundef 10, i32 noundef 2) #6
; call checksum::hash_slice
  %digest = tail call noundef i32 @_RNvCskswR8SsoY6l_8checksum10hash_slice(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) %0, i64 noundef 4) #6
  %other.i.i = load i32, ptr %0, align 4, !alias.scope !9, !noundef !12
  %other.i.i.1 = load i32, ptr %2, align 4, !alias.scope !9, !noundef !12
  %_5.0.i.i.1 = add i32 %other.i.i.1, %other.i.i
  %other.i.i.2 = load i32, ptr %3, align 4, !alias.scope !9, !noundef !12
  %_5.0.i.i.2 = add i32 %other.i.i.2, %_5.0.i.i.1
  %other.i.i.3 = load i32, ptr %4, align 4, !alias.scope !9, !noundef !12
  %_5.0.i.i.3 = add i32 %other.i.i.3, %_5.0.i.i.2
  tail call void @trace_i32(ptr noundef nonnull @alloc_dd3ee3922e9285d39b00560adbf9c1bf, i64 noundef 3, i32 noundef %_5.0.i.i.3) #6
  tail call void @trace_i32(ptr noundef nonnull @alloc_d45056b07a161b34063088d19b2fbf6a, i64 noundef 6, i32 noundef %digest) #6
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 16, i64 noundef range(i64 1, -9223372036854775807) 4) #6, !noalias !13
  ret i32 %_5.0.i.i.3
}

declare i32 @rust_eh_personality(...) unnamed_addr #1

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #2

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #3

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #4

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

; transform::normalize_and_scale
; Function Attrs: noinline nounwind uwtable
declare void @_RNvCsa8GSJe5yY59_9transform19normalize_and_scale(ptr noalias nofree noundef nonnull align 4, i64 noundef range(i64 0, 2305843009213693952), i32 noundef, i32 noundef) unnamed_addr #5

; checksum::hash_slice
; Function Attrs: noinline nounwind uwtable
declare noundef i32 @_RNvCskswR8SsoY6l_8checksum10hash_slice(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance), i64 noundef range(i64 0, 2305843009213693952)) unnamed_addr #5

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { "target-cpu"="generic" }
attributes #2 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #6 = { nounwind }
attributes #7 = { noreturn nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 -412965088342525052}
!1 = !{i64 -4180473856247103784}
!2 = !{i64 -7527001280839275023}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 -2624081020897602054}
!8 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!9 = !{!10}
!10 = distinct !{!10, !11, !"_RNCINvXsc_NtNtNtCscp9wYLKclqE_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Csl8Gf1O6snxx_4main: %b"}
!11 = distinct !{!11, !"_RNCINvXsc_NtNtNtCscp9wYLKclqE_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Csl8Gf1O6snxx_4main"}
!12 = !{}
!13 = !{!14, !16, !18, !20}
!14 = distinct !{!14, !15, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!15 = distinct !{!15, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!16 = distinct !{!16, !17, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!17 = distinct !{!17, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!18 = distinct !{!18, !19, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main: %_1"}
!19 = distinct !{!19, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main"}
!20 = distinct !{!20, !21, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main: %_1"}
!21 = distinct !{!21, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main"}
