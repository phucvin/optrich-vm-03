; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_a8a43196faa262f01ac6eb491055d52b = private unnamed_addr constant [10 x i8] c"mem.before", align 1
@alloc_4c33ebe9d402b24330711f906ea9ec11 = private unnamed_addr constant [12 x i8] c"rust.vec.ptr", align 1
@alloc_3113f96f44265e155b766bcc44babfc6 = private unnamed_addr constant [15 x i8] c"rust.scaled_sum", align 1
@alloc_941785b89f6c7c233f5dcfd0da80d0c4 = private unnamed_addr constant [9 x i8] c"mem.after", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
; call main::trace_mem_stats
  tail call void @_RNvCsapUEd6f1toS_4main15trace_mem_stats(ptr noundef nonnull @alloc_a8a43196faa262f01ac6eb491055d52b, i32 noundef 10) #9
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #9
; call __rustc::__rust_alloc
  %0 = tail call noundef align 4 dereferenceable_or_null(20) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 20, i64 noundef 4) #9
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit, !prof !1

bb4.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 4, i64 noundef 20) #10
  unreachable

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store i32 10, ptr %0, align 4
  %2 = getelementptr inbounds nuw i8, ptr %0, i64 4
  store i32 20, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i32 30, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 12
  store i32 40, ptr %4, align 4
  %5 = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i32 50, ptr %5, align 4
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #9
; call __rustc::__rust_alloc
  %6 = tail call noundef align 4 dereferenceable_or_null(20) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 20, i64 noundef 4) #9
  %7 = icmp eq ptr %6, null
  br i1 %7, label %bb4.i1, label %bb5.i, !prof !1

bb4.i1:                                           ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 4, i64 noundef 20) #10
  unreachable

bb5.i:                                            ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit
  store i32 1, ptr %6, align 4
  %8 = getelementptr inbounds nuw i8, ptr %6, i64 4
  store i32 2, ptr %8, align 4
  %9 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store i32 3, ptr %9, align 4
  %10 = getelementptr inbounds nuw i8, ptr %6, i64 12
  store i32 4, ptr %10, align 4
  %11 = getelementptr inbounds nuw i8, ptr %6, i64 16
  store i32 5, ptr %11, align 4
; call main::trace_handle
  tail call void @_RNvCsapUEd6f1toS_4main12trace_handle(ptr noundef nonnull @alloc_4c33ebe9d402b24330711f906ea9ec11, i32 noundef 12, ptr noundef nonnull %0) #9
; call main::scale_slice
  tail call void @_RNvCsapUEd6f1toS_4main11scale_slice(ptr noundef nonnull %0, i64 noundef 5, i32 noundef 3) #9
  %elt.i.i = load i32, ptr %0, align 4, !alias.scope !2, !noundef !5
  %elt.i.i.1 = load i32, ptr %2, align 4, !alias.scope !2, !noundef !5
  %_4.0.i.i.i.1 = add i32 %elt.i.i.1, %elt.i.i
  %elt.i.i.2 = load i32, ptr %3, align 4, !alias.scope !2, !noundef !5
  %_4.0.i.i.i.2 = add i32 %elt.i.i.2, %_4.0.i.i.i.1
  %elt.i.i.3 = load i32, ptr %4, align 4, !alias.scope !2, !noundef !5
  %_4.0.i.i.i.3 = add i32 %elt.i.i.3, %_4.0.i.i.i.2
  %elt.i.i.4 = load i32, ptr %5, align 4, !alias.scope !2, !noundef !5
  %_4.0.i.i.i.4 = add i32 %elt.i.i.4, %_4.0.i.i.i.3
; call main::trace_i32
  tail call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_3113f96f44265e155b766bcc44babfc6, i32 noundef 15, i32 noundef %_4.0.i.i.i.4) #9
; call main::dot_product
  %dot = tail call noundef i32 @_RNvCsapUEd6f1toS_4main11dot_product(ptr noundef nonnull %0, ptr noundef nonnull %6, i64 noundef 5) #9
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %6, i64 noundef range(i64 4, 0) 20, i64 noundef 4) #9, !noalias !6
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef range(i64 4, 0) 20, i64 noundef 4) #9, !noalias !15
; call main::trace_mem_stats
  tail call void @_RNvCsapUEd6f1toS_4main15trace_mem_stats(ptr noundef nonnull @alloc_941785b89f6c7c233f5dcfd0da80d0c4, i32 noundef 9) #9
  ret i32 %dot
}

; main::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #1

; main::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #2

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #3

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #4

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #5

; main::trace_handle
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main12trace_handle(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #6

; main::scale_slice
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main11scale_slice(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #7

; main::dot_product
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCsapUEd6f1toS_4main11dot_product(ptr noundef, ptr noundef, i64 noundef) unnamed_addr #8

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #2 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #3 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_handle" }
attributes #7 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="scale" "wasm-import-name"="scale_slice" }
attributes #8 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="scale" "wasm-import-name"="dot_product" }
attributes #9 = { nounwind }
attributes #10 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RNCINvNtNtNtCs3BrL5760FL7_4core4iter8adapters6copied9copy_foldllNCINvXsa_NtNtB8_6traits5accumlNtB19_3Sum3sumINtB4_6CopiedINtNtNtBa_5slice4iter4IterlEEE0E0CsapUEd6f1toS_4main: %_3"}
!4 = distinct !{!4, !"_RNCINvNtNtNtCs3BrL5760FL7_4core4iter8adapters6copied9copy_foldllNCINvXsa_NtNtB8_6traits5accumlNtB19_3Sum3sumINtB4_6CopiedINtNtNtBa_5slice4iter4IterlEEE0E0CsapUEd6f1toS_4main"}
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
!15 = !{!16, !18, !20, !22}
!16 = distinct !{!16, !17, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!17 = distinct !{!17, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!18 = distinct !{!18, !19, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!19 = distinct !{!19, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVeclENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!20 = distinct !{!20, !21, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVeclEECsapUEd6f1toS_4main: %_1"}
!21 = distinct !{!21, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVeclEECsapUEd6f1toS_4main"}
!22 = distinct !{!22, !23, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VeclEECsapUEd6f1toS_4main: %_1"}
!23 = distinct !{!23, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VeclEECsapUEd6f1toS_4main"}
