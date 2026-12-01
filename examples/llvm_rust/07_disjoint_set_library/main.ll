; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_05c169b89fdc8e7a56d01ab7a1ceaaad = private unnamed_addr constant [6 x i8] c"merged", align 1
@alloc_cd881d37be0a6f926aef82c8a72940a1 = private unnamed_addr constant [10 x i8] c"components", align 1
@alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c = private unnamed_addr constant [8 x i8] c"same_0_2", align 1
@alloc_8c3f3bf869f4e6981e9f1f1491fc0b58 = private unnamed_addr constant [8 x i8] c"same_3_7", align 1
@alloc_31061329f090c30a8cf28fa05dea7763 = private unnamed_addr constant [8 x i8] c"same_0_7", align 1
@alloc_1b2f10f69ce73648616295f18da675ee = private unnamed_addr constant [10 x i8] c"after_drop", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %edges = alloca [56 x i8], align 4
  %d = alloca [28 x i8], align 4
; call host::ffi::trace_mem_stats
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %d)
; call <dsu::Dsu>::new
  call void @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu3new(ptr noalias nofree noundef nonnull sret([28 x i8]) align 4 captures(none) dereferenceable(28) %d, i32 noundef 8) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %edges)
  store i32 0, ptr %edges, align 4
  %0 = getelementptr inbounds nuw i8, ptr %edges, i32 4
  store i32 1, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %edges, i32 8
  store i32 1, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %edges, i32 12
  store i32 2, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %edges, i32 16
  store i32 2, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %edges, i32 20
  store i32 0, ptr %4, align 4
  %5 = getelementptr inbounds nuw i8, ptr %edges, i32 24
  store i32 3, ptr %5, align 4
  %6 = getelementptr inbounds nuw i8, ptr %edges, i32 28
  store i32 4, ptr %6, align 4
  %7 = getelementptr inbounds nuw i8, ptr %edges, i32 32
  store i32 5, ptr %7, align 4
  %8 = getelementptr inbounds nuw i8, ptr %edges, i32 36
  store i32 6, ptr %8, align 4
  %9 = getelementptr inbounds nuw i8, ptr %edges, i32 40
  store i32 6, ptr %9, align 4
  %10 = getelementptr inbounds nuw i8, ptr %edges, i32 44
  store i32 7, ptr %10, align 4
  %11 = getelementptr inbounds nuw i8, ptr %edges, i32 48
  store i32 4, ptr %11, align 4
  %12 = getelementptr inbounds nuw i8, ptr %edges, i32 52
  store i32 5, ptr %12, align 4
; call <dsu::Dsu>::union_batch
  %merged = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu11union_batch(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) %edges, i32 noundef 7) #7
; call <dsu::Dsu>::components
  %comps = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu10components(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable(28) %d) #7
; call <dsu::Dsu>::find
  %_12 = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, i32 noundef 0) #7
; call <dsu::Dsu>::find
  %_14 = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, i32 noundef 2) #7
  %_11 = icmp eq i32 %_12, %_14
  %same_0_2 = zext i1 %_11 to i32
; call <dsu::Dsu>::find
  %_18 = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, i32 noundef 3) #7
; call <dsu::Dsu>::find
  %_20 = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, i32 noundef 7) #7
  %_17 = icmp eq i32 %_18, %_20
  %same_3_7 = zext i1 %_17 to i32
; call <dsu::Dsu>::find
  %_24 = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, i32 noundef 0) #7
; call <dsu::Dsu>::find
  %_26 = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 4 dereferenceable(28) %d, i32 noundef 7) #7
  %_23 = icmp eq i32 %_24, %_26
  %same_0_7 = zext i1 %_23 to i32
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_05c169b89fdc8e7a56d01ab7a1ceaaad, i32 noundef 6, i32 noundef %merged) #7
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_cd881d37be0a6f926aef82c8a72940a1, i32 noundef 10, i32 noundef %comps) #7
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c, i32 noundef 8, i32 noundef %same_0_2) #7
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_8c3f3bf869f4e6981e9f1f1491fc0b58, i32 noundef 8, i32 noundef %same_3_7) #7
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_31061329f090c30a8cf28fa05dea7763, i32 noundef 8, i32 noundef %same_0_7) #7
  call void @llvm.lifetime.end.p0(ptr nonnull %edges)
  call void @llvm.experimental.noalias.scope.decl(metadata !1)
  call void @llvm.experimental.noalias.scope.decl(metadata !4)
  call void @llvm.experimental.noalias.scope.decl(metadata !7)
  call void @llvm.experimental.noalias.scope.decl(metadata !10)
  call void @llvm.experimental.noalias.scope.decl(metadata !13)
  %self1.i.i.i.i.i.i = load i32, ptr %d, align 4, !range !16, !alias.scope !17, !noalias !20, !noundef !22
  %13 = icmp eq i32 %self1.i.i.i.i.i.i, 0
  br i1 %13, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i, label %bb2.i.i.i.i.i

bb2.i.i.i.i.i:                                    ; preds = %start
  %alloc_size.i.i.i.i.i.i = shl nuw i32 %self1.i.i.i.i.i.i, 2
  %14 = getelementptr inbounds nuw i8, ptr %d, i32 4
  %_15.i.i.i.i.i.i = load ptr, ptr %14, align 4, !alias.scope !17, !noalias !20, !nonnull !22, !noundef !22
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i.i, i32 noundef %alloc_size.i.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #7, !noalias !23
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i: ; preds = %bb2.i.i.i.i.i, %start
  %15 = getelementptr inbounds nuw i8, ptr %d, i32 12
  call void @llvm.experimental.noalias.scope.decl(metadata !24)
  call void @llvm.experimental.noalias.scope.decl(metadata !27)
  call void @llvm.experimental.noalias.scope.decl(metadata !30)
  call void @llvm.experimental.noalias.scope.decl(metadata !33)
  %self1.i.i.i.i.i1.i = load i32, ptr %15, align 4, !range !16, !alias.scope !36, !noalias !39, !noundef !22
  %16 = icmp eq i32 %self1.i.i.i.i.i1.i, 0
  br i1 %16, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main.exit, label %bb2.i.i.i.i2.i

bb2.i.i.i.i2.i:                                   ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i
  %alloc_size.i.i.i.i.i3.i = shl nuw i32 %self1.i.i.i.i.i1.i, 2
  %17 = getelementptr inbounds nuw i8, ptr %d, i32 16
  %_15.i.i.i.i.i4.i = load ptr, ptr %17, align 4, !alias.scope !36, !noalias !39, !nonnull !22, !noundef !22
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i4.i, i32 noundef %alloc_size.i.i.i.i.i3.i, i32 noundef range(i32 1, -2147483647) 4) #7, !noalias !41
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main.exit: ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i, %bb2.i.i.i.i2.i
  call void @llvm.lifetime.end.p0(ptr nonnull %d)
; call host::ffi::trace_mem_stats
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_1b2f10f69ce73648616295f18da675ee, i32 noundef 10) #7
  %_36 = mul i32 %merged, 10
  %_0 = add i32 %comps, %_36
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #2

; host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #3

; <dsu::Dsu>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu3new(ptr dead_on_unwind noalias nofree noundef writable sret([28 x i8]) align 4 captures(none) dereferenceable(28), i32 noundef) unnamed_addr #4

; <dsu::Dsu>::union_batch
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu11union_batch(ptr noalias nofree noundef align 4 dereferenceable(28), ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance), i32 noundef range(i32 0, 268435456)) unnamed_addr #4

; <dsu::Dsu>::components
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu10components(ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(28)) unnamed_addr #4

; <dsu::Dsu>::find
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef align 4 dereferenceable(28), i32 noundef) unnamed_addr #4

; host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #6

attributes #0 = { nounwind "target-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #3 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #4 = { noinline nounwind "target-cpu"="generic" }
attributes #5 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #7 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main: %_1"}
!3 = distinct !{!3, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main"}
!4 = !{!5}
!5 = distinct !{!5, !6, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main: %_1"}
!6 = distinct !{!6, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main"}
!7 = !{!8}
!8 = distinct !{!8, !9, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main: %_1"}
!9 = distinct !{!9, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main"}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!12 = distinct !{!12, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!13 = !{!14}
!14 = distinct !{!14, !15, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!15 = distinct !{!15, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!16 = !{i32 0, i32 -2147483648}
!17 = !{!18, !14, !11, !8, !5, !2}
!18 = distinct !{!18, !19, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!19 = distinct !{!19, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!20 = !{!21}
!21 = distinct !{!21, !19, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!22 = !{}
!23 = !{!14, !11, !8, !5, !2}
!24 = !{!25}
!25 = distinct !{!25, !26, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main: %_1"}
!26 = distinct !{!26, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecmEECse0lensxwTFW_4main"}
!27 = !{!28}
!28 = distinct !{!28, !29, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main: %_1"}
!29 = distinct !{!29, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main"}
!30 = !{!31}
!31 = distinct !{!31, !32, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!32 = distinct !{!32, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!33 = !{!34}
!34 = distinct !{!34, !35, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!35 = distinct !{!35, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!36 = !{!37, !34, !31, !28, !25, !2}
!37 = distinct !{!37, !38, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!38 = distinct !{!38, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!39 = !{!40}
!40 = distinct !{!40, !38, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!41 = !{!34, !31, !28, !25, !2}
