; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_5a4bcc30dd1b484cc338f1eefec17364 = private unnamed_addr constant [9 x i8] c"first_val", align 1, !guid !0
@alloc_166053f150c11ea30f45cc8cd468fe20 = private unnamed_addr constant [8 x i8] c"last_key", align 1, !guid !1
@alloc_236883c7abe42cf9260e2f2a3ce7c47f = private unnamed_addr constant [11 x i8] c"comparisons", align 1, !guid !2

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !7 {
start:
  %ctx = alloca [8 x i8], align 4
  %recs = alloca [32 x i8], align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %recs)
  store i32 3, ptr %recs, align 4
  %0 = getelementptr inbounds nuw i8, ptr %recs, i64 4
  store i32 1, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %recs, i64 8
  store i32 1, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %recs, i64 12
  store i32 9, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %recs, i64 16
  store i32 2, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %recs, i64 20
  store i32 5, ptr %4, align 4
  %5 = getelementptr inbounds nuw i8, ptr %recs, i64 24
  store i32 1, ptr %5, align 4
  %6 = getelementptr inbounds nuw i8, ptr %recs, i64 28
  store i32 2, ptr %6, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %ctx)
  store i32 10, ptr %ctx, align 4
  %7 = getelementptr inbounds nuw i8, ptr %ctx, i64 4
  store i32 0, ptr %7, align 4
  call void @insertion_sort_by(ptr noundef nonnull %recs, i64 noundef 4, ptr noundef nonnull @weighted_cmp, ptr noundef nonnull %ctx) #3
  %_13 = load i32, ptr %0, align 4, !noundef !8
  call void @trace_i32(ptr noundef nonnull @alloc_5a4bcc30dd1b484cc338f1eefec17364, i64 noundef 9, i32 noundef %_13) #3
  %_17 = load i32, ptr %5, align 4, !noundef !8
  call void @trace_i32(ptr noundef nonnull @alloc_166053f150c11ea30f45cc8cd468fe20, i64 noundef 8, i32 noundef %_17) #3
  %_21 = load i32, ptr %7, align 4, !noundef !8
  call void @trace_i32(ptr noundef nonnull @alloc_236883c7abe42cf9260e2f2a3ce7c47f, i64 noundef 11, i32 noundef %_21) #3
  %_24 = load i32, ptr %0, align 4, !noundef !8
  %_23 = mul i32 %_24, 100
  %_26 = load i32, ptr %5, align 4, !noundef !8
  %_25 = mul i32 %_26, 10
  %_22 = add i32 %_25, %_23
  %_27 = load i32, ptr %7, align 4, !noundef !8
  %_0 = add i32 %_22, %_27
  call void @llvm.lifetime.end.p0(ptr nonnull %ctx)
  call void @llvm.lifetime.end.p0(ptr nonnull %recs)
  ret i32 %_0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable
define noundef i32 @weighted_cmp(ptr nofree noundef captures(none) %raw_ctx, ptr nofree noundef readonly captures(none) %a, ptr nofree noundef readonly captures(none) %b) unnamed_addr #1 !guid !9 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %raw_ctx, i64 4
  %1 = load i32, ptr %0, align 4, !noundef !8
  %2 = add i32 %1, 1
  store i32 %2, ptr %0, align 4
  %_7 = load i32, ptr %a, align 4, !noundef !8
  %_8 = load i32, ptr %raw_ctx, align 4, !noundef !8
  %3 = getelementptr inbounds nuw i8, ptr %a, i64 4
  %_9 = load i32, ptr %3, align 4, !noundef !8
  %_12 = load i32, ptr %b, align 4, !noundef !8
  %4 = getelementptr inbounds nuw i8, ptr %b, i64 4
  %_14 = load i32, ptr %4, align 4, !noundef !8
  %reass.add = sub i32 %_7, %_12
  %reass.mul = mul i32 %reass.add, %_8
  %sa = sub i32 %_9, %_14
  %_0 = add i32 %sa, %reass.mul
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
declare void @insertion_sort_by(ptr noundef, i64 noundef, ptr noundef nonnull, ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 5023417250202140480}
!1 = !{i64 1896999913638766103}
!2 = !{i64 -853498838591249800}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 -2624081020897602054}
!8 = !{}
!9 = !{i64 -145241372310278565}
