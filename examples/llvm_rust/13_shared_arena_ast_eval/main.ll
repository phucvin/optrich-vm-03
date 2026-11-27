; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_1b213c85ba408c4582c7ccf294900626 = private unnamed_addr constant [4 x i8] c"eval", align 1, !guid !1
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !2

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !7 {
start:
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #1
  %a = tail call noundef ptr @arena_new(i32 noundef 256) #1
  %root = tail call noundef ptr @build_sample_ast(ptr noundef %a) #1
  %res = tail call noundef i32 @eval_ast(ptr noundef %root) #1
  tail call void @trace_i32(ptr noundef nonnull @alloc_1b213c85ba408c4582c7ccf294900626, i64 noundef 4, i32 noundef %res) #1
  tail call void @arena_free(ptr noundef %a) #1
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #1
  ret i32 %res
}

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef ptr @arena_new(i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef ptr @build_sample_ast(ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @eval_ast(ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @arena_free(ptr noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 4061363896469548428}
!1 = !{i64 -2042013177369432301}
!2 = !{i64 -6677583744894483168}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 -2624081020897602054}
