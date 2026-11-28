; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@vtable.0 = private unnamed_addr constant <{ [24 x i8], ptr, ptr }> <{ [24 x i8] c"\00\00\00\00\00\00\00\00\10\00\00\00\00\00\00\00\08\00\00\00\00\00\00\00", ptr @_RNSNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1i_EE9call_once6vtableB8_, ptr @_RNCNvCsl8Gf1O6snxx_4main4main0B3_ }>, align 8, !guid !0
@alloc_5a4bcc30dd1b484cc338f1eefec17364 = private unnamed_addr constant [9 x i8] c"first_val", align 1, !guid !1
@alloc_166053f150c11ea30f45cc8cd468fe20 = private unnamed_addr constant [8 x i8] c"last_key", align 1, !guid !2
@alloc_236883c7abe42cf9260e2f2a3ce7c47f = private unnamed_addr constant [11 x i8] c"comparisons", align 1, !guid !3

; main::main::{closure#0}
; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal noundef i32 @_RNCNvCsl8Gf1O6snxx_4main4main0B3_(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(16) %_1, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %a, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %b) unnamed_addr #0 !guid !8 {
start:
  %_14 = load ptr, ptr %_1, align 8, !nonnull !9, !align !10, !noundef !9
  %0 = load i32, ptr %_14, align 4, !noundef !9
  %1 = add i32 %0, 1
  store i32 %1, ptr %_14, align 4
  %_6 = load i32, ptr %a, align 4, !noundef !9
  %2 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %_16 = load ptr, ptr %2, align 8, !nonnull !9, !align !10, !noundef !9
  %_7 = load i32, ptr %_16, align 4, !noundef !9
  %3 = getelementptr inbounds nuw i8, ptr %a, i64 4
  %_8 = load i32, ptr %3, align 4, !noundef !9
  %_11 = load i32, ptr %b, align 4, !noundef !9
  %4 = getelementptr inbounds nuw i8, ptr %b, i64 4
  %_13 = load i32, ptr %4, align 4, !noundef !9
  %reass.add = sub i32 %_6, %_11
  %reass.mul = mul i32 %reass.add, %_7
  %_4 = sub i32 %_8, %_13
  %_0 = add i32 %_4, %reass.mul
  ret i32 %_0
}

; <main::main::{closure#0} as core::ops::function::FnOnce<(&sorter::Record, &sorter::Record)>>::call_once::{shim:vtable#0}
; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, target_mem: none) uwtable
define internal noundef i32 @_RNSNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1i_EE9call_once6vtableB8_(ptr nofree noundef readonly captures(none) %_1, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %0, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(8) %1) unnamed_addr #1 !guid !11 {
start:
  %2 = load ptr, ptr %_1, align 8, !nonnull !9, !align !10, !noundef !9
  %3 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %4 = load ptr, ptr %3, align 8, !nonnull !9, !align !10, !noundef !9
  tail call void @llvm.experimental.noalias.scope.decl(metadata !12)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !15)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !17)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !19)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !21)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !24)
  %5 = load i32, ptr %2, align 4, !alias.scope !12, !noalias !26, !noundef !9
  %6 = add i32 %5, 1
  store i32 %6, ptr %2, align 4, !alias.scope !12, !noalias !26
  %_6.i.i = load i32, ptr %0, align 4, !alias.scope !28, !noalias !29, !noundef !9
  %_7.i.i = load i32, ptr %4, align 4, !alias.scope !15, !noalias !30, !noundef !9
  %7 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %_8.i.i = load i32, ptr %7, align 4, !alias.scope !28, !noalias !29, !noundef !9
  %_11.i.i = load i32, ptr %1, align 4, !alias.scope !31, !noalias !32, !noundef !9
  %8 = getelementptr inbounds nuw i8, ptr %1, i64 4
  %_13.i.i = load i32, ptr %8, align 4, !alias.scope !31, !noalias !32, !noundef !9
  %reass.add.i.i = sub i32 %_6.i.i, %_11.i.i
  %reass.mul.i.i = mul i32 %reass.add.i.i, %_7.i.i
  %_4.i.i = sub i32 %_8.i.i, %_13.i.i
  %_0.i.i = add i32 %_4.i.i, %reass.mul.i.i
  ret i32 %_0.i.i
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #2 !guid !33 {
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
  call void @_RNvCs2RUVRxRrBA0_6sorter18insertion_sort_dyn(ptr noalias nofree noundef nonnull align 4 %recs, i64 noundef 4, ptr noundef nonnull %_9, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40) @vtable.0) #6
  call void @llvm.lifetime.end.p0(ptr nonnull %_9)
  %_13 = load i32, ptr %0, align 4, !noundef !9
  call void @trace_i32(ptr noundef nonnull @alloc_5a4bcc30dd1b484cc338f1eefec17364, i64 noundef 9, i32 noundef %_13) #6
  %_15 = load i32, ptr %5, align 4, !noundef !9
  call void @trace_i32(ptr noundef nonnull @alloc_166053f150c11ea30f45cc8cd468fe20, i64 noundef 8, i32 noundef %_15) #6
  %_17 = load i32, ptr %comparisons, align 4, !noundef !9
  call void @trace_i32(ptr noundef nonnull @alloc_236883c7abe42cf9260e2f2a3ce7c47f, i64 noundef 11, i32 noundef %_17) #6
  %_20 = load i32, ptr %0, align 4, !noundef !9
  %_19 = mul i32 %_20, 100
  %_22 = load i32, ptr %5, align 4, !noundef !9
  %_21 = mul i32 %_22, 10
  %_18 = add i32 %_21, %_19
  %_23 = load i32, ptr %comparisons, align 4, !noundef !9
  %_0 = add i32 %_18, %_23
  call void @llvm.lifetime.end.p0(ptr nonnull %comparisons)
  call void @llvm.lifetime.end.p0(ptr nonnull %weight)
  call void @llvm.lifetime.end.p0(ptr nonnull %recs)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; sorter::insertion_sort_dyn
; Function Attrs: noinline nounwind uwtable
declare void @_RNvCs2RUVRxRrBA0_6sorter18insertion_sort_dyn(ptr noalias nofree noundef nonnull align 4, i64 noundef range(i64 0, 1152921504606846976), ptr noundef nonnull, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40)) unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #5

attributes #0 = { inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { inlinehint mustprogress nofree norecurse nosync nounwind willreturn memory(readwrite, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #6 = { nounwind }

!llvm.module.flags = !{!4, !5, !6}
!llvm.ident = !{!7}

!0 = !{i64 528911219060405811}
!1 = !{i64 5023417250202140480}
!2 = !{i64 1896999913638766103}
!3 = !{i64 -853498838591249800}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"uwtable", i32 2}
!6 = !{i32 7, !"frame-pointer", i32 1}
!7 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!8 = !{i64 -5480150559985085665}
!9 = !{}
!10 = !{i64 4}
!11 = !{i64 1781888816349910157}
!12 = !{!13}
!13 = distinct !{!13, !14, !"_RNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1g_EE9call_onceB6_: argument 0"}
!14 = distinct !{!14, !"_RNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1g_EE9call_onceB6_"}
!15 = !{!16}
!16 = distinct !{!16, !14, !"_RNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1g_EE9call_onceB6_: argument 1"}
!17 = !{!18}
!18 = distinct !{!18, !14, !"_RNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1g_EE9call_onceB6_: argument 2"}
!19 = !{!20}
!20 = distinct !{!20, !14, !"_RNvYNCNvCsl8Gf1O6snxx_4main4main0INtNtNtCscp9wYLKclqE_4core3ops8function6FnOnceTRNtCs2RUVRxRrBA0_6sorter6RecordB1g_EE9call_onceB6_: argument 3"}
!21 = !{!22}
!22 = distinct !{!22, !23, !"_RNCNvCsl8Gf1O6snxx_4main4main0B3_: %a"}
!23 = distinct !{!23, !"_RNCNvCsl8Gf1O6snxx_4main4main0B3_"}
!24 = !{!25}
!25 = distinct !{!25, !23, !"_RNCNvCsl8Gf1O6snxx_4main4main0B3_: %b"}
!26 = !{!27, !22, !25, !16, !18, !20}
!27 = distinct !{!27, !23, !"_RNCNvCsl8Gf1O6snxx_4main4main0B3_: %_1"}
!28 = !{!22, !18}
!29 = !{!27, !25, !13, !16, !20}
!30 = !{!27, !22, !25, !13, !18, !20}
!31 = !{!25, !20}
!32 = !{!27, !22, !13, !16, !18}
!33 = !{i64 -2624081020897602054}
