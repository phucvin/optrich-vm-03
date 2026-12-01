; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_4aaf236902d14f1efabd7c2d2806e150 = private unnamed_addr constant [53 x i8] c"examples/llvm_rust/14_cross_module_graph_bfs/main.rs\00", align 1
@alloc_d13e6336893838706c4604e9d3b53bfb = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_4aaf236902d14f1efabd7c2d2806e150, [12 x i8] c"4\00\00\00\11\00\00\00!\00\00\00" }>, align 4
@alloc_5f31df3e8480202cd3a534a4730bba09 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_4aaf236902d14f1efabd7c2d2806e150, [12 x i8] c"4\00\00\00\11\00\00\00*\00\00\00" }>, align 4
@alloc_445137d6332a3c83b6e5c84f11c92c8e = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_4aaf236902d14f1efabd7c2d2806e150, [12 x i8] c"4\00\00\00\11\00\00\003\00\00\00" }>, align 4
@alloc_73b34e28f213f5543525aef6a15ecdee = private unnamed_addr constant [6 x i8] c"dist_0", align 1
@alloc_f3ab07307ced6dbf79d2b9916da9f84e = private unnamed_addr constant [6 x i8] c"dist_3", align 1
@alloc_c76f16b34ea37ac53b9c80cde0856390 = private unnamed_addr constant [6 x i8] c"dist_4", align 1
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %dist = alloca [12 x i8], align 4
  %gv = alloca [20 x i8], align 4
; call host::ffi::trace_mem_stats
  tail call void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #8
  call void @llvm.lifetime.start.p0(ptr nonnull %gv)
; call graph::sample_graph
  call void @_RNvCseY8bxdwt164_5graph12sample_graph(ptr noalias nofree noundef nonnull sret([20 x i8]) align 4 captures(none) dereferenceable(20) %gv) #8
  call void @llvm.lifetime.start.p0(ptr nonnull %dist)
; call bfs::run_bfs
  call void @_RNvCsiWzXAUA8eCR_3bfs7run_bfs(ptr noalias nofree noundef nonnull sret([12 x i8]) align 4 captures(address) dereferenceable(12) %dist, ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable(20) %gv, i32 noundef 0) #8
  %0 = getelementptr inbounds nuw i8, ptr %dist, i32 4
  %_25 = load ptr, ptr %0, align 4, !nonnull !1, !noundef !1
  %1 = getelementptr inbounds nuw i8, ptr %dist, i32 8
  %_24 = load i32, ptr %1, align 4, !noundef !1
  %_26.not = icmp eq i32 %_24, 0
  br i1 %_26.not, label %panic, label %bb5

bb5:                                              ; preds = %start
  %d0 = load i32, ptr %_25, align 4, !noundef !1
  %_31 = icmp ugt i32 %_24, 3
  br i1 %_31, label %bb6, label %panic1

panic:                                            ; preds = %start
; call core::panicking::panic_bounds_check
  call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef 0, i32 noundef 0, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_d13e6336893838706c4604e9d3b53bfb) #9
  unreachable

bb6:                                              ; preds = %bb5
  %_36.not = icmp eq i32 %_24, 4
  br i1 %_36.not, label %panic2, label %bb7

panic1:                                           ; preds = %bb5
; call core::panicking::panic_bounds_check
  call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef 3, i32 noundef %_24, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_5f31df3e8480202cd3a534a4730bba09) #9
  unreachable

bb7:                                              ; preds = %bb6
  %_8 = getelementptr inbounds nuw i8, ptr %_25, i32 12
  %d3 = load i32, ptr %_8, align 4, !noundef !1
  %_10 = getelementptr inbounds nuw i8, ptr %_25, i32 16
  %d4 = load i32, ptr %_10, align 4, !noundef !1
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_73b34e28f213f5543525aef6a15ecdee, i32 noundef 6, i32 noundef %d0) #8
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_f3ab07307ced6dbf79d2b9916da9f84e, i32 noundef 6, i32 noundef %d3) #8
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_c76f16b34ea37ac53b9c80cde0856390, i32 noundef 6, i32 noundef %d4) #8
  call void @llvm.experimental.noalias.scope.decl(metadata !2)
  call void @llvm.experimental.noalias.scope.decl(metadata !5)
  call void @llvm.experimental.noalias.scope.decl(metadata !8)
  call void @llvm.experimental.noalias.scope.decl(metadata !11)
  %self1.i.i.i.i.i = load i32, ptr %dist, align 4, !range !14, !alias.scope !15, !noalias !18, !noundef !1
  %2 = icmp eq i32 %self1.i.i.i.i.i, 0
  br i1 %2, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb7
  %alloc_size.i.i.i.i.i = shl nuw i32 %self1.i.i.i.i.i, 2
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_25, i32 noundef %alloc_size.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #8, !noalias !20
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main.exit: ; preds = %bb7, %bb2.i.i.i.i
  %_14 = add i32 %d3, %d0
  %total = add i32 %_14, %d4
  call void @llvm.lifetime.end.p0(ptr nonnull %dist)
  call void @llvm.lifetime.end.p0(ptr nonnull %gv)
; call host::ffi::trace_mem_stats
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i32 noundef 10) #8
  ret i32 %total

panic2:                                           ; preds = %bb6
; call core::panicking::panic_bounds_check
  call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef 4, i32 noundef 4, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_445137d6332a3c83b6e5c84f11c92c8e) #9
  unreachable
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

; graph::sample_graph
; Function Attrs: noinline nounwind
declare dso_local void @_RNvCseY8bxdwt164_5graph12sample_graph(ptr dead_on_unwind noalias nofree noundef writable sret([20 x i8]) align 4 captures(none) dereferenceable(20)) unnamed_addr #4

; bfs::run_bfs
; Function Attrs: noinline nounwind
declare dso_local void @_RNvCsiWzXAUA8eCR_3bfs7run_bfs(ptr dead_on_unwind noalias nofree noundef writable sret([12 x i8]) align 4 captures(address) dereferenceable(12), ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(20), i32 noundef) unnamed_addr #4

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #5

; host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #7

attributes #0 = { nounwind "target-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #3 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #4 = { noinline nounwind "target-cpu"="generic" }
attributes #5 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" }
attributes #6 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #8 = { nounwind }
attributes #9 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main: %_1"}
!4 = distinct !{!4, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main"}
!5 = !{!6}
!6 = distinct !{!6, !7, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVeclEECse0lensxwTFW_4main: %_1"}
!7 = distinct !{!7, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVeclEECse0lensxwTFW_4main"}
!8 = !{!9}
!9 = distinct !{!9, !10, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!10 = distinct !{!10, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!11 = !{!12}
!12 = distinct !{!12, !13, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!13 = distinct !{!13, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!14 = !{i32 0, i32 -2147483648}
!15 = !{!16, !12, !9, !6, !3}
!16 = distinct !{!16, !17, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!17 = distinct !{!17, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!18 = !{!19}
!19 = distinct !{!19, !17, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!20 = !{!12, !9, !6, !3}
