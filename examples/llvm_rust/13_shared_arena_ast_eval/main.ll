; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_1b213c85ba408c4582c7ccf294900626 = private unnamed_addr constant [4 x i8] c"eval", align 1, !guid !1
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !2

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !7 {
start:
  %a = alloca [32 x i8], align 8
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #5
  call void @llvm.lifetime.start.p0(ptr nonnull %a)
; call <arena::Arena>::new
  call void @_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena3new(ptr noalias nofree noundef nonnull sret([32 x i8]) align 8 captures(none) dereferenceable(32) %a, i64 noundef 256) #5
; call builder::build_sample_ast
  %root = call noundef ptr @_RNvCshD0skVYyP7m_7builder16build_sample_ast(ptr noalias nofree noundef nonnull align 8 dereferenceable(32) %a) #5
; call evaluator::eval_ast
  %res = call noundef i32 @_RNvCsiFzamGe84c4_9evaluator8eval_ast(ptr noundef %root) #5
  call void @trace_i32(ptr noundef nonnull @alloc_1b213c85ba408c4582c7ccf294900626, i64 noundef 4, i32 noundef %res) #5
  call void @llvm.experimental.noalias.scope.decl(metadata !8)
  call void @llvm.experimental.noalias.scope.decl(metadata !11)
  call void @llvm.experimental.noalias.scope.decl(metadata !14)
  call void @llvm.experimental.noalias.scope.decl(metadata !17)
  call void @llvm.experimental.noalias.scope.decl(metadata !20)
  %self1.i.i.i.i.i.i = load i64, ptr %a, align 8, !range !23, !alias.scope !24, !noalias !27, !noundef !29
  %0 = icmp eq i64 %self1.i.i.i.i.i.i, 0
  br i1 %0, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCscIkwAuONPWh_5arena5ArenaECsl8Gf1O6snxx_4main.exit, label %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i

_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i: ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %a, i64 8
  %self3.i.i.i.i.i.i = load ptr, ptr %1, align 8, !alias.scope !24, !noalias !27, !nonnull !29, !noundef !29
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %self3.i.i.i.i.i.i, i64 noundef %self1.i.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775807) 1) #5, !noalias !30
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCscIkwAuONPWh_5arena5ArenaECsl8Gf1O6snxx_4main.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCscIkwAuONPWh_5arena5ArenaECsl8Gf1O6snxx_4main.exit: ; preds = %start, %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %a)
  call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #5
  ret i32 %res
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #2

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; <arena::Arena>::new
; Function Attrs: noinline nounwind uwtable
declare void @_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena3new(ptr dead_on_unwind noalias nofree noundef writable sret([32 x i8]) align 8 captures(none) dereferenceable(32), i64 noundef) unnamed_addr #3

; builder::build_sample_ast
; Function Attrs: noinline nounwind uwtable
declare noundef ptr @_RNvCshD0skVYyP7m_7builder16build_sample_ast(ptr noalias nofree noundef align 8 dereferenceable(32)) unnamed_addr #3

; evaluator::eval_ast
; Function Attrs: noinline nounwind uwtable
declare noundef i32 @_RNvCsiFzamGe84c4_9evaluator8eval_ast(ptr noundef) unnamed_addr #3

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #4

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #5 = { nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 4061363896469548428}
!1 = !{i64 -2042013177369432301}
!2 = !{i64 -6677583744894483168}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 -2624081020897602054}
!8 = !{!9}
!9 = distinct !{!9, !10, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCscIkwAuONPWh_5arena5ArenaECsl8Gf1O6snxx_4main: %_1"}
!10 = distinct !{!10, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCscIkwAuONPWh_5arena5ArenaECsl8Gf1O6snxx_4main"}
!11 = !{!12}
!12 = distinct !{!12, !13, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main: %_1"}
!13 = distinct !{!13, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main"}
!14 = !{!15}
!15 = distinct !{!15, !16, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main: %_1"}
!16 = distinct !{!16, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main"}
!17 = !{!18}
!18 = distinct !{!18, !19, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!19 = distinct !{!19, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!20 = !{!21}
!21 = distinct !{!21, !22, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!22 = distinct !{!22, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!23 = !{i64 0, i64 -9223372036854775808}
!24 = !{!25, !21, !18, !15, !12, !9}
!25 = distinct !{!25, !26, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %self"}
!26 = distinct !{!26, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main"}
!27 = !{!28}
!28 = distinct !{!28, !26, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %_0"}
!29 = !{}
!30 = !{!21, !18, !15, !12, !9}
