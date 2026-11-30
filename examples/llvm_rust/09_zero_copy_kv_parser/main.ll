; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_0ff8d393a146305d2fabb6a4ee191845 = private unnamed_addr constant [34 x i8] c"host=localhost;port=8080;mode=fast", align 1
@alloc_3c4636491fa4307606368e8d005b0b9b = private unnamed_addr constant [9 x i8] c"input_buf", align 1
@alloc_cf49a750d6fbb7528728207623c220d8 = private unnamed_addr constant [5 x i8] c"count", align 1
@alloc_8f5f38b2e97d276ddd179ef20997fca8 = private unnamed_addr constant [2 x i8] c"k0", align 1
@alloc_4fdc182f7ad16f33883e312fa459f448 = private unnamed_addr constant [2 x i8] c"v0", align 1
@alloc_3444bebb799f1a86dc470040ceae6e77 = private unnamed_addr constant [2 x i8] c"k1", align 1
@alloc_4708833df625061546a6b3f99554ca2c = private unnamed_addr constant [2 x i8] c"v1", align 1
@alloc_bc47beb9c5d19eb08489e57f9cbe2b1d = private unnamed_addr constant [2 x i8] c"k2", align 1
@alloc_8f96945e3024e6985f2e60d09c120143 = private unnamed_addr constant [2 x i8] c"v2", align 1
@alloc_e1a2fc61cccbe86aedb1eda70d1cfced = private unnamed_addr constant [6 x i8] c"v2_ptr", align 1

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %entries = alloca [96 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %entries)
  store ptr inttoptr (i64 1 to ptr), ptr %entries, align 8
  %_3.sroa.4.0..sroa_idx = getelementptr inbounds nuw i8, ptr %entries, i64 8
  store i64 0, ptr %_3.sroa.4.0..sroa_idx, align 8
  %_3.sroa.5.0..sroa_idx = getelementptr inbounds nuw i8, ptr %entries, i64 16
  store ptr inttoptr (i64 1 to ptr), ptr %_3.sroa.5.0..sroa_idx, align 8
  %_3.sroa.6.0..sroa_idx = getelementptr inbounds nuw i8, ptr %entries, i64 24
  store i64 0, ptr %_3.sroa.6.0..sroa_idx, align 8
  %0 = getelementptr inbounds nuw i8, ptr %entries, i64 32
  store ptr inttoptr (i64 1 to ptr), ptr %0, align 8
  %_3.sroa.4.0..sroa_idx.1 = getelementptr inbounds nuw i8, ptr %entries, i64 40
  store i64 0, ptr %_3.sroa.4.0..sroa_idx.1, align 8
  %_3.sroa.5.0..sroa_idx.1 = getelementptr inbounds nuw i8, ptr %entries, i64 48
  store ptr inttoptr (i64 1 to ptr), ptr %_3.sroa.5.0..sroa_idx.1, align 8
  %_3.sroa.6.0..sroa_idx.1 = getelementptr inbounds nuw i8, ptr %entries, i64 56
  store i64 0, ptr %_3.sroa.6.0..sroa_idx.1, align 8
  %1 = getelementptr inbounds nuw i8, ptr %entries, i64 64
  store ptr inttoptr (i64 1 to ptr), ptr %1, align 8
  %_3.sroa.4.0..sroa_idx.2 = getelementptr inbounds nuw i8, ptr %entries, i64 72
  store i64 0, ptr %_3.sroa.4.0..sroa_idx.2, align 8
  %_3.sroa.5.0..sroa_idx.2 = getelementptr inbounds nuw i8, ptr %entries, i64 80
  store ptr inttoptr (i64 1 to ptr), ptr %_3.sroa.5.0..sroa_idx.2, align 8
  %_3.sroa.6.0..sroa_idx.2 = getelementptr inbounds nuw i8, ptr %entries, i64 88
  store i64 0, ptr %_3.sroa.6.0..sroa_idx.2, align 8
; call optrich_host::ffi::trace_handle
  tail call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi12trace_handle(ptr noundef nonnull @alloc_3c4636491fa4307606368e8d005b0b9b, i32 noundef 9, ptr noundef nonnull @alloc_0ff8d393a146305d2fabb6a4ee191845) #6
; call parser::parse_kv
  %n = call noundef i64 @_RNvCsgmq5gzplP5h_6parser8parse_kv(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_0ff8d393a146305d2fabb6a4ee191845, i64 noundef 34, ptr noalias nofree noundef nonnull align 8 %entries, i64 noundef 3) #6
  %_0 = trunc i64 %n to i32
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_cf49a750d6fbb7528728207623c220d8, i32 noundef 5, i32 noundef %_0) #6
  %_18.0 = load ptr, ptr %entries, align 8, !nonnull !1, !noundef !1
  %_18.1 = load i64, ptr %_3.sroa.4.0..sroa_idx, align 8, !noundef !1
  %_44 = trunc i64 %_18.1 to i32
; call optrich_host::ffi::trace_str
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_8f5f38b2e97d276ddd179ef20997fca8, i32 noundef 2, ptr noundef nonnull %_18.0, i32 noundef %_44) #6
  %_19.0 = load ptr, ptr %_3.sroa.5.0..sroa_idx, align 8, !nonnull !1, !noundef !1
  %_19.1 = load i64, ptr %_3.sroa.6.0..sroa_idx, align 8, !noundef !1
  %_54 = trunc i64 %_19.1 to i32
; call optrich_host::ffi::trace_str
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_4fdc182f7ad16f33883e312fa459f448, i32 noundef 2, ptr noundef nonnull %_19.0, i32 noundef %_54) #6
  %_20.0 = load ptr, ptr %0, align 8, !nonnull !1, !noundef !1
  %2 = getelementptr inbounds nuw i8, ptr %entries, i64 40
  %_20.1 = load i64, ptr %2, align 8, !noundef !1
  %_64 = trunc i64 %_20.1 to i32
; call optrich_host::ffi::trace_str
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_3444bebb799f1a86dc470040ceae6e77, i32 noundef 2, ptr noundef nonnull %_20.0, i32 noundef %_64) #6
  %3 = getelementptr inbounds nuw i8, ptr %entries, i64 48
  %_21.0 = load ptr, ptr %3, align 8, !nonnull !1, !noundef !1
  %4 = getelementptr inbounds nuw i8, ptr %entries, i64 56
  %_21.1 = load i64, ptr %4, align 8, !noundef !1
  %_74 = trunc i64 %_21.1 to i32
; call optrich_host::ffi::trace_str
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_4708833df625061546a6b3f99554ca2c, i32 noundef 2, ptr noundef nonnull %_21.0, i32 noundef %_74) #6
  %_22.0 = load ptr, ptr %1, align 8, !nonnull !1, !noundef !1
  %5 = getelementptr inbounds nuw i8, ptr %entries, i64 72
  %_22.1 = load i64, ptr %5, align 8, !noundef !1
  %_84 = trunc i64 %_22.1 to i32
; call optrich_host::ffi::trace_str
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_bc47beb9c5d19eb08489e57f9cbe2b1d, i32 noundef 2, ptr noundef nonnull %_22.0, i32 noundef %_84) #6
  %6 = getelementptr inbounds nuw i8, ptr %entries, i64 80
  %_23.0 = load ptr, ptr %6, align 8, !nonnull !1, !noundef !1
  %7 = getelementptr inbounds nuw i8, ptr %entries, i64 88
  %_23.1 = load i64, ptr %7, align 8, !noundef !1
  %_94 = trunc i64 %_23.1 to i32
; call optrich_host::ffi::trace_str
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef nonnull @alloc_8f96945e3024e6985f2e60d09c120143, i32 noundef 2, ptr noundef nonnull %_23.0, i32 noundef %_94) #6
  %_24.0 = load ptr, ptr %6, align 8, !nonnull !1, !noundef !1
; call optrich_host::ffi::trace_handle
  call void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi12trace_handle(ptr noundef nonnull @alloc_e1a2fc61cccbe86aedb1eda70d1cfced, i32 noundef 6, ptr noundef nonnull %_24.0) #6
  call void @llvm.lifetime.end.p0(ptr nonnull %entries)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; optrich_host::ffi::trace_handle
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi12trace_handle(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #2

; parser::parse_kv
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvCsgmq5gzplP5h_6parser8parse_kv(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance), i64 noundef range(i64 0, -9223372036854775808), ptr noalias nofree noundef nonnull align 8, i64 noundef range(i64 0, 288230376151711744)) unnamed_addr #3

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #4

; optrich_host::ffi::trace_str
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsgKdao3jMUNy_12optrich_host3ffi9trace_str(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #5

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_handle" }
attributes #3 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #5 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_str" }
attributes #6 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{}
