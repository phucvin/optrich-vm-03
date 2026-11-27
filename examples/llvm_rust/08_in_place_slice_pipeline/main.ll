; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_eb42bb155e522775dbe309aa775d10d8 = private unnamed_addr constant [12 x i8] c"producer_buf", align 1, !guid !0
@alloc_dd3ee3922e9285d39b00560adbf9c1bf = private unnamed_addr constant [3 x i8] c"sum", align 1, !guid !1
@alloc_d45056b07a161b34063088d19b2fbf6a = private unnamed_addr constant [6 x i8] c"digest", align 1, !guid !2

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !7 {
start:
  %_2 = tail call noundef ptr @optrich_alloc(i64 noundef 16) #1
  store i32 1, ptr %_2, align 4
  %_3 = getelementptr inbounds nuw i8, ptr %_2, i64 4
  store i32 2, ptr %_3, align 4
  %_4 = getelementptr inbounds nuw i8, ptr %_2, i64 8
  store i32 3, ptr %_4, align 4
  %_5 = getelementptr inbounds nuw i8, ptr %_2, i64 12
  store i32 4, ptr %_5, align 4
  tail call void @trace_handle(ptr noundef nonnull @alloc_eb42bb155e522775dbe309aa775d10d8, i64 noundef 12, ptr noundef nonnull %_2) #1
  tail call void @normalize_and_scale(ptr noundef nonnull %_2, i64 noundef 4, i32 noundef 10, i32 noundef 2) #1
  %digest = tail call noundef i32 @hash_slice(ptr noundef nonnull %_2, i64 noundef 4) #1
  %_15 = load i32, ptr %_2, align 4, !noundef !8
  %_16 = load i32, ptr %_3, align 4, !noundef !8
  %_14 = add i32 %_16, %_15
  %_17 = load i32, ptr %_4, align 4, !noundef !8
  %_13 = add i32 %_14, %_17
  %_18 = load i32, ptr %_5, align 4, !noundef !8
  %sum = add i32 %_13, %_18
  tail call void @trace_i32(ptr noundef nonnull @alloc_dd3ee3922e9285d39b00560adbf9c1bf, i64 noundef 3, i32 noundef %sum) #1
  tail call void @trace_i32(ptr noundef nonnull @alloc_d45056b07a161b34063088d19b2fbf6a, i64 noundef 6, i32 noundef %digest) #1
  tail call void @optrich_free(ptr noundef nonnull %_2) #1
  ret i32 %sum
}

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_handle(ptr noundef, i64 noundef, ptr noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @normalize_and_scale(ptr noundef, i64 noundef, i32 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @hash_slice(ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #0

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 -412965088342525052}
!1 = !{i64 -4180473856247103784}
!2 = !{i64 -7527001280839275023}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 -2624081020897602054}
!8 = !{}
