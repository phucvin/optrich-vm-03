; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_a8a43196faa262f01ac6eb491055d52b = private unnamed_addr constant [10 x i8] c"mem.before", align 1, !guid !0
@alloc_4c33ebe9d402b24330711f906ea9ec11 = private unnamed_addr constant [12 x i8] c"rust.vec.ptr", align 1, !guid !1
@alloc_3113f96f44265e155b766bcc44babfc6 = private unnamed_addr constant [15 x i8] c"rust.scaled_sum", align 1, !guid !2
@alloc_941785b89f6c7c233f5dcfd0da80d0c4 = private unnamed_addr constant [9 x i8] c"mem.after", align 1, !guid !3

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 personality ptr @rust_eh_personality !guid !8 {
start:
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_a8a43196faa262f01ac6eb491055d52b, i64 noundef 10) #5
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #5
; call __rustc::__rust_alloc
  %0 = tail call noundef align 4 dereferenceable_or_null(20) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 20, i64 noundef 4) #5
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb2.i, label %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit, !prof !9

bb2.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef 4, i64 noundef 20) #6
  unreachable

_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit: ; preds = %start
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
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #5
; call __rustc::__rust_alloc
  %6 = tail call noundef align 4 dereferenceable_or_null(20) ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef 20, i64 noundef 4) #5
  %7 = icmp eq ptr %6, null
  br i1 %7, label %bb2.i1, label %bb5.i, !prof !9

bb2.i1:                                           ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc5alloc18handle_alloc_error(i64 noundef 4, i64 noundef 20) #6
  unreachable

bb5.i:                                            ; preds = %_RNvNtCseXacos5ZgoL_5alloc5boxed14box_new_uninit.exit
  store i32 1, ptr %6, align 4
  %8 = getelementptr inbounds nuw i8, ptr %6, i64 4
  store i32 2, ptr %8, align 4
  %9 = getelementptr inbounds nuw i8, ptr %6, i64 8
  store i32 3, ptr %9, align 4
  %10 = getelementptr inbounds nuw i8, ptr %6, i64 12
  store i32 4, ptr %10, align 4
  %11 = getelementptr inbounds nuw i8, ptr %6, i64 16
  store i32 5, ptr %11, align 4
  tail call void @trace_handle(ptr noundef nonnull @alloc_4c33ebe9d402b24330711f906ea9ec11, i64 noundef 12, ptr noundef nonnull %0) #5
  tail call void @scale_slice(ptr noundef nonnull %0, i64 noundef 5, i32 noundef 3) #5
  %elt.i.i = load i32, ptr %0, align 4, !alias.scope !10, !noundef !13
  %elt.i.i.1 = load i32, ptr %2, align 4, !alias.scope !10, !noundef !13
  %_4.0.i.i.i.1 = add i32 %elt.i.i.1, %elt.i.i
  %elt.i.i.2 = load i32, ptr %3, align 4, !alias.scope !10, !noundef !13
  %_4.0.i.i.i.2 = add i32 %elt.i.i.2, %_4.0.i.i.i.1
  %elt.i.i.3 = load i32, ptr %4, align 4, !alias.scope !10, !noundef !13
  %_4.0.i.i.i.3 = add i32 %elt.i.i.3, %_4.0.i.i.i.2
  %elt.i.i.4 = load i32, ptr %5, align 4, !alias.scope !10, !noundef !13
  %_4.0.i.i.i.4 = add i32 %elt.i.i.4, %_4.0.i.i.i.3
  tail call void @trace_i32(ptr noundef nonnull @alloc_3113f96f44265e155b766bcc44babfc6, i64 noundef 15, i32 noundef %_4.0.i.i.i.4) #5
  %dot = tail call noundef i32 @dot_product(ptr noundef nonnull %0, ptr noundef nonnull %6, i64 noundef 5) #5
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %6, i64 noundef 20, i64 noundef range(i64 1, -9223372036854775807) 4) #5, !noalias !14
; call __rustc::__rust_dealloc
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 20, i64 noundef range(i64 1, -9223372036854775807) 4) #5, !noalias !23
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_941785b89f6c7c233f5dcfd0da80d0c4, i64 noundef 9) #5
  ret i32 %dot
}

declare i32 @rust_eh_personality(...) unnamed_addr #1

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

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

; Function Attrs: nounwind uwtable
declare void @scale_slice(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @dot_product(ptr noundef, ptr noundef, i64 noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { "target-cpu"="generic" }
attributes #2 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { nounwind }
attributes #6 = { noreturn nounwind }

!llvm.module.flags = !{!4, !5, !6}
!llvm.ident = !{!7}

!0 = !{i64 4159111297984090041}
!1 = !{i64 3174317772830825071}
!2 = !{i64 8366317126949120840}
!3 = !{i64 2763833256793438570}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"uwtable", i32 2}
!6 = !{i32 7, !"frame-pointer", i32 1}
!7 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!8 = !{i64 -2624081020897602054}
!9 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RNCINvNtNtNtCscp9wYLKclqE_4core4iter8adapters6copied9copy_foldllNCINvXsa_NtNtB8_6traits5accumlNtB19_3Sum3sumINtB4_6CopiedINtNtNtBa_5slice4iter4IterlEEE0E0Csl8Gf1O6snxx_4main: %_3"}
!12 = distinct !{!12, !"_RNCINvNtNtNtCscp9wYLKclqE_4core4iter8adapters6copied9copy_foldllNCINvXsa_NtNtB8_6traits5accumlNtB19_3Sum3sumINtB4_6CopiedINtNtNtBa_5slice4iter4IterlEEE0E0Csl8Gf1O6snxx_4main"}
!13 = !{}
!14 = !{!15, !17, !19, !21}
!15 = distinct !{!15, !16, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!16 = distinct !{!16, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!17 = distinct !{!17, !18, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!18 = distinct !{!18, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!19 = distinct !{!19, !20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main: %_1"}
!20 = distinct !{!20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main"}
!21 = distinct !{!21, !22, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main: %_1"}
!22 = distinct !{!22, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main"}
!23 = !{!24, !26, !28, !30}
!24 = distinct !{!24, !25, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!25 = distinct !{!25, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!26 = distinct !{!26, !27, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!27 = distinct !{!27, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!28 = distinct !{!28, !29, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main: %_1"}
!29 = distinct !{!29, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main"}
!30 = distinct !{!30, !31, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main: %_1"}
!31 = distinct !{!31, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main"}
