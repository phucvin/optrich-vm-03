; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_1b213c85ba408c4582c7ccf294900626 = private unnamed_addr constant [4 x i8] c"eval", align 1
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %a = alloca [32 x i8], align 8
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %a)
; call <arena::Arena>::new
  call void @_RNvMCsekHcRn9d4Kb_5arenaNtB2_5Arena3new(ptr noalias nofree noundef nonnull sret([32 x i8]) align 8 captures(none) dereferenceable(32) %a, i64 noundef 256) #7
; call builder::build_sample_ast
  %root = call noundef ptr @_RNvCs8ykeXRQmrmd_7builder16build_sample_ast(ptr noalias nofree noundef nonnull align 8 dereferenceable(32) %a) #7
; call evaluator::eval_ast
  %res = call noundef i32 @_RNvCsey5k1ajo39l_9evaluator8eval_ast(ptr noundef %root) #7
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_1b213c85ba408c4582c7ccf294900626, i32 noundef 4, i32 noundef %res) #7
  call void @llvm.experimental.noalias.scope.decl(metadata !1)
  call void @llvm.experimental.noalias.scope.decl(metadata !4)
  call void @llvm.experimental.noalias.scope.decl(metadata !7)
  call void @llvm.experimental.noalias.scope.decl(metadata !10)
  call void @llvm.experimental.noalias.scope.decl(metadata !13)
  %_9.i.i.i.i.i = load i64, ptr %a, align 8, !range !16, !alias.scope !17, !noundef !18
  %0 = icmp eq i64 %_9.i.i.i.i.i, 0
  br i1 %0, label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCsekHcRn9d4Kb_5arena5ArenaECse0lensxwTFW_4main.exit, label %bb6.i.i.i.i.i

bb6.i.i.i.i.i:                                    ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %a, i64 8
  %_16.i.i.i.i.i = load ptr, ptr %1, align 8, !alias.scope !17, !nonnull !18, !noundef !18
; call __rustc::__rust_dealloc
  call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775808) %_9.i.i.i.i.i, i64 noundef 1) #7, !noalias !17
  br label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCsekHcRn9d4Kb_5arena5ArenaECse0lensxwTFW_4main.exit

_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCsekHcRn9d4Kb_5arena5ArenaECse0lensxwTFW_4main.exit: ; preds = %start, %bb6.i.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %a)
; call optrich_host::ffi::trace_mem_stats
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i32 noundef 10) #7
  ret i32 %res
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

; <arena::Arena>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCsekHcRn9d4Kb_5arenaNtB2_5Arena3new(ptr dead_on_unwind noalias nofree noundef writable sret([32 x i8]) align 8 captures(none) dereferenceable(32), i64 noundef) unnamed_addr #4

; builder::build_sample_ast
; Function Attrs: noinline nounwind
declare dso_local noundef ptr @_RNvCs8ykeXRQmrmd_7builder16build_sample_ast(ptr noalias nofree noundef align 8 dereferenceable(32)) unnamed_addr #4

; evaluator::eval_ast
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvCsey5k1ajo39l_9evaluator8eval_ast(ptr noundef) unnamed_addr #4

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
!2 = distinct !{!2, !3, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCsekHcRn9d4Kb_5arena5ArenaECse0lensxwTFW_4main: %_1"}
!3 = distinct !{!3, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueNtCsekHcRn9d4Kb_5arena5ArenaECse0lensxwTFW_4main"}
!4 = !{!5}
!5 = distinct !{!5, !6, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!6 = distinct !{!6, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VechEECse0lensxwTFW_4main"}
!7 = !{!8}
!8 = distinct !{!8, !9, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!9 = distinct !{!9, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVechENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!12 = distinct !{!12, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVechENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!13 = !{!14}
!14 = distinct !{!14, !15, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!15 = distinct !{!15, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!16 = !{i64 0, i64 -9223372036854775808}
!17 = !{!14, !11, !8, !5, !2}
!18 = !{}
