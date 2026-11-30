; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_5b585ba8fad554f2889365f7c20cfce6 = private unnamed_addr constant [2 x i8] c"b0", align 1
@alloc_7a58b78d265f3a5eeaa888eb840a31f0 = private unnamed_addr constant [2 x i8] c"b3", align 1
@alloc_dd3ee3922e9285d39b00560adbf9c1bf = private unnamed_addr constant [3 x i8] c"sum", align 1

; main::apply_all
; Function Attrs: noinline nounwind
define internal fastcc void @_RNvCse0lensxwTFW_4main9apply_all(ptr noalias nofree noundef nonnull readonly align 8 captures(none) dead_on_return dereferenceable(32) %plugins, ptr noalias nofree noundef nonnull align 4 captures(none) %buf.0) unnamed_addr #0 {
start:
  %_9.0 = load ptr, ptr %plugins, align 8, !nonnull !1, !noundef !1
  %0 = getelementptr inbounds nuw i8, ptr %plugins, i64 8
  %_9.1 = load ptr, ptr %0, align 8, !nonnull !1, !align !2, !noundef !1
  %1 = getelementptr inbounds nuw i8, ptr %_9.1, i64 24
  %2 = load ptr, ptr %1, align 8, !invariant.load !1, !nonnull !1
  %3 = getelementptr inbounds nuw i8, ptr %plugins, i64 16
  %_10.0 = load ptr, ptr %3, align 8, !nonnull !1
  %4 = getelementptr inbounds nuw i8, ptr %plugins, i64 24
  %_10.1 = load ptr, ptr %4, align 8, !nonnull !1, !align !2
  %5 = getelementptr inbounds nuw i8, ptr %_10.1, i64 24
  %6 = load i32, ptr %buf.0, align 4, !noundef !1
  %7 = tail call noundef i32 %2(ptr noundef nonnull %_9.0, i32 noundef %6) #4
  %8 = load ptr, ptr %5, align 8, !invariant.load !1, !nonnull !1
  %_8 = tail call noundef i32 %8(ptr noundef nonnull %_10.0, i32 noundef %7) #4
  store i32 %_8, ptr %buf.0, align 4
  %iter.sroa.0.0.ptr.1 = getelementptr inbounds nuw i8, ptr %buf.0, i64 4
  %9 = load i32, ptr %iter.sroa.0.0.ptr.1, align 4, !noundef !1
  %10 = tail call noundef i32 %2(ptr noundef nonnull %_9.0, i32 noundef %9) #4
  %_8.1 = tail call noundef i32 %8(ptr noundef nonnull %_10.0, i32 noundef %10) #4
  store i32 %_8.1, ptr %iter.sroa.0.0.ptr.1, align 4
  %iter.sroa.0.0.ptr.2 = getelementptr inbounds nuw i8, ptr %buf.0, i64 8
  %11 = load i32, ptr %iter.sroa.0.0.ptr.2, align 4, !noundef !1
  %12 = tail call noundef i32 %2(ptr noundef nonnull %_9.0, i32 noundef %11) #4
  %_8.2 = tail call noundef i32 %8(ptr noundef nonnull %_10.0, i32 noundef %12) #4
  store i32 %_8.2, ptr %iter.sroa.0.0.ptr.2, align 4
  %iter.sroa.0.0.ptr.3 = getelementptr inbounds nuw i8, ptr %buf.0, i64 12
  %13 = load i32, ptr %iter.sroa.0.0.ptr.3, align 4, !noundef !1
  %14 = tail call noundef i32 %2(ptr noundef nonnull %_9.0, i32 noundef %13) #4
  %_8.3 = tail call noundef i32 %8(ptr noundef nonnull %_10.0, i32 noundef %14) #4
  store i32 %_8.3, ptr %iter.sroa.0.0.ptr.3, align 4
  ret void
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #1 {
start:
  %_5 = alloca [32 x i8], align 8
  %buf = alloca [16 x i8], align 4
; call plugin_add::get_add_plugin
  %0 = tail call { ptr, ptr } @_RNvCslnsER4Pefn2_10plugin_add14get_add_plugin() #4
  %p0.0 = extractvalue { ptr, ptr } %0, 0
  %p0.1 = extractvalue { ptr, ptr } %0, 1
; call plugin_mul::get_mul_plugin
  %1 = tail call { ptr, ptr } @_RNvCsi2QSoLdXyMZ_10plugin_mul14get_mul_plugin() #4
  %p1.0 = extractvalue { ptr, ptr } %1, 0
  %p1.1 = extractvalue { ptr, ptr } %1, 1
  call void @llvm.lifetime.start.p0(ptr nonnull %buf)
  store i32 1, ptr %buf, align 4
  %2 = getelementptr inbounds nuw i8, ptr %buf, i64 4
  store i32 2, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %buf, i64 8
  store i32 3, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %buf, i64 12
  store i32 4, ptr %4, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %_5)
  store ptr %p0.0, ptr %_5, align 8
  %5 = getelementptr inbounds nuw i8, ptr %_5, i64 8
  store ptr %p0.1, ptr %5, align 8
  %6 = getelementptr inbounds nuw i8, ptr %_5, i64 16
  store ptr %p1.0, ptr %6, align 8
  %7 = getelementptr inbounds nuw i8, ptr %_5, i64 24
  store ptr %p1.1, ptr %7, align 8
; call main::apply_all
  call fastcc void @_RNvCse0lensxwTFW_4main9apply_all(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(32) %_5, ptr noalias nofree noundef nonnull align 4 %buf) #4
  call void @llvm.lifetime.end.p0(ptr nonnull %_5)
  %_10 = load i32, ptr %buf, align 4, !noundef !1
  %_11 = load i32, ptr %2, align 4, !noundef !1
  %_9 = add i32 %_11, %_10
  %_12 = load i32, ptr %3, align 4, !noundef !1
  %_8 = add i32 %_9, %_12
  %_13 = load i32, ptr %4, align 4, !noundef !1
  %sum = add i32 %_8, %_13
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_5b585ba8fad554f2889365f7c20cfce6, i32 noundef 2, i32 noundef %_10) #4
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_7a58b78d265f3a5eeaa888eb840a31f0, i32 noundef 2, i32 noundef %_13) #4
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_dd3ee3922e9285d39b00560adbf9c1bf, i32 noundef 3, i32 noundef %sum) #4
  call void @llvm.lifetime.end.p0(ptr nonnull %buf)
  ret i32 %sum
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; plugin_add::get_add_plugin
; Function Attrs: noinline nounwind
declare dso_local { ptr, ptr } @_RNvCslnsER4Pefn2_10plugin_add14get_add_plugin() unnamed_addr #0

; plugin_mul::get_mul_plugin
; Function Attrs: noinline nounwind
declare dso_local { ptr, ptr } @_RNvCsi2QSoLdXyMZ_10plugin_mul14get_mul_plugin() unnamed_addr #0

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #3

attributes #0 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #4 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{}
!2 = !{i64 8}
