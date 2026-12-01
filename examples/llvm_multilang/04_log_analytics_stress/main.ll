; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_9212fdc9c45166c555fd99d5c23bb9cf = private unnamed_addr constant [56 x i8] c"examples/llvm_multilang/04_log_analytics_stress/main.rs\00", align 1
@alloc_015dc45810de5f8fc6b2e076fe77c045 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [12 x i8] c"7\00\00\007\00\00\00\08\00\00\00" }>, align 4
@alloc_fbd5f466f3b72a24d0a86ca01e023c2e = private unnamed_addr constant [11 x i8] c"/api/orders", align 1
@alloc_d235e0837bf0759885c30b47a093a96e = private unnamed_addr constant [10 x i8] c"/api/users", align 1
@alloc_814761d592efe6cd6e7dbb2445f71aa4 = private unnamed_addr constant [7 x i8] c"/health", align 1
@alloc_a075a648f13fb0ad6423d64242d1a228 = private unnamed_addr constant [14 x i8] c"/static/app.js", align 1
@alloc_64fbf2c9df1949173d7d4de7b2ec6fa2 = private unnamed_addr constant [3 x i8] c"ts=", align 1
@alloc_49c0c528887d905dc13ae137afb93cfd = private unnamed_addr constant [5 x i8] c" lat=", align 1
@alloc_dd74528de36711d169e0d8d7053d1e6f = private unnamed_addr constant [7 x i8] c" bytes=", align 1
@alloc_648ee9fe551ae1d82b1814bff7e745bc = private unnamed_addr constant [6 x i8] c" path=", align 1
@alloc_83134a54e81f76fd69e55f9745ddc0a4 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [12 x i8] c"7\00\00\00j\00\00\00\0C\00\00\00" }>, align 4
@alloc_cc8b4fec77e0e4799286458658e98df5 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [12 x i8] c"7\00\00\00?\00\00\00\09\00\00\00" }>, align 4
@alloc_ecd8caa79bb05a01f97f0537b3b0f2e9 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [12 x i8] c"7\00\00\00J\00\00\00\09\00\00\00" }>, align 4
@alloc_a8a43196faa262f01ac6eb491055d52b = private unnamed_addr constant [10 x i8] c"mem.before", align 1
@alloc_2f0c92d9daf61d8be1598211ce893f3d = private unnamed_addr constant [7 x i8] c"raw.len", align 1
@alloc_5d4ea2cf94c0186132bcb9a86707893d = private unnamed_addr constant [8 x i8] c"comp.len", align 1
@alloc_ae554f7cddd597d78c31b1406945ed50 = private unnamed_addr constant [12 x i8] c"roundtrip.ok", align 1
@alloc_e67fd6e12aa00088ec4504b69243dea9 = private unnamed_addr constant [10 x i8] c"decomp.buf", align 1
@alloc_e6ddc978ee99e6cce0db30d7906d6bd7 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_9212fdc9c45166c555fd99d5c23bb9cf, [12 x i8] c"7\00\00\00\9B\00\00\00'\00\00\00" }>, align 4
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
define internal fastcc void @_RNvCse0lensxwTFW_4main9write_u32(ptr noalias nofree noundef nonnull writeonly captures(none) %buf.0, i32 noundef range(i32 0, -2147483648) %buf.1, ptr noalias nofree noundef nonnull align 4 captures(none) dereferenceable(4) %pos, i32 noundef %0) unnamed_addr #0 {
start:
  %digits = alloca [10 x i8], align 1
  call void @llvm.lifetime.start.p0(ptr nonnull %digits)
  call void @llvm.memset.p0.i32(ptr noundef nonnull align 1 dereferenceable(10) %digits, i8 0, i32 10, i1 false)
  %1 = icmp eq i32 %0, 0
  br i1 %1, label %bb1, label %bb6

bb1:                                              ; preds = %start
  %_7 = load i32, ptr %pos, align 4, !noundef !1
  %_9 = icmp ult i32 %_7, %buf.1
  br i1 %_9, label %bb2, label %panic

bb2:                                              ; preds = %bb1
  %2 = getelementptr inbounds nuw i8, ptr %buf.0, i32 %_7
  store i8 48, ptr %2, align 1
  %3 = add nuw nsw i32 %_7, 1
  store i32 %3, ptr %pos, align 4
  br label %bb13

panic:                                            ; preds = %bb1
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %_7, i32 noundef %buf.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_cc8b4fec77e0e4799286458658e98df5) #22
  unreachable

bb13:                                             ; preds = %bb11, %bb2
  call void @llvm.lifetime.end.p0(ptr nonnull %digits)
  ret void

bb8.preheader:                                    ; preds = %bb5.8, %bb5.7, %bb5.6, %bb5.5, %bb5.4, %bb5.3, %bb5.2, %bb5.1, %bb5, %bb6
  %.lcssa = phi i32 [ 1, %bb6 ], [ 2, %bb5 ], [ 3, %bb5.1 ], [ 4, %bb5.2 ], [ 5, %bb5.3 ], [ 6, %bb5.4 ], [ 7, %bb5.5 ], [ 8, %bb5.6 ], [ 9, %bb5.7 ], [ 10, %bb5.8 ]
  %pos.promoted = load i32, ptr %pos, align 4
  %umax = tail call i32 @llvm.umax.i32(i32 %pos.promoted, i32 %buf.1)
  br label %bb10

bb5:                                              ; preds = %bb6
  %_13.1 = urem i32 %35, 10
  %_12.1 = trunc nuw nsw i32 %_13.1 to i8
  %4 = getelementptr inbounds nuw i8, ptr %digits, i32 1
  %5 = or disjoint i8 %_12.1, 48
  store i8 %5, ptr %4, align 1
  %_10.not.1 = icmp ult i32 %0, 100
  br i1 %_10.not.1, label %bb8.preheader, label %bb5.1

bb5.1:                                            ; preds = %bb5
  %6 = udiv i32 %0, 100
  %_13.2 = urem i32 %6, 10
  %_12.2 = trunc nuw nsw i32 %_13.2 to i8
  %7 = getelementptr inbounds nuw i8, ptr %digits, i32 2
  %8 = or disjoint i8 %_12.2, 48
  store i8 %8, ptr %7, align 1
  %_10.not.2 = icmp ult i32 %0, 1000
  br i1 %_10.not.2, label %bb8.preheader, label %bb5.2

bb5.2:                                            ; preds = %bb5.1
  %9 = udiv i32 %0, 1000
  %_13.3 = urem i32 %9, 10
  %_12.3 = trunc nuw nsw i32 %_13.3 to i8
  %10 = getelementptr inbounds nuw i8, ptr %digits, i32 3
  %11 = or disjoint i8 %_12.3, 48
  store i8 %11, ptr %10, align 1
  %_10.not.3 = icmp ult i32 %0, 10000
  br i1 %_10.not.3, label %bb8.preheader, label %bb5.3

bb5.3:                                            ; preds = %bb5.2
  %12 = udiv i32 %0, 10000
  %_13.4 = urem i32 %12, 10
  %_12.4 = trunc nuw nsw i32 %_13.4 to i8
  %13 = getelementptr inbounds nuw i8, ptr %digits, i32 4
  %14 = or disjoint i8 %_12.4, 48
  store i8 %14, ptr %13, align 1
  %_10.not.4 = icmp ult i32 %0, 100000
  br i1 %_10.not.4, label %bb8.preheader, label %bb5.4

bb5.4:                                            ; preds = %bb5.3
  %15 = udiv i32 %0, 100000
  %_13.5 = urem i32 %15, 10
  %_12.5 = trunc nuw nsw i32 %_13.5 to i8
  %16 = getelementptr inbounds nuw i8, ptr %digits, i32 5
  %17 = or disjoint i8 %_12.5, 48
  store i8 %17, ptr %16, align 1
  %_10.not.5 = icmp ult i32 %0, 1000000
  br i1 %_10.not.5, label %bb8.preheader, label %bb5.5

bb5.5:                                            ; preds = %bb5.4
  %18 = udiv i32 %0, 1000000
  %_13.6 = urem i32 %18, 10
  %_12.6 = trunc nuw nsw i32 %_13.6 to i8
  %19 = getelementptr inbounds nuw i8, ptr %digits, i32 6
  %20 = or disjoint i8 %_12.6, 48
  store i8 %20, ptr %19, align 1
  %_10.not.6 = icmp ult i32 %0, 10000000
  br i1 %_10.not.6, label %bb8.preheader, label %bb5.6

bb5.6:                                            ; preds = %bb5.5
  %21 = udiv i32 %0, 10000000
  %_13.7 = urem i32 %21, 10
  %_12.7 = trunc nuw nsw i32 %_13.7 to i8
  %22 = getelementptr inbounds nuw i8, ptr %digits, i32 7
  %23 = or disjoint i8 %_12.7, 48
  store i8 %23, ptr %22, align 1
  %_10.not.7 = icmp ult i32 %0, 100000000
  br i1 %_10.not.7, label %bb8.preheader, label %bb5.7

bb5.7:                                            ; preds = %bb5.6
  %24 = udiv i32 %0, 100000000
  %_13.8 = urem i32 %24, 10
  %_12.8 = trunc nuw nsw i32 %_13.8 to i8
  %25 = getelementptr inbounds nuw i8, ptr %digits, i32 8
  %26 = or disjoint i8 %_12.8, 48
  store i8 %26, ptr %25, align 1
  %_10.not.8 = icmp ult i32 %0, 1000000000
  br i1 %_10.not.8, label %bb8.preheader, label %bb5.8

bb5.8:                                            ; preds = %bb5.7
  %27 = udiv i32 %0, 1000000000
  %_12.9 = trunc nuw nsw i32 %27 to i8
  %28 = getelementptr inbounds nuw i8, ptr %digits, i32 9
  %29 = or disjoint i8 %_12.9, 48
  store i8 %29, ptr %28, align 1
  br label %bb8.preheader

bb10:                                             ; preds = %bb8.preheader, %bb11
  %n.sroa.0.115 = phi i32 [ %.lcssa, %bb8.preheader ], [ %31, %bb11 ]
  %30 = phi i32 [ %pos.promoted, %bb8.preheader ], [ %34, %bb11 ]
  %exitcond19.not = icmp eq i32 %30, %umax
  br i1 %exitcond19.not, label %panic2, label %bb11

bb11:                                             ; preds = %bb10
  %31 = add nsw i32 %n.sroa.0.115, -1
  %32 = getelementptr inbounds nuw i8, ptr %digits, i32 %31
  %_19 = load i8, ptr %32, align 1, !noundef !1
  %33 = getelementptr inbounds nuw i8, ptr %buf.0, i32 %30
  store i8 %_19, ptr %33, align 1
  %34 = add i32 %30, 1
  store i32 %34, ptr %pos, align 4
  %_17.not = icmp eq i32 %31, 0
  br i1 %_17.not, label %bb13, label %bb10

panic2:                                           ; preds = %bb10
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %umax, i32 noundef %buf.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_ecd8caa79bb05a01f97f0537b3b0f2e9) #22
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
  %_0 = tail call noundef i32 @run_pipeline(i32 noundef 128) #23
  ret i32 %_0
}

; Function Attrs: nounwind
define dso_local noundef i32 @run_pipeline(i32 noundef %n_lines) unnamed_addr #0 {
start:
  %pos.i = alloca [4 x i8], align 4
  %statuses.i = alloca [20 x i8], align 4
  %paths.i = alloca [32 x i8], align 4
  %summary = alloca [32 x i8], align 8
; call main::trace_mem_stats
  tail call void @_RNvCse0lensxwTFW_4main15trace_mem_stats(ptr noundef nonnull @alloc_a8a43196faa262f01ac6eb491055d52b, i32 noundef 10) #23
  call void @llvm.lifetime.start.p0(ptr nonnull %paths.i), !noalias !2
  store ptr @alloc_fbd5f466f3b72a24d0a86ca01e023c2e, ptr %paths.i, align 4, !noalias !2
  %0 = getelementptr inbounds nuw i8, ptr %paths.i, i32 4
  store i32 11, ptr %0, align 4, !noalias !2
  %1 = getelementptr inbounds nuw i8, ptr %paths.i, i32 8
  store ptr @alloc_d235e0837bf0759885c30b47a093a96e, ptr %1, align 4, !noalias !2
  %2 = getelementptr inbounds nuw i8, ptr %paths.i, i32 12
  store i32 10, ptr %2, align 4, !noalias !2
  %3 = getelementptr inbounds nuw i8, ptr %paths.i, i32 16
  store ptr @alloc_814761d592efe6cd6e7dbb2445f71aa4, ptr %3, align 4, !noalias !2
  %4 = getelementptr inbounds nuw i8, ptr %paths.i, i32 20
  store i32 7, ptr %4, align 4, !noalias !2
  %5 = getelementptr inbounds nuw i8, ptr %paths.i, i32 24
  store ptr @alloc_a075a648f13fb0ad6423d64242d1a228, ptr %5, align 4, !noalias !2
  %6 = getelementptr inbounds nuw i8, ptr %paths.i, i32 28
  store i32 14, ptr %6, align 4, !noalias !2
  call void @llvm.lifetime.start.p0(ptr nonnull %statuses.i), !noalias !2
  store i32 200, ptr %statuses.i, align 4, !noalias !2
  %7 = getelementptr inbounds nuw i8, ptr %statuses.i, i32 4
  store i32 200, ptr %7, align 4, !noalias !2
  %8 = getelementptr inbounds nuw i8, ptr %statuses.i, i32 8
  store i32 200, ptr %8, align 4, !noalias !2
  %9 = getelementptr inbounds nuw i8, ptr %statuses.i, i32 12
  store i32 404, ptr %9, align 4, !noalias !2
  %10 = getelementptr inbounds nuw i8, ptr %statuses.i, i32 16
  store i32 503, ptr %10, align 4, !noalias !2
  %_9.i = mul i32 %n_lines, 80
  %_37.not.i.i.i = icmp slt i32 %_9.i, 0
  br i1 %_37.not.i.i.i, label %bb6.i.i, label %bb15.i.i.i, !prof !5

bb15.i.i.i:                                       ; preds = %start
  %11 = icmp eq i32 %_9.i, 0
  br i1 %11, label %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i, label %bb3.i.i.i

bb3.i.i.i:                                        ; preds = %bb15.i.i.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #23, !noalias !6
; call __rustc::__rust_alloc_zeroed
  %12 = tail call noundef ptr @_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed(i32 noundef range(i32 1, -2147483648) %_9.i, i32 noundef range(i32 1, 5) 1) #23, !noalias !6
  %13 = icmp eq ptr %12, null
  br i1 %13, label %bb6.i.i, label %bb10.i.i.i

bb10.i.i.i:                                       ; preds = %bb3.i.i.i
  %14 = ptrtoint ptr %12 to i32
  br label %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i

bb6.i.i:                                          ; preds = %bb3.i.i.i, %start
  %_10.sroa.4.0.ph.i.i = phi i32 [ 1, %bb3.i.i.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %_10.sroa.4.0.ph.i.i, i32 %_9.i) #22, !noalias !11
  unreachable

_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i: ; preds = %bb10.i.i.i, %bb15.i.i.i
  %_10.sroa.10.0.i.i = phi i32 [ %14, %bb10.i.i.i ], [ 1, %bb15.i.i.i ]
  %15 = inttoptr i32 %_10.sroa.10.0.i.i to ptr
  call void @llvm.lifetime.start.p0(ptr nonnull %pos.i), !noalias !2
  %_6886.not.i = icmp eq i32 %n_lines, 0
  br i1 %_6886.not.i, label %_RNvCse0lensxwTFW_4main13generate_logs.exit, label %bb15.i

bb15.i:                                           ; preds = %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i, %bb17.i
  %iter.sroa.0.088.i = phi i32 [ %16, %bb17.i ], [ 0, %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i ]
  %storemerge87.i = phi i32 [ %20, %bb17.i ], [ 0, %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i ]
  %16 = add nuw i32 %iter.sroa.0.088.i, 1
  %_28.i = and i32 %iter.sroa.0.088.i, 3
  %_26.i = mul i32 %iter.sroa.0.088.i, 131
  %_25.i = and i32 %_26.i, 8191
  %bytes.i = add nuw nsw i32 %_25.i, 256
  %_23.i = mul i32 %iter.sroa.0.088.i, 73
  %_22.i = add i32 %_23.i, 19
  %_21.i = urem i32 %_22.i, 4000
  %lat.i = add nuw nsw i32 %_21.i, 120
  %_17.i = urem i32 %iter.sroa.0.088.i, 5
  %17 = getelementptr inbounds nuw [4 x i8], ptr %statuses.i, i32 %_17.i
  %status.i = load i32, ptr %17, align 4, !noalias !2, !noundef !1
  %18 = getelementptr inbounds nuw [8 x i8], ptr %paths.i, i32 %_28.i
  %path.0.i = load ptr, ptr %18, align 4, !noalias !2, !nonnull !1, !noundef !1
  %19 = getelementptr inbounds nuw i8, ptr %18, i32 4
  %path.1.i = load i32, ptr %19, align 4, !noalias !2, !noundef !1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !12)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !15)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !17)
  %end.i.i = add nuw i32 %storemerge87.i, 3
  %_10.not.i.i = icmp ugt i32 %end.i.i, %_9.i
  br i1 %_10.not.i.i, label %bb3.i.i, label %_RNvCse0lensxwTFW_4main11write_bytes.exit.i, !prof !19

bb3.i.i:                                          ; preds = %bb15.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %storemerge87.i, i32 noundef %end.i.i, i32 noundef range(i32 0, -2147483648) %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_015dc45810de5f8fc6b2e076fe77c045) #22, !noalias !20
  unreachable

_RNvCse0lensxwTFW_4main11write_bytes.exit.i:      ; preds = %bb15.i
  %_15.i = mul i32 %iter.sroa.0.088.i, 7
  %ts.i = add i32 %_15.i, 1700000000
  %_19.i.i = getelementptr inbounds nuw i8, ptr %15, i32 %storemerge87.i
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(3) %_19.i.i, ptr noundef nonnull readonly align 1 dereferenceable(3) @alloc_64fbf2c9df1949173d7d4de7b2ec6fa2, i32 range(i32 0, -2147483648) 3, i1 false), !alias.scope !21, !noalias !25
  store i32 %end.i.i, ptr %pos.i, align 4, !alias.scope !15, !noalias !26
; call main::write_u32
  call fastcc void @_RNvCse0lensxwTFW_4main9write_u32(ptr noalias nofree noundef nonnull %15, i32 noundef %_9.i, ptr noalias nofree noundef align 4 dereferenceable(4) %pos.i, i32 noundef %ts.i) #23, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !27)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !30)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !32)
  %_5.i4.i = load i32, ptr %pos.i, align 4, !alias.scope !30, !noalias !34, !noundef !1
  %end.i5.i = add i32 %_5.i4.i, 8
  %_16.i6.i = icmp ugt i32 %_5.i4.i, -9
  %_10.not.i7.i = icmp ugt i32 %end.i5.i, %_9.i
  %or.cond.i8.i = or i1 %_16.i6.i, %_10.not.i7.i
  br i1 %or.cond.i8.i, label %bb3.i10.i, label %_RNvCse0lensxwTFW_4main11write_bytes.exit11.i, !prof !19

bb3.i10.i:                                        ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %_5.i4.i, i32 noundef %end.i5.i, i32 noundef range(i32 0, -2147483648) %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_015dc45810de5f8fc6b2e076fe77c045) #22, !noalias !35
  unreachable

_RNvCse0lensxwTFW_4main11write_bytes.exit11.i:    ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit.i
  %_19.i9.i = getelementptr inbounds nuw i8, ptr %15, i32 %_5.i4.i
  store i64 4428012001347007264, ptr %_19.i9.i, align 1, !alias.scope !36, !noalias !40
  store i32 %end.i5.i, ptr %pos.i, align 4, !alias.scope !30, !noalias !34
; call main::write_u32
  call fastcc void @_RNvCse0lensxwTFW_4main9write_u32(ptr noalias nofree noundef nonnull %15, i32 noundef %_9.i, ptr noalias nofree noundef align 4 dereferenceable(4) %pos.i, i32 noundef %status.i) #23, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !41)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !44)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !46)
  %_5.i12.i = load i32, ptr %pos.i, align 4, !alias.scope !44, !noalias !48, !noundef !1
  %end.i13.i = add i32 %_5.i12.i, 5
  %_16.i14.i = icmp ugt i32 %_5.i12.i, -6
  %_10.not.i15.i = icmp ugt i32 %end.i13.i, %_9.i
  %or.cond.i16.i = or i1 %_16.i14.i, %_10.not.i15.i
  br i1 %or.cond.i16.i, label %bb3.i18.i, label %_RNvCse0lensxwTFW_4main11write_bytes.exit19.i, !prof !19

bb3.i18.i:                                        ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit11.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %_5.i12.i, i32 noundef %end.i13.i, i32 noundef range(i32 0, -2147483648) %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_015dc45810de5f8fc6b2e076fe77c045) #22, !noalias !49
  unreachable

_RNvCse0lensxwTFW_4main11write_bytes.exit19.i:    ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit11.i
  %_19.i17.i = getelementptr inbounds nuw i8, ptr %15, i32 %_5.i12.i
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(5) %_19.i17.i, ptr noundef nonnull readonly align 1 dereferenceable(5) @alloc_49c0c528887d905dc13ae137afb93cfd, i32 range(i32 0, -2147483648) 5, i1 false), !alias.scope !50, !noalias !54
  store i32 %end.i13.i, ptr %pos.i, align 4, !alias.scope !44, !noalias !48
; call main::write_u32
  call fastcc void @_RNvCse0lensxwTFW_4main9write_u32(ptr noalias nofree noundef nonnull %15, i32 noundef %_9.i, ptr noalias nofree noundef align 4 dereferenceable(4) %pos.i, i32 noundef %lat.i) #23, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !55)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !58)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !60)
  %_5.i20.i = load i32, ptr %pos.i, align 4, !alias.scope !58, !noalias !62, !noundef !1
  %end.i21.i = add i32 %_5.i20.i, 7
  %_16.i22.i = icmp ugt i32 %_5.i20.i, -8
  %_10.not.i23.i = icmp ugt i32 %end.i21.i, %_9.i
  %or.cond.i24.i = or i1 %_16.i22.i, %_10.not.i23.i
  br i1 %or.cond.i24.i, label %bb3.i26.i, label %_RNvCse0lensxwTFW_4main11write_bytes.exit27.i, !prof !19

bb3.i26.i:                                        ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit19.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %_5.i20.i, i32 noundef %end.i21.i, i32 noundef range(i32 0, -2147483648) %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_015dc45810de5f8fc6b2e076fe77c045) #22, !noalias !63
  unreachable

_RNvCse0lensxwTFW_4main11write_bytes.exit27.i:    ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit19.i
  %_19.i25.i = getelementptr inbounds nuw i8, ptr %15, i32 %_5.i20.i
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(7) %_19.i25.i, ptr noundef nonnull readonly align 1 dereferenceable(7) @alloc_dd74528de36711d169e0d8d7053d1e6f, i32 range(i32 0, -2147483648) 7, i1 false), !alias.scope !64, !noalias !68
  store i32 %end.i21.i, ptr %pos.i, align 4, !alias.scope !58, !noalias !62
; call main::write_u32
  call fastcc void @_RNvCse0lensxwTFW_4main9write_u32(ptr noalias nofree noundef nonnull %15, i32 noundef %_9.i, ptr noalias nofree noundef align 4 dereferenceable(4) %pos.i, i32 noundef %bytes.i) #23, !noalias !2
  tail call void @llvm.experimental.noalias.scope.decl(metadata !69)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !72)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !74)
  %_5.i28.i = load i32, ptr %pos.i, align 4, !alias.scope !72, !noalias !76, !noundef !1
  %end.i29.i = add i32 %_5.i28.i, 6
  %_16.i30.i = icmp ugt i32 %_5.i28.i, -7
  %_10.not.i31.i = icmp ugt i32 %end.i29.i, %_9.i
  %or.cond.i32.i = or i1 %_16.i30.i, %_10.not.i31.i
  br i1 %or.cond.i32.i, label %bb3.i34.i, label %_RNvCse0lensxwTFW_4main11write_bytes.exit35.i, !prof !19

bb3.i34.i:                                        ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit27.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %_5.i28.i, i32 noundef %end.i29.i, i32 noundef range(i32 0, -2147483648) %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_015dc45810de5f8fc6b2e076fe77c045) #22, !noalias !77
  unreachable

_RNvCse0lensxwTFW_4main11write_bytes.exit35.i:    ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit27.i
  %_19.i33.i = getelementptr inbounds nuw i8, ptr %15, i32 %_5.i28.i
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(6) %_19.i33.i, ptr noundef nonnull readonly align 1 dereferenceable(6) @alloc_648ee9fe551ae1d82b1814bff7e745bc, i32 range(i32 0, -2147483648) 6, i1 false), !alias.scope !78, !noalias !82
  tail call void @llvm.experimental.noalias.scope.decl(metadata !83)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !86)
  %end.i37.i = add i32 %end.i29.i, %path.1.i
  %_16.i38.i = icmp ult i32 %end.i37.i, %end.i29.i
  %_10.not.i39.i = icmp ugt i32 %end.i37.i, %_9.i
  %or.cond.i40.i = or i1 %_16.i38.i, %_10.not.i39.i
  br i1 %or.cond.i40.i, label %bb3.i42.i, label %_RNvCse0lensxwTFW_4main11write_bytes.exit43.i, !prof !19

bb3.i42.i:                                        ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit35.i
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %end.i29.i, i32 noundef %end.i37.i, i32 noundef range(i32 0, -2147483648) %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_015dc45810de5f8fc6b2e076fe77c045) #22, !noalias !88
  unreachable

_RNvCse0lensxwTFW_4main11write_bytes.exit43.i:    ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit35.i
  %_19.i41.i = getelementptr inbounds nuw i8, ptr %15, i32 %end.i29.i
  tail call void @llvm.memcpy.p0.p0.i32(ptr nonnull align 1 %_19.i41.i, ptr nonnull readonly align 1 %path.0.i, i32 range(i32 0, -2147483648) %path.1.i, i1 false), !alias.scope !90, !noalias !94
  %_77.i = icmp ult i32 %end.i37.i, %_9.i
  br i1 %_77.i, label %bb17.i, label %panic2.i

bb17.i:                                           ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit43.i
  %_65.i = getelementptr inbounds nuw i8, ptr %15, i32 %end.i37.i
  store i8 10, ptr %_65.i, align 1, !noalias !2
  %20 = add nuw nsw i32 %end.i37.i, 1
  store i32 %20, ptr %pos.i, align 4, !noalias !2
  %exitcond.not.i = icmp eq i32 %16, %n_lines
  br i1 %exitcond.not.i, label %_RNvCse0lensxwTFW_4main13generate_logs.exit, label %bb15.i

panic2.i:                                         ; preds = %_RNvCse0lensxwTFW_4main11write_bytes.exit43.i
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %end.i37.i, i32 noundef %_9.i, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_83134a54e81f76fd69e55f9745ddc0a4) #22, !noalias !2
  unreachable

_RNvCse0lensxwTFW_4main13generate_logs.exit:      ; preds = %bb17.i, %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i
  %storemerge.lcssa.i = phi i32 [ 0, %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit.i ], [ %20, %bb17.i ]
  call void @llvm.lifetime.end.p0(ptr nonnull %pos.i), !noalias !2
  call void @llvm.lifetime.end.p0(ptr nonnull %statuses.i), !noalias !2
  call void @llvm.lifetime.end.p0(ptr nonnull %paths.i), !noalias !2
; call main::fnv1a_32
  %orig_hash = tail call noundef i32 @_RNvCse0lensxwTFW_4main8fnv1a_32(ptr noundef nonnull %15, i32 noundef %storemerge.lcssa.i) #23
  %_10 = shl nuw i32 %storemerge.lcssa.i, 1
  %_9 = add i32 %_10, 16
  %_37.not.i.i = icmp slt i32 %_9, 0
  br i1 %_37.not.i.i, label %bb6.i, label %bb15.i.i, !prof !5

bb15.i.i:                                         ; preds = %_RNvCse0lensxwTFW_4main13generate_logs.exit
  %21 = icmp eq i32 %_9, 0
  br i1 %21, label %bb15.i.i3, label %bb3.i.i1

bb3.i.i1:                                         ; preds = %bb15.i.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #23, !noalias !95
; call __rustc::__rust_alloc_zeroed
  %22 = tail call noundef ptr @_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed(i32 noundef range(i32 1, -2147483648) %_9, i32 noundef range(i32 1, 5) 1) #23, !noalias !95
  %23 = icmp eq ptr %22, null
  br i1 %23, label %bb6.i, label %bb10.i.i

bb10.i.i:                                         ; preds = %bb3.i.i1
  %24 = ptrtoint ptr %22 to i32
  br label %bb15.i.i3

bb6.i:                                            ; preds = %bb3.i.i1, %_RNvCse0lensxwTFW_4main13generate_logs.exit
  %_10.sroa.4.0.ph.i = phi i32 [ 1, %bb3.i.i1 ], [ 0, %_RNvCse0lensxwTFW_4main13generate_logs.exit ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %_10.sroa.4.0.ph.i, i32 %_9) #22, !noalias !100
  unreachable

bb15.i.i3:                                        ; preds = %bb10.i.i, %bb15.i.i
  %_10.sroa.10.0.i = phi i32 [ %24, %bb10.i.i ], [ 1, %bb15.i.i ]
  %25 = inttoptr i32 %_10.sroa.10.0.i to ptr
; call main::rle_compress
  %comp_len = tail call noundef i32 @_RNvCse0lensxwTFW_4main12rle_compress(ptr noundef nonnull %15, i32 noundef %storemerge.lcssa.i, ptr noundef nonnull %25, i32 noundef %_9) #23
  %26 = icmp eq i32 %storemerge.lcssa.i, 0
  br i1 %26, label %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit9, label %bb3.i.i4

bb3.i.i4:                                         ; preds = %bb15.i.i3
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #23, !noalias !101
; call __rustc::__rust_alloc_zeroed
  %27 = tail call noundef ptr @_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed(i32 noundef range(i32 1, -2147483648) %storemerge.lcssa.i, i32 noundef range(i32 1, 5) 1) #23, !noalias !101
  %28 = icmp eq ptr %27, null
  br i1 %28, label %bb6.i7, label %bb10.i.i5

bb10.i.i5:                                        ; preds = %bb3.i.i4
  %29 = ptrtoint ptr %27 to i32
  br label %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit9

bb6.i7:                                           ; preds = %bb3.i.i4
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef 1, i32 %storemerge.lcssa.i) #22, !noalias !106
  unreachable

_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit9: ; preds = %bb15.i.i3, %bb10.i.i5
  %_10.sroa.10.0.i6 = phi i32 [ %29, %bb10.i.i5 ], [ 1, %bb15.i.i3 ]
  %30 = inttoptr i32 %_10.sroa.10.0.i6 to ptr
; call main::rle_decompress
  %decomp_len = tail call noundef i32 @_RNvCse0lensxwTFW_4main14rle_decompress(ptr noundef nonnull %25, i32 noundef %comp_len, ptr noundef nonnull %30, i32 noundef %storemerge.lcssa.i) #23
; call main::fnv1a_32
  %decomp_hash = tail call noundef i32 @_RNvCse0lensxwTFW_4main8fnv1a_32(ptr noundef nonnull %30, i32 noundef %decomp_len) #23
; call main::trace_i32
  tail call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_2f0c92d9daf61d8be1598211ce893f3d, i32 noundef 7, i32 noundef %storemerge.lcssa.i) #23
; call main::trace_i32
  tail call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_5d4ea2cf94c0186132bcb9a86707893d, i32 noundef 8, i32 noundef %comp_len) #23
  %_28 = icmp eq i32 %storemerge.lcssa.i, %decomp_len
  %_29 = icmp eq i32 %orig_hash, %decomp_hash
  %or.cond = and i1 %_28, %_29
  %. = zext i1 %or.cond to i32
; call main::trace_i32
  tail call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_ae554f7cddd597d78c31b1406945ed50, i32 noundef 12, i32 noundef %.) #23
  %_32.0.i.i.i = mul i32 %n_lines, 24
  %or.cond.i.i.i = icmp ugt i32 %n_lines, 89478485
  br i1 %or.cond.i.i.i, label %bb3.i.i13, label %bb15.i.i.i10, !prof !5

bb15.i.i.i10:                                     ; preds = %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit9
  %31 = icmp eq i32 %_32.0.i.i.i, 0
  br i1 %31, label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCse0lensxwTFW_4main.exit.i, label %bb3.i.i.i11

bb3.i.i.i11:                                      ; preds = %bb15.i.i.i10
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #23, !noalias !107
; call __rustc::__rust_alloc
  %32 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, -2147483648) %_32.0.i.i.i, i32 noundef range(i32 1, 5) 4) #23, !noalias !107
  %33 = icmp eq ptr %32, null
  br i1 %33, label %bb3.i.i13, label %bb10.i.i.i12

bb10.i.i.i12:                                     ; preds = %bb3.i.i.i11
  %34 = ptrtoint ptr %32 to i32
  br label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCse0lensxwTFW_4main.exit.i

bb3.i.i13:                                        ; preds = %bb3.i.i.i11, %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit9
  %_4.sroa.4.0.ph.i.i = phi i32 [ 4, %bb3.i.i.i11 ], [ 0, %_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main.exit9 ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %_4.sroa.4.0.ph.i.i, i32 %_32.0.i.i.i) #22, !noalias !113
  unreachable

_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCse0lensxwTFW_4main.exit.i: ; preds = %bb10.i.i.i12, %bb15.i.i.i10
  %_4.sroa.4.0.i.i = phi i32 [ %n_lines, %bb10.i.i.i12 ], [ 0, %bb15.i.i.i10 ]
  %_4.sroa.10.0.i.i = phi i32 [ %34, %bb10.i.i.i12 ], [ 4, %bb15.i.i.i10 ]
  %35 = inttoptr i32 %_4.sroa.10.0.i.i to ptr
  %_7.i.i = icmp samesign ule i32 %n_lines, %_4.sroa.4.0.i.i
  tail call void @llvm.assume(i1 %_7.i.i)
  br i1 %_6886.not.i, label %panic.critedge, label %bb5.i.i.preheader

bb5.i.i.preheader:                                ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCse0lensxwTFW_4main.exit.i
  tail call void @llvm.memset.p0.i32(ptr align 4 %35, i8 0, i32 %_32.0.i.i.i, i1 false), !noalias !114
; call main::parse_logs
  %n_parsed = tail call noundef i32 @_RNvCse0lensxwTFW_4main10parse_logs(ptr noundef nonnull %30, i32 noundef %decomp_len, ptr noundef nonnull %35, i32 noundef %n_lines) #23
; call main::trace_handle
  tail call void @_RNvCse0lensxwTFW_4main12trace_handle(ptr noundef nonnull @alloc_e67fd6e12aa00088ec4504b69243dea9, i32 noundef 10, ptr noundef nonnull %30) #23
  %36 = getelementptr inbounds nuw i8, ptr %35, i32 16
  %_40 = load ptr, ptr %36, align 4, !noundef !1
; call main::trace_handle
  tail call void @_RNvCse0lensxwTFW_4main12trace_handle(ptr noundef nonnull @alloc_17daab066942400d1f314429db60f5ea, i32 noundef 9, ptr noundef %_40) #23
  call void @llvm.lifetime.start.p0(ptr nonnull %summary)
  %37 = getelementptr inbounds nuw i8, ptr %summary, i32 4
  %38 = getelementptr inbounds nuw i8, ptr %summary, i32 8
  %39 = getelementptr inbounds nuw i8, ptr %summary, i32 12
  %40 = getelementptr inbounds nuw i8, ptr %summary, i32 16
  %41 = getelementptr inbounds nuw i8, ptr %summary, i32 24
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(28) %summary, i8 0, i64 28, i1 false)
; call main::analyze_logs
  call void @_RNvCse0lensxwTFW_4main12analyze_logs(ptr noundef nonnull %35, i32 noundef %n_parsed, ptr noundef nonnull %summary) #23
  %_48 = load i32, ptr %summary, align 8, !noundef !1
; call main::trace_i32
  call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_4a5433c92e29a2af2b9af53b2e72ea10, i32 noundef 13, i32 noundef %_48) #23
  %_51 = load i32, ptr %37, align 4, !noundef !1
; call main::trace_i32
  call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_6c9f4d33b96191ea7b6dfa3dccdac6a4, i32 noundef 11, i32 noundef %_51) #23
  %_54 = load i32, ptr %38, align 8, !noundef !1
; call main::trace_i32
  call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_aef607d4cf60efbd7d1616c2303d08e2, i32 noundef 14, i32 noundef %_54) #23
  %_57 = load i32, ptr %39, align 4, !noundef !1
; call main::trace_i32
  call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_6fed1af854d1a35d1a245e85dc2aa60b, i32 noundef 14, i32 noundef %_57) #23
  %_60 = load i64, ptr %40, align 8, !noundef !1
; call main::trace_i64
  call void @_RNvCse0lensxwTFW_4main9trace_i64(ptr noundef nonnull @alloc_d173b3c468fe1b1ef0d9263ee063e082, i32 noundef 13, i64 noundef %_60) #23
  %_63 = load i32, ptr %41, align 8, !noundef !1
; call main::trace_i32
  call void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef nonnull @alloc_b255ae024dacabf6346bce3b4a56e1c5, i32 noundef 17, i32 noundef %_63) #23
  %_66 = load i32, ptr %summary, align 8, !noundef !1
  %_68 = load i32, ptr %37, align 4, !noundef !1
  %_70 = load i32, ptr %38, align 8, !noundef !1
  call void @llvm.lifetime.end.p0(ptr nonnull %summary)
  %alloc_size.i.i.i.i.i = mul nuw nsw i32 %_4.sroa.4.0.i.i, 24
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %35, i32 noundef %alloc_size.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #23, !noalias !117
  br i1 %26, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit, label %bb2.i.i.i.i15

bb2.i.i.i.i15:                                    ; preds = %bb5.i.i.preheader
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %30, i32 noundef %storemerge.lcssa.i, i32 noundef range(i32 1, -2147483647) 1) #23, !noalias !126
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit: ; preds = %bb5.i.i.preheader, %bb2.i.i.i.i15
  br i1 %21, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit20, label %bb2.i.i.i.i18

bb2.i.i.i.i18:                                    ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %25, i32 noundef %_9, i32 noundef range(i32 1, -2147483647) 1) #23, !noalias !135
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit20

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit20: ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit, %bb2.i.i.i.i18
  br i1 %11, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit24, label %bb2.i.i.i.i22

bb2.i.i.i.i22:                                    ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit20
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %15, i32 noundef %_9.i, i32 noundef range(i32 1, -2147483647) 1) #23, !noalias !144
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit24

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit24: ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main.exit20, %bb2.i.i.i.i22
  %_64 = add i32 %_68, %_66
  %ret = add i32 %_64, %_70
; call main::trace_mem_stats
  call void @_RNvCse0lensxwTFW_4main15trace_mem_stats(ptr noundef nonnull @alloc_941785b89f6c7c233f5dcfd0da80d0c4, i32 noundef 9) #23
  ret i32 %ret

panic.critedge:                                   ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCse0lensxwTFW_4main.exit.i
; call main::parse_logs
  %n_parsed.c = tail call noundef i32 @_RNvCse0lensxwTFW_4main10parse_logs(ptr noundef nonnull %30, i32 noundef %decomp_len, ptr noundef nonnull %35, i32 noundef 0) #23
; call main::trace_handle
  tail call void @_RNvCse0lensxwTFW_4main12trace_handle(ptr noundef nonnull @alloc_e67fd6e12aa00088ec4504b69243dea9, i32 noundef 10, ptr noundef nonnull %30) #23
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef 0, i32 noundef 0, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_e6ddc978ee99e6cce0db30d7906d6bd7) #22
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i32(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i32, i1 immarg) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef range(i32 0, -2147483647), i32) unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i32(ptr writeonly captures(none), i8, i32, i1 immarg) #4

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef, i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #5

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #6

; main::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvCse0lensxwTFW_4main9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #7

; main::trace_i64
; Function Attrs: nounwind
declare dso_local void @_RNvCse0lensxwTFW_4main9trace_i64(ptr noundef, i32 noundef, i64 noundef) unnamed_addr #8

; main::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvCse0lensxwTFW_4main15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #9

; main::trace_handle
; Function Attrs: nounwind
declare dso_local void @_RNvCse0lensxwTFW_4main12trace_handle(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #10

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #11

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef, i32 allocalign noundef range(i32 1, -2147483647)) unnamed_addr #12

; __rustc::__rust_alloc_zeroed
; Function Attrs: nounwind allockind("alloc,zeroed,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed(i32 noundef, i32 allocalign noundef range(i32 1, -2147483647)) unnamed_addr #13

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #14

; main::fnv1a_32
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCse0lensxwTFW_4main8fnv1a_32(ptr noundef, i32 noundef) unnamed_addr #15

; main::rle_compress
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCse0lensxwTFW_4main12rle_compress(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #16

; main::rle_decompress
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCse0lensxwTFW_4main14rle_decompress(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #17

; main::parse_logs
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCse0lensxwTFW_4main10parse_logs(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #18

; main::analyze_logs
; Function Attrs: nounwind
declare dso_local void @_RNvCse0lensxwTFW_4main12analyze_logs(ptr noundef, i32 noundef, ptr noundef) unnamed_addr #19

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #20

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #21

attributes #0 = { nounwind "target-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { cold noinline noreturn nounwind "target-cpu"="generic" }
attributes #6 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" }
attributes #7 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #8 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_i64" }
attributes #9 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #10 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_handle" }
attributes #11 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #12 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" }
attributes #13 = { nounwind allockind("alloc,zeroed,aligned") allocsize(0) "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #14 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #15 = { nounwind "target-cpu"="generic" "wasm-import-module"="codec" "wasm-import-name"="fnv1a_32" }
attributes #16 = { nounwind "target-cpu"="generic" "wasm-import-module"="codec" "wasm-import-name"="rle_compress" }
attributes #17 = { nounwind "target-cpu"="generic" "wasm-import-module"="codec" "wasm-import-name"="rle_decompress" }
attributes #18 = { nounwind "target-cpu"="generic" "wasm-import-module"="parser" "wasm-import-name"="parse_logs" }
attributes #19 = { nounwind "target-cpu"="generic" "wasm-import-module"="analytics" "wasm-import-name"="analyze_logs" }
attributes #20 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #21 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #22 = { noreturn nounwind }
attributes #23 = { nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RNvCse0lensxwTFW_4main13generate_logs: %_0"}
!4 = distinct !{!4, !"_RNvCse0lensxwTFW_4main13generate_logs"}
!5 = !{!"branch_weights", i32 2002, i32 2000}
!6 = !{!7, !9, !3}
!7 = distinct !{!7, !8, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main: %_0"}
!8 = distinct !{!8, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main"}
!9 = distinct !{!9, !10, !"_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main: %v"}
!10 = distinct !{!10, !"_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main"}
!11 = !{!9, !3}
!12 = !{!13}
!13 = distinct !{!13, !14, !"_RNvCse0lensxwTFW_4main11write_bytes: %buf.0"}
!14 = distinct !{!14, !"_RNvCse0lensxwTFW_4main11write_bytes"}
!15 = !{!16}
!16 = distinct !{!16, !14, !"_RNvCse0lensxwTFW_4main11write_bytes: %pos"}
!17 = !{!18}
!18 = distinct !{!18, !14, !"_RNvCse0lensxwTFW_4main11write_bytes: %src.0"}
!19 = !{!"branch_weights", i32 4001, i32 4000000}
!20 = !{!13, !16, !18, !3}
!21 = !{!22, !24, !13, !18}
!22 = distinct !{!22, !23, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %dest.0"}
!23 = distinct !{!23, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main"}
!24 = distinct !{!24, !23, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %src.0"}
!25 = !{!16, !3}
!26 = !{!13, !18, !3}
!27 = !{!28}
!28 = distinct !{!28, !29, !"_RNvCse0lensxwTFW_4main11write_bytes: %buf.0"}
!29 = distinct !{!29, !"_RNvCse0lensxwTFW_4main11write_bytes"}
!30 = !{!31}
!31 = distinct !{!31, !29, !"_RNvCse0lensxwTFW_4main11write_bytes: %pos"}
!32 = !{!33}
!33 = distinct !{!33, !29, !"_RNvCse0lensxwTFW_4main11write_bytes: %src.0"}
!34 = !{!28, !33, !3}
!35 = !{!28, !31, !33, !3}
!36 = !{!37, !39, !28, !33}
!37 = distinct !{!37, !38, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %dest.0"}
!38 = distinct !{!38, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main"}
!39 = distinct !{!39, !38, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %src.0"}
!40 = !{!31, !3}
!41 = !{!42}
!42 = distinct !{!42, !43, !"_RNvCse0lensxwTFW_4main11write_bytes: %buf.0"}
!43 = distinct !{!43, !"_RNvCse0lensxwTFW_4main11write_bytes"}
!44 = !{!45}
!45 = distinct !{!45, !43, !"_RNvCse0lensxwTFW_4main11write_bytes: %pos"}
!46 = !{!47}
!47 = distinct !{!47, !43, !"_RNvCse0lensxwTFW_4main11write_bytes: %src.0"}
!48 = !{!42, !47, !3}
!49 = !{!42, !45, !47, !3}
!50 = !{!51, !53, !42, !47}
!51 = distinct !{!51, !52, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %dest.0"}
!52 = distinct !{!52, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main"}
!53 = distinct !{!53, !52, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %src.0"}
!54 = !{!45, !3}
!55 = !{!56}
!56 = distinct !{!56, !57, !"_RNvCse0lensxwTFW_4main11write_bytes: %buf.0"}
!57 = distinct !{!57, !"_RNvCse0lensxwTFW_4main11write_bytes"}
!58 = !{!59}
!59 = distinct !{!59, !57, !"_RNvCse0lensxwTFW_4main11write_bytes: %pos"}
!60 = !{!61}
!61 = distinct !{!61, !57, !"_RNvCse0lensxwTFW_4main11write_bytes: %src.0"}
!62 = !{!56, !61, !3}
!63 = !{!56, !59, !61, !3}
!64 = !{!65, !67, !56, !61}
!65 = distinct !{!65, !66, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %dest.0"}
!66 = distinct !{!66, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main"}
!67 = distinct !{!67, !66, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %src.0"}
!68 = !{!59, !3}
!69 = !{!70}
!70 = distinct !{!70, !71, !"_RNvCse0lensxwTFW_4main11write_bytes: %buf.0"}
!71 = distinct !{!71, !"_RNvCse0lensxwTFW_4main11write_bytes"}
!72 = !{!73}
!73 = distinct !{!73, !71, !"_RNvCse0lensxwTFW_4main11write_bytes: %pos"}
!74 = !{!75}
!75 = distinct !{!75, !71, !"_RNvCse0lensxwTFW_4main11write_bytes: %src.0"}
!76 = !{!70, !75, !3}
!77 = !{!70, !73, !75, !3}
!78 = !{!79, !81, !70, !75}
!79 = distinct !{!79, !80, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %dest.0"}
!80 = distinct !{!80, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main"}
!81 = distinct !{!81, !80, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %src.0"}
!82 = !{!73, !3}
!83 = !{!84}
!84 = distinct !{!84, !85, !"_RNvCse0lensxwTFW_4main11write_bytes: %buf.0"}
!85 = distinct !{!85, !"_RNvCse0lensxwTFW_4main11write_bytes"}
!86 = !{!87}
!87 = distinct !{!87, !85, !"_RNvCse0lensxwTFW_4main11write_bytes: %src.0"}
!88 = !{!84, !89, !87, !3}
!89 = distinct !{!89, !85, !"_RNvCse0lensxwTFW_4main11write_bytes: %pos"}
!90 = !{!91, !93, !84, !87}
!91 = distinct !{!91, !92, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %dest.0"}
!92 = distinct !{!92, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main"}
!93 = distinct !{!93, !92, !"_RINvNtCsif6UbKzGJsO_4core5slice20copy_from_slice_implhECse0lensxwTFW_4main: %src.0"}
!94 = !{!89, !3}
!95 = !{!96, !98}
!96 = distinct !{!96, !97, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main: %_0"}
!97 = distinct !{!97, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main"}
!98 = distinct !{!98, !99, !"_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main: %v"}
!99 = distinct !{!99, !"_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main"}
!100 = !{!98}
!101 = !{!102, !104}
!102 = distinct !{!102, !103, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main: %_0"}
!103 = distinct !{!103, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main"}
!104 = distinct !{!104, !105, !"_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main: %v"}
!105 = distinct !{!105, !"_RINvXs1_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECse0lensxwTFW_4main"}
!106 = !{!104}
!107 = !{!108, !110, !112}
!108 = distinct !{!108, !109, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main: %_0"}
!109 = distinct !{!109, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main"}
!110 = distinct !{!110, !111, !"_RINvXNtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemNtCse0lensxwTFW_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_: %_0"}
!111 = distinct !{!111, !"_RINvXNtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemNtCse0lensxwTFW_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_"}
!112 = distinct !{!112, !111, !"_RINvXNtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemNtCse0lensxwTFW_4main9LogRecordNtB3_12SpecFromElem9from_elemNtNtB7_5alloc6GlobalEBN_: %elem"}
!113 = !{!110, !112}
!114 = !{!115, !110}
!115 = distinct !{!115, !116, !"_RNvXs_NtNtCs8wZRT1VDkY0_5alloc3vec16spec_extend_withINtB6_3VecNtCse0lensxwTFW_4main9LogRecordEINtB4_14SpecExtendWithBY_E16spec_extend_withB10_: %self"}
!116 = distinct !{!116, !"_RNvXs_NtNtCs8wZRT1VDkY0_5alloc3vec16spec_extend_withINtB6_3VecNtCse0lensxwTFW_4main9LogRecordEINtB4_14SpecExtendWithBY_E16spec_extend_withB10_"}
!117 = !{!118, !120, !122, !124}
!118 = distinct !{!118, !119, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!119 = distinct !{!119, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!120 = distinct !{!120, !121, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecNtCse0lensxwTFW_4main9LogRecordENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropBO_: %self"}
!121 = distinct !{!121, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecNtCse0lensxwTFW_4main9LogRecordENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropBO_"}
!122 = distinct !{!122, !123, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecNtCse0lensxwTFW_4main9LogRecordEEB1h_: %_1"}
!123 = distinct !{!123, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecNtCse0lensxwTFW_4main9LogRecordEEB1h_"}
!124 = distinct !{!124, !125, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecNtCse0lensxwTFW_4main9LogRecordEEB1a_: %_1"}
!125 = distinct !{!125, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecNtCse0lensxwTFW_4main9LogRecordEEB1a_"}
!126 = !{!127, !129, !131, !133}
!127 = distinct !{!127, !128, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!128 = distinct !{!128, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!129 = distinct !{!129, !130, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!130 = distinct !{!130, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!131 = distinct !{!131, !132, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!132 = distinct !{!132, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!133 = distinct !{!133, !134, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!134 = distinct !{!134, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
!135 = !{!136, !138, !140, !142}
!136 = distinct !{!136, !137, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!137 = distinct !{!137, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!138 = distinct !{!138, !139, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!139 = distinct !{!139, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!140 = distinct !{!140, !141, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!141 = distinct !{!141, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!142 = distinct !{!142, !143, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!143 = distinct !{!143, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
!144 = !{!145, !147, !149, !151}
!145 = distinct !{!145, !146, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!146 = distinct !{!146, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!147 = distinct !{!147, !148, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!148 = distinct !{!148, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!149 = distinct !{!149, !150, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!150 = distinct !{!150, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!151 = distinct !{!151, !152, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!152 = distinct !{!152, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
