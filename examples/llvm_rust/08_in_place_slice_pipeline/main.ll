; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_eb42bb155e522775dbe309aa775d10d8 = private unnamed_addr constant [12 x i8] c"producer_buf", align 1
@alloc_dd3ee3922e9285d39b00560adbf9c1bf = private unnamed_addr constant [3 x i8] c"sum", align 1
@alloc_d45056b07a161b34063088d19b2fbf6a = private unnamed_addr constant [6 x i8] c"digest", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #7
; call __rustc::__rust_alloc
  %0 = tail call noundef align 4 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 4) #7
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb4.i, label %bb5.i, !prof !1

bb4.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 4, i64 noundef 16) #8
  unreachable

bb5.i:                                            ; preds = %start
  store i32 1, ptr %0, align 4
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 4
  store i32 2, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i32 3, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 12
  store i32 4, ptr %4, align 4
; call optrich_host::ffi::trace_handle
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi12trace_handle(ptr noundef nonnull @alloc_eb42bb155e522775dbe309aa775d10d8, i32 noundef 12, ptr noundef nonnull %0) #7
; call transform::normalize_and_scale
  tail call void @_RNvCsgUkpz4MZD3h_9transform19normalize_and_scale(ptr noalias nofree noundef nonnull align 4 %0, i64 noundef 4, i32 noundef 10, i32 noundef 2) #7
; call checksum::hash_slice
  %digest = tail call noundef i32 @_RNvCs9e2qVDeCgZ8_8checksum10hash_slice(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) %0, i64 noundef 4) #7
  %_4.i.i = load i32, ptr %0, align 4, !alias.scope !2, !noundef !5
  %_4.i.i.1 = load i32, ptr %2, align 4, !alias.scope !2, !noundef !5
  %_5.0.i.i.1 = add i32 %_4.i.i.1, %_4.i.i
  %_4.i.i.2 = load i32, ptr %3, align 4, !alias.scope !2, !noundef !5
  %_5.0.i.i.2 = add i32 %_4.i.i.2, %_5.0.i.i.1
  %_4.i.i.3 = load i32, ptr %4, align 4, !alias.scope !2, !noundef !5
  %_5.0.i.i.3 = add i32 %_4.i.i.3, %_5.0.i.i.2
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_dd3ee3922e9285d39b00560adbf9c1bf, i32 noundef 3, i32 noundef %_5.0.i.i.3) #7
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_d45056b07a161b34063088d19b2fbf6a, i32 noundef 6, i32 noundef %digest) #7
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef range(i64 4, 0) 16, i64 noundef 4) #7, !noalias !6
  ret i32 %_5.0.i.i.3
}

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #1

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #2

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #3

; optrich_host::ffi::trace_handle
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi12trace_handle(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #4

; transform::normalize_and_scale
; Function Attrs: noinline nounwind
declare dso_local void @_RNvCsgUkpz4MZD3h_9transform19normalize_and_scale(ptr noalias nofree noundef nonnull align 4, i64 noundef range(i64 0, 2305843009213693952), i32 noundef, i32 noundef) unnamed_addr #5

; checksum::hash_slice
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvCs9e2qVDeCgZ8_8checksum10hash_slice(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance), i64 noundef range(i64 0, 2305843009213693952)) unnamed_addr #5

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #6

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_handle" }
attributes #5 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #7 = { nounwind }
attributes #8 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RNCINvXsc_NtNtNtCs3BrL5760FL7_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0CsapUEd6f1toS_4main: %b"}
!4 = distinct !{!4, !"_RNCINvXsc_NtNtNtCs3BrL5760FL7_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0CsapUEd6f1toS_4main"}
!5 = !{}
!6 = !{!7, !9, !11, !13}
!7 = distinct !{!7, !8, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!8 = distinct !{!8, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!9 = distinct !{!9, !10, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!10 = distinct !{!10, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!11 = distinct !{!11, !12, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVeclEECsapUEd6f1toS_4main: %_1"}
!12 = distinct !{!12, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVeclEECsapUEd6f1toS_4main"}
!13 = distinct !{!13, !14, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VeclEECsapUEd6f1toS_4main: %_1"}
!14 = distinct !{!14, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VeclEECsapUEd6f1toS_4main"}
