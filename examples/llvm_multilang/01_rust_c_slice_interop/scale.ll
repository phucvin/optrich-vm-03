; ModuleID = 'examples/llvm_multilang/01_rust_c_slice_interop/scale.c'
source_filename = "examples/llvm_multilang/01_rust_c_slice_interop/scale.c"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@scale_slice.lbl = internal constant [18 x i8] c"c.scale_slice.ptr\00", align 16
@dot_product.lbl = internal constant [14 x i8] c"c.dot_product\00", align 1

; Function Attrs: nounwind
define hidden void @scale_slice(ptr noundef %0, i64 noundef %1, i32 noundef %2) local_unnamed_addr #0 {
  tail call void @trace_handle(ptr noundef nonnull @scale_slice.lbl, i32 noundef 17, ptr noundef %0) #2
  %4 = icmp eq i64 %1, 0
  br i1 %4, label %22, label %5

5:                                                ; preds = %3
  %6 = and i64 %1, 3
  %7 = icmp ult i64 %1, 4
  br i1 %7, label %10, label %8

8:                                                ; preds = %5
  %9 = and i64 %1, -4
  br label %23

10:                                               ; preds = %23, %5
  %11 = phi i64 [ 0, %5 ], [ %41, %23 ]
  %12 = icmp eq i64 %6, 0
  br i1 %12, label %22, label %13

13:                                               ; preds = %10, %13
  %14 = phi i64 [ %19, %13 ], [ %11, %10 ]
  %15 = phi i64 [ %20, %13 ], [ 0, %10 ]
  %16 = getelementptr inbounds i32, ptr %0, i64 %14
  %17 = load i32, ptr %16, align 4, !tbaa !2
  %18 = mul nsw i32 %17, %2
  store i32 %18, ptr %16, align 4, !tbaa !2
  %19 = add nuw i64 %14, 1
  %20 = add i64 %15, 1
  %21 = icmp eq i64 %20, %6
  br i1 %21, label %22, label %13, !llvm.loop !6

22:                                               ; preds = %10, %13, %3
  ret void

23:                                               ; preds = %23, %8
  %24 = phi i64 [ 0, %8 ], [ %41, %23 ]
  %25 = phi i64 [ 0, %8 ], [ %42, %23 ]
  %26 = getelementptr inbounds i32, ptr %0, i64 %24
  %27 = load i32, ptr %26, align 4, !tbaa !2
  %28 = mul nsw i32 %27, %2
  store i32 %28, ptr %26, align 4, !tbaa !2
  %29 = or disjoint i64 %24, 1
  %30 = getelementptr inbounds i32, ptr %0, i64 %29
  %31 = load i32, ptr %30, align 4, !tbaa !2
  %32 = mul nsw i32 %31, %2
  store i32 %32, ptr %30, align 4, !tbaa !2
  %33 = or disjoint i64 %24, 2
  %34 = getelementptr inbounds i32, ptr %0, i64 %33
  %35 = load i32, ptr %34, align 4, !tbaa !2
  %36 = mul nsw i32 %35, %2
  store i32 %36, ptr %34, align 4, !tbaa !2
  %37 = or disjoint i64 %24, 3
  %38 = getelementptr inbounds i32, ptr %0, i64 %37
  %39 = load i32, ptr %38, align 4, !tbaa !2
  %40 = mul nsw i32 %39, %2
  store i32 %40, ptr %38, align 4, !tbaa !2
  %41 = add nuw i64 %24, 4
  %42 = add i64 %25, 4
  %43 = icmp eq i64 %42, %9
  br i1 %43, label %10, label %23, !llvm.loop !8
}

declare void @trace_handle(ptr noundef, i32 noundef, ptr noundef) local_unnamed_addr #1

; Function Attrs: nounwind
define hidden noundef i32 @dot_product(ptr nocapture noundef readonly %0, ptr nocapture noundef readonly %1, i64 noundef %2) local_unnamed_addr #0 {
  %4 = icmp eq i64 %2, 0
  br i1 %4, label %28, label %5

5:                                                ; preds = %3
  %6 = and i64 %2, 3
  %7 = icmp ult i64 %2, 4
  br i1 %7, label %10, label %8

8:                                                ; preds = %5
  %9 = and i64 %2, -4
  br label %30

10:                                               ; preds = %30, %5
  %11 = phi i32 [ poison, %5 ], [ %60, %30 ]
  %12 = phi i64 [ 0, %5 ], [ %61, %30 ]
  %13 = phi i32 [ 0, %5 ], [ %60, %30 ]
  %14 = icmp eq i64 %6, 0
  br i1 %14, label %28, label %15

15:                                               ; preds = %10, %15
  %16 = phi i64 [ %25, %15 ], [ %12, %10 ]
  %17 = phi i32 [ %24, %15 ], [ %13, %10 ]
  %18 = phi i64 [ %26, %15 ], [ 0, %10 ]
  %19 = getelementptr inbounds i32, ptr %0, i64 %16
  %20 = load i32, ptr %19, align 4, !tbaa !2
  %21 = getelementptr inbounds i32, ptr %1, i64 %16
  %22 = load i32, ptr %21, align 4, !tbaa !2
  %23 = mul nsw i32 %22, %20
  %24 = add nsw i32 %23, %17
  %25 = add nuw i64 %16, 1
  %26 = add i64 %18, 1
  %27 = icmp eq i64 %26, %6
  br i1 %27, label %28, label %15, !llvm.loop !10

28:                                               ; preds = %10, %15, %3
  %29 = phi i32 [ 0, %3 ], [ %11, %10 ], [ %24, %15 ]
  tail call void @trace_i32(ptr noundef nonnull @dot_product.lbl, i32 noundef 13, i32 noundef %29) #2
  ret i32 %29

30:                                               ; preds = %30, %8
  %31 = phi i64 [ 0, %8 ], [ %61, %30 ]
  %32 = phi i32 [ 0, %8 ], [ %60, %30 ]
  %33 = phi i64 [ 0, %8 ], [ %62, %30 ]
  %34 = getelementptr inbounds i32, ptr %0, i64 %31
  %35 = load i32, ptr %34, align 4, !tbaa !2
  %36 = getelementptr inbounds i32, ptr %1, i64 %31
  %37 = load i32, ptr %36, align 4, !tbaa !2
  %38 = mul nsw i32 %37, %35
  %39 = add nsw i32 %38, %32
  %40 = or disjoint i64 %31, 1
  %41 = getelementptr inbounds i32, ptr %0, i64 %40
  %42 = load i32, ptr %41, align 4, !tbaa !2
  %43 = getelementptr inbounds i32, ptr %1, i64 %40
  %44 = load i32, ptr %43, align 4, !tbaa !2
  %45 = mul nsw i32 %44, %42
  %46 = add nsw i32 %45, %39
  %47 = or disjoint i64 %31, 2
  %48 = getelementptr inbounds i32, ptr %0, i64 %47
  %49 = load i32, ptr %48, align 4, !tbaa !2
  %50 = getelementptr inbounds i32, ptr %1, i64 %47
  %51 = load i32, ptr %50, align 4, !tbaa !2
  %52 = mul nsw i32 %51, %49
  %53 = add nsw i32 %52, %46
  %54 = or disjoint i64 %31, 3
  %55 = getelementptr inbounds i32, ptr %0, i64 %54
  %56 = load i32, ptr %55, align 4, !tbaa !2
  %57 = getelementptr inbounds i32, ptr %1, i64 %54
  %58 = load i32, ptr %57, align 4, !tbaa !2
  %59 = mul nsw i32 %58, %56
  %60 = add nsw i32 %59, %53
  %61 = add nuw i64 %31, 4
  %62 = add i64 %33, 4
  %63 = icmp eq i64 %62, %9
  br i1 %63, label %10, label %30, !llvm.loop !11
}

declare void @trace_i32(ptr noundef, i32 noundef, i32 noundef) local_unnamed_addr #1

attributes #0 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" "wasm-import-module"="host" }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0}
!llvm.ident = !{!1}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{!"Debian clang version 19.1.7 (3+b1)"}
!2 = !{!3, !3, i64 0}
!3 = !{!"int", !4, i64 0}
!4 = !{!"omnipotent char", !5, i64 0}
!5 = !{!"Simple C/C++ TBAA"}
!6 = distinct !{!6, !7}
!7 = !{!"llvm.loop.unroll.disable"}
!8 = distinct !{!8, !9}
!9 = !{!"llvm.loop.mustprogress"}
!10 = distinct !{!10, !7}
!11 = distinct !{!11, !9}
