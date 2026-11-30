; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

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
  %edges = alloca [112 x i8], align 8
  %d = alloca [56 x i8], align 8
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %d)
; call <dsu::Dsu>::new
  call void @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu3new(ptr noalias nofree noundef nonnull sret([56 x i8]) align 8 captures(none) dereferenceable(56) %d, i64 noundef 8) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %edges)
  store i64 0, ptr %edges, align 8
  %0 = getelementptr inbounds nuw i8, ptr %edges, i64 8
  store i64 1, ptr %0, align 8
  %1 = getelementptr inbounds nuw i8, ptr %edges, i64 16
  store i64 1, ptr %1, align 8
  %2 = getelementptr inbounds nuw i8, ptr %edges, i64 24
  store i64 2, ptr %2, align 8
  %3 = getelementptr inbounds nuw i8, ptr %edges, i64 32
  store i64 2, ptr %3, align 8
  %4 = getelementptr inbounds nuw i8, ptr %edges, i64 40
  store i64 0, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %edges, i64 48
  store i64 3, ptr %5, align 8
  %6 = getelementptr inbounds nuw i8, ptr %edges, i64 56
  store i64 4, ptr %6, align 8
  %7 = getelementptr inbounds nuw i8, ptr %edges, i64 64
  store i64 5, ptr %7, align 8
  %8 = getelementptr inbounds nuw i8, ptr %edges, i64 72
  store i64 6, ptr %8, align 8
  %9 = getelementptr inbounds nuw i8, ptr %edges, i64 80
  store i64 6, ptr %9, align 8
  %10 = getelementptr inbounds nuw i8, ptr %edges, i64 88
  store i64 7, ptr %10, align 8
  %11 = getelementptr inbounds nuw i8, ptr %edges, i64 96
  store i64 4, ptr %11, align 8
  %12 = getelementptr inbounds nuw i8, ptr %edges, i64 104
  store i64 5, ptr %12, align 8
; call <dsu::Dsu>::union_batch
  %merged = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu11union_batch(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) %edges, i64 noundef 7) #7
; call <dsu::Dsu>::components
  %comps = call noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu10components(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(56) %d) #7
; call <dsu::Dsu>::find
  %_12 = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 0) #7
; call <dsu::Dsu>::find
  %_14 = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 2) #7
  %_11 = icmp eq i64 %_12, %_14
  %same_0_2 = zext i1 %_11 to i32
; call <dsu::Dsu>::find
  %_18 = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 3) #7
; call <dsu::Dsu>::find
  %_20 = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 7) #7
  %_17 = icmp eq i64 %_18, %_20
  %same_3_7 = zext i1 %_17 to i32
; call <dsu::Dsu>::find
  %_24 = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 0) #7
; call <dsu::Dsu>::find
  %_26 = call noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 7) #7
  %_23 = icmp eq i64 %_24, %_26
  %same_0_7 = zext i1 %_23 to i32
  %merged1 = trunc i64 %merged to i32
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_05c169b89fdc8e7a56d01ab7a1ceaaad, i32 noundef 6, i32 noundef %merged1) #7
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_cd881d37be0a6f926aef82c8a72940a1, i32 noundef 10, i32 noundef %comps) #7
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c, i32 noundef 8, i32 noundef %same_0_2) #7
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_8c3f3bf869f4e6981e9f1f1491fc0b58, i32 noundef 8, i32 noundef %same_3_7) #7
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_31061329f090c30a8cf28fa05dea7763, i32 noundef 8, i32 noundef %same_0_7) #7
  call void @llvm.lifetime.end.p0(ptr nonnull %edges)
  call void @llvm.experimental.noalias.scope.decl(metadata !1)
  call void @llvm.experimental.noalias.scope.decl(metadata !4)
  call void @llvm.experimental.noalias.scope.decl(metadata !7)
  call void @llvm.experimental.noalias.scope.decl(metadata !10)
  call void @llvm.experimental.noalias.scope.decl(metadata !13)
  %_9.i.i.i.i.i = load i64, ptr %d, align 8, !range !16, !alias.scope !17, !noundef !18
  %13 = icmp eq i64 %_9.i.i.i.i.i, 0
  br i1 %13, label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i, label %bb6.i.i.i.i.i

bb6.i.i.i.i.i:                                    ; preds = %start
  %_10.i.i.i.i.i = shl nuw i64 %_9.i.i.i.i.i, 2
  %14 = getelementptr inbounds nuw i8, ptr %d, i64 8
  %_16.i.i.i.i.i = load ptr, ptr %14, align 8, !alias.scope !17, !nonnull !18, !noundef !18
; call __rustc::__rust_dealloc
  call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i.i, i64 noundef range(i64 4, 0) %_10.i.i.i.i.i, i64 noundef 4) #7, !noalias !17
  br label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i

_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i: ; preds = %bb6.i.i.i.i.i, %start
  %15 = getelementptr inbounds nuw i8, ptr %d, i64 24
  call void @llvm.experimental.noalias.scope.decl(metadata !19)
  call void @llvm.experimental.noalias.scope.decl(metadata !22)
  call void @llvm.experimental.noalias.scope.decl(metadata !25)
  call void @llvm.experimental.noalias.scope.decl(metadata !28)
  %_9.i.i.i.i1.i = load i64, ptr %15, align 8, !range !16, !alias.scope !31, !noundef !18
  %16 = icmp eq i64 %_9.i.i.i.i1.i, 0
  br i1 %16, label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main.exit, label %bb6.i.i.i.i2.i

bb6.i.i.i.i2.i:                                   ; preds = %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i
  %_10.i.i.i.i3.i = shl nuw i64 %_9.i.i.i.i1.i, 2
  %17 = getelementptr inbounds nuw i8, ptr %d, i64 32
  %_16.i.i.i.i4.i = load ptr, ptr %17, align 8, !alias.scope !31, !nonnull !18, !noundef !18
; call __rustc::__rust_dealloc
  call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i4.i, i64 noundef range(i64 4, 0) %_10.i.i.i.i3.i, i64 noundef 4) #7, !noalias !31
  br label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main.exit

_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main.exit: ; preds = %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main.exit.i, %bb6.i.i.i.i2.i
  call void @llvm.lifetime.end.p0(ptr nonnull %d)
; call optrich_host::ffi::trace_mem_stats
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_1b2f10f69ce73648616295f18da675ee, i32 noundef 10) #7
  %_36 = mul i32 %merged1, 10
  %_0 = add i32 %_36, %comps
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #2

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #3

; <dsu::Dsu>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu3new(ptr dead_on_unwind noalias nofree noundef writable sret([56 x i8]) align 8 captures(none) dereferenceable(56), i64 noundef) unnamed_addr #4

; <dsu::Dsu>::union_batch
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu11union_batch(ptr noalias nofree noundef align 8 dereferenceable(56), ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance), i64 noundef range(i64 0, 576460752303423488)) unnamed_addr #4

; <dsu::Dsu>::components
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu10components(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(56)) unnamed_addr #4

; <dsu::Dsu>::find
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef align 8 dereferenceable(56), i64 noundef) unnamed_addr #4

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #6

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #4 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #7 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main: %_1"}
!3 = distinct !{!3, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCs1Sn1r6UvZN2_3dsu3DsuECse0lensxwTFW_4main"}
!4 = !{!5}
!5 = distinct !{!5, !6, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main: %_1"}
!6 = distinct !{!6, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main"}
!7 = !{!8}
!8 = distinct !{!8, !9, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main: %_1"}
!9 = distinct !{!9, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main"}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!12 = distinct !{!12, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!13 = !{!14}
!14 = distinct !{!14, !15, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!15 = distinct !{!15, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!16 = !{i64 0, i64 -9223372036854775808}
!17 = !{!14, !11, !8, !5, !2}
!18 = !{}
!19 = !{!20}
!20 = distinct !{!20, !21, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main: %_1"}
!21 = distinct !{!21, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecmEECse0lensxwTFW_4main"}
!22 = !{!23}
!23 = distinct !{!23, !24, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main: %_1"}
!24 = distinct !{!24, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecmEECse0lensxwTFW_4main"}
!25 = !{!26}
!26 = distinct !{!26, !27, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!27 = distinct !{!27, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecmENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!30 = distinct !{!30, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!31 = !{!29, !26, !23, !20, !2}
