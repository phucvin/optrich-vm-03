; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_73b34e28f213f5543525aef6a15ecdee = private unnamed_addr constant [6 x i8] c"dist_0", align 1, !guid !1
@alloc_f3ab07307ced6dbf79d2b9916da9f84e = private unnamed_addr constant [6 x i8] c"dist_3", align 1, !guid !2
@alloc_c76f16b34ea37ac53b9c80cde0856390 = private unnamed_addr constant [6 x i8] c"dist_4", align 1, !guid !3
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !4

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !9 {
start:
  %gv = alloca [24 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %gv)
  store i32 0, ptr %gv, align 8
  %0 = getelementptr inbounds nuw i8, ptr %gv, i64 8
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %0, i8 0, i64 16, i1 false)
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #3
  call void @get_sample_graph(ptr noundef nonnull %gv) #3
  %dist = call noundef ptr @run_bfs(ptr noundef nonnull %gv, i32 noundef 0) #3
  %d0 = load i32, ptr %dist, align 4, !noundef !10
  %_11 = getelementptr inbounds nuw i8, ptr %dist, i64 12
  %d3 = load i32, ptr %_11, align 4, !noundef !10
  %_13 = getelementptr inbounds nuw i8, ptr %dist, i64 16
  %d4 = load i32, ptr %_13, align 4, !noundef !10
  call void @trace_i32(ptr noundef nonnull @alloc_73b34e28f213f5543525aef6a15ecdee, i64 noundef 6, i32 noundef %d0) #3
  call void @trace_i32(ptr noundef nonnull @alloc_f3ab07307ced6dbf79d2b9916da9f84e, i64 noundef 6, i32 noundef %d3) #3
  call void @trace_i32(ptr noundef nonnull @alloc_c76f16b34ea37ac53b9c80cde0856390, i64 noundef 6, i32 noundef %d4) #3
  call void @optrich_free(ptr noundef nonnull %dist) #3
  call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #3
  %_28 = add i32 %d3, %d0
  %_0 = add i32 %_28, %d4
  call void @llvm.lifetime.end.p0(ptr nonnull %gv)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @get_sample_graph(ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef ptr @run_bfs(ptr noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #0

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { nounwind }

!llvm.module.flags = !{!5, !6, !7}
!llvm.ident = !{!8}

!0 = !{i64 4061363896469548428}
!1 = !{i64 -9047218437680179648}
!2 = !{i64 8852629262857375572}
!3 = !{i64 -1995904065176813086}
!4 = !{i64 -6677583744894483168}
!5 = !{i32 8, !"PIC Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 1}
!8 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!9 = !{i64 -2624081020897602054}
!10 = !{}
