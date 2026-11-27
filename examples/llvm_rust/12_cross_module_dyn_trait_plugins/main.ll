; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_5b585ba8fad554f2889365f7c20cfce6 = private unnamed_addr constant [2 x i8] c"b0", align 1, !guid !0
@alloc_7a58b78d265f3a5eeaa888eb840a31f0 = private unnamed_addr constant [2 x i8] c"b3", align 1, !guid !1
@alloc_dd3ee3922e9285d39b00560adbf9c1bf = private unnamed_addr constant [3 x i8] c"sum", align 1, !guid !2

; main::apply_all
; Function Attrs: noinline nounwind uwtable
define internal fastcc void @_RNvCsl8Gf1O6snxx_4main9apply_all(ptr noalias nofree noundef nonnull readonly align 8 captures(none) dead_on_return dereferenceable(32) %plugins, ptr noalias nofree noundef nonnull align 4 captures(none) %buf.0) unnamed_addr #0 !guid !7 {
start:
  %_14.0 = load ptr, ptr %plugins, align 8, !nonnull !8, !noundef !8
  %0 = getelementptr inbounds nuw i8, ptr %plugins, i64 8
  %_14.1 = load ptr, ptr %0, align 8, !nonnull !8, !align !9, !noundef !8
  %1 = getelementptr inbounds nuw i8, ptr %_14.1, i64 24
  %2 = load ptr, ptr %1, align 8, !invariant.load !8, !nonnull !8
  %3 = getelementptr inbounds nuw i8, ptr %plugins, i64 16
  %_15.0 = load ptr, ptr %3, align 8, !nonnull !8
  %4 = getelementptr inbounds nuw i8, ptr %plugins, i64 24
  %_15.1 = load ptr, ptr %4, align 8, !nonnull !8, !align !9
  %5 = getelementptr inbounds nuw i8, ptr %_15.1, i64 24
  %6 = load i32, ptr %buf.0, align 4, !noundef !8
  %_10 = tail call noundef i32 %2(ptr noundef nonnull %_14.0, i32 noundef %6) #3
  %7 = load ptr, ptr %5, align 8, !invariant.load !8, !nonnull !8
  %_11 = tail call noundef i32 %7(ptr noundef nonnull %_15.0, i32 noundef %_10) #3
  store i32 %_11, ptr %buf.0, align 4
  %8 = getelementptr inbounds nuw i8, ptr %buf.0, i64 4
  %9 = load i32, ptr %8, align 4, !noundef !8
  %_10.1 = tail call noundef i32 %2(ptr noundef nonnull %_14.0, i32 noundef %9) #3
  %_11.1 = tail call noundef i32 %7(ptr noundef nonnull %_15.0, i32 noundef %_10.1) #3
  store i32 %_11.1, ptr %8, align 4
  %10 = getelementptr inbounds nuw i8, ptr %buf.0, i64 8
  %11 = load i32, ptr %10, align 4, !noundef !8
  %_10.2 = tail call noundef i32 %2(ptr noundef nonnull %_14.0, i32 noundef %11) #3
  %_11.2 = tail call noundef i32 %7(ptr noundef nonnull %_15.0, i32 noundef %_10.2) #3
  store i32 %_11.2, ptr %10, align 4
  %12 = getelementptr inbounds nuw i8, ptr %buf.0, i64 12
  %13 = load i32, ptr %12, align 4, !noundef !8
  %_10.3 = tail call noundef i32 %2(ptr noundef nonnull %_14.0, i32 noundef %13) #3
  %_11.3 = tail call noundef i32 %7(ptr noundef nonnull %_15.0, i32 noundef %_10.3) #3
  store i32 %_11.3, ptr %12, align 4
  ret void
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #1 !guid !10 {
start:
  %_21 = alloca [32 x i8], align 8
  %buf = alloca [16 x i8], align 4
  %v1 = alloca [8 x i8], align 8
  %d1 = alloca [8 x i8], align 8
  %v0 = alloca [8 x i8], align 8
  %d0 = alloca [8 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %d0)
  store ptr null, ptr %d0, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %v0)
  store ptr null, ptr %v0, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %d1)
  store ptr null, ptr %d1, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %v1)
  store ptr null, ptr %v1, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %buf)
  store i32 1, ptr %buf, align 4
  %0 = getelementptr inbounds nuw i8, ptr %buf, i64 4
  store i32 2, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %buf, i64 8
  store i32 3, ptr %1, align 4
  %2 = getelementptr inbounds nuw i8, ptr %buf, i64 12
  store i32 4, ptr %2, align 4
  call void @get_add_plugin(ptr noundef nonnull %d0, ptr noundef nonnull %v0) #3
  call void @get_mul_plugin(ptr noundef nonnull %d1, ptr noundef nonnull %v1) #3
  %_14 = load ptr, ptr %d0, align 8, !nonnull !8, !noundef !8
  %_15 = load ptr, ptr %v0, align 8, !nonnull !8, !noundef !8
  %_18 = load ptr, ptr %d1, align 8, !nonnull !8, !noundef !8
  %_19 = load ptr, ptr %v1, align 8, !nonnull !8, !noundef !8
  call void @llvm.lifetime.start.p0(ptr nonnull %_21)
  store ptr %_14, ptr %_21, align 8
  %3 = getelementptr inbounds nuw i8, ptr %_21, i64 8
  store ptr %_15, ptr %3, align 8
  %4 = getelementptr inbounds nuw i8, ptr %_21, i64 16
  store ptr %_18, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %_21, i64 24
  store ptr %_19, ptr %5, align 8
; call main::apply_all
  call fastcc void @_RNvCsl8Gf1O6snxx_4main9apply_all(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(32) %_21, ptr noalias nofree noundef nonnull align 4 %buf) #3
  call void @llvm.lifetime.end.p0(ptr nonnull %_21)
  %_26 = load i32, ptr %buf, align 4, !noundef !8
  %_27 = load i32, ptr %0, align 4, !noundef !8
  %_25 = add i32 %_27, %_26
  %_28 = load i32, ptr %1, align 4, !noundef !8
  %_24 = add i32 %_25, %_28
  %_29 = load i32, ptr %2, align 4, !noundef !8
  %sum = add i32 %_24, %_29
  call void @trace_i32(ptr noundef nonnull @alloc_5b585ba8fad554f2889365f7c20cfce6, i64 noundef 2, i32 noundef %_26) #3
  call void @trace_i32(ptr noundef nonnull @alloc_7a58b78d265f3a5eeaa888eb840a31f0, i64 noundef 2, i32 noundef %_29) #3
  call void @trace_i32(ptr noundef nonnull @alloc_dd3ee3922e9285d39b00560adbf9c1bf, i64 noundef 3, i32 noundef %sum) #3
  call void @llvm.lifetime.end.p0(ptr nonnull %buf)
  call void @llvm.lifetime.end.p0(ptr nonnull %v1)
  call void @llvm.lifetime.end.p0(ptr nonnull %d1)
  call void @llvm.lifetime.end.p0(ptr nonnull %v0)
  call void @llvm.lifetime.end.p0(ptr nonnull %d0)
  ret i32 %sum
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
declare void @get_add_plugin(ptr noundef, ptr noundef) unnamed_addr #1

; Function Attrs: nounwind uwtable
declare void @get_mul_plugin(ptr noundef, ptr noundef) unnamed_addr #1

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 5239967293619017934}
!1 = !{i64 5380683947987321867}
!2 = !{i64 -4180473856247103784}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 8945244493170502496}
!8 = !{}
!9 = !{i64 8}
!10 = !{i64 -2624081020897602054}
