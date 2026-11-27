; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_05c169b89fdc8e7a56d01ab7a1ceaaad = private unnamed_addr constant [6 x i8] c"merged", align 1, !guid !1
@alloc_cd881d37be0a6f926aef82c8a72940a1 = private unnamed_addr constant [10 x i8] c"components", align 1, !guid !2
@alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c = private unnamed_addr constant [8 x i8] c"same_0_2", align 1, !guid !3
@alloc_8c3f3bf869f4e6981e9f1f1491fc0b58 = private unnamed_addr constant [8 x i8] c"same_3_7", align 1, !guid !4
@alloc_31061329f090c30a8cf28fa05dea7763 = private unnamed_addr constant [8 x i8] c"same_0_7", align 1, !guid !5
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !6

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !11 {
start:
  %edges = alloca [56 x i8], align 4
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #2
  %dsu = tail call noundef ptr @dsu_new(i32 noundef 8) #2
  call void @llvm.lifetime.start.p0(ptr nonnull %edges)
  store i32 0, ptr %edges, align 4
  %0 = getelementptr inbounds nuw i8, ptr %edges, i64 4
  store i32 1, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %edges, i64 8
  store i32 1, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %edges, i64 12
  store i32 2, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %edges, i64 16
  store i32 2, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %edges, i64 20
  store i32 0, ptr %4, align 4
  %5 = getelementptr inbounds nuw i8, ptr %edges, i64 24
  store i32 3, ptr %5, align 4
  %6 = getelementptr inbounds nuw i8, ptr %edges, i64 28
  store i32 4, ptr %6, align 4
  %7 = getelementptr inbounds nuw i8, ptr %edges, i64 32
  store i32 5, ptr %7, align 4
  %8 = getelementptr inbounds nuw i8, ptr %edges, i64 36
  store i32 6, ptr %8, align 4
  %9 = getelementptr inbounds nuw i8, ptr %edges, i64 40
  store i32 6, ptr %9, align 4
  %10 = getelementptr inbounds nuw i8, ptr %edges, i64 44
  store i32 7, ptr %10, align 4
  %11 = getelementptr inbounds nuw i8, ptr %edges, i64 48
  store i32 4, ptr %11, align 4
  %12 = getelementptr inbounds nuw i8, ptr %edges, i64 52
  store i32 5, ptr %12, align 4
  %merged = call noundef i32 @dsu_union_batch(ptr noundef %dsu, ptr noundef nonnull %edges, i32 noundef 7) #2
  %comps = call noundef i32 @dsu_components(ptr noundef %dsu) #2
  %_14 = call noundef i32 @dsu_find(ptr noundef %dsu, i32 noundef 0) #2
  %_15 = call noundef i32 @dsu_find(ptr noundef %dsu, i32 noundef 2) #2
  %_13 = icmp eq i32 %_14, %_15
  %same_0_2 = zext i1 %_13 to i32
  %_18 = call noundef i32 @dsu_find(ptr noundef %dsu, i32 noundef 3) #2
  %_19 = call noundef i32 @dsu_find(ptr noundef %dsu, i32 noundef 7) #2
  %_17 = icmp eq i32 %_18, %_19
  %same_3_7 = zext i1 %_17 to i32
  %_22 = call noundef i32 @dsu_find(ptr noundef %dsu, i32 noundef 0) #2
  %_23 = call noundef i32 @dsu_find(ptr noundef %dsu, i32 noundef 7) #2
  %_21 = icmp eq i32 %_22, %_23
  %same_0_7 = zext i1 %_21 to i32
  call void @trace_i32(ptr noundef nonnull @alloc_05c169b89fdc8e7a56d01ab7a1ceaaad, i64 noundef 6, i32 noundef %merged) #2
  call void @trace_i32(ptr noundef nonnull @alloc_cd881d37be0a6f926aef82c8a72940a1, i64 noundef 10, i32 noundef %comps) #2
  call void @trace_i32(ptr noundef nonnull @alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c, i64 noundef 8, i32 noundef %same_0_2) #2
  call void @trace_i32(ptr noundef nonnull @alloc_8c3f3bf869f4e6981e9f1f1491fc0b58, i64 noundef 8, i32 noundef %same_3_7) #2
  call void @trace_i32(ptr noundef nonnull @alloc_31061329f090c30a8cf28fa05dea7763, i64 noundef 8, i32 noundef %same_0_7) #2
  call void @dsu_free(ptr noundef %dsu) #2
  call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #2
  %_45 = mul i32 %merged, 10
  %_0 = add i32 %_45, %comps
  call void @llvm.lifetime.end.p0(ptr nonnull %edges)
  ret i32 %_0
}

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef ptr @dsu_new(i32 noundef) unnamed_addr #0

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
declare noundef i32 @dsu_union_batch(ptr noundef, ptr noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @dsu_components(ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @dsu_find(ptr noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @dsu_free(ptr noundef) unnamed_addr #0

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.module.flags = !{!7, !8, !9}
!llvm.ident = !{!10}

!0 = !{i64 4061363896469548428}
!1 = !{i64 4966294746516954789}
!2 = !{i64 -4307604980934186067}
!3 = !{i64 -8235329505734839799}
!4 = !{i64 -4999186617262021191}
!5 = !{i64 -3144762851151012816}
!6 = !{i64 -6677583744894483168}
!7 = !{i32 8, !"PIC Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{i32 7, !"frame-pointer", i32 1}
!10 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!11 = !{i64 -2624081020897602054}
