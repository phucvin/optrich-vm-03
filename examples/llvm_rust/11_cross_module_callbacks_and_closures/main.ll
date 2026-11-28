; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@vtable.0 = private unnamed_addr constant <{ [24 x i8], ptr, ptr }> <{ [24 x i8] c"\00\00\00\00\00\00\00\00\10\00\00\00\00\00\00\00\08\00\00\00\00\00\00\00", ptr @_RNSNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1i_EE9call_once6vtableB8_, ptr @_RNCNvCsapUEd6f1toS_4main4main0B3_ }>, align 8
@alloc_5a4bcc30dd1b484cc338f1eefec17364 = private unnamed_addr constant [9 x i8] c"first_val", align 1
@alloc_166053f150c11ea30f45cc8cd468fe20 = private unnamed_addr constant [8 x i8] c"last_key", align 1
@alloc_236883c7abe42cf9260e2f2a3ce7c47f = private unnamed_addr constant [11 x i8] c"comparisons", align 1

; main::main::{closure#0}
; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none, target_mem: none)
define internal noundef i32 @_RNCNvCsapUEd6f1toS_4main4main0B3_(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(16) %_1, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %a, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %b) unnamed_addr #0 {
start:
  %_14 = load ptr, ptr %_1, align 8, !nonnull !1, !align !2, !noundef !1
  %0 = load i32, ptr %_14, align 4, !noundef !1
  %1 = add i32 %0, 1
  store i32 %1, ptr %_14, align 4
  %_6 = load i32, ptr %a, align 4, !noundef !1
  %2 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %_16 = load ptr, ptr %2, align 8, !nonnull !1, !align !2, !noundef !1
  %_7 = load i32, ptr %_16, align 4, !noundef !1
  %3 = getelementptr inbounds nuw i8, ptr %a, i64 4
  %_8 = load i32, ptr %3, align 4, !noundef !1
  %_11 = load i32, ptr %b, align 4, !noundef !1
  %4 = getelementptr inbounds nuw i8, ptr %b, i64 4
  %_13 = load i32, ptr %4, align 4, !noundef !1
  %reass.add = sub i32 %_6, %_11
  %reass.mul = mul i32 %reass.add, %_7
  %_4 = sub i32 %_8, %_13
  %_0 = add i32 %_4, %reass.mul
  ret i32 %_0
}

; <main::main::{closure#0} as core::ops::function::FnOnce<(&sorter::Record, &sorter::Record)>>::call_once::{shim:vtable#0}
; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, target_mem: none)
define internal noundef i32 @_RNSNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1i_EE9call_once6vtableB8_(ptr nofree noundef readonly captures(none) %_1, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %0, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %1) unnamed_addr #1 {
start:
  %2 = load ptr, ptr %_1, align 8, !nonnull !1, !align !2, !noundef !1
  %3 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %4 = load ptr, ptr %3, align 8, !nonnull !1, !align !2, !noundef !1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !3)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !6)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !8)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !10)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !12)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !15)
  %5 = load i32, ptr %2, align 4, !alias.scope !3, !noalias !17, !noundef !1
  %6 = add i32 %5, 1
  store i32 %6, ptr %2, align 4, !alias.scope !3, !noalias !17
  %_6.i.i = load i32, ptr %0, align 4, !alias.scope !19, !noalias !20, !noundef !1
  %_7.i.i = load i32, ptr %4, align 4, !alias.scope !6, !noalias !21, !noundef !1
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %_8.i.i = load i32, ptr %7, align 4, !alias.scope !19, !noalias !20, !noundef !1
  %_11.i.i = load i32, ptr %1, align 4, !alias.scope !22, !noalias !23, !noundef !1
  %8 = getelementptr inbounds nuw i8, ptr %1, i64 4
  %_13.i.i = load i32, ptr %8, align 4, !alias.scope !22, !noalias !23, !noundef !1
  %reass.add.i.i = sub i32 %_6.i.i, %_11.i.i
  %reass.mul.i.i = mul i32 %reass.add.i.i, %_7.i.i
  %_4.i.i = sub i32 %_8.i.i, %_13.i.i
  %_0.i.i = add i32 %_4.i.i, %reass.mul.i.i
  ret i32 %_0.i.i
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #2 {
start:
  %_9 = alloca [16 x i8], align 8
  %comparisons = alloca [4 x i8], align 4
  %weight = alloca [4 x i8], align 4
  %recs = alloca [32 x i8], align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %recs)
  store i32 3, ptr %recs, align 4
  %0 = getelementptr inbounds nuw i8, ptr %recs, i64 4
  store i32 1, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %recs, i64 8
  store i32 1, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %recs, i64 12
  store i32 9, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %recs, i64 16
  store i32 2, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %recs, i64 20
  store i32 5, ptr %4, align 4
  %5 = getelementptr inbounds nuw i8, ptr %recs, i64 24
  store i32 1, ptr %5, align 4
  %6 = getelementptr inbounds nuw i8, ptr %recs, i64 28
  store i32 2, ptr %6, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %weight)
  store i32 10, ptr %weight, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %comparisons)
  store i32 0, ptr %comparisons, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %_9)
  store ptr %comparisons, ptr %_9, align 8
  %7 = getelementptr inbounds nuw i8, ptr %_9, i64 8
  store ptr %weight, ptr %7, align 8
; call sorter::insertion_sort_dyn
  call void @_RNvCsgHf6ioVXYCN_6sorter18insertion_sort_dyn(ptr noalias nofree noundef nonnull align 4 %recs, i64 noundef 4, ptr noundef nonnull %_9, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40) @vtable.0) #7
  call void @llvm.lifetime.end.p0(ptr nonnull %_9)
  %_13 = load i32, ptr %0, align 4, !noundef !1
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_5a4bcc30dd1b484cc338f1eefec17364, i32 noundef 9, i32 noundef %_13) #7
  %_15 = load i32, ptr %5, align 4, !noundef !1
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_166053f150c11ea30f45cc8cd468fe20, i32 noundef 8, i32 noundef %_15) #7
  %_17 = load i32, ptr %comparisons, align 4, !noundef !1
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_236883c7abe42cf9260e2f2a3ce7c47f, i32 noundef 11, i32 noundef %_17) #7
  %_20 = load i32, ptr %0, align 4, !noundef !1
  %_19 = mul i32 %_20, 100
  %_22 = load i32, ptr %5, align 4, !noundef !1
  %_21 = mul i32 %_22, 10
  %_18 = add i32 %_21, %_19
  %_23 = load i32, ptr %comparisons, align 4, !noundef !1
  %_0 = add i32 %_18, %_23
  call void @llvm.lifetime.end.p0(ptr nonnull %comparisons)
  call void @llvm.lifetime.end.p0(ptr nonnull %weight)
  call void @llvm.lifetime.end.p0(ptr nonnull %recs)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; sorter::insertion_sort_dyn
; Function Attrs: noinline nounwind
declare dso_local void @_RNvCsgHf6ioVXYCN_6sorter18insertion_sort_dyn(ptr noalias nofree noundef nonnull align 4, i64 noundef range(i64 0, 1152921504606846976), ptr noundef nonnull, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40)) unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #6

attributes #0 = { inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none, target_mem: none) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, target_mem: none) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #7 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
!2 = !{i64 4}
!3 = !{!4}
!4 = distinct !{!4, !5, !"_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1g_EE9call_onceB6_: argument 0"}
!5 = distinct !{!5, !"_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1g_EE9call_onceB6_"}
!6 = !{!7}
!7 = distinct !{!7, !5, !"_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1g_EE9call_onceB6_: argument 1"}
!8 = !{!9}
!9 = distinct !{!9, !5, !"_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1g_EE9call_onceB6_: argument 2"}
!10 = !{!11}
!11 = distinct !{!11, !5, !"_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceTRNtCsgHf6ioVXYCN_6sorter6RecordB1g_EE9call_onceB6_: argument 3"}
!12 = !{!13}
!13 = distinct !{!13, !14, !"_RNCNvCsapUEd6f1toS_4main4main0B3_: %a"}
!14 = distinct !{!14, !"_RNCNvCsapUEd6f1toS_4main4main0B3_"}
!15 = !{!16}
!16 = distinct !{!16, !14, !"_RNCNvCsapUEd6f1toS_4main4main0B3_: %b"}
!17 = !{!18, !13, !16, !7, !9, !11}
!18 = distinct !{!18, !14, !"_RNCNvCsapUEd6f1toS_4main4main0B3_: %_1"}
!19 = !{!13, !9}
!20 = !{!18, !16, !4, !7, !11}
!21 = !{!18, !13, !16, !4, !9, !11}
!22 = !{!16, !11}
!23 = !{!18, !13, !4, !7, !9}
