; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_9212fdc9c45166c555fd99d5c23bb9cf = private unnamed_addr constant [56 x i8] c"examples/llvm_multilang/04_log_analytics_stress/main.rs\00", align 1, !guid !0
@alloc_d2dc21d58d063f430c7eb0a52d1da8d8 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00+\00\00\00\08\00\00\00" }>, align 8, !guid !1
@alloc_fbd5f466f3b72a24d0a86ca01e023c2e = private unnamed_addr constant [11 x i8] c"/api/orders", align 1, !guid !2
@alloc_d235e0837bf0759885c30b47a093a96e = private unnamed_addr constant [10 x i8] c"/api/users", align 1, !guid !3
@alloc_814761d592efe6cd6e7dbb2445f71aa4 = private unnamed_addr constant [7 x i8] c"/health", align 1, !guid !4
@alloc_a075a648f13fb0ad6423d64242d1a228 = private unnamed_addr constant [14 x i8] c"/static/app.js", align 1, !guid !5
@alloc_64fbf2c9df1949173d7d4de7b2ec6fa2 = private unnamed_addr constant [3 x i8] c"ts=", align 1, !guid !6
@alloc_49c0c528887d905dc13ae137afb93cfd = private unnamed_addr constant [5 x i8] c" lat=", align 1, !guid !7
@alloc_dd74528de36711d169e0d8d7053d1e6f = private unnamed_addr constant [7 x i8] c" bytes=", align 1, !guid !8
@alloc_648ee9fe551ae1d82b1814bff7e745bc = private unnamed_addr constant [6 x i8] c" path=", align 1, !guid !9
@alloc_74f0a82645a212d5028a462218079bb2 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00^\00\00\00\0C\00\00\00" }>, align 8, !guid !10
@alloc_4b2df6548f8c47a3a88cebb788257495 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\003\00\00\00\09\00\00\00" }>, align 8, !guid !11
@alloc_ee9122ff8a7b64ec39bdd1ffb845bd1e = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00>\00\00\00\09\00\00\00" }>, align 8, !guid !12
@alloc_a8a43196faa262f01ac6eb491055d52b = private unnamed_addr constant [10 x i8] c"mem.before", align 1, !guid !13
@alloc_2f0c92d9daf61d8be1598211ce893f3d = private unnamed_addr constant [7 x i8] c"raw.len", align 1, !guid !14
@alloc_5d4ea2cf94c0186132bcb9a86707893d = private unnamed_addr constant [8 x i8] c"comp.len", align 1, !guid !15
@alloc_ae554f7cddd597d78c31b1406945ed50 = private unnamed_addr constant [12 x i8] c"roundtrip.ok", align 1, !guid !16
@alloc_e67fd6e12aa00088ec4504b69243dea9 = private unnamed_addr constant [10 x i8] c"decomp.buf", align 1, !guid !17
@alloc_910e929454a624e5df0421f25cd82f6b = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [16 x i8] c"7\00\00\00\00\00\00\00\8F\00\00\00'\00\00\00" }>, align 8, !guid !18
@alloc_17daab066942400d1f314429db60f5ea = private unnamed_addr constant [9 x i8] c"rec0.path", align 1, !guid !19
@alloc_4a5433c92e29a2af2b9af53b2e72ea10 = private unnamed_addr constant [13 x i8] c"summary.total", align 1, !guid !20
@alloc_6c9f4d33b96191ea7b6dfa3dccdac6a4 = private unnamed_addr constant [11 x i8] c"summary.api", align 1, !guid !21
@alloc_aef607d4cf60efbd7d1616c2303d08e2 = private unnamed_addr constant [14 x i8] c"summary.errors", align 1, !guid !22
@alloc_6fed1af854d1a35d1a245e85dc2aa60b = private unnamed_addr constant [14 x i8] c"summary.p95_us", align 1, !guid !23
@alloc_d173b3c468fe1b1ef0d9263ee063e082 = private unnamed_addr constant [13 x i8] c"summary.bytes", align 1, !guid !24
@alloc_b255ae024dacabf6346bce3b4a56e1c5 = private unnamed_addr constant [17 x i8] c"summary.path_hash", align 1, !guid !25
@alloc_941785b89f6c7c233f5dcfd0da80d0c4 = private unnamed_addr constant [9 x i8] c"mem.after", align 1, !guid !26

; main::write_u32
; Function Attrs: nounwind uwtable
define internal fastcc void @_RNvCsl8Gf1O6snxx_4main9write_u32(ptr noalias nofree noundef nonnull writeonly captures(none) %buf.0, i64 noundef range(i64 0, -9223372036854775808) %buf.1, ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(8) %pos, i32 noundef %0) unnamed_addr #0 !guid !31 {
start:
  %digits = alloca [10 x i8], align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %digits)
  %1 = getelementptr inbounds nuw i8, ptr %digits, i64 1
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 dereferenceable(9) %1, i8 0, i64 9, i1 false)
  %2 = icmp eq i32 %0, 0
  br i1 %2, label %bb1, label %bb5.preheader

bb5.preheader:                                    ; preds = %start
  %3 = udiv i32 %0, 10
  %4 = mul i32 %3, 10
  %_13.decomposed = sub i32 %0, %4
  %_12 = trunc nuw nsw i32 %_13.decomposed to i8
  %5 = or disjoint i8 %_12, 48
  store i8 %5, ptr %digits, align 4
  %_10.not = icmp ult i32 %0, 10
  br i1 %_10.not, label %bb8.preheader, label %bb5.1

bb1:                                              ; preds = %start
  %_7 = load i64, ptr %pos, align 8, !noundef !32
  %_9 = icmp ult i64 %_7, %buf.1
  br i1 %_9, label %bb2, label %panic

bb2:                                              ; preds = %bb1
  %6 = getelementptr inbounds nuw i8, ptr %buf.0, i64 %_7
  store i8 48, ptr %6, align 1
  %7 = add nuw nsw i64 %_7, 1
  store i64 %7, ptr %pos, align 8
  br label %bb13

panic:                                            ; preds = %bb1
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef %_7, i64 noundef %buf.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_4b2df6548f8c47a3a88cebb788257495) #12
  unreachable

bb13:                                             ; preds = %bb11, %bb2
  call void @llvm.lifetime.end.p0(ptr nonnull %digits)
  ret void

bb8.preheader:                                    ; preds = %bb5.9, %bb5.8, %bb5.7, %bb5.6, %bb5.5, %bb5.4, %bb5.3, %bb5.2, %bb5.1, %bb5.preheader
  %.lcssa18 = phi i64 [ 1, %bb5.preheader ], [ 2, %bb5.1 ], [ 3, %bb5.2 ], [ 4, %bb5.3 ], [ 5, %bb5.4 ], [ 6, %bb5.5 ], [ 7, %bb5.6 ], [ 8, %bb5.7 ], [ 9, %bb5.8 ], [ 10, %bb5.9 ]
  %pos.promoted = load i64, ptr %pos, align 8
  %umax = tail call i64 @llvm.umax.i64(i64 %pos.promoted, i64 %buf.1)
  br label %bb10

bb10:                                             ; preds = %bb8.preheader, %bb11
  %n.sroa.0.115 = phi i64 [ %.lcssa18, %bb8.preheader ], [ %9, %bb11 ]
  %8 = phi i64 [ %pos.promoted, %bb8.preheader ], [ %12, %bb11 ]
  %exitcond.not = icmp eq i64 %8, %umax
  br i1 %exitcond.not, label %panic2, label %bb11

bb11:                                             ; preds = %bb10
  %9 = add nsw i64 %n.sroa.0.115, -1
  %10 = getelementptr inbounds nuw i8, ptr %digits, i64 %9
  %_19 = load i8, ptr %10, align 1, !noundef !32
  %11 = getelementptr inbounds nuw i8, ptr %buf.0, i64 %8
  store i8 %_19, ptr %11, align 1
  %12 = add i64 %8, 1
  store i64 %12, ptr %pos, align 8
  %_17.not = icmp eq i64 %9, 0
  br i1 %_17.not, label %bb13, label %bb10

panic2:                                           ; preds = %bb10
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef %umax, i64 noundef %buf.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_ee9122ff8a7b64ec39bdd1ffb845bd1e) #12
  unreachable

bb5.1:                                            ; preds = %bb5.preheader
  %_13.1 = urem i32 %3, 10
  %_12.1 = trunc nuw nsw i32 %_13.1 to i8
  %13 = getelementptr inbounds nuw i8, ptr %digits, i64 1
  %14 = or disjoint i8 %_12.1, 48
  store i8 %14, ptr %13, align 1
  %_10.not.1 = icmp ult i32 %0, 100
  br i1 %_10.not.1, label %bb8.preheader, label %bb5.2

bb5.2:                                            ; preds = %bb5.1
  %15 = udiv i32 %0, 100
  %_13.2 = urem i32 %15, 10
  %_12.2 = trunc nuw nsw i32 %_13.2 to i8
  %16 = getelementptr inbounds nuw i8, ptr %digits, i64 2
  %17 = or disjoint i8 %_12.2, 48
  store i8 %17, ptr %16, align 2
  %_10.not.2 = icmp ult i32 %0, 1000
  br i1 %_10.not.2, label %bb8.preheader, label %bb5.3

bb5.3:                                            ; preds = %bb5.2
  %18 = udiv i32 %0, 1000
  %_13.3 = urem i32 %18, 10
  %_12.3 = trunc nuw nsw i32 %_13.3 to i8
  %19 = getelementptr inbounds nuw i8, ptr %digits, i64 3
  %20 = or disjoint i8 %_12.3, 48
  store i8 %20, ptr %19, align 1
  %_10.not.3 = icmp ult i32 %0, 10000
  br i1 %_10.not.3, label %bb8.preheader, label %bb5.4

bb5.4:                                            ; preds = %bb5.3
  %21 = udiv i32 %0, 10000
  %_13.4 = urem i32 %21, 10
  %_12.4 = trunc nuw nsw i32 %_13.4 to i8
  %22 = getelementptr inbounds nuw i8, ptr %digits, i64 4
  %23 = or disjoint i8 %_12.4, 48
  store i8 %23, ptr %22, align 4
  %_10.not.4 = icmp ult i32 %0, 100000
  br i1 %_10.not.4, label %bb8.preheader, label %bb5.5

bb5.5:                                            ; preds = %bb5.4
  %24 = udiv i32 %0, 100000
  %_13.5.lhs.trunc = trunc nuw i32 %24 to i16
  %_13.521 = urem i16 %_13.5.lhs.trunc, 10
  %_12.5 = trunc nuw nsw i16 %_13.521 to i8
  %25 = getelementptr inbounds nuw i8, ptr %digits, i64 5
  %26 = or disjoint i8 %_12.5, 48
  store i8 %26, ptr %25, align 1
  %_10.not.5 = icmp ult i32 %0, 1000000
  br i1 %_10.not.5, label %bb8.preheader, label %bb5.6

bb5.6:                                            ; preds = %bb5.5
  %27 = udiv i32 %0, 1000000
  %_13.6.lhs.trunc = trunc nuw nsw i32 %27 to i16
  %_13.622 = urem i16 %_13.6.lhs.trunc, 10
  %_12.6 = trunc nuw nsw i16 %_13.622 to i8
  %28 = getelementptr inbounds nuw i8, ptr %digits, i64 6
  %29 = or disjoint i8 %_12.6, 48
  store i8 %29, ptr %28, align 2
  %_10.not.6 = icmp ult i32 %0, 10000000
  br i1 %_10.not.6, label %bb8.preheader, label %bb5.7

bb5.7:                                            ; preds = %bb5.6
  %30 = udiv i32 %0, 10000000
  %_13.7.lhs.trunc = trunc nuw nsw i32 %30 to i16
  %_13.723 = urem i16 %_13.7.lhs.trunc, 10
  %_12.7 = trunc nuw nsw i16 %_13.723 to i8
  %31 = getelementptr inbounds nuw i8, ptr %digits, i64 7
  %32 = or disjoint i8 %_12.7, 48
  store i8 %32, ptr %31, align 1
  %_10.not.7 = icmp ult i32 %0, 100000000
  br i1 %_10.not.7, label %bb8.preheader, label %bb5.8

bb5.8:                                            ; preds = %bb5.7
  %33 = udiv i32 %0, 100000000
  %_13.8.lhs.trunc = trunc nuw nsw i32 %33 to i8
  %_13.824 = urem i8 %_13.8.lhs.trunc, 10
  %34 = getelementptr inbounds nuw i8, ptr %digits, i64 8
  %35 = or disjoint i8 %_13.824, 48
  store i8 %35, ptr %34, align 4
  %_10.not.8 = icmp ult i32 %0, 1000000000
  br i1 %_10.not.8, label %bb8.preheader, label %bb5.9

bb5.9:                                            ; preds = %bb5.8
  %36 = udiv i32 %0, 1000000000
  %_12.9 = trunc nuw nsw i32 %36 to i8
  %37 = getelementptr inbounds nuw i8, ptr %digits, i64 9
  %38 = or disjoint i8 %_12.9, 48
  store i8 %38, ptr %37, align 1
  br label %bb8.preheader
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !33 {
start:
  %_0 = tail call noundef i32 @run_pipeline(i32 noundef 128) #13
  ret i32 %_0
}

; Function Attrs: nounwind uwtable
define noundef i32 @run_pipeline(i32 noundef %n_lines) unnamed_addr #0 personality ptr @rust_eh_personality !guid !34 {
start:
  %pos.i = alloca [8 x i8], align 8
  %statuses.i = alloca [20 x i8], align 4
  %paths.i = alloca [64 x i8], align 8
  %summary = alloca [32 x i8], align 8
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_a8a43196faa262f01ac6eb491055d52b, i64 noundef 10) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %paths.i), !noalias !35
  store ptr @alloc_fbd5f466f3b72a24d0a86ca01e023c2e, ptr %paths.i, align 8, !noalias !35
  %0 = getelementptr inbounds nuw i8, ptr %paths.i, i64 8
  store i64 11, ptr %0, align 8, !noalias !35
  %1 = getelementptr inbounds nuw i8, ptr %paths.i, i64 16
  store ptr @alloc_d235e0837bf0759885c30b47a093a96e, ptr %1, align 8, !noalias !35
  %2 = getelementptr inbounds nuw i8, ptr %paths.i, i64 24
  store i64 10, ptr %2, align 8, !noalias !35
  %3 = getelementptr inbounds nuw i8, ptr %paths.i, i64 32
  store ptr @alloc_814761d592efe6cd6e7dbb2445f71aa4, ptr %3, align 8, !noalias !35
  %4 = getelementptr inbounds nuw i8, ptr %paths.i, i64 40
  store i64 7, ptr %4, align 8, !noalias !35
  %5 = getelementptr inbounds nuw i8, ptr %paths.i, i64 48
  store ptr @alloc_a075a648f13fb0ad6423d64242d1a228, ptr %5, align 8, !noalias !35
  %6 = getelementptr inbounds nuw i8, ptr %paths.i, i64 56
  store i64 14, ptr %6, align 8, !noalias !35
  call void @llvm.lifetime.start.p0(ptr nonnull %statuses.i), !noalias !35
  store i32 200, ptr %statuses.i, align 4, !noalias !35
  %7 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 4
  store i32 200, ptr %7, align 4, !noalias !35
  %8 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 8
  store i32 200, ptr %8, align 4, !noalias !35
  %9 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 12
  store i32 404, ptr %9, align 4, !noalias !35
  %10 = getelementptr inbounds nuw i8, ptr %statuses.i, i64 16
  store i32 503, ptr %10, align 4, !noalias !35
  %_10.i = zext i32 %n_lines to i64
  %_9.i = mul nuw nsw i64 %_10.i, 80
  %11 = icmp eq i32 %n_lines, 0
  br i1 %11, label %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit.thread.i, label %bb3.i.i.i

_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit.thread.i: ; preds = %start
  call void @llvm.lifetime.start.p0(ptr nonnull %pos.i), !noalias !35
  br label %bb3.i.i1

bb3.i.i.i:                                        ; preds = %start
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !38
; call __rustc::__rust_alloc_zeroed
  %12 = tail call noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %_9.i, i64 noundef range(i64 1, 9) 1) #13, !noalias !38
  %13 = icmp eq ptr %12, null
  br i1 %13, label %bb6.i.i, label %bb15.preheader.i

bb6.i.i:                                          ; preds = %bb3.i.i.i
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef 1, i64 %_9.i) #12, !noalias !43
  unreachable

bb15.preheader.i:                                 ; preds = %bb3.i.i.i
  call void @llvm.lifetime.start.p0(ptr nonnull %pos.i), !noalias !35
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
  %status.i = load i32, ptr %16, align 4, !noalias !35, !noundef !32
  %17 = getelementptr inbounds nuw [16 x i8], ptr %paths.i, i64 %_28.i
  %path.0.i = load ptr, ptr %17, align 8, !noalias !35, !nonnull !32, !noundef !32
  %18 = getelementptr inbounds nuw i8, ptr %17, i64 8
  %path.1.i = load i64, ptr %18, align 8, !noalias !35, !noundef !32
  tail call void @llvm.experimental.noalias.scope.decl(metadata !44)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !47)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !49)
  %end.i.i = add nuw nsw i64 %storemerge88.i, 3
  %_10.not.i.i = icmp ugt i64 %end.i.i, %_9.i
  br i1 %_10.not.i.i, label %bb3.i.i, label %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit.i, !prof !51

bb3.i.i:                                          ; preds = %bb15.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef %storemerge88.i, i64 noundef %end.i.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d2dc21d58d063f430c7eb0a52d1da8d8) #12, !noalias !52
  unreachable

_RNvCsl8Gf1O6snxx_4main11write_bytes.exit.i:      ; preds = %bb15.i
  %_15.i = mul i32 %iter.sroa.0.089.i, 7
  %ts.i = add i32 %_15.i, 1700000000
  %_19.i.i = getelementptr inbounds nuw i8, ptr %12, i64 %storemerge88.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(3) %_19.i.i, ptr noundef nonnull readonly align 1 dereferenceable(3) @alloc_64fbf2c9df1949173d7d4de7b2ec6fa2, i64 range(i64 0, -9223372036854775808) 3, i1 false), !alias.scope !53, !noalias !57
  store i64 %end.i.i, ptr %pos.i, align 8, !alias.scope !47, !noalias !58
; call main::write_u32
  call fastcc void @_RNvCsl8Gf1O6snxx_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %ts.i) #13, !noalias !35
  tail call void @llvm.experimental.noalias.scope.decl(metadata !59)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !62)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !64)
  %_5.i4.i = load i64, ptr %pos.i, align 8, !alias.scope !62, !noalias !66, !noundef !32
  %end.i5.i = add i64 %_5.i4.i, 8
  %_16.i6.i = icmp ugt i64 %_5.i4.i, -9
  %_10.not.i7.i = icmp ugt i64 %end.i5.i, %_9.i
  %or.cond.i8.i = or i1 %_16.i6.i, %_10.not.i7.i
  br i1 %or.cond.i8.i, label %bb3.i10.i, label %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit11.i, !prof !51

bb3.i10.i:                                        ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef %_5.i4.i, i64 noundef %end.i5.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d2dc21d58d063f430c7eb0a52d1da8d8) #12, !noalias !67
  unreachable

_RNvCsl8Gf1O6snxx_4main11write_bytes.exit11.i:    ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit.i
  %_19.i9.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i4.i
  store i64 4428012001347007264, ptr %_19.i9.i, align 1, !alias.scope !68, !noalias !72
  store i64 %end.i5.i, ptr %pos.i, align 8, !alias.scope !62, !noalias !66
; call main::write_u32
  call fastcc void @_RNvCsl8Gf1O6snxx_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %status.i) #13, !noalias !35
  tail call void @llvm.experimental.noalias.scope.decl(metadata !73)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !76)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !78)
  %_5.i12.i = load i64, ptr %pos.i, align 8, !alias.scope !76, !noalias !80, !noundef !32
  %end.i13.i = add i64 %_5.i12.i, 5
  %_16.i14.i = icmp ugt i64 %_5.i12.i, -6
  %_10.not.i15.i = icmp ugt i64 %end.i13.i, %_9.i
  %or.cond.i16.i = or i1 %_16.i14.i, %_10.not.i15.i
  br i1 %or.cond.i16.i, label %bb3.i18.i, label %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit19.i, !prof !51

bb3.i18.i:                                        ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit11.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef %_5.i12.i, i64 noundef %end.i13.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d2dc21d58d063f430c7eb0a52d1da8d8) #12, !noalias !81
  unreachable

_RNvCsl8Gf1O6snxx_4main11write_bytes.exit19.i:    ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit11.i
  %_19.i17.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i12.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(5) %_19.i17.i, ptr noundef nonnull readonly align 1 dereferenceable(5) @alloc_49c0c528887d905dc13ae137afb93cfd, i64 range(i64 0, -9223372036854775808) 5, i1 false), !alias.scope !82, !noalias !86
  store i64 %end.i13.i, ptr %pos.i, align 8, !alias.scope !76, !noalias !80
; call main::write_u32
  call fastcc void @_RNvCsl8Gf1O6snxx_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %lat.i) #13, !noalias !35
  tail call void @llvm.experimental.noalias.scope.decl(metadata !87)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !90)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !92)
  %_5.i20.i = load i64, ptr %pos.i, align 8, !alias.scope !90, !noalias !94, !noundef !32
  %end.i21.i = add i64 %_5.i20.i, 7
  %_16.i22.i = icmp ugt i64 %_5.i20.i, -8
  %_10.not.i23.i = icmp ugt i64 %end.i21.i, %_9.i
  %or.cond.i24.i = or i1 %_16.i22.i, %_10.not.i23.i
  br i1 %or.cond.i24.i, label %bb3.i26.i, label %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit27.i, !prof !51

bb3.i26.i:                                        ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit19.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef %_5.i20.i, i64 noundef %end.i21.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d2dc21d58d063f430c7eb0a52d1da8d8) #12, !noalias !95
  unreachable

_RNvCsl8Gf1O6snxx_4main11write_bytes.exit27.i:    ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit19.i
  %_19.i25.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i20.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(7) %_19.i25.i, ptr noundef nonnull readonly align 1 dereferenceable(7) @alloc_dd74528de36711d169e0d8d7053d1e6f, i64 range(i64 0, -9223372036854775808) 7, i1 false), !alias.scope !96, !noalias !100
  store i64 %end.i21.i, ptr %pos.i, align 8, !alias.scope !90, !noalias !94
; call main::write_u32
  call fastcc void @_RNvCsl8Gf1O6snxx_4main9write_u32(ptr noalias nofree noundef nonnull %12, i64 noundef %_9.i, ptr noalias nofree noundef align 8 dereferenceable(8) %pos.i, i32 noundef %bytes.i) #13, !noalias !35
  tail call void @llvm.experimental.noalias.scope.decl(metadata !101)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !104)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !106)
  %_5.i28.i = load i64, ptr %pos.i, align 8, !alias.scope !104, !noalias !108, !noundef !32
  %end.i29.i = add i64 %_5.i28.i, 6
  %_16.i30.i = icmp ugt i64 %_5.i28.i, -7
  %_10.not.i31.i = icmp ugt i64 %end.i29.i, %_9.i
  %or.cond.i32.i = or i1 %_16.i30.i, %_10.not.i31.i
  br i1 %or.cond.i32.i, label %bb3.i34.i, label %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit35.i, !prof !51

bb3.i34.i:                                        ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit27.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef %_5.i28.i, i64 noundef %end.i29.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d2dc21d58d063f430c7eb0a52d1da8d8) #12, !noalias !109
  unreachable

_RNvCsl8Gf1O6snxx_4main11write_bytes.exit35.i:    ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit27.i
  %_19.i33.i = getelementptr inbounds nuw i8, ptr %12, i64 %_5.i28.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(6) %_19.i33.i, ptr noundef nonnull readonly align 1 dereferenceable(6) @alloc_648ee9fe551ae1d82b1814bff7e745bc, i64 range(i64 0, -9223372036854775808) 6, i1 false), !alias.scope !110, !noalias !114
  tail call void @llvm.experimental.noalias.scope.decl(metadata !115)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !118)
  %end.i37.i = add i64 %end.i29.i, %path.1.i
  %_16.i38.i = icmp ult i64 %end.i37.i, %end.i29.i
  %_10.not.i39.i = icmp ugt i64 %end.i37.i, %_9.i
  %or.cond.i40.i = or i1 %_16.i38.i, %_10.not.i39.i
  br i1 %or.cond.i40.i, label %bb3.i42.i, label %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit43.i, !prof !51

bb3.i42.i:                                        ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit35.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef %end.i29.i, i64 noundef %end.i37.i, i64 noundef range(i64 0, -9223372036854775808) %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_d2dc21d58d063f430c7eb0a52d1da8d8) #12, !noalias !120
  unreachable

_RNvCsl8Gf1O6snxx_4main11write_bytes.exit43.i:    ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit35.i
  %_19.i41.i = getelementptr inbounds nuw i8, ptr %12, i64 %end.i29.i
  tail call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 1 %_19.i41.i, ptr nonnull readonly align 1 %path.0.i, i64 range(i64 0, -9223372036854775808) %path.1.i, i1 false), !alias.scope !122, !noalias !126
  %_77.i = icmp ult i64 %end.i37.i, %_9.i
  br i1 %_77.i, label %bb17.i, label %panic2.i

bb17.i:                                           ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit43.i
  %_65.i = getelementptr inbounds nuw i8, ptr %12, i64 %end.i37.i
  store i8 10, ptr %_65.i, align 1, !noalias !35
  %19 = add nuw nsw i64 %end.i37.i, 1
  store i64 %19, ptr %pos.i, align 8, !noalias !35
  %exitcond.not.i = icmp eq i32 %14, %n_lines
  br i1 %exitcond.not.i, label %bb3.i.i1, label %bb15.i

panic2.i:                                         ; preds = %_RNvCsl8Gf1O6snxx_4main11write_bytes.exit43.i
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef %end.i37.i, i64 noundef %_9.i, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_74f0a82645a212d5028a462218079bb2) #12, !noalias !35
  unreachable

bb3.i.i1:                                         ; preds = %bb17.i, %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit.thread.i
  %20 = phi ptr [ inttoptr (i64 1 to ptr), %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit.thread.i ], [ %12, %bb17.i ]
  %storemerge.lcssa.i = phi i64 [ 0, %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit.thread.i ], [ %19, %bb17.i ]
  call void @llvm.lifetime.end.p0(ptr nonnull %pos.i), !noalias !35
  call void @llvm.lifetime.end.p0(ptr nonnull %statuses.i), !noalias !35
  call void @llvm.lifetime.end.p0(ptr nonnull %paths.i), !noalias !35
  %orig_hash = tail call noundef i32 @fnv1a_32(ptr noundef nonnull %20, i64 noundef %storemerge.lcssa.i) #13
  %_10 = shl nuw nsw i64 %storemerge.lcssa.i, 1
  %_9 = add nuw nsw i64 %_10, 16
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !127
; call __rustc::__rust_alloc_zeroed
  %21 = tail call noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %_9, i64 noundef range(i64 1, 9) 1) #13, !noalias !127
  %22 = icmp eq ptr %21, null
  br i1 %22, label %bb6.i, label %bb18.i.i3

bb6.i:                                            ; preds = %bb3.i.i1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef 1, i64 %_9) #12, !noalias !132
  unreachable

bb18.i.i3:                                        ; preds = %bb3.i.i1
  %comp_len = tail call noundef i64 @rle_compress(ptr noundef nonnull %20, i64 noundef %storemerge.lcssa.i, ptr noundef nonnull %21, i64 noundef %_9) #13
  %23 = icmp eq i64 %storemerge.lcssa.i, 0
  br i1 %23, label %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit9, label %bb3.i.i4

bb3.i.i4:                                         ; preds = %bb18.i.i3
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !133
; call __rustc::__rust_alloc_zeroed
  %24 = tail call noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %storemerge.lcssa.i, i64 noundef range(i64 1, 9) 1) #13, !noalias !133
  %25 = icmp eq ptr %24, null
  br i1 %25, label %bb6.i7, label %bb10.i.i5

bb10.i.i5:                                        ; preds = %bb3.i.i4
  %26 = ptrtoint ptr %24 to i64
  br label %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit9

bb6.i7:                                           ; preds = %bb3.i.i4
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef 1, i64 %storemerge.lcssa.i) #12, !noalias !138
  unreachable

_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit9: ; preds = %bb18.i.i3, %bb10.i.i5
  %_10.sroa.10.0.i6 = phi i64 [ %26, %bb10.i.i5 ], [ 1, %bb18.i.i3 ]
  %27 = inttoptr i64 %_10.sroa.10.0.i6 to ptr
  %decomp_len = tail call noundef i64 @rle_decompress(ptr noundef nonnull %21, i64 noundef %comp_len, ptr noundef nonnull %27, i64 noundef %storemerge.lcssa.i) #13
  %decomp_hash = tail call noundef i32 @fnv1a_32(ptr noundef nonnull %27, i64 noundef %decomp_len) #13
  %_23 = trunc i64 %storemerge.lcssa.i to i32
  tail call void @trace_i32(ptr noundef nonnull @alloc_2f0c92d9daf61d8be1598211ce893f3d, i64 noundef 7, i32 noundef %_23) #13
  %_25 = trunc i64 %comp_len to i32
  tail call void @trace_i32(ptr noundef nonnull @alloc_5d4ea2cf94c0186132bcb9a86707893d, i64 noundef 8, i32 noundef %_25) #13
  %_28 = icmp eq i64 %decomp_len, %storemerge.lcssa.i
  %_29 = icmp eq i32 %decomp_hash, %orig_hash
  %or.cond = and i1 %_28, %_29
  %. = zext i1 %or.cond to i32
  tail call void @trace_i32(ptr noundef nonnull @alloc_ae554f7cddd597d78c31b1406945ed50, i64 noundef 12, i32 noundef %.) #13
  %28 = shl nuw nsw i64 %_10.i, 5
  br i1 %11, label %panic.critedge, label %bb3.i.i.i10

bb3.i.i.i10:                                      ; preds = %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit9
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #13, !noalias !139
; call __rustc::__rust_alloc
  %29 = tail call noundef align 8 ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef range(i64 0, -9223372036854775808) %28, i64 noundef range(i64 1, 9) 8) #13, !noalias !139
  %30 = icmp eq ptr %29, null
  br i1 %30, label %bb3.i.i11, label %_RNvMs_NtCseXacos5ZgoL_5alloc3vecINtB4_3VecNtCsl8Gf1O6snxx_4main9LogRecordE7reserveBG_.exit.i.i

bb3.i.i11:                                        ; preds = %bb3.i.i.i10
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef 8, i64 %28) #12, !noalias !145
  unreachable

_RNvMs_NtCseXacos5ZgoL_5alloc3vecINtB4_3VecNtCsl8Gf1O6snxx_4main9LogRecordE7reserveBG_.exit.i.i: ; preds = %bb3.i.i.i10
  %_2410.i.not.i = icmp eq i32 %n_lines, 1
  br i1 %_2410.i.not.i, label %bb4.i.i, label %bb13.i.i.preheader

bb13.i.i.preheader:                               ; preds = %_RNvMs_NtCseXacos5ZgoL_5alloc3vecINtB4_3VecNtCsl8Gf1O6snxx_4main9LogRecordE7reserveBG_.exit.i.i
  %31 = add nsw i64 %28, -32
  tail call void @llvm.memset.p0.i64(ptr nonnull align 8 %29, i8 0, i64 %31, i1 false), !noalias !146
  %scevgep = getelementptr i8, ptr %29, i64 %31
  br label %bb4.i.i

bb4.i.i:                                          ; preds = %bb13.i.i.preheader, %_RNvMs_NtCseXacos5ZgoL_5alloc3vecINtB4_3VecNtCsl8Gf1O6snxx_4main9LogRecordE7reserveBG_.exit.i.i
  %ptr.sroa.0.0.lcssa20.i.i = phi ptr [ %29, %_RNvMs_NtCseXacos5ZgoL_5alloc3vecINtB4_3VecNtCsl8Gf1O6snxx_4main9LogRecordE7reserveBG_.exit.i.i ], [ %scevgep, %bb13.i.i.preheader ]
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %ptr.sroa.0.0.lcssa20.i.i, i8 0, i64 32, i1 false)
  %n_parsed = tail call noundef i64 @parse_logs(ptr noundef nonnull %27, i64 noundef %decomp_len, ptr noundef nonnull %29, i64 noundef %_10.i) #13
  tail call void @trace_handle(ptr noundef nonnull @alloc_e67fd6e12aa00088ec4504b69243dea9, i64 noundef 10, ptr noundef nonnull %27) #13
  %32 = getelementptr inbounds nuw i8, ptr %29, i64 16
  %_40 = load ptr, ptr %32, align 8, !noundef !32
  tail call void @trace_handle(ptr noundef nonnull @alloc_17daab066942400d1f314429db60f5ea, i64 noundef 9, ptr noundef %_40) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %summary)
  %33 = getelementptr inbounds nuw i8, ptr %summary, i64 4
  %34 = getelementptr inbounds nuw i8, ptr %summary, i64 8
  %35 = getelementptr inbounds nuw i8, ptr %summary, i64 12
  %36 = getelementptr inbounds nuw i8, ptr %summary, i64 16
  %37 = getelementptr inbounds nuw i8, ptr %summary, i64 24
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(28) %summary, i8 0, i64 28, i1 false)
  call void @analyze_logs(ptr noundef nonnull %29, i64 noundef %n_parsed, ptr noundef nonnull %summary) #13
  %_48 = load i32, ptr %summary, align 8, !noundef !32
  call void @trace_i32(ptr noundef nonnull @alloc_4a5433c92e29a2af2b9af53b2e72ea10, i64 noundef 13, i32 noundef %_48) #13
  %_51 = load i32, ptr %33, align 4, !noundef !32
  call void @trace_i32(ptr noundef nonnull @alloc_6c9f4d33b96191ea7b6dfa3dccdac6a4, i64 noundef 11, i32 noundef %_51) #13
  %_54 = load i32, ptr %34, align 8, !noundef !32
  call void @trace_i32(ptr noundef nonnull @alloc_aef607d4cf60efbd7d1616c2303d08e2, i64 noundef 14, i32 noundef %_54) #13
  %_57 = load i32, ptr %35, align 4, !noundef !32
  call void @trace_i32(ptr noundef nonnull @alloc_6fed1af854d1a35d1a245e85dc2aa60b, i64 noundef 14, i32 noundef %_57) #13
  %_60 = load i64, ptr %36, align 8, !noundef !32
  call void @trace_i64(ptr noundef nonnull @alloc_d173b3c468fe1b1ef0d9263ee063e082, i64 noundef 13, i64 noundef %_60) #13
  %_63 = load i32, ptr %37, align 8, !noundef !32
  call void @trace_i32(ptr noundef nonnull @alloc_b255ae024dacabf6346bce3b4a56e1c5, i64 noundef 17, i32 noundef %_63) #13
  %_66 = load i32, ptr %summary, align 8, !noundef !32
  %_68 = load i32, ptr %33, align 4, !noundef !32
  %_70 = load i32, ptr %34, align 8, !noundef !32
  call void @llvm.lifetime.end.p0(ptr nonnull %summary)
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %29, i64 noundef %28, i64 noundef range(i64 1, -9223372036854775807) 8) #13, !noalias !149
  br i1 %23, label %bb2.i.i.i.i20, label %bb2.i.i.i.i13

bb2.i.i.i.i13:                                    ; preds = %bb4.i.i
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %27, i64 noundef %storemerge.lcssa.i, i64 noundef range(i64 1, -9223372036854775807) 1) #13, !noalias !158
  br label %bb2.i.i.i.i20

bb2.i.i.i.i20:                                    ; preds = %bb4.i.i, %bb2.i.i.i.i13
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %21, i64 noundef %_9, i64 noundef range(i64 1, -9223372036854775807) 1) #13, !noalias !167
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %20, i64 noundef %_9.i, i64 noundef range(i64 1, -9223372036854775807) 1) #13, !noalias !176
  %_64 = add i32 %_68, %_66
  %ret = add i32 %_64, %_70
  call void @trace_mem_stats(ptr noundef nonnull @alloc_941785b89f6c7c233f5dcfd0da80d0c4, i64 noundef 9) #13
  ret i32 %ret

panic.critedge:                                   ; preds = %_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main.exit9
  %n_parsed.c = tail call noundef i64 @parse_logs(ptr noundef nonnull %27, i64 noundef %decomp_len, ptr noundef nonnull inttoptr (i64 8 to ptr), i64 noundef %_10.i) #13
  tail call void @trace_handle(ptr noundef nonnull @alloc_e67fd6e12aa00088ec4504b69243dea9, i64 noundef 10, ptr noundef nonnull %27) #13
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef 0, i64 noundef 0, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_910e929454a624e5df0421f25cd82f6b) #12
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize uwtable
declare void @_RNvNtCseXacos5ZgoL_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare i32 @rust_eh_personality(...) unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef, i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #5

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize uwtable
declare void @_RNvNtCscp9wYLKclqE_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #6

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i64(ptr noundef, i64 noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #7

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #8

; __rustc::__rust_alloc_zeroed
; Function Attrs: nounwind allockind("alloc,zeroed,aligned") allocsize(0) uwtable
declare noalias noundef ptr @_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #9

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #10

; Function Attrs: nounwind uwtable
declare noundef i32 @fnv1a_32(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i64 @rle_compress(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i64 @rle_decompress(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i64 @parse_logs(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @analyze_logs(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #11

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { cold minsize noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { "target-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #6 = { cold minsize noinline noreturn nounwind optsize uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #7 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #8 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs5WqGp7zLRnA_7___rustc19___rust_alloc_zeroed" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #9 = { nounwind allockind("alloc,zeroed,aligned") allocsize(0) uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #10 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #12 = { noreturn nounwind }
attributes #13 = { nounwind }

!llvm.module.flags = !{!27, !28, !29}
!llvm.ident = !{!30}

!0 = !{i64 -2799467138641907856}
!1 = !{i64 -3965128772935905952}
!2 = !{i64 8661337322028436485}
!3 = !{i64 1814517300645673962}
!4 = !{i64 5524693528370698177}
!5 = !{i64 9051397651460704796}
!6 = !{i64 3355168868905633779}
!7 = !{i64 -7505947047486445843}
!8 = !{i64 775591440072560633}
!9 = !{i64 -7011023725178870133}
!10 = !{i64 7546455929137069838}
!11 = !{i64 4223774388792979542}
!12 = !{i64 9048964532763677456}
!13 = !{i64 4159111297984090041}
!14 = !{i64 121735716734990135}
!15 = !{i64 -7007736351885339508}
!16 = !{i64 5771618191739711236}
!17 = !{i64 -8275922590410231015}
!18 = !{i64 -8751519143410136491}
!19 = !{i64 -7737142590077119666}
!20 = !{i64 -4335647856978920915}
!21 = !{i64 4650843328702311513}
!22 = !{i64 3706486300482506590}
!23 = !{i64 8723497351294367691}
!24 = !{i64 -2373318265807127000}
!25 = !{i64 -4392739169991507426}
!26 = !{i64 2763833256793438570}
!27 = !{i32 8, !"PIC Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{i32 7, !"frame-pointer", i32 1}
!30 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!31 = !{i64 795111815102680367}
!32 = !{}
!33 = !{i64 -2624081020897602054}
!34 = !{i64 -3531965636126431735}
!35 = !{!36}
!36 = distinct !{!36, !37, !"_RNvCsl8Gf1O6snxx_4main13generate_logs: %_0"}
!37 = distinct !{!37, !"_RNvCsl8Gf1O6snxx_4main13generate_logs"}
!38 = !{!39, !41, !36}
!39 = distinct !{!39, !40, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main: %_0"}
!40 = distinct !{!40, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main"}
!41 = distinct !{!41, !42, !"_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main: %v"}
!42 = distinct !{!42, !"_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main"}
!43 = !{!41, !36}
!44 = !{!45}
!45 = distinct !{!45, !46, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %buf.0"}
!46 = distinct !{!46, !"_RNvCsl8Gf1O6snxx_4main11write_bytes"}
!47 = !{!48}
!48 = distinct !{!48, !46, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %pos"}
!49 = !{!50}
!50 = distinct !{!50, !46, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %src.0"}
!51 = !{!"branch_weights", i32 4001, i32 4000000}
!52 = !{!45, !48, !50, !36}
!53 = !{!54, !56, !45, !50}
!54 = distinct !{!54, !55, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %dest.0"}
!55 = distinct !{!55, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main"}
!56 = distinct !{!56, !55, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %src.0"}
!57 = !{!48, !36}
!58 = !{!45, !50, !36}
!59 = !{!60}
!60 = distinct !{!60, !61, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %buf.0"}
!61 = distinct !{!61, !"_RNvCsl8Gf1O6snxx_4main11write_bytes"}
!62 = !{!63}
!63 = distinct !{!63, !61, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %pos"}
!64 = !{!65}
!65 = distinct !{!65, !61, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %src.0"}
!66 = !{!60, !65, !36}
!67 = !{!60, !63, !65, !36}
!68 = !{!69, !71, !60, !65}
!69 = distinct !{!69, !70, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %dest.0"}
!70 = distinct !{!70, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main"}
!71 = distinct !{!71, !70, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %src.0"}
!72 = !{!63, !36}
!73 = !{!74}
!74 = distinct !{!74, !75, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %buf.0"}
!75 = distinct !{!75, !"_RNvCsl8Gf1O6snxx_4main11write_bytes"}
!76 = !{!77}
!77 = distinct !{!77, !75, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %pos"}
!78 = !{!79}
!79 = distinct !{!79, !75, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %src.0"}
!80 = !{!74, !79, !36}
!81 = !{!74, !77, !79, !36}
!82 = !{!83, !85, !74, !79}
!83 = distinct !{!83, !84, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %dest.0"}
!84 = distinct !{!84, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main"}
!85 = distinct !{!85, !84, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %src.0"}
!86 = !{!77, !36}
!87 = !{!88}
!88 = distinct !{!88, !89, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %buf.0"}
!89 = distinct !{!89, !"_RNvCsl8Gf1O6snxx_4main11write_bytes"}
!90 = !{!91}
!91 = distinct !{!91, !89, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %pos"}
!92 = !{!93}
!93 = distinct !{!93, !89, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %src.0"}
!94 = !{!88, !93, !36}
!95 = !{!88, !91, !93, !36}
!96 = !{!97, !99, !88, !93}
!97 = distinct !{!97, !98, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %dest.0"}
!98 = distinct !{!98, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main"}
!99 = distinct !{!99, !98, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %src.0"}
!100 = !{!91, !36}
!101 = !{!102}
!102 = distinct !{!102, !103, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %buf.0"}
!103 = distinct !{!103, !"_RNvCsl8Gf1O6snxx_4main11write_bytes"}
!104 = !{!105}
!105 = distinct !{!105, !103, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %pos"}
!106 = !{!107}
!107 = distinct !{!107, !103, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %src.0"}
!108 = !{!102, !107, !36}
!109 = !{!102, !105, !107, !36}
!110 = !{!111, !113, !102, !107}
!111 = distinct !{!111, !112, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %dest.0"}
!112 = distinct !{!112, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main"}
!113 = distinct !{!113, !112, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %src.0"}
!114 = !{!105, !36}
!115 = !{!116}
!116 = distinct !{!116, !117, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %buf.0"}
!117 = distinct !{!117, !"_RNvCsl8Gf1O6snxx_4main11write_bytes"}
!118 = !{!119}
!119 = distinct !{!119, !117, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %src.0"}
!120 = !{!116, !121, !119, !36}
!121 = distinct !{!121, !117, !"_RNvCsl8Gf1O6snxx_4main11write_bytes: %pos"}
!122 = !{!123, !125, !116, !119}
!123 = distinct !{!123, !124, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %dest.0"}
!124 = distinct !{!124, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main"}
!125 = distinct !{!125, !124, !"_RINvNtCscp9wYLKclqE_4core5slice20copy_from_slice_implhECsl8Gf1O6snxx_4main: %src.0"}
!126 = !{!121, !36}
!127 = !{!128, !130}
!128 = distinct !{!128, !129, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main: %_0"}
!129 = distinct !{!129, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main"}
!130 = distinct !{!130, !131, !"_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main: %v"}
!131 = distinct !{!131, !"_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main"}
!132 = !{!130}
!133 = !{!134, !136}
!134 = distinct !{!134, !135, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main: %_0"}
!135 = distinct !{!135, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main"}
!136 = distinct !{!136, !137, !"_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main: %v"}
!137 = distinct !{!137, !"_RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsl8Gf1O6snxx_4main"}
!138 = !{!136}
!139 = !{!140, !142, !144}
!140 = distinct !{!140, !141, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main: %_0"}
!141 = distinct !{!141, !"_RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsl8Gf1O6snxx_4main"}
!142 = distinct !{!142, !143, !"_RINvXNtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemNtCsl8Gf1O6snxx_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_: %_0"}
!143 = distinct !{!143, !"_RINvXNtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemNtCsl8Gf1O6snxx_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_"}
!144 = distinct !{!144, !143, !"_RINvXNtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemNtCsl8Gf1O6snxx_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_: %elem"}
!145 = !{!142, !144}
!146 = !{!147, !142}
!147 = distinct !{!147, !148, !"_RNvMs4_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecNtCsl8Gf1O6snxx_4main9LogRecordE11extend_withBH_: %self"}
!148 = distinct !{!148, !"_RNvMs4_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecNtCsl8Gf1O6snxx_4main9LogRecordE11extend_withBH_"}
!149 = !{!150, !152, !154, !156}
!150 = distinct !{!150, !151, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!151 = distinct !{!151, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!152 = distinct !{!152, !153, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecNtCsl8Gf1O6snxx_4main9LogRecordENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBO_: %self"}
!153 = distinct !{!153, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecNtCsl8Gf1O6snxx_4main9LogRecordENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropBO_"}
!154 = distinct !{!154, !155, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecNtCsl8Gf1O6snxx_4main9LogRecordEEB1h_: %_1"}
!155 = distinct !{!155, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecNtCsl8Gf1O6snxx_4main9LogRecordEEB1h_"}
!156 = distinct !{!156, !157, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecNtCsl8Gf1O6snxx_4main9LogRecordEEB1a_: %_1"}
!157 = distinct !{!157, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecNtCsl8Gf1O6snxx_4main9LogRecordEEB1a_"}
!158 = !{!159, !161, !163, !165}
!159 = distinct !{!159, !160, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!160 = distinct !{!160, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!161 = distinct !{!161, !162, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!162 = distinct !{!162, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!163 = distinct !{!163, !164, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main: %_1"}
!164 = distinct !{!164, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main"}
!165 = distinct !{!165, !166, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main: %_1"}
!166 = distinct !{!166, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main"}
!167 = !{!168, !170, !172, !174}
!168 = distinct !{!168, !169, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!169 = distinct !{!169, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!170 = distinct !{!170, !171, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!171 = distinct !{!171, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!172 = distinct !{!172, !173, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main: %_1"}
!173 = distinct !{!173, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main"}
!174 = distinct !{!174, !175, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main: %_1"}
!175 = distinct !{!175, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main"}
!176 = !{!177, !179, !181, !183}
!177 = distinct !{!177, !178, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!178 = distinct !{!178, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!179 = distinct !{!179, !180, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!180 = distinct !{!180, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!181 = distinct !{!181, !182, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main: %_1"}
!182 = distinct !{!182, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main"}
!183 = distinct !{!183, !184, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main: %_1"}
!184 = distinct !{!184, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main"}
