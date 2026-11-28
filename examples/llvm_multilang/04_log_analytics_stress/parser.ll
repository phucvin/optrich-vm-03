; ModuleID = 'examples/llvm_multilang/04_log_analytics_stress/parser.c'
source_filename = "examples/llvm_multilang/04_log_analytics_stress/parser.c"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

%struct.LogRecord = type { i32, i32, i32, i32, ptr, i64 }

; Function Attrs: nofree norecurse nosync nounwind memory(argmem: readwrite)
define hidden i64 @parse_logs(ptr noundef %0, i64 noundef %1, ptr nocapture noundef writeonly %2, i64 noundef %3) local_unnamed_addr #0 {
  %5 = icmp ne i64 %1, 0
  %6 = icmp ne i64 %3, 0
  %7 = and i1 %5, %6
  br i1 %7, label %8, label %215

8:                                                ; preds = %4, %197
  %9 = phi i64 [ %204, %197 ], [ 0, %4 ]
  %10 = phi i64 [ %205, %197 ], [ 0, %4 ]
  br label %11

11:                                               ; preds = %8, %15
  %12 = phi i64 [ %9, %8 ], [ %16, %15 ]
  %13 = getelementptr inbounds i8, ptr %0, i64 %12
  %14 = load i8, ptr %13, align 1, !tbaa !2
  switch i8 %14, label %18 [
    i8 32, label %15
    i8 10, label %15
    i8 13, label %15
  ]

15:                                               ; preds = %11, %11, %11
  %16 = add i64 %12, 1
  %17 = icmp ult i64 %16, %1
  br i1 %17, label %11, label %215, !llvm.loop !5

18:                                               ; preds = %11
  %19 = icmp ult i64 %12, %1
  br i1 %19, label %20, label %182

20:                                               ; preds = %18, %173
  %21 = phi i64 [ %180, %173 ], [ %12, %18 ]
  %22 = phi i32 [ %179, %173 ], [ 0, %18 ]
  %23 = phi i32 [ %178, %173 ], [ 0, %18 ]
  %24 = phi i32 [ %177, %173 ], [ 0, %18 ]
  %25 = phi i32 [ %176, %173 ], [ 0, %18 ]
  %26 = phi ptr [ %175, %173 ], [ %13, %18 ]
  %27 = phi i64 [ %174, %173 ], [ 0, %18 ]
  %28 = getelementptr inbounds i8, ptr %0, i64 %21
  %29 = load i8, ptr %28, align 1, !tbaa !2
  %30 = icmp ne i8 %29, 10
  %31 = icmp ult i64 %21, %1
  %32 = and i1 %30, %31
  br i1 %32, label %33, label %182

33:                                               ; preds = %20, %37
  %34 = phi i64 [ %38, %37 ], [ %21, %20 ]
  %35 = getelementptr inbounds i8, ptr %0, i64 %34
  %36 = load i8, ptr %35, align 1, !tbaa !2
  switch i8 %36, label %40 [
    i8 32, label %37
    i8 10, label %182
  ]

37:                                               ; preds = %33
  %38 = add i64 %34, 1
  %39 = icmp eq i64 %38, %1
  br i1 %39, label %197, label %33, !llvm.loop !7

40:                                               ; preds = %33
  %41 = icmp ult i64 %34, %1
  br i1 %41, label %42, label %53

42:                                               ; preds = %40, %46
  %43 = phi i64 [ %47, %46 ], [ %34, %40 ]
  %44 = getelementptr inbounds i8, ptr %0, i64 %43
  %45 = load i8, ptr %44, align 1, !tbaa !2
  switch i8 %45, label %46 [
    i8 61, label %49
    i8 32, label %49
    i8 10, label %49
  ]

46:                                               ; preds = %42
  %47 = add nuw i64 %43, 1
  %48 = icmp ult i64 %47, %1
  br i1 %48, label %42, label %53, !llvm.loop !8

49:                                               ; preds = %42, %42, %42
  %50 = icmp eq i8 %45, 61
  %51 = zext i1 %50 to i64
  %52 = add nuw i64 %43, %51
  br label %53

53:                                               ; preds = %46, %40, %49
  %54 = phi i64 [ %43, %49 ], [ %34, %40 ], [ %1, %46 ]
  %55 = phi i64 [ %52, %49 ], [ %34, %40 ], [ %1, %46 ]
  %56 = sub i64 %54, %34
  switch i64 %56, label %164 [
    i64 2, label %57
    i64 6, label %79
    i64 3, label %101
    i64 5, label %123
    i64 4, label %145
  ]

57:                                               ; preds = %53
  %58 = icmp eq i8 %36, 116
  br i1 %58, label %59, label %164

59:                                               ; preds = %57
  %60 = getelementptr i8, ptr %35, i64 1
  %61 = load i8, ptr %60, align 1, !tbaa !2
  %62 = icmp eq i8 %61, 115
  br i1 %62, label %63, label %164

63:                                               ; preds = %59
  %64 = tail call i64 @llvm.umax.i64(i64 %55, i64 %1)
  br label %65

65:                                               ; preds = %69, %63
  %66 = phi i32 [ 0, %63 ], [ %77, %69 ]
  %67 = phi i64 [ %55, %63 ], [ %78, %69 ]
  %68 = icmp eq i64 %67, %64
  br i1 %68, label %197, label %69

69:                                               ; preds = %65
  %70 = getelementptr inbounds i8, ptr %0, i64 %67
  %71 = load i8, ptr %70, align 1, !tbaa !2
  %72 = add i8 %71, -58
  %73 = icmp ult i8 %72, -10
  %74 = zext nneg i8 %71 to i32
  %75 = mul i32 %66, 10
  %76 = add i32 %75, -48
  %77 = add i32 %76, %74
  %78 = add i64 %67, 1
  br i1 %73, label %173, label %65

79:                                               ; preds = %53
  %80 = icmp eq i8 %36, 115
  br i1 %80, label %81, label %164

81:                                               ; preds = %79
  %82 = getelementptr i8, ptr %35, i64 1
  %83 = load i8, ptr %82, align 1, !tbaa !2
  %84 = icmp eq i8 %83, 116
  br i1 %84, label %85, label %164

85:                                               ; preds = %81
  %86 = tail call i64 @llvm.umax.i64(i64 %55, i64 %1)
  br label %87

87:                                               ; preds = %91, %85
  %88 = phi i32 [ 0, %85 ], [ %99, %91 ]
  %89 = phi i64 [ %55, %85 ], [ %100, %91 ]
  %90 = icmp eq i64 %89, %86
  br i1 %90, label %197, label %91

91:                                               ; preds = %87
  %92 = getelementptr inbounds i8, ptr %0, i64 %89
  %93 = load i8, ptr %92, align 1, !tbaa !2
  %94 = add i8 %93, -58
  %95 = icmp ult i8 %94, -10
  %96 = zext nneg i8 %93 to i32
  %97 = mul i32 %88, 10
  %98 = add i32 %97, -48
  %99 = add i32 %98, %96
  %100 = add i64 %89, 1
  br i1 %95, label %173, label %87

101:                                              ; preds = %53
  %102 = icmp eq i8 %36, 108
  br i1 %102, label %103, label %164

103:                                              ; preds = %101
  %104 = getelementptr i8, ptr %35, i64 1
  %105 = load i8, ptr %104, align 1, !tbaa !2
  %106 = icmp eq i8 %105, 97
  br i1 %106, label %107, label %164

107:                                              ; preds = %103
  %108 = tail call i64 @llvm.umax.i64(i64 %55, i64 %1)
  br label %109

109:                                              ; preds = %113, %107
  %110 = phi i32 [ 0, %107 ], [ %121, %113 ]
  %111 = phi i64 [ %55, %107 ], [ %122, %113 ]
  %112 = icmp eq i64 %111, %108
  br i1 %112, label %197, label %113

113:                                              ; preds = %109
  %114 = getelementptr inbounds i8, ptr %0, i64 %111
  %115 = load i8, ptr %114, align 1, !tbaa !2
  %116 = add i8 %115, -58
  %117 = icmp ult i8 %116, -10
  %118 = zext nneg i8 %115 to i32
  %119 = mul i32 %110, 10
  %120 = add i32 %119, -48
  %121 = add i32 %120, %118
  %122 = add i64 %111, 1
  br i1 %117, label %173, label %109

123:                                              ; preds = %53
  %124 = icmp eq i8 %36, 98
  br i1 %124, label %125, label %164

125:                                              ; preds = %123
  %126 = getelementptr i8, ptr %35, i64 1
  %127 = load i8, ptr %126, align 1, !tbaa !2
  %128 = icmp eq i8 %127, 121
  br i1 %128, label %129, label %164

129:                                              ; preds = %125
  %130 = tail call i64 @llvm.umax.i64(i64 %55, i64 %1)
  br label %131

131:                                              ; preds = %135, %129
  %132 = phi i32 [ 0, %129 ], [ %143, %135 ]
  %133 = phi i64 [ %55, %129 ], [ %144, %135 ]
  %134 = icmp eq i64 %133, %130
  br i1 %134, label %197, label %135

135:                                              ; preds = %131
  %136 = getelementptr inbounds i8, ptr %0, i64 %133
  %137 = load i8, ptr %136, align 1, !tbaa !2
  %138 = add i8 %137, -58
  %139 = icmp ult i8 %138, -10
  %140 = zext nneg i8 %137 to i32
  %141 = mul i32 %132, 10
  %142 = add i32 %141, -48
  %143 = add i32 %142, %140
  %144 = add i64 %133, 1
  br i1 %139, label %173, label %131

145:                                              ; preds = %53
  %146 = icmp eq i8 %36, 112
  br i1 %146, label %147, label %164

147:                                              ; preds = %145
  %148 = getelementptr i8, ptr %35, i64 1
  %149 = load i8, ptr %148, align 1, !tbaa !2
  %150 = icmp eq i8 %149, 97
  br i1 %150, label %151, label %164

151:                                              ; preds = %147
  %152 = icmp ult i64 %55, %1
  br i1 %152, label %153, label %160

153:                                              ; preds = %151, %157
  %154 = phi i64 [ %158, %157 ], [ %55, %151 ]
  %155 = getelementptr inbounds i8, ptr %0, i64 %154
  %156 = load i8, ptr %155, align 1, !tbaa !2
  switch i8 %156, label %157 [
    i8 32, label %160
    i8 10, label %160
    i8 13, label %160
  ]

157:                                              ; preds = %153
  %158 = add nuw i64 %154, 1
  %159 = icmp eq i64 %158, %1
  br i1 %159, label %160, label %153, !llvm.loop !9

160:                                              ; preds = %157, %153, %153, %153, %151
  %161 = phi i64 [ %55, %151 ], [ %154, %153 ], [ %154, %153 ], [ %154, %153 ], [ %1, %157 ]
  %162 = getelementptr inbounds i8, ptr %0, i64 %55
  %163 = sub i64 %161, %55
  br label %173

164:                                              ; preds = %123, %125, %101, %103, %79, %81, %57, %59, %53, %147, %145
  %165 = icmp ult i64 %55, %1
  br i1 %165, label %166, label %173

166:                                              ; preds = %164, %170
  %167 = phi i64 [ %171, %170 ], [ %55, %164 ]
  %168 = getelementptr inbounds i8, ptr %0, i64 %167
  %169 = load i8, ptr %168, align 1, !tbaa !2
  switch i8 %169, label %170 [
    i8 32, label %173
    i8 10, label %173
  ]

170:                                              ; preds = %166
  %171 = add i64 %167, 1
  %172 = icmp eq i64 %171, %1
  br i1 %172, label %197, label %166, !llvm.loop !10

173:                                              ; preds = %135, %113, %91, %69, %166, %166, %164, %160
  %174 = phi i64 [ %163, %160 ], [ %27, %164 ], [ %27, %166 ], [ %27, %166 ], [ %27, %69 ], [ %27, %91 ], [ %27, %113 ], [ %27, %135 ]
  %175 = phi ptr [ %162, %160 ], [ %26, %164 ], [ %26, %166 ], [ %26, %166 ], [ %26, %69 ], [ %26, %91 ], [ %26, %113 ], [ %26, %135 ]
  %176 = phi i32 [ %25, %160 ], [ %25, %164 ], [ %25, %166 ], [ %25, %166 ], [ %25, %69 ], [ %25, %91 ], [ %25, %113 ], [ %132, %135 ]
  %177 = phi i32 [ %24, %160 ], [ %24, %164 ], [ %24, %166 ], [ %24, %166 ], [ %24, %69 ], [ %24, %91 ], [ %110, %113 ], [ %24, %135 ]
  %178 = phi i32 [ %23, %160 ], [ %23, %164 ], [ %23, %166 ], [ %23, %166 ], [ %23, %69 ], [ %88, %91 ], [ %23, %113 ], [ %23, %135 ]
  %179 = phi i32 [ %22, %160 ], [ %22, %164 ], [ %22, %166 ], [ %22, %166 ], [ %66, %69 ], [ %22, %91 ], [ %22, %113 ], [ %22, %135 ]
  %180 = phi i64 [ %161, %160 ], [ %55, %164 ], [ %167, %166 ], [ %167, %166 ], [ %67, %69 ], [ %89, %91 ], [ %111, %113 ], [ %133, %135 ]
  %181 = icmp ult i64 %180, %1
  br i1 %181, label %20, label %182, !llvm.loop !11

182:                                              ; preds = %20, %173, %33, %18
  %183 = phi i64 [ 0, %18 ], [ %27, %33 ], [ %27, %20 ], [ %174, %173 ]
  %184 = phi ptr [ %13, %18 ], [ %26, %33 ], [ %26, %20 ], [ %175, %173 ]
  %185 = phi i32 [ 0, %18 ], [ %25, %33 ], [ %25, %20 ], [ %176, %173 ]
  %186 = phi i32 [ 0, %18 ], [ %24, %33 ], [ %24, %20 ], [ %177, %173 ]
  %187 = phi i32 [ 0, %18 ], [ %23, %33 ], [ %23, %20 ], [ %178, %173 ]
  %188 = phi i32 [ 0, %18 ], [ %22, %33 ], [ %22, %20 ], [ %179, %173 ]
  %189 = phi i64 [ %12, %18 ], [ %34, %33 ], [ %21, %20 ], [ %180, %173 ]
  %190 = icmp ult i64 %189, %1
  br i1 %190, label %191, label %197

191:                                              ; preds = %182
  %192 = getelementptr inbounds i8, ptr %0, i64 %189
  %193 = load i8, ptr %192, align 1, !tbaa !2
  %194 = icmp eq i8 %193, 10
  %195 = zext i1 %194 to i64
  %196 = add nuw i64 %189, %195
  br label %197

197:                                              ; preds = %37, %131, %109, %87, %65, %170, %191, %182
  %198 = phi i32 [ %188, %182 ], [ %188, %191 ], [ %22, %170 ], [ %66, %65 ], [ %22, %87 ], [ %22, %109 ], [ %22, %131 ], [ %22, %37 ]
  %199 = phi i32 [ %187, %182 ], [ %187, %191 ], [ %23, %170 ], [ %23, %65 ], [ %88, %87 ], [ %23, %109 ], [ %23, %131 ], [ %23, %37 ]
  %200 = phi i32 [ %186, %182 ], [ %186, %191 ], [ %24, %170 ], [ %24, %65 ], [ %24, %87 ], [ %110, %109 ], [ %24, %131 ], [ %24, %37 ]
  %201 = phi i32 [ %185, %182 ], [ %185, %191 ], [ %25, %170 ], [ %25, %65 ], [ %25, %87 ], [ %25, %109 ], [ %132, %131 ], [ %25, %37 ]
  %202 = phi ptr [ %184, %182 ], [ %184, %191 ], [ %26, %170 ], [ %26, %65 ], [ %26, %87 ], [ %26, %109 ], [ %26, %131 ], [ %26, %37 ]
  %203 = phi i64 [ %183, %182 ], [ %183, %191 ], [ %27, %170 ], [ %27, %65 ], [ %27, %87 ], [ %27, %109 ], [ %27, %131 ], [ %27, %37 ]
  %204 = phi i64 [ %189, %182 ], [ %196, %191 ], [ %1, %170 ], [ %64, %65 ], [ %86, %87 ], [ %108, %109 ], [ %130, %131 ], [ %1, %37 ]
  %205 = add nuw i64 %10, 1
  %206 = getelementptr inbounds %struct.LogRecord, ptr %2, i64 %10
  store i32 %198, ptr %206, align 8, !tbaa !12
  %207 = getelementptr inbounds i8, ptr %206, i64 4
  store i32 %199, ptr %207, align 4, !tbaa !12
  %208 = getelementptr inbounds i8, ptr %206, i64 8
  store i32 %200, ptr %208, align 8, !tbaa !12
  %209 = getelementptr inbounds i8, ptr %206, i64 12
  store i32 %201, ptr %209, align 4, !tbaa !12
  %210 = getelementptr inbounds i8, ptr %206, i64 16
  store ptr %202, ptr %210, align 8, !tbaa !14
  %211 = getelementptr inbounds i8, ptr %206, i64 24
  store i64 %203, ptr %211, align 8, !tbaa !16
  %212 = icmp ult i64 %204, %1
  %213 = icmp ult i64 %205, %3
  %214 = select i1 %212, i1 %213, i1 false
  br i1 %214, label %8, label %215, !llvm.loop !18

215:                                              ; preds = %197, %15, %4
  %216 = phi i64 [ 0, %4 ], [ %10, %15 ], [ %205, %197 ]
  ret i64 %216
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #1

attributes #0 = { nofree norecurse nosync nounwind memory(argmem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }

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
!9 = distinct !{!9, !6}
!10 = distinct !{!10, !6}
!11 = distinct !{!11, !6}
!12 = !{!13, !13, i64 0}
!13 = !{!"int", !3, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"any pointer", !3, i64 0}
!16 = !{!17, !17, i64 0}
!17 = !{!"long", !3, i64 0}
!18 = distinct !{!18, !6}
