; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_4aaf236902d14f1efabd7c2d2806e150 = private unnamed_addr constant [53 x i8] c"examples/llvm_rust/14_cross_module_graph_bfs/main.rs\00", align 1, !guid !1
@alloc_8b46a58aa4a10e3f8860a004a912baa3 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_4aaf236902d14f1efabd7c2d2806e150, [16 x i8] c"4\00\00\00\00\00\00\00\11\00\00\00!\00\00\00" }>, align 8, !guid !2
@alloc_57fa14fd567d01b416326ea3eb9231c0 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_4aaf236902d14f1efabd7c2d2806e150, [16 x i8] c"4\00\00\00\00\00\00\00\11\00\00\00*\00\00\00" }>, align 8, !guid !3
@alloc_fbc338fc00b8183188c5d6de906762c8 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_4aaf236902d14f1efabd7c2d2806e150, [16 x i8] c"4\00\00\00\00\00\00\00\11\00\00\003\00\00\00" }>, align 8, !guid !4
@alloc_73b34e28f213f5543525aef6a15ecdee = private unnamed_addr constant [6 x i8] c"dist_0", align 1, !guid !5
@alloc_f3ab07307ced6dbf79d2b9916da9f84e = private unnamed_addr constant [6 x i8] c"dist_3", align 1, !guid !6
@alloc_c76f16b34ea37ac53b9c80cde0856390 = private unnamed_addr constant [6 x i8] c"dist_4", align 1, !guid !7
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !8

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !13 {
start:
  %dist = alloca [24 x i8], align 8
  %gv = alloca [40 x i8], align 8
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #6
  call void @llvm.lifetime.start.p0(ptr nonnull %gv)
; call graph::sample_graph
  call void @_RNvCsSB4ogwiMxM_5graph12sample_graph(ptr noalias nofree noundef nonnull sret([40 x i8]) align 8 captures(none) dereferenceable(40) %gv) #6
  call void @llvm.lifetime.start.p0(ptr nonnull %dist)
; call bfs::run_bfs
  call void @_RNvCs5TgNTMDzp6S_3bfs7run_bfs(ptr noalias nofree noundef nonnull sret([24 x i8]) align 8 captures(address) dereferenceable(24) %dist, ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(40) %gv, i64 noundef 0) #6
  %0 = getelementptr inbounds nuw i8, ptr %dist, i64 8
  %_24 = load ptr, ptr %0, align 8, !nonnull !14, !noundef !14
  %1 = getelementptr inbounds nuw i8, ptr %dist, i64 16
  %_23 = load i64, ptr %1, align 8, !noundef !14
  %_25.not = icmp eq i64 %_23, 0
  br i1 %_25.not, label %panic, label %bb5

bb5:                                              ; preds = %start
  %d0 = load i32, ptr %_24, align 4, !noundef !14
  %_30 = icmp ugt i64 %_23, 3
  br i1 %_30, label %bb6, label %panic1

panic:                                            ; preds = %start
; call core::panicking::panic_bounds_check
  call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef 0, i64 noundef 0, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_8b46a58aa4a10e3f8860a004a912baa3) #7
  unreachable

bb6:                                              ; preds = %bb5
  %_35.not = icmp eq i64 %_23, 4
  br i1 %_35.not, label %panic2, label %bb7

panic1:                                           ; preds = %bb5
; call core::panicking::panic_bounds_check
  call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef 3, i64 noundef %_23, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_57fa14fd567d01b416326ea3eb9231c0) #7
  unreachable

bb7:                                              ; preds = %bb6
  %_8 = getelementptr inbounds nuw i8, ptr %_24, i64 12
  %d3 = load i32, ptr %_8, align 4, !noundef !14
  %_10 = getelementptr inbounds nuw i8, ptr %_24, i64 16
  %d4 = load i32, ptr %_10, align 4, !noundef !14
  call void @trace_i32(ptr noundef nonnull @alloc_73b34e28f213f5543525aef6a15ecdee, i64 noundef 6, i32 noundef %d0) #6
  call void @trace_i32(ptr noundef nonnull @alloc_f3ab07307ced6dbf79d2b9916da9f84e, i64 noundef 6, i32 noundef %d3) #6
  call void @trace_i32(ptr noundef nonnull @alloc_c76f16b34ea37ac53b9c80cde0856390, i64 noundef 6, i32 noundef %d4) #6
  call void @llvm.experimental.noalias.scope.decl(metadata !15)
  call void @llvm.experimental.noalias.scope.decl(metadata !18)
  call void @llvm.experimental.noalias.scope.decl(metadata !21)
  call void @llvm.experimental.noalias.scope.decl(metadata !24)
  %self1.i.i.i.i.i = load i64, ptr %dist, align 8, !range !27, !alias.scope !28, !noalias !31, !noundef !14
  %2 = icmp eq i64 %self1.i.i.i.i.i, 0
  br i1 %2, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb7
  %alloc_size.i.i.i.i.i = shl nuw i64 %self1.i.i.i.i.i, 2
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %_24, i64 noundef %alloc_size.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775807) 4) #6, !noalias !33
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main.exit: ; preds = %bb7, %bb2.i.i.i.i
  %_14 = add i32 %d3, %d0
  %total = add i32 %_14, %d4
  call void @llvm.lifetime.end.p0(ptr nonnull %dist)
  call void @llvm.lifetime.end.p0(ptr nonnull %gv)
  call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #6
  ret i32 %total

panic2:                                           ; preds = %bb6
; call core::panicking::panic_bounds_check
  call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef 4, i64 noundef 4, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_fbc338fc00b8183188c5d6de906762c8) #7
  unreachable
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

; graph::sample_graph
; Function Attrs: noinline nounwind uwtable
declare void @_RNvCsSB4ogwiMxM_5graph12sample_graph(ptr dead_on_unwind noalias nofree noundef writable sret([40 x i8]) align 8 captures(none) dereferenceable(40)) unnamed_addr #3

; bfs::run_bfs
; Function Attrs: noinline nounwind uwtable
declare void @_RNvCs5TgNTMDzp6S_3bfs7run_bfs(ptr dead_on_unwind noalias nofree noundef writable sret([24 x i8]) align 8 captures(address) dereferenceable(24), ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40), i64 noundef) unnamed_addr #3

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize uwtable
declare void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #5

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { cold minsize noinline noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #6 = { nounwind }
attributes #7 = { noreturn nounwind }

!llvm.module.flags = !{!9, !10, !11}
!llvm.ident = !{!12}

!0 = !{i64 4061363896469548428}
!1 = !{i64 -6925206019199403894}
!2 = !{i64 1971950222376098990}
!3 = !{i64 1519212717896959900}
!4 = !{i64 -151931510677577954}
!5 = !{i64 -9047218437680179648}
!6 = !{i64 8852629262857375572}
!7 = !{i64 -1995904065176813086}
!8 = !{i64 -6677583744894483168}
!9 = !{i32 8, !"PIC Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 1}
!12 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!13 = !{i64 -2624081020897602054}
!14 = !{}
!15 = !{!16}
!16 = distinct !{!16, !17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main: %_1"}
!17 = distinct !{!17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main"}
!18 = !{!19}
!19 = distinct !{!19, !20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main: %_1"}
!20 = distinct !{!20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVeclEECsl8Gf1O6snxx_4main"}
!21 = !{!22}
!22 = distinct !{!22, !23, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!23 = distinct !{!23, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVeclENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!24 = !{!25}
!25 = distinct !{!25, !26, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!26 = distinct !{!26, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!27 = !{i64 0, i64 -9223372036854775808}
!28 = !{!29, !25, !22, !19, !16}
!29 = distinct !{!29, !30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %self"}
!30 = distinct !{!30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %_0"}
!33 = !{!25, !22, !19, !16}
