; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_9212fdc9c45166c555fd99d5c23bb9cf = private unnamed_addr constant [56 x i8] c"examples/llvm_multilang/04_log_analytics_stress/main.rs\00", align 1
@alloc_b145d4d0a2a70209fdf0137d62fbc013 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\007\00\00\00\08\00\00\00" }>, align 8
@alloc_fbd5f466f3b72a24d0a86ca01e023c2e = private unnamed_addr constant [11 x i8] c"/api/orders", align 1
@alloc_d235e0837bf0759885c30b47a093a96e = private unnamed_addr constant [10 x i8] c"/api/users", align 1
@alloc_814761d592efe6cd6e7dbb2445f71aa4 = private unnamed_addr constant [7 x i8] c"/health", align 1
@alloc_a075a648f13fb0ad6423d64242d1a228 = private unnamed_addr constant [14 x i8] c"/static/app.js", align 1
@alloc_64fbf2c9df1949173d7d4de7b2ec6fa2 = private unnamed_addr constant [3 x i8] c"ts=", align 1
@alloc_49c0c528887d905dc13ae137afb93cfd = private unnamed_addr constant [5 x i8] c" lat=", align 1
@alloc_dd74528de36711d169e0d8d7053d1e6f = private unnamed_addr constant [7 x i8] c" bytes=", align 1
@alloc_648ee9fe551ae1d82b1814bff7e745bc = private unnamed_addr constant [6 x i8] c" path=", align 1
@alloc_d7067236a6cbbbbcaf9baf0900202ae4 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00j\00\00\00\0C\00\00\00" }>, align 8
@alloc_94486ced9224ae12299b38deb121de95 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00?\00\00\00\09\00\00\00" }>, align 8
@alloc_4ad38a4d895a53c95139a550a6fb178f = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00J\00\00\00\09\00\00\00" }>, align 8
@alloc_a8a43196faa262f01ac6eb491055d52b = private unnamed_addr constant [10 x i8] c"mem.before", align 1
@alloc_2f0c92d9daf61d8be1598211ce893f3d = private unnamed_addr constant [7 x i8] c"raw.len", align 1
@alloc_5d4ea2cf94c0186132bcb9a86707893d = private unnamed_addr constant [8 x i8] c"comp.len", align 1
@alloc_ae554f7cddd597d78c31b1406945ed50 = private unnamed_addr constant [12 x i8] c"roundtrip.ok", align 1
@alloc_e67fd6e12aa00088ec4504b69243dea9 = private unnamed_addr constant [10 x i8] c"decomp.buf", align 1
@alloc_7b3fa9ffda2355d60af6c9aeae736e5e = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00\9B\00\00\00'\00\00\00" }>, align 8
@alloc_17daab066942400d1f314429db60f5ea = private unnamed_addr constant [9 x i8] c"rec0.path", align 1
@alloc_4a5433c92e29a2af2b9af53b2e72ea10 = private unnamed_addr constant [13 x i8] c"summary.total", align 1
@alloc_6c9f4d33b96191ea7b6dfa3dccdac6a4 = private unnamed_addr constant [11 x i8] c"summary.api", align 1
@alloc_aef607d4cf60efbd7d1616c2303d08e2 = private unnamed_addr constant [14 x i8] c"summary.errors", align 1
@alloc_6fed1af854d1a35d1a245e85dc2aa60b = private unnamed_addr constant [14 x i8] c"summary.p95_us", align 1
@alloc_d173b3c468fe1b1ef0d9263ee063e082 = private unnamed_addr constant [13 x i8] c"summary.bytes", align 1
@alloc_b255ae024dacabf6346bce3b4a56e1c5 = private unnamed_addr constant [17 x i8] c"summary.path_hash", align 1
@alloc_941785b89f6c7c233f5dcfd0da80d0c4 = private unnamed_addr constant [9 x i8] c"mem.after", align 1

; main::write_u32
; Function Attrs: nounwind
define internal fastcc void @_RNvCsapUEd6f1toS_4main9write_u32(ptr noalias nofree noundef nonnull writeonly captures(none) %buf.0, i64 noundef range(i64 0, -9223372036854775808) %buf.1, ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(8) %pos, i32 noundef %0) unnamed_addr #0 {
start:
  %digits = alloca [10 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %digits)
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 dereferenceable(10) %digits, i8 0, i64 10, i1 false)
  %1 = icmp eq i32 %0, 0
  br i1 %1, label %bb1, label %bb6

bb1:                                              ; preds = %start
  %_7 = load i64, ptr %pos, align 8, !noundef !1
  %_9 = icmp ult i64 %_7, %buf.1
  br i1 %_9, label %bb2, label %panic

bb2:                                              ; preds = %bb1
  %2 = getelementptr inbounds nuw i8, ptr %buf.0, i64 %_7
  store i8 48, ptr %2, align 1
  %3 = add nuw nsw i64 %_7, 1
  store i64 %3, ptr %pos, align 8
  br label %bb13

panic:                                            ; preds = %bb1
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef %_7, i64 noundef %buf.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_94486ced9224ae12299b38deb121de95) #19
  unreachable

bb13:                                             ; preds = %bb11, %bb2
  call void @llvm.lifetime.end.p0(ptr nonnull %digits)
  ret void

bb8.preheader:                                    ; preds = %bb5.8, %bb5.7, %bb5.6, %bb5.5, %bb5.4, %bb5.3, %bb5.2, %bb5.1, %bb5, %bb6
  %.lcssa = phi i64 [ 1, %bb6 ], [ 2, %bb5 ], [ 3, %bb5.1 ], [ 4, %bb5.2 ], [ 5, %bb5.3 ], [ 6, %bb5.4 ], [ 7, %bb5.5 ], [ 8, %bb5.6 ], [ 9, %bb5.7 ], [ 10, %bb5.8 ]
  %pos.promoted = load i64, ptr %pos, align 8
  %umax = tail call i64 @llvm.umax.i64(i64 %pos.promoted, i64 %buf.1)
  br label %bb10

bb5:                                              ; preds = %bb6
  %_13.1 = urem i32 %35, 10
  %_12.1 = trunc nuw nsw i32 %_13.1 to i8
  %4 = getelementptr inbounds nuw i8, ptr %digits, i64 1
  %5 = or disjoint i8 %_12.1, 48
  store i8 %5, ptr %4, align 1
  %_10.not.1 = icmp ult i32 %0, 100
  br i1 %_10.not.1, label %bb8.preheader, label %bb5.1

bb5.1:                                            ; preds = %bb5
  %6 = udiv i32 %0, 100
  %_13.2 = urem i32 %6, 10
  %_12.2 = trunc nuw nsw i32 %_13.2 to i8
  %7 = getelementptr inbounds nuw i8, ptr %digits, i64 2
  %8 = or disjoint i8 %_12.2, 48
  store i8 %8, ptr %7, align 1
  %_10.not.2 = icmp ult i32 %0, 1000
  br i1 %_10.not.2, label %bb8.preheader, label %bb5.2

bb5.2:                                            ; preds = %bb5.1
  %9 = udiv i32 %0, 1000
  %_13.3 = urem i32 %9, 10
  %_12.3 = trunc nuw nsw i32 %_13.3 to i8
  %10 = getelementptr inbounds nuw i8, ptr %digits, i64 3
  %11 = or disjoint i8 %_12.3, 48
  store i8 %11, ptr %10, align 1
  %_10.not.3 = icmp ult i32 %0, 10000
  br i1 %_10.not.3, label %bb8.preheader, label %bb5.3

bb5.3:                                            ; preds = %bb5.2
  %12 = udiv i32 %0, 10000
  %_13.4 = urem i32 %12, 10
  %_12.4 = trunc nuw nsw i32 %_13.4 to i8
  %13 = getelementptr inbounds nuw i8, ptr %digits, i64 4
  %14 = or disjoint i8 %_12.4, 48
  store i8 %14, ptr %13, align 1
  %_10.not.4 = icmp ult i32 %0, 100000
  br i1 %_10.not.4, label %bb8.preheader, label %bb5.4

bb5.4:                                            ; preds = %bb5.3
  %15 = udiv i32 %0, 100000
  %_13.5 = urem i32 %15, 10
  %_12.5 = trunc nuw nsw i32 %_13.5 to i8
  %16 = getelementptr inbounds nuw i8, ptr %digits, i64 5
  %17 = or disjoint i8 %_12.5, 48
  store i8 %17, ptr %16, align 1
  %_10.not.5 = icmp ult i32 %0, 1000000
  br i1 %_10.not.5, label %bb8.preheader, label %bb5.5

bb5.5:                                            ; preds = %bb5.4
  %18 = udiv i32 %0, 1000000
  %_13.6 = urem i32 %18, 10
  %_12.6 = trunc nuw nsw i32 %_13.6 to i8
  %19 = getelementptr inbounds nuw i8, ptr %digits, i64 6
  %20 = or disjoint i8 %_12.6, 48
  store i8 %20, ptr %19, align 1
  %_10.not.6 = icmp ult i32 %0, 10000000
  br i1 %_10.not.6, label %bb8.preheader, label %bb5.6

bb5.6:                                            ; preds = %bb5.5
  %21 = udiv i32 %0, 10000000
  %_13.7 = urem i32 %21, 10
  %_12.7 = trunc nuw nsw i32 %_13.7 to i8
  %22 = getelementptr inbounds nuw i8, ptr %digits, i64 7
  %23 = or disjoint i8 %_12.7, 48
  store i8 %23, ptr %22, align 1
  %_10.not.7 = icmp ult i32 %0, 100000000
  br i1 %_10.not.7, label %bb8.preheader, label %bb5.7

bb5.7:                                            ; preds = %bb5.6
  %24 = udiv i32 %0, 100000000
  %_13.8 = urem i32 %24, 10
  %_12.8 = trunc nuw nsw i32 %_13.8 to i8
  %25 = getelementptr inbounds nuw i8, ptr %digits, i64 8
  %26 = or disjoint i8 %_12.8, 48
  store i8 %26, ptr %25, align 1
  %_10.not.8 = icmp ult i32 %0, 1000000000
  br i1 %_10.not.8, label %bb8.preheader, label %bb5.8

bb5.8:                                            ; preds = %bb5.7
  %27 = udiv i32 %0, 1000000000
  %_12.9 = trunc nuw nsw i32 %27 to i8
  %28 = getelementptr inbounds nuw i8, ptr %digits, i64 9
  %29 = or disjoint i8 %_12.9, 48
  store i8 %29, ptr %28, align 1
  br label %bb8.preheader

bb10:                                             ; preds = %bb8.preheader, %bb11
  %n.sroa.0.115 = phi i64 [ %.lcssa, %bb8.preheader ], [ %31, %bb11 ]
  %30 = phi i64 [ %pos.promoted, %bb8.preheader ], [ %34, %bb11 ]
  %exitcond19.not = icmp eq i64 %30, %umax
  br i1 %exitcond19.not, label %panic2, label %bb11

bb11:                                             ; preds = %bb10
  %31 = add nsw i64 %n.sroa.0.115, -1
  %32 = getelementptr inbounds nuw i8, ptr %digits, i64 %31
  %_19 = load i8, ptr %32, align 1, !noundef !1
  %33 = getelementptr inbounds nuw i8, ptr %buf.0, i64 %30
  store i8 %_19, ptr %33, align 1
  %34 = add i64 %30, 1
  store i64 %34, ptr %pos, align 8
  %_17.not = icmp eq i64 %31, 0
  br i1 %_17.not, label %bb13, label %bb10

panic2:                                           ; preds = %bb10
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef %umax, i64 noundef %buf.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_4ad38a4d895a53c95139a550a6fb178f) #19
  unreachable

bb6:                                              ; preds = %start
  %35 = udiv i32 %0, 10
  %36 = mul i32 %35, 10
  %_13.decomposed = sub i32 %0, %36
  %_12 = trunc nuw nsw i32 %_13.decomposed to i8
  %37 = or disjoint i8 %_12, 48
  store i8 %37, ptr %digits, align 1
  %_10.not = icmp ult i32 %0, 10
  br i1 %_10.not, label %bb8.preheader, label %bb5
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %_0 = tail call noundef i32 @run_pipeline(i32 noundef 128) #20
  ret i32 %_0
}

; Function Attrs: nounwind
define dso_local noundef i32 @run_pipeline(i32 noundef %n_lines) unnamed_addr #0 {
start:
  %pos.i = alloca [8 x i8], align 8
  %statuses.i = alloca [20 x i8], align 4
  %paths.i = alloca [64 x i8], align 8
  %summary = alloca [32 x i8], align 8
; call main::trace_mem_stats
  tail call void @_RNvCsapUEd6f1toS_4main15trace_mem_stats(ptr noundef nonnull @alloc_a8a43196faa262f01ac6eb491055d52b, i32 noundef 10) #20
  call void @llvm.lifetime.start.p0(ptr nonnull %paths.i), !noalias !2
  store ptr @alloc_fbd5f466f3b72a24d0a86ca01e023c2e, ptr %paths.i, align 8, !noalias !2
  %0 = getelementptr inbounds nuw i8, ptr %paths.i, i64 8
  store i64 11, ptr %0, align 8, !noalias !2
  %1 = getelementptr inbounds nuw i8, ptr %paths.i, i64 16
  store ptr @alloc_d235e0837bf0759885c30b47a093a96e, ptr %1, align 8, !noalias !2
  %2 = getelementptr inbounds nuw i8, ptr %paths.i, i64 24
  store i64 10, ptr %2, align 8, !noalias !2
  %3 = getelementptr inbounds nuw i8, ptr %paths.i, i64 32
  store ptr @alloc_814761d592efe6cd6e7dbb2445f71aa4, ptr %3, align 8, !noalias !2
  %4 = getelementptr inbounds nuw i8, ptr %paths.i, i64 40
  store i64 7, ptr %4, align 8, !noalias !2
  %5 = getelementptr inbounds nuw i8, ptr %paths.i, i64 48
  store ptr @alloc_a075a648f13fb0ad6423d64242d1a228, ptr %5, align 8, !noalias !2
  %6 = getelementptr inbounds nuw i8, ptr %paths.i, i64 56
  store i64 14, ptr %6, align 8, !noalias !2
  call void @llvm.lifetime.start.p0(ptr nonnull %statuses.i), !noalias !2
  store i32 200, ptr %statuses.i, align 4, !noalias !2
  %7 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 4
  store i32 200, ptr %7, align 4, !noalias !2
  %8 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 8
  store i32 200, ptr %8, align 4, !noalias !2
  %9 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 12
  store i32 404, ptr %9, align 4, !noalias !2
  %10 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 16
  store i32 503, ptr %10, align 4, !noalias !2
  %_10.i = zext i32 %n_lines to i64
  %_9.i = mul nuw nsw i64 %_10.i, 80
  %11 = icmp eq i32 %n_lines, 0
  br i1 %11, label %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit.thread.i, label %bb3.i.i.i

_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit.thread.i: ; preds = %start
  call void @llvm.lifetime.start.p0(ptr nonnull %pos.i), !noalias !2
  br label %bb3.i.i1

bb3.i.i.i:                                        ; preds = %start
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20, !noalias !5
; call __rustc::__rust_alloc_zeroed
  %12 = tail call noundef ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %_9.i, i64 noundef range(i64 1, 9) 1) #20, !noalias !5
  %13 = icmp eq ptr %12, null
  br i1 %13, label %bb6.i.i, label %bb15.preheader.i

bb6.i.i:                                          ; preds = %bb3.i.i.i
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef 1, i64 %_9.i) #19, !noalias !10
  unreachable

bb15.preheader.i:                                 ; preds = %bb3.i.i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %pos.i), !noalias !2
  br label %bb15.i

bb15.i:                                           ; preds = %bb17.i, %bb15.preheader.i
  %iter.sroa.0.089.i = phi i32 [ %14, %bb17.i ], [ 0, %bb15.preheader.i ]
  %storemerge88.i = phi i64 [ %19, %bb17.i ], [ 0, %bb15.preheader.i ]
  %14 = add nuw i32 %iter.sroa.0.089.i, 1
  %15 = and i32 %iter.sroa.0.089.i, 3
  %_28.i = zext nneg i32 %15 to i64
  %_26.i = mul i32 %iter.sroa.0.089.i, 131
  %_25.i = and i32 %_26.i, 8191
  %bytes.i = add nuw nsw i32 %_25.i, 256
  %_23.i = mul i32 %iter.sroa.0.089.i, 73
  %_22.i = add i32 %_23.i, 19
  %_21.i = urem i32 %_22.i, 4000
  %lat.i = add nuw nsw i32 %_21.i, 120
  %_1744.i = urem i32 %iter.sroa.0.089.i, 5
  %_17.zext.i = zext nneg i32 %_1744.i to i64
  %16 = getelementptr inbounds nuw [4 x i8], ptr %statuses.i, i64 %_17.zext.i
  %status.i = load i32, ptr %16, align 4, !noalias !2, !noundef !1
  %17 = getelementptr inbounds nuw [16 x i8], ptr %paths.i, i64 %_28.i
  %path.0.i = load ptr, ptr %17, align 8, !noalias !2, !nonnull !1, !noundef !1
  %18 = getelementptr inbounds nuw i8, ptr %17, i64 8
  %path.1.i = load i64, ptr %18, align 8, !noalias !2, !noundef !1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !11)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !14)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !16)
  %end.i.i = add nuw nsw i64 %storemerge88.i, 3
  %_10.not.i.i = icmp ugt i64 %end.i.i, %_9.i
  br i1 %_10.not.i.i, label %bb3.i.i, label %_RNvCsapUEd6f1toS_4main11write_bytes.exit.i, !prof !18

bb3.i.i:                                          ; preds = %bb15.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %storemerge88.i, i64 noundef %end.i.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b145d4d0a2a70209fdf0137d62fbc013) #19, !noalias !19
  unreachable

_RNvCsapUEd6f1toS_4main11write_bytes.exit.i:      ; preds = %bb15.i
  %_15.i = mul i32 %iter.sroa.0.089.i, 7
  %ts.i = add i32 %_15.i, 1700000000
  %_19.i.i = getelementptr inbounds nuw i8, ptr %12, i64 %storemerge88.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(3) %_19.i.i, ptr noundef nonnull readonly align 1 dereferenceable(3) @alloc_64fbf2c9df1949173d7d4de7b2ec6fa2, i64 range(i64 0, -9223372036854775808) 3, i1 false), !alias.scope !20, !noalias !24
  store i64 %end.i.i, ptr %pos.i, align 8, !alias.scope !14, !noalias !25
; call main::write_u32
  call fastcc void @_RNvCsapUEd6f1toS_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %ts.i) #20, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !26)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !29)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !31)
  %_5.i4.i = load i64, ptr %pos.i, align 8, !alias.scope !29, !noalias !33, !noundef !1
  %end.i5.i = add i64 %_5.i4.i, 8
  %_16.i6.i = icmp ugt i64 %_5.i4.i, -9
  %_10.not.i7.i = icmp ugt i64 %end.i5.i, %_9.i
  %or.cond.i8.i = or i1 %_16.i6.i, %_10.not.i7.i
  br i1 %or.cond.i8.i, label %bb3.i10.i, label %_RNvCsapUEd6f1toS_4main11write_bytes.exit11.i, !prof !18

bb3.i10.i:                                        ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %_5.i4.i, i64 noundef %end.i5.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b145d4d0a2a70209fdf0137d62fbc013) #19, !noalias !34
  unreachable

_RNvCsapUEd6f1toS_4main11write_bytes.exit11.i:    ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit.i
  %_19.i9.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i4.i
  store i64 4428012001347007264, ptr %_19.i9.i, align 1, !alias.scope !35, !noalias !39
  store i64 %end.i5.i, ptr %pos.i, align 8, !alias.scope !29, !noalias !33
; call main::write_u32
  call fastcc void @_RNvCsapUEd6f1toS_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %status.i) #20, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !40)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !43)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !45)
  %_5.i12.i = load i64, ptr %pos.i, align 8, !alias.scope !43, !noalias !47, !noundef !1
  %end.i13.i = add i64 %_5.i12.i, 5
  %_16.i14.i = icmp ugt i64 %_5.i12.i, -6
  %_10.not.i15.i = icmp ugt i64 %end.i13.i, %_9.i
  %or.cond.i16.i = or i1 %_16.i14.i, %_10.not.i15.i
  br i1 %or.cond.i16.i, label %bb3.i18.i, label %_RNvCsapUEd6f1toS_4main11write_bytes.exit19.i, !prof !18

bb3.i18.i:                                        ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit11.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %_5.i12.i, i64 noundef %end.i13.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b145d4d0a2a70209fdf0137d62fbc013) #19, !noalias !48
  unreachable

_RNvCsapUEd6f1toS_4main11write_bytes.exit19.i:    ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit11.i
  %_19.i17.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i12.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(5) %_19.i17.i, ptr noundef nonnull readonly align 1 dereferenceable(5) @alloc_49c0c528887d905dc13ae137afb93cfd, i64 range(i64 0, -9223372036854775808) 5, i1 false), !alias.scope !49, !noalias !53
  store i64 %end.i13.i, ptr %pos.i, align 8, !alias.scope !43, !noalias !47
; call main::write_u32
  call fastcc void @_RNvCsapUEd6f1toS_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %lat.i) #20, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !54)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !57)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !59)
  %_5.i20.i = load i64, ptr %pos.i, align 8, !alias.scope !57, !noalias !61, !noundef !1
  %end.i21.i = add i64 %_5.i20.i, 7
  %_16.i22.i = icmp ugt i64 %_5.i20.i, -8
  %_10.not.i23.i = icmp ugt i64 %end.i21.i, %_9.i
  %or.cond.i24.i = or i1 %_16.i22.i, %_10.not.i23.i
  br i1 %or.cond.i24.i, label %bb3.i26.i, label %_RNvCsapUEd6f1toS_4main11write_bytes.exit27.i, !prof !18

bb3.i26.i:                                        ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit19.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %_5.i20.i, i64 noundef %end.i21.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b145d4d0a2a70209fdf0137d62fbc013) #19, !noalias !62
  unreachable

_RNvCsapUEd6f1toS_4main11write_bytes.exit27.i:    ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit19.i
  %_19.i25.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i20.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(7) %_19.i25.i, ptr noundef nonnull readonly align 1 dereferenceable(7) @alloc_dd74528de36711d169e0d8d7053d1e6f, i64 range(i64 0, -9223372036854775808) 7, i1 false), !alias.scope !63, !noalias !67
  store i64 %end.i21.i, ptr %pos.i, align 8, !alias.scope !57, !noalias !61
; call main::write_u32
  call fastcc void @_RNvCsapUEd6f1toS_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %bytes.i) #20, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !68)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !71)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !73)
  %_5.i28.i = load i64, ptr %pos.i, align 8, !alias.scope !71, !noalias !75, !noundef !1
  %end.i29.i = add i64 %_5.i28.i, 6
  %_16.i30.i = icmp ugt i64 %_5.i28.i, -7
  %_10.not.i31.i = icmp ugt i64 %end.i29.i, %_9.i
  %or.cond.i32.i = or i1 %_16.i30.i, %_10.not.i31.i
  br i1 %or.cond.i32.i, label %bb3.i34.i, label %_RNvCsapUEd6f1toS_4main11write_bytes.exit35.i, !prof !18

bb3.i34.i:                                        ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit27.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %_5.i28.i, i64 noundef %end.i29.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b145d4d0a2a70209fdf0137d62fbc013) #19, !noalias !76
  unreachable

_RNvCsapUEd6f1toS_4main11write_bytes.exit35.i:    ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit27.i
  %_19.i33.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i28.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(6) %_19.i33.i, ptr noundef nonnull readonly align 1 dereferenceable(6) @alloc_648ee9fe551ae1d82b1814bff7e745bc, i64 range(i64 0, -9223372036854775808) 6, i1 false), !alias.scope !77, !noalias !81
  tail call void @llvm.experimental.noalias.scope.decl(metadata !82)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !85)
  %end.i37.i = add i64 %end.i29.i, %path.1.i
  %_16.i38.i = icmp ult i64 %end.i37.i, %end.i29.i
  %_10.not.i39.i = icmp ugt i64 %end.i37.i, %_9.i
  %or.cond.i40.i = or i1 %_16.i38.i, %_10.not.i39.i
  br i1 %or.cond.i40.i, label %bb3.i42.i, label %_RNvCsapUEd6f1toS_4main11write_bytes.exit43.i, !prof !18

bb3.i42.i:                                        ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit35.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %end.i29.i, i64 noundef %end.i37.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b145d4d0a2a70209fdf0137d62fbc013) #19, !noalias !87
  unreachable

_RNvCsapUEd6f1toS_4main11write_bytes.exit43.i:    ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit35.i
  %_19.i41.i = getelementptr inbounds nuw i8, ptr %12, i64 %end.i29.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %_19.i41.i, ptr nonnull readonly align 1 %path.0.i, i64 range(i64 0, -9223372036854775808) %path.1.i, i1 false), !alias.scope !89, !noalias !93
  %_77.i = icmp ult i64 %end.i37.i, %_9.i
  br i1 %_77.i, label %bb17.i, label %panic2.i

bb17.i:                                           ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit43.i
  %_65.i = getelementptr inbounds nuw i8, ptr %12, i64 %end.i37.i
  store i8 10, ptr %_65.i, align 1, !noalias !2
  %19 = add nuw nsw i64 %end.i37.i, 1
  store i64 %19, ptr %pos.i, align 8, !noalias !2
  %exitcond.not.i = icmp eq i32 %14, %n_lines
  br i1 %exitcond.not.i, label %bb3.i.i1, label %bb15.i

panic2.i:                                         ; preds = %_RNvCsapUEd6f1toS_4main11write_bytes.exit43.i
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef %end.i37.i, i64 noundef %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d7067236a6cbbbbcaf9baf0900202ae4) #19, !noalias !2
  unreachable

bb3.i.i1:                                         ; preds = %bb17.i, %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit.thread.i
  %20 = phi ptr [ inttoptr (i64 1 to ptr), %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit.thread.i ], [ %12, %bb17.i ]
  %storemerge.lcssa.i = phi i64 [ 0, %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit.thread.i ], [ %19, %bb17.i ]
  call void @llvm.lifetime.end.p0(ptr nonnull %pos.i), !noalias !2
  call void @llvm.lifetime.end.p0(ptr nonnull %statuses.i), !noalias !2
  call void @llvm.lifetime.end.p0(ptr nonnull %paths.i), !noalias !2
; call main::fnv1a_32
  %orig_hash = tail call noundef i32 @_RNvCsapUEd6f1toS_4main8fnv1a_32(ptr noundef nonnull %20, i64 noundef %storemerge.lcssa.i) #20
  %_10 = shl nuw nsw i64 %storemerge.lcssa.i, 1
  %_9 = add nuw nsw i64 %_10, 16
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20, !noalias !94
; call __rustc::__rust_alloc_zeroed
  %21 = tail call noundef ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %_9, i64 noundef range(i64 1, 9) 1) #20, !noalias !94
  %22 = icmp eq ptr %21, null
  br i1 %22, label %bb6.i, label %bb15.i.i3

bb6.i:                                            ; preds = %bb3.i.i1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef 1, i64 %_9) #19, !noalias !99
  unreachable

bb15.i.i3:                                        ; preds = %bb3.i.i1
; call main::rle_compress
  %comp_len = tail call noundef i64 @_RNvCsapUEd6f1toS_4main12rle_compress(ptr noundef nonnull %20, i64 noundef %storemerge.lcssa.i, ptr noundef nonnull %21, i64 noundef %_9) #20
  %23 = icmp eq i64 %storemerge.lcssa.i, 0
  br i1 %23, label %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit9, label %bb3.i.i4

bb3.i.i4:                                         ; preds = %bb15.i.i3
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20, !noalias !100
; call __rustc::__rust_alloc_zeroed
  %24 = tail call noundef ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %storemerge.lcssa.i, i64 noundef range(i64 1, 9) 1) #20, !noalias !100
  %25 = icmp eq ptr %24, null
  br i1 %25, label %bb6.i7, label %bb10.i.i5

bb10.i.i5:                                        ; preds = %bb3.i.i4
  %26 = ptrtoint ptr %24 to i64
  br label %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit9

bb6.i7:                                           ; preds = %bb3.i.i4
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef 1, i64 %storemerge.lcssa.i) #19, !noalias !105
  unreachable

_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit9: ; preds = %bb15.i.i3, %bb10.i.i5
  %_8.sroa.10.0.i6 = phi i64 [ %26, %bb10.i.i5 ], [ 1, %bb15.i.i3 ]
  %27 = inttoptr i64 %_8.sroa.10.0.i6 to ptr
; call main::rle_decompress
  %decomp_len = tail call noundef i64 @_RNvCsapUEd6f1toS_4main14rle_decompress(ptr noundef nonnull %21, i64 noundef %comp_len, ptr noundef nonnull %27, i64 noundef %storemerge.lcssa.i) #20
; call main::fnv1a_32
  %decomp_hash = tail call noundef i32 @_RNvCsapUEd6f1toS_4main8fnv1a_32(ptr noundef nonnull %27, i64 noundef %decomp_len) #20
  %_23 = trunc i64 %storemerge.lcssa.i to i32
; call main::trace_i32
  tail call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_2f0c92d9daf61d8be1598211ce893f3d, i32 noundef 7, i32 noundef %_23) #20
  %_25 = trunc i64 %comp_len to i32
; call main::trace_i32
  tail call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_5d4ea2cf94c0186132bcb9a86707893d, i32 noundef 8, i32 noundef %_25) #20
  %_28 = icmp eq i64 %storemerge.lcssa.i, %decomp_len
  %_29 = icmp eq i32 %orig_hash, %decomp_hash
  %or.cond = and i1 %_28, %_29
  %. = zext i1 %or.cond to i32
; call main::trace_i32
  tail call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_ae554f7cddd597d78c31b1406945ed50, i32 noundef 12, i32 noundef %.) #20
  %28 = shl nuw nsw i64 %_10.i, 5
  br i1 %11, label %panic.critedge, label %bb3.i.i10

bb3.i.i10:                                        ; preds = %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit9
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #20, !noalias !106
; call __rustc::__rust_alloc_zeroed
  %_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed = tail call align 8 ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 %28, i64 8)
  %29 = icmp eq ptr %_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed, null
  br i1 %29, label %bb3.i, label %bb5.i.i.preheader

bb5.i.i.preheader:                                ; preds = %bb3.i.i10
; call main::parse_logs
  %n_parsed = tail call noundef i64 @_RNvCsapUEd6f1toS_4main10parse_logs(ptr noundef nonnull %27, i64 noundef %decomp_len, ptr noundef nonnull %_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed, i64 noundef %_10.i) #20
; call main::trace_handle
  tail call void @_RNvCsapUEd6f1toS_4main12trace_handle(ptr noundef nonnull @alloc_e67fd6e12aa00088ec4504b69243dea9, i32 noundef 10, ptr noundef nonnull %27) #20
  %30 = getelementptr inbounds nuw i8, ptr %_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed, i64 16
  %_40 = load ptr, ptr %30, align 8, !noundef !1
; call main::trace_handle
  tail call void @_RNvCsapUEd6f1toS_4main12trace_handle(ptr noundef nonnull @alloc_17daab066942400d1f314429db60f5ea, i32 noundef 9, ptr noundef %_40) #20
  call void @llvm.lifetime.start.p0(ptr nonnull %summary)
  %31 = getelementptr inbounds nuw i8, ptr %summary, i64 4
  %32 = getelementptr inbounds nuw i8, ptr %summary, i64 8
  %33 = getelementptr inbounds nuw i8, ptr %summary, i64 12
  %34 = getelementptr inbounds nuw i8, ptr %summary, i64 16
  %35 = getelementptr inbounds nuw i8, ptr %summary, i64 24
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(28) %summary, i8 0, i64 28, i1 false)
; call main::analyze_logs
  call void @_RNvCsapUEd6f1toS_4main12analyze_logs(ptr noundef nonnull %_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed, i64 noundef %n_parsed, ptr noundef nonnull %summary) #20
  %_48 = load i32, ptr %summary, align 8, !noundef !1
; call main::trace_i32
  call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_4a5433c92e29a2af2b9af53b2e72ea10, i32 noundef 13, i32 noundef %_48) #20
  %_51 = load i32, ptr %31, align 4, !noundef !1
; call main::trace_i32
  call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_6c9f4d33b96191ea7b6dfa3dccdac6a4, i32 noundef 11, i32 noundef %_51) #20
  %_54 = load i32, ptr %32, align 8, !noundef !1
; call main::trace_i32
  call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_aef607d4cf60efbd7d1616c2303d08e2, i32 noundef 14, i32 noundef %_54) #20
  %_57 = load i32, ptr %33, align 4, !noundef !1
; call main::trace_i32
  call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_6fed1af854d1a35d1a245e85dc2aa60b, i32 noundef 14, i32 noundef %_57) #20
  %_60 = load i64, ptr %34, align 8, !noundef !1
; call main::trace_i64
  call void @_RNvCsapUEd6f1toS_4main9trace_i64(ptr noundef nonnull @alloc_d173b3c468fe1b1ef0d9263ee063e082, i32 noundef 13, i64 noundef %_60) #20
  %_63 = load i32, ptr %35, align 8, !noundef !1
; call main::trace_i32
  call void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef nonnull @alloc_b255ae024dacabf6346bce3b4a56e1c5, i32 noundef 17, i32 noundef %_63) #20
  %_66 = load i32, ptr %summary, align 8, !noundef !1
  %_68 = load i32, ptr %31, align 4, !noundef !1
  %_70 = load i32, ptr %32, align 8, !noundef !1
  call void @llvm.lifetime.end.p0(ptr nonnull %summary)
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed, i64 noundef range(i64 1, 0) %28, i64 noundef range(i64 1, 9) 8) #20, !noalias !112
  br i1 %23, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main.exit21, label %bb6.i.i.i.i12

bb3.i:                                            ; preds = %bb3.i.i10
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef 8, i64 %28) #19, !noalias !121
  unreachable

bb6.i.i.i.i12:                                    ; preds = %bb5.i.i.preheader
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %27, i64 noundef range(i64 1, 0) %storemerge.lcssa.i, i64 noundef range(i64 1, 9) 1) #20, !noalias !122
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main.exit21

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main.exit21: ; preds = %bb5.i.i.preheader, %bb6.i.i.i.i12
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %21, i64 noundef range(i64 1, 0) %_9, i64 noundef range(i64 1, 9) 1) #20, !noalias !131
  %_64 = add i32 %_68, %_66
  %ret = add i32 %_64, %_70
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %20, i64 noundef range(i64 1, 0) %_9.i, i64 noundef range(i64 1, 9) 1) #20, !noalias !140
; call main::trace_mem_stats
  call void @_RNvCsapUEd6f1toS_4main15trace_mem_stats(ptr noundef nonnull @alloc_941785b89f6c7c233f5dcfd0da80d0c4, i32 noundef 9) #20
  ret i32 %ret

panic.critedge:                                   ; preds = %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main.exit9
; call main::parse_logs
  %n_parsed.c = tail call noundef i64 @_RNvCsapUEd6f1toS_4main10parse_logs(ptr noundef nonnull %27, i64 noundef %decomp_len, ptr noundef nonnull inttoptr (i64 8 to ptr), i64 noundef %_10.i) #20
; call main::trace_handle
  tail call void @_RNvCsapUEd6f1toS_4main12trace_handle(ptr noundef nonnull @alloc_e67fd6e12aa00088ec4504b69243dea9, i32 noundef 10, ptr noundef nonnull %27) #20
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef 0, i64 noundef 0, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_7b3fa9ffda2355d60af6c9aeae736e5e) #19
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #3

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef, i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #5

; main::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #6

; main::trace_i64
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main9trace_i64(ptr noundef, i32 noundef, i64 noundef) unnamed_addr #7

; main::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #8

; main::trace_handle
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main12trace_handle(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #9

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #10

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc_zeroed
; Function Attrs: nounwind allockind("alloc,zeroed,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #11

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #12

; main::fnv1a_32
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCsapUEd6f1toS_4main8fnv1a_32(ptr noundef, i64 noundef) unnamed_addr #13

; main::rle_compress
; Function Attrs: nounwind
declare dso_local noundef i64 @_RNvCsapUEd6f1toS_4main12rle_compress(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #14

; main::rle_decompress
; Function Attrs: nounwind
declare dso_local noundef i64 @_RNvCsapUEd6f1toS_4main14rle_decompress(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #15

; main::parse_logs
; Function Attrs: nounwind
declare dso_local noundef i64 @_RNvCsapUEd6f1toS_4main10parse_logs(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #16

; main::analyze_logs
; Function Attrs: nounwind
declare dso_local void @_RNvCsapUEd6f1toS_4main12analyze_logs(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #17

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #18

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #4 = { cold noinline noreturn nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #7 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i64" }
attributes #8 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #9 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_handle" }
attributes #10 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #11 = { nounwind allockind("alloc,zeroed,aligned") allocsize(0) "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #12 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #13 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="codec" "wasm-import-name"="fnv1a_32" }
attributes #14 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="codec" "wasm-import-name"="rle_compress" }
attributes #15 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="codec" "wasm-import-name"="rle_decompress" }
attributes #16 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="parser" "wasm-import-name"="parse_logs" }
attributes #17 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="analytics" "wasm-import-name"="analyze_logs" }
attributes #18 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #19 = { noreturn nounwind }
attributes #20 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RNvCsapUEd6f1toS_4main13generate_logs: %_0"}
!4 = distinct !{!4, !"_RNvCsapUEd6f1toS_4main13generate_logs"}
!5 = !{!6, !8, !3}
!6 = distinct !{!6, !7, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main: %_0"}
!7 = distinct !{!7, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main"}
!8 = distinct !{!8, !9, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main: %v"}
!9 = distinct !{!9, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main"}
!10 = !{!8, !3}
!11 = !{!12}
!12 = distinct !{!12, !13, !"_RNvCsapUEd6f1toS_4main11write_bytes: %buf.0"}
!13 = distinct !{!13, !"_RNvCsapUEd6f1toS_4main11write_bytes"}
!14 = !{!15}
!15 = distinct !{!15, !13, !"_RNvCsapUEd6f1toS_4main11write_bytes: %pos"}
!16 = !{!17}
!17 = distinct !{!17, !13, !"_RNvCsapUEd6f1toS_4main11write_bytes: %src.0"}
!18 = !{!"branch_weights", i32 4001, i32 4000000}
!19 = !{!12, !15, !17, !3}
!20 = !{!21, !23, !12, !17}
!21 = distinct !{!21, !22, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %dest.0"}
!22 = distinct !{!22, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main"}
!23 = distinct !{!23, !22, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %src.0"}
!24 = !{!15, !3}
!25 = !{!12, !17, !3}
!26 = !{!27}
!27 = distinct !{!27, !28, !"_RNvCsapUEd6f1toS_4main11write_bytes: %buf.0"}
!28 = distinct !{!28, !"_RNvCsapUEd6f1toS_4main11write_bytes"}
!29 = !{!30}
!30 = distinct !{!30, !28, !"_RNvCsapUEd6f1toS_4main11write_bytes: %pos"}
!31 = !{!32}
!32 = distinct !{!32, !28, !"_RNvCsapUEd6f1toS_4main11write_bytes: %src.0"}
!33 = !{!27, !32, !3}
!34 = !{!27, !30, !32, !3}
!35 = !{!36, !38, !27, !32}
!36 = distinct !{!36, !37, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %dest.0"}
!37 = distinct !{!37, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main"}
!38 = distinct !{!38, !37, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %src.0"}
!39 = !{!30, !3}
!40 = !{!41}
!41 = distinct !{!41, !42, !"_RNvCsapUEd6f1toS_4main11write_bytes: %buf.0"}
!42 = distinct !{!42, !"_RNvCsapUEd6f1toS_4main11write_bytes"}
!43 = !{!44}
!44 = distinct !{!44, !42, !"_RNvCsapUEd6f1toS_4main11write_bytes: %pos"}
!45 = !{!46}
!46 = distinct !{!46, !42, !"_RNvCsapUEd6f1toS_4main11write_bytes: %src.0"}
!47 = !{!41, !46, !3}
!48 = !{!41, !44, !46, !3}
!49 = !{!50, !52, !41, !46}
!50 = distinct !{!50, !51, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %dest.0"}
!51 = distinct !{!51, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main"}
!52 = distinct !{!52, !51, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %src.0"}
!53 = !{!44, !3}
!54 = !{!55}
!55 = distinct !{!55, !56, !"_RNvCsapUEd6f1toS_4main11write_bytes: %buf.0"}
!56 = distinct !{!56, !"_RNvCsapUEd6f1toS_4main11write_bytes"}
!57 = !{!58}
!58 = distinct !{!58, !56, !"_RNvCsapUEd6f1toS_4main11write_bytes: %pos"}
!59 = !{!60}
!60 = distinct !{!60, !56, !"_RNvCsapUEd6f1toS_4main11write_bytes: %src.0"}
!61 = !{!55, !60, !3}
!62 = !{!55, !58, !60, !3}
!63 = !{!64, !66, !55, !60}
!64 = distinct !{!64, !65, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %dest.0"}
!65 = distinct !{!65, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main"}
!66 = distinct !{!66, !65, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %src.0"}
!67 = !{!58, !3}
!68 = !{!69}
!69 = distinct !{!69, !70, !"_RNvCsapUEd6f1toS_4main11write_bytes: %buf.0"}
!70 = distinct !{!70, !"_RNvCsapUEd6f1toS_4main11write_bytes"}
!71 = !{!72}
!72 = distinct !{!72, !70, !"_RNvCsapUEd6f1toS_4main11write_bytes: %pos"}
!73 = !{!74}
!74 = distinct !{!74, !70, !"_RNvCsapUEd6f1toS_4main11write_bytes: %src.0"}
!75 = !{!69, !74, !3}
!76 = !{!69, !72, !74, !3}
!77 = !{!78, !80, !69, !74}
!78 = distinct !{!78, !79, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %dest.0"}
!79 = distinct !{!79, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main"}
!80 = distinct !{!80, !79, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %src.0"}
!81 = !{!72, !3}
!82 = !{!83}
!83 = distinct !{!83, !84, !"_RNvCsapUEd6f1toS_4main11write_bytes: %buf.0"}
!84 = distinct !{!84, !"_RNvCsapUEd6f1toS_4main11write_bytes"}
!85 = !{!86}
!86 = distinct !{!86, !84, !"_RNvCsapUEd6f1toS_4main11write_bytes: %src.0"}
!87 = !{!83, !88, !86, !3}
!88 = distinct !{!88, !84, !"_RNvCsapUEd6f1toS_4main11write_bytes: %pos"}
!89 = !{!90, !92, !83, !86}
!90 = distinct !{!90, !91, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %dest.0"}
!91 = distinct !{!91, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main"}
!92 = distinct !{!92, !91, !"_RINvNtCs3BrL5760FL7_4core5slice20copy_from_slice_implhECsapUEd6f1toS_4main: %src.0"}
!93 = !{!88, !3}
!94 = !{!95, !97}
!95 = distinct !{!95, !96, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main: %_0"}
!96 = distinct !{!96, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main"}
!97 = distinct !{!97, !98, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main: %v"}
!98 = distinct !{!98, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main"}
!99 = !{!97}
!100 = !{!101, !103}
!101 = distinct !{!101, !102, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main: %_0"}
!102 = distinct !{!102, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main"}
!103 = distinct !{!103, !104, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main: %v"}
!104 = distinct !{!104, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsapUEd6f1toS_4main"}
!105 = !{!103}
!106 = !{!107, !109, !111}
!107 = distinct !{!107, !108, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main: %_0"}
!108 = distinct !{!108, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsapUEd6f1toS_4main"}
!109 = distinct !{!109, !110, !"_RINvXNtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemNtCsapUEd6f1toS_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_: %_0"}
!110 = distinct !{!110, !"_RINvXNtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemNtCsapUEd6f1toS_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_"}
!111 = distinct !{!111, !110, !"_RINvXNtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemNtCsapUEd6f1toS_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_: %elem"}
!112 = !{!113, !115, !117, !119}
!113 = distinct !{!113, !114, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!114 = distinct !{!114, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!115 = distinct !{!115, !116, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecNtCsapUEd6f1toS_4main9LogRecordENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBO_: %self"}
!116 = distinct !{!116, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecNtCsapUEd6f1toS_4main9LogRecordENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBO_"}
!117 = distinct !{!117, !118, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecNtCsapUEd6f1toS_4main9LogRecordEEB1h_: %_1"}
!118 = distinct !{!118, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecNtCsapUEd6f1toS_4main9LogRecordEEB1h_"}
!119 = distinct !{!119, !120, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCsapUEd6f1toS_4main9LogRecordEEB1a_: %_1"}
!120 = distinct !{!120, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCsapUEd6f1toS_4main9LogRecordEEB1a_"}
!121 = !{!109, !111}
!122 = !{!123, !125, !127, !129}
!123 = distinct !{!123, !124, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!124 = distinct !{!124, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!125 = distinct !{!125, !126, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVechENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!126 = distinct !{!126, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVechENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!127 = distinct !{!127, !128, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVechEECsapUEd6f1toS_4main: %_1"}
!128 = distinct !{!128, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVechEECsapUEd6f1toS_4main"}
!129 = distinct !{!129, !130, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main: %_1"}
!130 = distinct !{!130, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main"}
!131 = !{!132, !134, !136, !138}
!132 = distinct !{!132, !133, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!133 = distinct !{!133, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!134 = distinct !{!134, !135, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVechENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!135 = distinct !{!135, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVechENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!136 = distinct !{!136, !137, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVechEECsapUEd6f1toS_4main: %_1"}
!137 = distinct !{!137, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVechEECsapUEd6f1toS_4main"}
!138 = distinct !{!138, !139, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main: %_1"}
!139 = distinct !{!139, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main"}
!140 = !{!141, !143, !145, !147}
!141 = distinct !{!141, !142, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!142 = distinct !{!142, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!143 = distinct !{!143, !144, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVechENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!144 = distinct !{!144, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVechENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!145 = distinct !{!145, !146, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVechEECsapUEd6f1toS_4main: %_1"}
!146 = distinct !{!146, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVechEECsapUEd6f1toS_4main"}
!147 = distinct !{!147, !148, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main: %_1"}
!148 = distinct !{!148, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VechEECsapUEd6f1toS_4main"}
