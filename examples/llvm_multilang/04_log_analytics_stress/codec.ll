; ModuleID = 'examples/llvm_multilang/04_log_analytics_stress/codec.c'
source_filename = "examples/llvm_multilang/04_log_analytics_stress/codec.c"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define hidden i32 @rle_compress(ptr nocapture noundef readonly %0, i32 noundef %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #0 {
  %5 = icmp eq i32 %1, 0
  br i1 %5, label %127, label %6

6:                                                ; preds = %4
  %7 = getelementptr i8, ptr %2, i32 1
  %8 = getelementptr i8, ptr %2, i32 2
  %9 = getelementptr i8, ptr %2, i32 3
  br label %10

10:                                               ; preds = %6, %123
  %11 = phi i32 [ %125, %123 ], [ 0, %6 ]
  %12 = phi i32 [ %124, %123 ], [ 0, %6 ]
  %13 = add nuw i32 %12, 1
  %14 = icmp ult i32 %13, %1
  br i1 %14, label %15, label %34

15:                                               ; preds = %10
  %16 = getelementptr inbounds i8, ptr %0, i32 %12
  %17 = load i8, ptr %16, align 1, !tbaa !2
  br label %18

18:                                               ; preds = %15, %24
  %19 = phi i32 [ %13, %15 ], [ %26, %24 ]
  %20 = phi i32 [ 1, %15 ], [ %25, %24 ]
  %21 = getelementptr inbounds i8, ptr %0, i32 %19
  %22 = load i8, ptr %21, align 1, !tbaa !2
  %23 = icmp eq i8 %22, %17
  br i1 %23, label %24, label %30

24:                                               ; preds = %18
  %25 = add nuw nsw i32 %20, 1
  %26 = add i32 %25, %12
  %27 = icmp ult i32 %26, %1
  %28 = icmp ult i32 %20, 129
  %29 = and i1 %28, %27
  br i1 %29, label %18, label %30, !llvm.loop !5

30:                                               ; preds = %18, %24
  %31 = phi i32 [ %20, %18 ], [ %25, %24 ]
  %32 = phi i32 [ %19, %18 ], [ %26, %24 ]
  %33 = icmp ugt i32 %31, 2
  br i1 %33, label %36, label %34

34:                                               ; preds = %10, %30
  %35 = icmp ult i32 %12, %1
  br i1 %35, label %46, label %67

36:                                               ; preds = %30
  %37 = add i32 %11, 2
  %38 = icmp ugt i32 %37, %3
  br i1 %38, label %127, label %39

39:                                               ; preds = %36
  %40 = trunc i32 %31 to i8
  %41 = add nuw i8 %40, 125
  %42 = getelementptr inbounds i8, ptr %2, i32 %11
  store i8 %41, ptr %42, align 1, !tbaa !2
  %43 = getelementptr inbounds i8, ptr %0, i32 %12
  %44 = load i8, ptr %43, align 1, !tbaa !2
  %45 = getelementptr i8, ptr %42, i32 1
  store i8 %44, ptr %45, align 1, !tbaa !2
  br label %123

46:                                               ; preds = %34, %61
  %47 = phi i32 [ %63, %61 ], [ 0, %34 ]
  %48 = phi i32 [ %62, %61 ], [ %12, %34 ]
  %49 = add i32 %48, 2
  %50 = icmp ult i32 %49, %1
  br i1 %50, label %51, label %61

51:                                               ; preds = %46
  %52 = getelementptr inbounds i8, ptr %0, i32 %48
  %53 = load i8, ptr %52, align 1, !tbaa !2
  %54 = getelementptr i8, ptr %52, i32 1
  %55 = load i8, ptr %54, align 1, !tbaa !2
  %56 = icmp eq i8 %53, %55
  br i1 %56, label %57, label %61

57:                                               ; preds = %51
  %58 = getelementptr inbounds i8, ptr %0, i32 %49
  %59 = load i8, ptr %58, align 1, !tbaa !2
  %60 = icmp eq i8 %53, %59
  br i1 %60, label %67, label %61

61:                                               ; preds = %57, %51, %46
  %62 = add nuw i32 %48, 1
  %63 = add nuw nsw i32 %47, 1
  %64 = icmp ult i32 %62, %1
  %65 = icmp ult i32 %47, 127
  %66 = select i1 %64, i1 %65, i1 false
  br i1 %66, label %46, label %67, !llvm.loop !7

67:                                               ; preds = %61, %57, %34
  %68 = phi i32 [ %12, %34 ], [ %48, %57 ], [ %62, %61 ]
  %69 = phi i32 [ 0, %34 ], [ %47, %57 ], [ %63, %61 ]
  %70 = add i32 %11, 1
  %71 = add i32 %69, %70
  %72 = icmp ugt i32 %71, %3
  br i1 %72, label %127, label %73

73:                                               ; preds = %67
  %74 = trunc i32 %69 to i8
  %75 = add i8 %74, -1
  %76 = getelementptr inbounds i8, ptr %2, i32 %11
  store i8 %75, ptr %76, align 1, !tbaa !2
  %77 = icmp eq i32 %69, 0
  br i1 %77, label %123, label %78

78:                                               ; preds = %73
  %79 = getelementptr i8, ptr %0, i32 %12
  %80 = and i32 %69, 3
  %81 = icmp ult i32 %69, 4
  br i1 %81, label %107, label %82

82:                                               ; preds = %78
  %83 = and i32 %69, -4
  br label %84

84:                                               ; preds = %84, %82
  %85 = phi i32 [ 0, %82 ], [ %104, %84 ]
  %86 = phi i32 [ %70, %82 ], [ %102, %84 ]
  %87 = phi i32 [ 0, %82 ], [ %105, %84 ]
  %88 = getelementptr i8, ptr %79, i32 %85
  %89 = load i8, ptr %88, align 1, !tbaa !2
  %90 = getelementptr inbounds i8, ptr %2, i32 %86
  store i8 %89, ptr %90, align 1, !tbaa !2
  %91 = or disjoint i32 %85, 1
  %92 = getelementptr i8, ptr %79, i32 %91
  %93 = load i8, ptr %92, align 1, !tbaa !2
  %94 = getelementptr i8, ptr %7, i32 %86
  store i8 %93, ptr %94, align 1, !tbaa !2
  %95 = or disjoint i32 %85, 2
  %96 = getelementptr i8, ptr %79, i32 %95
  %97 = load i8, ptr %96, align 1, !tbaa !2
  %98 = getelementptr i8, ptr %8, i32 %86
  store i8 %97, ptr %98, align 1, !tbaa !2
  %99 = or disjoint i32 %85, 3
  %100 = getelementptr i8, ptr %79, i32 %99
  %101 = load i8, ptr %100, align 1, !tbaa !2
  %102 = add i32 %86, 4
  %103 = getelementptr i8, ptr %9, i32 %86
  store i8 %101, ptr %103, align 1, !tbaa !2
  %104 = add nuw nsw i32 %85, 4
  %105 = add i32 %87, 4
  %106 = icmp eq i32 %105, %83
  br i1 %106, label %107, label %84, !llvm.loop !8

107:                                              ; preds = %84, %78
  %108 = phi i32 [ poison, %78 ], [ %102, %84 ]
  %109 = phi i32 [ 0, %78 ], [ %104, %84 ]
  %110 = phi i32 [ %70, %78 ], [ %102, %84 ]
  %111 = icmp eq i32 %80, 0
  br i1 %111, label %123, label %112

112:                                              ; preds = %107, %112
  %113 = phi i32 [ %120, %112 ], [ %109, %107 ]
  %114 = phi i32 [ %118, %112 ], [ %110, %107 ]
  %115 = phi i32 [ %121, %112 ], [ 0, %107 ]
  %116 = getelementptr i8, ptr %79, i32 %113
  %117 = load i8, ptr %116, align 1, !tbaa !2
  %118 = add i32 %114, 1
  %119 = getelementptr inbounds i8, ptr %2, i32 %114
  store i8 %117, ptr %119, align 1, !tbaa !2
  %120 = add nuw nsw i32 %113, 1
  %121 = add i32 %115, 1
  %122 = icmp eq i32 %121, %80
  br i1 %122, label %123, label %112, !llvm.loop !9

123:                                              ; preds = %107, %112, %73, %39
  %124 = phi i32 [ %32, %39 ], [ %68, %73 ], [ %68, %112 ], [ %68, %107 ]
  %125 = phi i32 [ %37, %39 ], [ %70, %73 ], [ %108, %107 ], [ %118, %112 ]
  %126 = icmp ult i32 %124, %1
  br i1 %126, label %10, label %127, !llvm.loop !11

127:                                              ; preds = %123, %36, %67, %4
  %128 = phi i32 [ 0, %4 ], [ 0, %67 ], [ 0, %36 ], [ %125, %123 ]
  ret i32 %128
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define hidden i32 @rle_decompress(ptr nocapture noundef readonly %0, i32 noundef %1, ptr nocapture noundef writeonly %2, i32 noundef %3) local_unnamed_addr #0 {
  %5 = icmp eq i32 %1, 0
  br i1 %5, label %83, label %6

6:                                                ; preds = %4
  %7 = getelementptr i8, ptr %0, i32 1
  %8 = getelementptr i8, ptr %2, i32 1
  %9 = getelementptr i8, ptr %0, i32 2
  %10 = getelementptr i8, ptr %2, i32 2
  %11 = getelementptr i8, ptr %0, i32 3
  %12 = getelementptr i8, ptr %2, i32 3
  br label %13

13:                                               ; preds = %6, %79
  %14 = phi i32 [ %81, %79 ], [ 0, %6 ]
  %15 = phi i32 [ %80, %79 ], [ 0, %6 ]
  %16 = add nuw i32 %14, 1
  %17 = getelementptr inbounds i8, ptr %0, i32 %14
  %18 = load i8, ptr %17, align 1, !tbaa !2
  %19 = zext i8 %18 to i32
  %20 = icmp sgt i8 %18, -1
  br i1 %20, label %21, label %66

21:                                               ; preds = %13
  %22 = add nuw nsw i32 %19, 1
  %23 = add i32 %22, %16
  %24 = icmp ugt i32 %23, %1
  %25 = add i32 %22, %15
  %26 = icmp ugt i32 %25, %3
  %27 = select i1 %24, i1 true, i1 %26
  br i1 %27, label %83, label %28

28:                                               ; preds = %21
  %29 = add nuw nsw i32 %19, 1
  %30 = and i32 %29, 3
  %31 = icmp eq i32 %30, 0
  br i1 %31, label %43, label %32

32:                                               ; preds = %28, %32
  %33 = phi i32 [ %36, %32 ], [ %16, %28 ]
  %34 = phi i32 [ %39, %32 ], [ %15, %28 ]
  %35 = phi i32 [ %41, %32 ], [ 0, %28 ]
  %36 = add i32 %33, 1
  %37 = getelementptr inbounds i8, ptr %0, i32 %33
  %38 = load i8, ptr %37, align 1, !tbaa !2
  %39 = add i32 %34, 1
  %40 = getelementptr inbounds i8, ptr %2, i32 %34
  store i8 %38, ptr %40, align 1, !tbaa !2
  %41 = add i32 %35, 1
  %42 = icmp eq i32 %41, %30
  br i1 %42, label %43, label %32, !llvm.loop !12

43:                                               ; preds = %32, %28
  %44 = phi i32 [ poison, %28 ], [ %39, %32 ]
  %45 = phi i32 [ %16, %28 ], [ %36, %32 ]
  %46 = phi i32 [ %15, %28 ], [ %39, %32 ]
  %47 = icmp ult i8 %18, 3
  br i1 %47, label %79, label %48

48:                                               ; preds = %43, %48
  %49 = phi i32 [ %60, %48 ], [ %45, %43 ]
  %50 = phi i32 [ %63, %48 ], [ %46, %43 ]
  %51 = getelementptr inbounds i8, ptr %0, i32 %49
  %52 = load i8, ptr %51, align 1, !tbaa !2
  %53 = getelementptr inbounds i8, ptr %2, i32 %50
  store i8 %52, ptr %53, align 1, !tbaa !2
  %54 = getelementptr i8, ptr %7, i32 %49
  %55 = load i8, ptr %54, align 1, !tbaa !2
  %56 = getelementptr i8, ptr %8, i32 %50
  store i8 %55, ptr %56, align 1, !tbaa !2
  %57 = getelementptr i8, ptr %9, i32 %49
  %58 = load i8, ptr %57, align 1, !tbaa !2
  %59 = getelementptr i8, ptr %10, i32 %50
  store i8 %58, ptr %59, align 1, !tbaa !2
  %60 = add i32 %49, 4
  %61 = getelementptr i8, ptr %11, i32 %49
  %62 = load i8, ptr %61, align 1, !tbaa !2
  %63 = add i32 %50, 4
  %64 = getelementptr i8, ptr %12, i32 %50
  store i8 %62, ptr %64, align 1, !tbaa !2
  %65 = icmp eq i32 %60, %23
  br i1 %65, label %79, label %48, !llvm.loop !13

66:                                               ; preds = %13
  %67 = icmp ult i32 %16, %1
  br i1 %67, label %68, label %83

68:                                               ; preds = %66
  %69 = add nuw i32 %14, 2
  %70 = getelementptr inbounds i8, ptr %0, i32 %16
  %71 = load i8, ptr %70, align 1, !tbaa !2
  %72 = add nsw i32 %19, -125
  %73 = add i32 %72, %15
  %74 = icmp ugt i32 %73, %3
  br i1 %74, label %83, label %75

75:                                               ; preds = %68
  %76 = icmp eq i32 %72, 0
  br i1 %76, label %79, label %77

77:                                               ; preds = %75
  %78 = getelementptr i8, ptr %2, i32 %15
  tail call void @llvm.memset.p0.i32(ptr align 1 %78, i8 %71, i32 %72, i1 false), !tbaa !2
  br label %79

79:                                               ; preds = %43, %48, %77, %75
  %80 = phi i32 [ %15, %75 ], [ %73, %77 ], [ %44, %43 ], [ %63, %48 ]
  %81 = phi i32 [ %69, %75 ], [ %69, %77 ], [ %23, %48 ], [ %23, %43 ]
  %82 = icmp ult i32 %81, %1
  br i1 %82, label %13, label %83, !llvm.loop !14

83:                                               ; preds = %79, %66, %21, %68, %4
  %84 = phi i32 [ 0, %4 ], [ 0, %68 ], [ 0, %21 ], [ 0, %66 ], [ %80, %79 ]
  ret i32 %84
}

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: read)
define hidden i32 @fnv1a_32(ptr nocapture noundef readonly %0, i32 noundef %1) local_unnamed_addr #1 {
  %3 = icmp eq i32 %1, 0
  br i1 %3, label %26, label %4

4:                                                ; preds = %2
  %5 = and i32 %1, 3
  %6 = icmp ult i32 %1, 4
  br i1 %6, label %9, label %7

7:                                                ; preds = %4
  %8 = and i32 %1, -4
  br label %28

9:                                                ; preds = %28, %4
  %10 = phi i32 [ poison, %4 ], [ %54, %28 ]
  %11 = phi i32 [ 0, %4 ], [ %55, %28 ]
  %12 = phi i32 [ -2128831035, %4 ], [ %54, %28 ]
  %13 = icmp eq i32 %5, 0
  br i1 %13, label %26, label %14

14:                                               ; preds = %9, %14
  %15 = phi i32 [ %23, %14 ], [ %11, %9 ]
  %16 = phi i32 [ %22, %14 ], [ %12, %9 ]
  %17 = phi i32 [ %24, %14 ], [ 0, %9 ]
  %18 = getelementptr inbounds i8, ptr %0, i32 %15
  %19 = load i8, ptr %18, align 1, !tbaa !2
  %20 = zext i8 %19 to i32
  %21 = xor i32 %16, %20
  %22 = mul i32 %21, 16777619
  %23 = add nuw i32 %15, 1
  %24 = add i32 %17, 1
  %25 = icmp eq i32 %24, %5
  br i1 %25, label %26, label %14, !llvm.loop !15

26:                                               ; preds = %9, %14, %2
  %27 = phi i32 [ -2128831035, %2 ], [ %10, %9 ], [ %22, %14 ]
  ret i32 %27

28:                                               ; preds = %28, %7
  %29 = phi i32 [ 0, %7 ], [ %55, %28 ]
  %30 = phi i32 [ -2128831035, %7 ], [ %54, %28 ]
  %31 = phi i32 [ 0, %7 ], [ %56, %28 ]
  %32 = getelementptr inbounds i8, ptr %0, i32 %29
  %33 = load i8, ptr %32, align 1, !tbaa !2
  %34 = zext i8 %33 to i32
  %35 = xor i32 %30, %34
  %36 = mul i32 %35, 16777619
  %37 = or disjoint i32 %29, 1
  %38 = getelementptr inbounds i8, ptr %0, i32 %37
  %39 = load i8, ptr %38, align 1, !tbaa !2
  %40 = zext i8 %39 to i32
  %41 = xor i32 %36, %40
  %42 = mul i32 %41, 16777619
  %43 = or disjoint i32 %29, 2
  %44 = getelementptr inbounds i8, ptr %0, i32 %43
  %45 = load i8, ptr %44, align 1, !tbaa !2
  %46 = zext i8 %45 to i32
  %47 = xor i32 %42, %46
  %48 = mul i32 %47, 16777619
  %49 = or disjoint i32 %29, 3
  %50 = getelementptr inbounds i8, ptr %0, i32 %49
  %51 = load i8, ptr %50, align 1, !tbaa !2
  %52 = zext i8 %51 to i32
  %53 = xor i32 %48, %52
  %54 = mul i32 %53, 16777619
  %55 = add nuw i32 %29, 4
  %56 = add i32 %31, 4
  %57 = icmp eq i32 %56, %8
  br i1 %57, label %9, label %28, !llvm.loop !16
}

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i32(ptr nocapture writeonly, i8, i32, i1 immarg) #2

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
