; ModuleID = '02_stack_alloca_and_structs.b275b91a0a38ad65-cgu.0'
source_filename = "02_stack_alloca_and_structs.b275b91a0a38ad65-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_e90a79cded9e434983d79a378795f547 = private unnamed_addr constant [8 x i8] c"origin_x", align 1
@alloc_20a8b473b258104f00f2ac4fd1b5b907 = private unnamed_addr constant [8 x i8] c"origin_y", align 1
@alloc_2691a423b10f6d71c4997e70669305a9 = private unnamed_addr constant [4 x i8] c"area", align 1
@alloc_fc072ab8e61f4205bdb882d5817625de = private unnamed_addr constant [5 x i8] c"bonus", align 1
@alloc_c90aa662b7398908e891dedcf90bb573 = private unnamed_addr constant [7 x i8] c"arr_sum", align 1
@alloc_b98c959d475e99953d99ecf1f2b00ecf = private unnamed_addr constant [8 x i8] c"in_frame", align 1

; 02_stack_alloca_and_structs::add_in_place
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: readwrite)
define dso_local void @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs12add_in_place(ptr noalias nofree noundef align 4 captures(none) dereferenceable(4) %dst, i32 noundef %delta) unnamed_addr #0 {
start:
  %0 = load i32, ptr %dst, align 4, !noundef !1
  %1 = add i32 %0, %delta
  store i32 %1, ptr %dst, align 4
  ret void
}

; 02_stack_alloca_and_structs::translate_point
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: readwrite)
define dso_local void @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs15translate_point(ptr noalias nofree noundef align 4 captures(none) dereferenceable(8) %p, i32 noundef %dx, i32 noundef %dy) unnamed_addr #0 {
start:
  %0 = load i32, ptr %p, align 4, !noundef !1
  %1 = add i32 %0, %dx
  store i32 %1, ptr %p, align 4
  %2 = getelementptr inbounds nuw i8, ptr %p, i64 4
  %3 = load i32, ptr %2, align 4, !noundef !1
  %4 = add i32 %3, %dy
  store i32 %4, ptr %2, align 4
  ret void
}

; 02_stack_alloca_and_structs::rect_area
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read)
define dso_local noundef i32 @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs9rect_area(ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(16) %r) unnamed_addr #1 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %r, i64 8
  %_2 = load i32, ptr %0, align 4, !noundef !1
  %1 = getelementptr inbounds nuw i8, ptr %r, i64 12
  %_3 = load i32, ptr %1, align 4, !noundef !1
  %_0 = mul i32 %_3, %_2
  ret i32 %_0
}

; 02_stack_alloca_and_structs::sum_array
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read)
define dso_local noundef i32 @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs9sum_array(ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(32) %arr) unnamed_addr #1 {
start:
  %x = load i32, ptr %arr, align 4, !noundef !1
  %iter.sroa.0.0.ptr.1 = getelementptr inbounds nuw i8, ptr %arr, i64 4
  %x.1 = load i32, ptr %iter.sroa.0.0.ptr.1, align 4, !noundef !1
  %0 = add i32 %x.1, %x
  %iter.sroa.0.0.ptr.2 = getelementptr inbounds nuw i8, ptr %arr, i64 8
  %x.2 = load i32, ptr %iter.sroa.0.0.ptr.2, align 4, !noundef !1
  %1 = add i32 %x.2, %0
  %iter.sroa.0.0.ptr.3 = getelementptr inbounds nuw i8, ptr %arr, i64 12
  %x.3 = load i32, ptr %iter.sroa.0.0.ptr.3, align 4, !noundef !1
  %2 = add i32 %x.3, %1
  %iter.sroa.0.0.ptr.4 = getelementptr inbounds nuw i8, ptr %arr, i64 16
  %x.4 = load i32, ptr %iter.sroa.0.0.ptr.4, align 4, !noundef !1
  %3 = add i32 %x.4, %2
  %iter.sroa.0.0.ptr.5 = getelementptr inbounds nuw i8, ptr %arr, i64 20
  %x.5 = load i32, ptr %iter.sroa.0.0.ptr.5, align 4, !noundef !1
  %4 = add i32 %x.5, %3
  %iter.sroa.0.0.ptr.6 = getelementptr inbounds nuw i8, ptr %arr, i64 24
  %x.6 = load i32, ptr %iter.sroa.0.0.ptr.6, align 4, !noundef !1
  %5 = add i32 %x.6, %4
  %iter.sroa.0.0.ptr.7 = getelementptr inbounds nuw i8, ptr %arr, i64 28
  %x.7 = load i32, ptr %iter.sroa.0.0.ptr.7, align 4, !noundef !1
  %6 = add i32 %x.7, %5
  ret i32 %6
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #2 {
start:
  %arr = alloca [32 x i8], align 4
  %bonus = alloca [4 x i8], align 4
  %r = alloca [16 x i8], align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %r)
  store i32 10, ptr %r, align 4
  %0 = getelementptr inbounds nuw i8, ptr %r, i64 4
  store i32 20, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %r, i64 8
  store i32 7, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %r, i64 12
  store i32 6, ptr %2, align 4
; call 02_stack_alloca_and_structs::translate_point
  call void @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs15translate_point(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %r, i32 noundef 5, i32 noundef -3) #6
; call 02_stack_alloca_and_structs::rect_area
  %area = call noundef i32 @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs9rect_area(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable(16) %r) #6
  call void @llvm.lifetime.start.p0(ptr nonnull %bonus)
  store i32 10, ptr %bonus, align 4
; call 02_stack_alloca_and_structs::add_in_place
  call void @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs12add_in_place(ptr noalias nofree noundef nonnull align 4 dereferenceable(4) %bonus, i32 noundef 15) #6
  call void @llvm.lifetime.start.p0(ptr nonnull %arr)
  %3 = getelementptr inbounds nuw i8, ptr %arr, i64 4
  store i32 2, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %arr, i64 8
  store i32 3, ptr %4, align 4
  %5 = getelementptr inbounds nuw i8, ptr %arr, i64 12
  store i32 4, ptr %5, align 4
  %6 = getelementptr inbounds nuw i8, ptr %arr, i64 16
  store i32 5, ptr %6, align 4
  %7 = getelementptr inbounds nuw i8, ptr %arr, i64 20
  store i32 6, ptr %7, align 4
  %8 = getelementptr inbounds nuw i8, ptr %arr, i64 24
  store i32 7, ptr %8, align 4
  %9 = getelementptr inbounds nuw i8, ptr %arr, i64 28
  %_10 = load i32, ptr %r, align 4, !noundef !1
  store i32 %_10, ptr %arr, align 4
  %_11 = load i32, ptr %0, align 4, !noundef !1
  store i32 %_11, ptr %9, align 4
; call 02_stack_alloca_and_structs::sum_array
  %total = call noundef i32 @_RNvCsfjW8e6pfy8j_27_02_stack_alloca_and_structs9sum_array(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable(32) %arr) #6
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_e90a79cded9e434983d79a378795f547, i32 noundef 8, i32 noundef %_10) #6
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_20a8b473b258104f00f2ac4fd1b5b907, i32 noundef 8, i32 noundef %_11) #6
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_2691a423b10f6d71c4997e70669305a9, i32 noundef 4, i32 noundef %area) #6
  %_20 = load i32, ptr %bonus, align 4, !noundef !1
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_fc072ab8e61f4205bdb882d5817625de, i32 noundef 5, i32 noundef %_20) #6
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_c90aa662b7398908e891dedcf90bb573, i32 noundef 7, i32 noundef %total) #6
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_b98c959d475e99953d99ecf1f2b00ecf, i32 noundef 8) #6
  %_23 = add i32 %total, %area
  %_0 = add i32 %_23, %_20
  call void @llvm.lifetime.end.p0(ptr nonnull %arr)
  call void @llvm.lifetime.end.p0(ptr nonnull %bonus)
  call void @llvm.lifetime.end.p0(ptr nonnull %r)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #4

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #5

attributes #0 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: readwrite) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #5 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #6 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
