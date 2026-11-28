; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_0ff8d393a146305d2fabb6a4ee191845 = private unnamed_addr constant [34 x i8] c"host=localhost;port=8080;mode=fast", align 1, !guid !0
@alloc_3c4636491fa4307606368e8d005b0b9b = private unnamed_addr constant [9 x i8] c"input_buf", align 1, !guid !1
@alloc_cf49a750d6fbb7528728207623c220d8 = private unnamed_addr constant [5 x i8] c"count", align 1, !guid !2
@alloc_8f5f38b2e97d276ddd179ef20997fca8 = private unnamed_addr constant [2 x i8] c"k0", align 1, !guid !3
@alloc_4fdc182f7ad16f33883e312fa459f448 = private unnamed_addr constant [2 x i8] c"v0", align 1, !guid !4
@alloc_3444bebb799f1a86dc470040ceae6e77 = private unnamed_addr constant [2 x i8] c"k1", align 1, !guid !5
@alloc_4708833df625061546a6b3f99554ca2c = private unnamed_addr constant [2 x i8] c"v1", align 1, !guid !6
@alloc_bc47beb9c5d19eb08489e57f9cbe2b1d = private unnamed_addr constant [2 x i8] c"k2", align 1, !guid !7
@alloc_8f96945e3024e6985f2e60d09c120143 = private unnamed_addr constant [2 x i8] c"v2", align 1, !guid !8
@alloc_e1a2fc61cccbe86aedb1eda70d1cfced = private unnamed_addr constant [6 x i8] c"v2_ptr", align 1, !guid !9

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !14 {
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
  tail call void @trace_handle(ptr noundef nonnull @alloc_3c4636491fa4307606368e8d005b0b9b, i64 noundef 9, ptr noundef nonnull @alloc_0ff8d393a146305d2fabb6a4ee191845) #3
; call parser::parse_kv
  %n = call noundef i64 @_RNvCshDcDplxbnx4_6parser8parse_kv(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_0ff8d393a146305d2fabb6a4ee191845, i64 noundef 34, ptr noalias nofree noundef nonnull align 8 %entries, i64 noundef 3) #3
  %_0 = trunc i64 %n to i32
  call void @trace_i32(ptr noundef nonnull @alloc_cf49a750d6fbb7528728207623c220d8, i64 noundef 5, i32 noundef %_0) #3
  %_18.0 = load ptr, ptr %entries, align 8, !nonnull !15, !noundef !15
  %_18.1 = load i64, ptr %_3.sroa.4.0..sroa_idx, align 8, !noundef !15
  call void @trace_str(ptr noundef nonnull @alloc_8f5f38b2e97d276ddd179ef20997fca8, i64 noundef 2, ptr noundef nonnull %_18.0, i64 noundef %_18.1) #3
  %_19.0 = load ptr, ptr %_3.sroa.5.0..sroa_idx, align 8, !nonnull !15, !noundef !15
  %_19.1 = load i64, ptr %_3.sroa.6.0..sroa_idx, align 8, !noundef !15
  call void @trace_str(ptr noundef nonnull @alloc_4fdc182f7ad16f33883e312fa459f448, i64 noundef 2, ptr noundef nonnull %_19.0, i64 noundef %_19.1) #3
  %_20.0 = load ptr, ptr %0, align 8, !nonnull !15, !noundef !15
  %2 = getelementptr inbounds nuw i8, ptr %entries, i64 40
  %_20.1 = load i64, ptr %2, align 8, !noundef !15
  call void @trace_str(ptr noundef nonnull @alloc_3444bebb799f1a86dc470040ceae6e77, i64 noundef 2, ptr noundef nonnull %_20.0, i64 noundef %_20.1) #3
  %3 = getelementptr inbounds nuw i8, ptr %entries, i64 48
  %_21.0 = load ptr, ptr %3, align 8, !nonnull !15, !noundef !15
  %4 = getelementptr inbounds nuw i8, ptr %entries, i64 56
  %_21.1 = load i64, ptr %4, align 8, !noundef !15
  call void @trace_str(ptr noundef nonnull @alloc_4708833df625061546a6b3f99554ca2c, i64 noundef 2, ptr noundef nonnull %_21.0, i64 noundef %_21.1) #3
  %_22.0 = load ptr, ptr %1, align 8, !nonnull !15, !noundef !15
  %5 = getelementptr inbounds nuw i8, ptr %entries, i64 72
  %_22.1 = load i64, ptr %5, align 8, !noundef !15
  call void @trace_str(ptr noundef nonnull @alloc_bc47beb9c5d19eb08489e57f9cbe2b1d, i64 noundef 2, ptr noundef nonnull %_22.0, i64 noundef %_22.1) #3
  %6 = getelementptr inbounds nuw i8, ptr %entries, i64 80
  %_23.0 = load ptr, ptr %6, align 8, !nonnull !15, !noundef !15
  %7 = getelementptr inbounds nuw i8, ptr %entries, i64 88
  %_23.1 = load i64, ptr %7, align 8, !noundef !15
  call void @trace_str(ptr noundef nonnull @alloc_8f96945e3024e6985f2e60d09c120143, i64 noundef 2, ptr noundef nonnull %_23.0, i64 noundef %_23.1) #3
  %_24.0 = load ptr, ptr %6, align 8, !nonnull !15, !noundef !15
  call void @trace_handle(ptr noundef nonnull @alloc_e1a2fc61cccbe86aedb1eda70d1cfced, i64 noundef 6, ptr noundef nonnull %_24.0) #3
  call void @llvm.lifetime.end.p0(ptr nonnull %entries)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

; parser::parse_kv
; Function Attrs: noinline nounwind uwtable
declare noundef i64 @_RNvCshDcDplxbnx4_6parser8parse_kv(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance), i64 noundef range(i64 0, -9223372036854775808), ptr noalias nofree noundef nonnull align 8, i64 noundef range(i64 0, 288230376151711744)) unnamed_addr #2

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_str(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { nounwind }

!llvm.module.flags = !{!10, !11, !12}
!llvm.ident = !{!13}

!0 = !{i64 -7101454519692035514}
!1 = !{i64 7342670967702369625}
!2 = !{i64 1763011169860614690}
!3 = !{i64 -1658256437711709747}
!4 = !{i64 5351665225346039336}
!5 = !{i64 -535053265105649748}
!6 = !{i64 -891091660675790265}
!7 = !{i64 6093561684105611517}
!8 = !{i64 -1237900745811923379}
!9 = !{i64 -5641709901113018926}
!10 = !{i32 8, !"PIC Level", i32 2}
!11 = !{i32 7, !"uwtable", i32 2}
!12 = !{i32 7, !"frame-pointer", i32 1}
!13 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!14 = !{i64 -2624081020897602054}
!15 = !{}
