; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_1a2b9f3efbe1a8edd339fa75af2334ed = private unnamed_addr constant [5 x i8] c"hello", align 1, !guid !0
@alloc_0f03e673adfc15661a6508c93f0aa0cf = private unnamed_addr constant [4 x i8] c"msg1", align 1, !guid !1
@alloc_8e8e0d41c4545259f5f78c9c3858cfc3 = private unnamed_addr constant [6 x i8] c"world!", align 1, !guid !2
@alloc_70028b330e13b7e9eab46c5dc0aa7bbd = private unnamed_addr constant [4 x i8] c"msg2", align 1, !guid !3
@alloc_ec25e53efb4aaa414a3b48068ceef085 = private unnamed_addr constant [13 x i8] c"total_written", align 1, !guid !4
@alloc_decea407de3debb676303f6cb9bf4ebf = private unnamed_addr constant [9 x i8] c"remaining", align 1, !guid !5

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !10 {
start:
  %out = alloca [8 x i8], align 8
  %rb = alloca [24 x i8], align 8
  %storage = tail call noundef ptr @optrich_alloc(i64 noundef 8) #2
  call void @llvm.lifetime.start.p0(ptr nonnull %rb)
  store ptr %storage, ptr %rb, align 8
  %0 = getelementptr inbounds nuw i8, ptr %rb, i64 8
  store i32 8, ptr %0, align 8
  %1 = getelementptr inbounds nuw i8, ptr %rb, i64 12
  store i32 0, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %rb, i64 16
  store i32 0, ptr %2, align 8
  %3 = getelementptr inbounds nuw i8, ptr %rb, i64 20
  store i32 0, ptr %3, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %out)
  store i64 0, ptr %out, align 8
  %w1 = call noundef i32 @write_msg(ptr noundef nonnull %rb, ptr noundef nonnull @alloc_1a2b9f3efbe1a8edd339fa75af2334ed, i32 noundef 5) #2
  %r1 = call noundef i32 @read_msg(ptr noundef nonnull %rb, ptr noundef nonnull %out, i32 noundef 3) #2
  %_19 = zext i32 %r1 to i64
  call void @trace_str(ptr noundef nonnull @alloc_0f03e673adfc15661a6508c93f0aa0cf, i64 noundef 4, ptr noundef nonnull %out, i64 noundef %_19) #2
  %w2 = call noundef i32 @write_msg(ptr noundef nonnull %rb, ptr noundef nonnull @alloc_8e8e0d41c4545259f5f78c9c3858cfc3, i32 noundef 6) #2
  %r2 = call noundef i32 @read_msg(ptr noundef nonnull %rb, ptr noundef nonnull %out, i32 noundef 8) #2
  %_35 = zext i32 %r2 to i64
  call void @trace_str(ptr noundef nonnull @alloc_70028b330e13b7e9eab46c5dc0aa7bbd, i64 noundef 4, ptr noundef nonnull %out, i64 noundef %_35) #2
  %_40 = add i32 %w2, %w1
  call void @trace_i32(ptr noundef nonnull @alloc_ec25e53efb4aaa414a3b48068ceef085, i64 noundef 13, i32 noundef %_40) #2
  %_45 = load i32, ptr %3, align 4, !noundef !11
  call void @trace_i32(ptr noundef nonnull @alloc_decea407de3debb676303f6cb9bf4ebf, i64 noundef 9, i32 noundef %_45) #2
  call void @optrich_free(ptr noundef %storage) #2
  %_47 = add i32 %r2, %r1
  call void @llvm.lifetime.end.p0(ptr nonnull %out)
  call void @llvm.lifetime.end.p0(ptr nonnull %rb)
  ret i32 %_47
}

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #0

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
declare noundef i32 @write_msg(ptr noundef, ptr noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare noundef i32 @read_msg(ptr noundef, ptr noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_str(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #0

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.module.flags = !{!6, !7, !8}
!llvm.ident = !{!9}

!0 = !{i64 1700596263256588067}
!1 = !{i64 -662974349750394725}
!2 = !{i64 7923992274156212109}
!3 = !{i64 3894007855371101921}
!4 = !{i64 80141160016957487}
!5 = !{i64 714546993560553924}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"uwtable", i32 2}
!8 = !{i32 7, !"frame-pointer", i32 1}
!9 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!10 = !{i64 -2624081020897602054}
!11 = !{}
