; ModuleID = 'examples/llvm_multilang/04_log_analytics_stress/codec.c'
source_filename = "examples/llvm_multilang/04_log_analytics_stress/codec.c"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define hidden i64 @rle_compress(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef writeonly %2, i64 noundef %3) local_unnamed_addr #0 {
  %5 = icmp eq i64 %1, 0
  br i1 %5, label %127, label %6

6:                                                ; preds = %4
  %7 = getelementptr i8, ptr %2, i64 1
  %8 = getelementptr i8, ptr %2, i64 2
  %9 = getelementptr i8, ptr %2, i64 3
  br label %10

10:                                               ; preds = %6, %123
  %11 = phi i64 [ %125, %123 ], [ 0, %6 ]
  %12 = phi i64 [ %124, %123 ], [ 0, %6 ]
  %13 = add nuw i64 %12, 1
  %14 = icmp ult i64 %13, %1
  br i1 %14, label %15, label %34

15:                                               ; preds = %10
  %16 = getelementptr inbounds i8, ptr %0, i64 %12
  %17 = load i8, ptr %16, align 1, !tbaa !2
  br label %18

18:                                               ; preds = %15, %24
  %19 = phi i64 [ %13, %15 ], [ %26, %24 ]
  %20 = phi i64 [ 1, %15 ], [ %25, %24 ]
  %21 = getelementptr inbounds i8, ptr %0, i64 %19
  %22 = load i8, ptr %21, align 1, !tbaa !2
  %23 = icmp eq i8 %22, %17
  br i1 %23, label %24, label %30

24:                                               ; preds = %18
  %25 = add nuw nsw i64 %20, 1
  %26 = add i64 %25, %12
  %27 = icmp ult i64 %26, %1
  %28 = icmp ult i64 %20, 129
  %29 = and i1 %28, %27
  br i1 %29, label %18, label %30, !llvm.loop !5

30:                                               ; preds = %18, %24
  %31 = phi i64 [ %20, %18 ], [ %25, %24 ]
  %32 = phi i64 [ %19, %18 ], [ %26, %24 ]
  %33 = icmp ugt i64 %31, 2
  br i1 %33, label %36, label %34

34:                                               ; preds = %10, %30
  %35 = icmp ult i64 %12, %1
  br i1 %35, label %46, label %67

36:                                               ; preds = %30
  %37 = add i64 %11, 2
  %38 = icmp ugt i64 %37, %3
  br i1 %38, label %127, label %39

39:                                               ; preds = %36
  %40 = trunc i64 %31 to i8
  %41 = add nuw i8 %40, 125
  %42 = getelementptr inbounds i8, ptr %2, i64 %11
  store i8 %41, ptr %42, align 1, !tbaa !2
  %43 = getelementptr inbounds i8, ptr %0, i64 %12
  %44 = load i8, ptr %43, align 1, !tbaa !2
  %45 = getelementptr i8, ptr %42, i64 1
  store i8 %44, ptr %45, align 1, !tbaa !2
  br label %123

46:                                               ; preds = %34, %61
  %47 = phi i64 [ %63, %61 ], [ 0, %34 ]
  %48 = phi i64 [ %62, %61 ], [ %12, %34 ]
  %49 = add i64 %48, 2
  %50 = icmp ult i64 %49, %1
  br i1 %50, label %51, label %61

51:                                               ; preds = %46
  %52 = getelementptr inbounds i8, ptr %0, i64 %48
  %53 = load i8, ptr %52, align 1, !tbaa !2
  %54 = getelementptr i8, ptr %52, i64 1
  %55 = load i8, ptr %54, align 1, !tbaa !2
  %56 = icmp eq i8 %53, %55
  br i1 %56, label %57, label %61

57:                                               ; preds = %51
  %58 = getelementptr inbounds i8, ptr %0, i64 %49
  %59 = load i8, ptr %58, align 1, !tbaa !2
  %60 = icmp eq i8 %53, %59
  br i1 %60, label %67, label %61

61:                                               ; preds = %57, %51, %46
  %62 = add nuw i64 %48, 1
  %63 = add nuw nsw i64 %47, 1
  %64 = icmp ult i64 %62, %1
  %65 = icmp ult i64 %47, 127
  %66 = select i1 %64, i1 %65, i1 false
  br i1 %66, label %46, label %67, !llvm.loop !7

67:                                               ; preds = %61, %57, %34
  %68 = phi i64 [ %12, %34 ], [ %48, %57 ], [ %62, %61 ]
  %69 = phi i64 [ 0, %34 ], [ %47, %57 ], [ %63, %61 ]
  %70 = add i64 %11, 1
  %71 = add i64 %69, %70
  %72 = icmp ugt i64 %71, %3
  br i1 %72, label %127, label %73

73:                                               ; preds = %67
  %74 = trunc i64 %69 to i8
  %75 = add i8 %74, -1
  %76 = getelementptr inbounds i8, ptr %2, i64 %11
  store i8 %75, ptr %76, align 1, !tbaa !2
  %77 = icmp eq i64 %69, 0
  br i1 %77, label %123, label %78

78:                                               ; preds = %73
  %79 = getelementptr i8, ptr %0, i64 %12
  %80 = and i64 %69, 3
  %81 = icmp ult i64 %69, 4
  br i1 %81, label %107, label %82

82:                                               ; preds = %78
  %83 = and i64 %69, -4
  br label %84

84:                                               ; preds = %84, %82
  %85 = phi i64 [ 0, %82 ], [ %104, %84 ]
  %86 = phi i64 [ %70, %82 ], [ %102, %84 ]
  %87 = phi i64 [ 0, %82 ], [ %105, %84 ]
  %88 = getelementptr i8, ptr %79, i64 %85
  %89 = load i8, ptr %88, align 1, !tbaa !2
  %90 = getelementptr inbounds i8, ptr %2, i64 %86
  store i8 %89, ptr %90, align 1, !tbaa !2
  %91 = or disjoint i64 %85, 1
  %92 = getelementptr i8, ptr %79, i64 %91
  %93 = load i8, ptr %92, align 1, !tbaa !2
  %94 = getelementptr i8, ptr %7, i64 %86
  store i8 %93, ptr %94, align 1, !tbaa !2
  %95 = or disjoint i64 %85, 2
  %96 = getelementptr i8, ptr %79, i64 %95
  %97 = load i8, ptr %96, align 1, !tbaa !2
  %98 = getelementptr i8, ptr %8, i64 %86
  store i8 %97, ptr %98, align 1, !tbaa !2
  %99 = or disjoint i64 %85, 3
  %100 = getelementptr i8, ptr %79, i64 %99
  %101 = load i8, ptr %100, align 1, !tbaa !2
  %102 = add i64 %86, 4
  %103 = getelementptr i8, ptr %9, i64 %86
  store i8 %101, ptr %103, align 1, !tbaa !2
  %104 = add nuw nsw i64 %85, 4
  %105 = add i64 %87, 4
  %106 = icmp eq i64 %105, %83
  br i1 %106, label %107, label %84, !llvm.loop !8

107:                                              ; preds = %84, %78
  %108 = phi i64 [ poison, %78 ], [ %102, %84 ]
  %109 = phi i64 [ 0, %78 ], [ %104, %84 ]
  %110 = phi i64 [ %70, %78 ], [ %102, %84 ]
  %111 = icmp eq i64 %80, 0
  br i1 %111, label %123, label %112

112:                                              ; preds = %107, %112
  %113 = phi i64 [ %120, %112 ], [ %109, %107 ]
  %114 = phi i64 [ %118, %112 ], [ %110, %107 ]
  %115 = phi i64 [ %121, %112 ], [ 0, %107 ]
  %116 = getelementptr i8, ptr %79, i64 %113
  %117 = load i8, ptr %116, align 1, !tbaa !2
  %118 = add i64 %114, 1
  %119 = getelementptr inbounds i8, ptr %2, i64 %114
  store i8 %117, ptr %119, align 1, !tbaa !2
  %120 = add nuw nsw i64 %113, 1
  %121 = add i64 %115, 1
  %122 = icmp eq i64 %121, %80
  br i1 %122, label %123, label %112, !llvm.loop !9

123:                                              ; preds = %107, %112, %73, %39
  %124 = phi i64 [ %32, %39 ], [ %68, %73 ], [ %68, %112 ], [ %68, %107 ]
  %125 = phi i64 [ %37, %39 ], [ %70, %73 ], [ %108, %107 ], [ %118, %112 ]
  %126 = icmp ult i64 %124, %1
  br i1 %126, label %10, label %127, !llvm.loop !11

127:                                              ; preds = %123, %36, %67, %4
  %128 = phi i64 [ 0, %4 ], [ 0, %67 ], [ 0, %36 ], [ %125, %123 ]
  ret i64 %128
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define hidden i64 @rle_decompress(ptr nocapture noundef readonly %0, i64 noundef %1, ptr nocapture noundef writeonly %2, i64 noundef %3) local_unnamed_addr #0 {
  %5 = icmp eq i64 %1, 0
  br i1 %5, label %82, label %6

6:                                                ; preds = %4
  %7 = getelementptr i8, ptr %0, i64 1
  %8 = getelementptr i8, ptr %2, i64 1
  %9 = getelementptr i8, ptr %0, i64 2
  %10 = getelementptr i8, ptr %2, i64 2
  %11 = getelementptr i8, ptr %0, i64 3
  %12 = getelementptr i8, ptr %2, i64 3
  br label %13

13:                                               ; preds = %6, %78
  %14 = phi i64 [ %80, %78 ], [ 0, %6 ]
  %15 = phi i64 [ %79, %78 ], [ 0, %6 ]
  %16 = add nuw i64 %14, 1
  %17 = getelementptr inbounds i8, ptr %0, i64 %14
  %18 = load i8, ptr %17, align 1, !tbaa !2
  %19 = icmp sgt i8 %18, -1
  br i1 %19, label %20, label %65

20:                                               ; preds = %13
  %21 = add nuw i8 %18, 1
  %22 = zext i8 %21 to i64
  %23 = add i64 %16, %22
  %24 = icmp ugt i64 %23, %1
  %25 = add i64 %15, %22
  %26 = icmp ugt i64 %25, %3
  %27 = or i1 %24, %26
  br i1 %27, label %82, label %28

28:                                               ; preds = %20
  %29 = and i64 %22, 3
  %30 = icmp eq i64 %29, 0
  br i1 %30, label %42, label %31

31:                                               ; preds = %28, %31
  %32 = phi i64 [ %35, %31 ], [ %16, %28 ]
  %33 = phi i64 [ %38, %31 ], [ %15, %28 ]
  %34 = phi i64 [ %40, %31 ], [ 0, %28 ]
  %35 = add i64 %32, 1
  %36 = getelementptr inbounds i8, ptr %0, i64 %32
  %37 = load i8, ptr %36, align 1, !tbaa !2
  %38 = add i64 %33, 1
  %39 = getelementptr inbounds i8, ptr %2, i64 %33
  store i8 %37, ptr %39, align 1, !tbaa !2
  %40 = add i64 %34, 1
  %41 = icmp eq i64 %40, %29
  br i1 %41, label %42, label %31, !llvm.loop !12

42:                                               ; preds = %31, %28
  %43 = phi i64 [ poison, %28 ], [ %38, %31 ]
  %44 = phi i64 [ %16, %28 ], [ %35, %31 ]
  %45 = phi i64 [ %15, %28 ], [ %38, %31 ]
  %46 = icmp ult i8 %18, 3
  br i1 %46, label %78, label %47

47:                                               ; preds = %42, %47
  %48 = phi i64 [ %59, %47 ], [ %44, %42 ]
  %49 = phi i64 [ %62, %47 ], [ %45, %42 ]
  %50 = getelementptr inbounds i8, ptr %0, i64 %48
  %51 = load i8, ptr %50, align 1, !tbaa !2
  %52 = getelementptr inbounds i8, ptr %2, i64 %49
  store i8 %51, ptr %52, align 1, !tbaa !2
  %53 = getelementptr i8, ptr %7, i64 %48
  %54 = load i8, ptr %53, align 1, !tbaa !2
  %55 = getelementptr i8, ptr %8, i64 %49
  store i8 %54, ptr %55, align 1, !tbaa !2
  %56 = getelementptr i8, ptr %9, i64 %48
  %57 = load i8, ptr %56, align 1, !tbaa !2
  %58 = getelementptr i8, ptr %10, i64 %49
  store i8 %57, ptr %58, align 1, !tbaa !2
  %59 = add i64 %48, 4
  %60 = getelementptr i8, ptr %11, i64 %48
  %61 = load i8, ptr %60, align 1, !tbaa !2
  %62 = add i64 %49, 4
  %63 = getelementptr i8, ptr %12, i64 %49
  store i8 %61, ptr %63, align 1, !tbaa !2
  %64 = icmp eq i64 %59, %23
  br i1 %64, label %78, label %47, !llvm.loop !13

65:                                               ; preds = %13
  %66 = icmp ult i64 %16, %1
  br i1 %66, label %67, label %82

67:                                               ; preds = %65
  %68 = and i8 %18, 127
  %69 = add nuw i8 %68, 3
  %70 = zext i8 %69 to i64
  %71 = add i64 %15, %70
  %72 = icmp ugt i64 %71, %3
  br i1 %72, label %82, label %73

73:                                               ; preds = %67
  %74 = getelementptr inbounds i8, ptr %0, i64 %16
  %75 = load i8, ptr %74, align 1, !tbaa !2
  %76 = add nuw i64 %14, 2
  %77 = getelementptr i8, ptr %2, i64 %15
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 1 dereferenceable(1) %77, i8 %75, i64 %70, i1 false), !tbaa !2
  br label %78

78:                                               ; preds = %42, %47, %73
  %79 = phi i64 [ %71, %73 ], [ %43, %42 ], [ %62, %47 ]
  %80 = phi i64 [ %76, %73 ], [ %23, %47 ], [ %23, %42 ]
  %81 = icmp ult i64 %80, %1
  br i1 %81, label %13, label %82, !llvm.loop !14

82:                                               ; preds = %78, %65, %20, %67, %4
  %83 = phi i64 [ 0, %4 ], [ 0, %67 ], [ 0, %20 ], [ 0, %65 ], [ %79, %78 ]
  ret i64 %83
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: read)
define hidden i32 @fnv1a_32(ptr nocapture noundef readonly %0, i64 noundef %1) local_unnamed_addr #1 {
  %3 = icmp eq i64 %1, 0
  br i1 %3, label %26, label %4

4:                                                ; preds = %2
  %5 = and i64 %1, 3
  %6 = icmp ult i64 %1, 4
  br i1 %6, label %9, label %7

7:                                                ; preds = %4
  %8 = and i64 %1, -4
  br label %28

9:                                                ; preds = %28, %4
  %10 = phi i32 [ poison, %4 ], [ %54, %28 ]
  %11 = phi i64 [ 0, %4 ], [ %55, %28 ]
  %12 = phi i32 [ -2128831035, %4 ], [ %54, %28 ]
  %13 = icmp eq i64 %5, 0
  br i1 %13, label %26, label %14

14:                                               ; preds = %9, %14
  %15 = phi i64 [ %23, %14 ], [ %11, %9 ]
  %16 = phi i32 [ %22, %14 ], [ %12, %9 ]
  %17 = phi i64 [ %24, %14 ], [ 0, %9 ]
  %18 = getelementptr inbounds i8, ptr %0, i64 %15
  %19 = load i8, ptr %18, align 1, !tbaa !2
  %20 = zext i8 %19 to i32
  %21 = xor i32 %16, %20
  %22 = mul i32 %21, 16777619
  %23 = add nuw i64 %15, 1
  %24 = add i64 %17, 1
  %25 = icmp eq i64 %24, %5
  br i1 %25, label %26, label %14, !llvm.loop !15

26:                                               ; preds = %9, %14, %2
  %27 = phi i32 [ -2128831035, %2 ], [ %10, %9 ], [ %22, %14 ]
  ret i32 %27

28:                                               ; preds = %28, %7
  %29 = phi i64 [ 0, %7 ], [ %55, %28 ]
  %30 = phi i32 [ -2128831035, %7 ], [ %54, %28 ]
  %31 = phi i64 [ 0, %7 ], [ %56, %28 ]
  %32 = getelementptr inbounds i8, ptr %0, i64 %29
  %33 = load i8, ptr %32, align 1, !tbaa !2
  %34 = zext i8 %33 to i32
  %35 = xor i32 %30, %34
  %36 = mul i32 %35, 16777619
  %37 = or disjoint i64 %29, 1
  %38 = getelementptr inbounds i8, ptr %0, i64 %37
  %39 = load i8, ptr %38, align 1, !tbaa !2
  %40 = zext i8 %39 to i32
  %41 = xor i32 %36, %40
  %42 = mul i32 %41, 16777619
  %43 = or disjoint i64 %29, 2
  %44 = getelementptr inbounds i8, ptr %0, i64 %43
  %45 = load i8, ptr %44, align 1, !tbaa !2
  %46 = zext i8 %45 to i32
  %47 = xor i32 %42, %46
  %48 = mul i32 %47, 16777619
  %49 = or disjoint i64 %29, 3
  %50 = getelementptr inbounds i8, ptr %0, i64 %49
  %51 = load i8, ptr %50, align 1, !tbaa !2
  %52 = zext i8 %51 to i32
  %53 = xor i32 %48, %52
  %54 = mul i32 %53, 16777619
  %55 = add nuw i64 %29, 4
  %56 = add i64 %31, 4
  %57 = icmp eq i64 %56, %8
  br i1 %57, label %9, label %28, !llvm.loop !16
}

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #2

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { nofree norecurse nosync nounwind memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #2 = { nocallback nofree nounwind willreturn memory(argmem: write) }

!llvm.module.flags = !{!0}
!llvm.ident = !{!1}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{!"Debian clang version 19.1.7 (3+b1)"}
!2 = !{!3, !3, i64 0}
!3 = !{!"omnipotent char", !4, i64 0}
!4 = !{!"Simple C/C++ TBAA"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
!8 = distinct !{!8, !6}
!9 = distinct !{!9, !10}
!10 = !{!"llvm.loop.unroll.disable"}
!11 = distinct !{!11, !6}
!12 = distinct !{!12, !10}
!13 = distinct !{!13, !6}
!14 = distinct !{!14, !6}
!15 = distinct !{!15, !10}
!16 = distinct !{!16, !6}
