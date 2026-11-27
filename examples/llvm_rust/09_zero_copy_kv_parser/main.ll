; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_3c4636491fa4307606368e8d005b0b9b = private unnamed_addr constant [9 x i8] c"input_buf", align 1, !guid !0
@alloc_0ff8d393a146305d2fabb6a4ee191845 = private unnamed_addr constant [34 x i8] c"host=localhost;port=8080;mode=fast", align 1, !guid !1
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
  store ptr null, ptr %entries, align 8
  %_2.sroa.6.0..sroa_idx = getelementptr inbounds nuw i8, ptr %entries, i64 8
  store i32 0, ptr %_2.sroa.6.0..sroa_idx, align 8
  %_2.sroa.711.0..sroa_idx = getelementptr inbounds nuw i8, ptr %entries, i64 16
  store ptr null, ptr %_2.sroa.711.0..sroa_idx, align 8
  %_2.sroa.8.0..sroa_idx = getelementptr inbounds nuw i8, ptr %entries, i64 24
  store i32 0, ptr %_2.sroa.8.0..sroa_idx, align 8
  %0 = getelementptr inbounds nuw i8, ptr %entries, i64 32
  store ptr null, ptr %0, align 8
  %_2.sroa.6.0..sroa_idx3 = getelementptr inbounds nuw i8, ptr %entries, i64 40
  store i32 0, ptr %_2.sroa.6.0..sroa_idx3, align 8
  %_2.sroa.711.0..sroa_idx12 = getelementptr inbounds nuw i8, ptr %entries, i64 48
  store ptr null, ptr %_2.sroa.711.0..sroa_idx12, align 8
  %_2.sroa.8.0..sroa_idx16 = getelementptr inbounds nuw i8, ptr %entries, i64 56
  store i32 0, ptr %_2.sroa.8.0..sroa_idx16, align 8
  %1 = getelementptr inbounds nuw i8, ptr %entries, i64 64
  store ptr null, ptr %1, align 8
  %_2.sroa.6.0..sroa_idx5 = getelementptr inbounds nuw i8, ptr %entries, i64 72
  store i32 0, ptr %_2.sroa.6.0..sroa_idx5, align 8
  %_2.sroa.711.0..sroa_idx14 = getelementptr inbounds nuw i8, ptr %entries, i64 80
  store ptr null, ptr %_2.sroa.711.0..sroa_idx14, align 8
  %_2.sroa.8.0..sroa_idx18 = getelementptr inbounds nuw i8, ptr %entries, i64 88
  store i32 0, ptr %_2.sroa.8.0..sroa_idx18, align 8
  tail call void @trace_handle(ptr noundef nonnull @alloc_3c4636491fa4307606368e8d005b0b9b, i64 noundef 9, ptr noundef nonnull @alloc_0ff8d393a146305d2fabb6a4ee191845) #2
  %n = call noundef i32 @parse_kv(ptr noundef nonnull @alloc_0ff8d393a146305d2fabb6a4ee191845, i32 noundef 34, ptr noundef nonnull %entries, i32 noundef 3) #2
  call void @trace_i32(ptr noundef nonnull @alloc_cf49a750d6fbb7528728207623c220d8, i64 noundef 5, i32 noundef %n) #2
  %_19 = load ptr, ptr %entries, align 8, !noundef !15
  %_21 = load i32, ptr %_2.sroa.6.0..sroa_idx, align 8, !noundef !15
  %_20 = zext i32 %_21 to i64
  call void @trace_str(ptr noundef nonnull @alloc_8f5f38b2e97d276ddd179ef20997fca8, i64 noundef 2, ptr noundef %_19, i64 noundef %_20) #2
  %_25 = load ptr, ptr %_2.sroa.711.0..sroa_idx, align 8, !noundef !15
  %_27 = load i32, ptr %_2.sroa.8.0..sroa_idx, align 8, !noundef !15
  %_26 = zext i32 %_27 to i64
  call void @trace_str(ptr noundef nonnull @alloc_4fdc182f7ad16f33883e312fa459f448, i64 noundef 2, ptr noundef %_25, i64 noundef %_26) #2
  %_31 = load ptr, ptr %0, align 8, !noundef !15
  %_33 = load i32, ptr %_2.sroa.6.0..sroa_idx3, align 8, !noundef !15
  %_32 = zext i32 %_33 to i64
  call void @trace_str(ptr noundef nonnull @alloc_3444bebb799f1a86dc470040ceae6e77, i64 noundef 2, ptr noundef %_31, i64 noundef %_32) #2
  %_37 = load ptr, ptr %_2.sroa.711.0..sroa_idx12, align 8, !noundef !15
  %_39 = load i32, ptr %_2.sroa.8.0..sroa_idx16, align 8, !noundef !15
  %_38 = zext i32 %_39 to i64
  call void @trace_str(ptr noundef nonnull @alloc_4708833df625061546a6b3f99554ca2c, i64 noundef 2, ptr noundef %_37, i64 noundef %_38) #2
  %_43 = load ptr, ptr %1, align 8, !noundef !15
  %_45 = load i32, ptr %_2.sroa.6.0..sroa_idx5, align 8, !noundef !15
  %_44 = zext i32 %_45 to i64
  call void @trace_str(ptr noundef nonnull @alloc_bc47beb9c5d19eb08489e57f9cbe2b1d, i64 noundef 2, ptr noundef %_43, i64 noundef %_44) #2
  %_49 = load ptr, ptr %_2.sroa.711.0..sroa_idx14, align 8, !noundef !15
  %_51 = load i32, ptr %_2.sroa.8.0..sroa_idx18, align 8, !noundef !15
  %_50 = zext i32 %_51 to i64
  call void @trace_str(ptr noundef nonnull @alloc_8f96945e3024e6985f2e60d09c120143, i64 noundef 2, ptr noundef %_49, i64 noundef %_50) #2
  %_55 = load ptr, ptr %_2.sroa.711.0..sroa_idx14, align 8, !noundef !15
  call void @trace_handle(ptr noundef nonnull @alloc_e1a2fc61cccbe86aedb1eda70d1cfced, i64 noundef 6, ptr noundef %_55) #2
  call void @llvm.lifetime.end.p0(ptr nonnull %entries)
  ret i32 %n
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @parse_kv(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_str(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.module.flags = !{!10, !11, !12}
!llvm.ident = !{!13}

!0 = !{i64 7342670967702369625}
!1 = !{i64 -7101454519692035514}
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
