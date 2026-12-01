; ModuleID = 'examples/llvm_multilang/02_cpp_shapes_vtable/shapes.cpp'
source_filename = "examples/llvm_multilang/02_cpp_shapes_vtable/shapes.cpp"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

$_ZNK4Rect4areaEv = comdat any

$_ZNK4Rect9perimeterEv = comdat any

$_ZN4RectD0Ev = comdat any

$_ZNK6Square4areaEv = comdat any

$_ZNK6Square9perimeterEv = comdat any

$_ZN5ShapeD2Ev = comdat any

$_ZN6SquareD0Ev = comdat any

$_ZTV4Rect = comdat any

$_ZTV6Square = comdat any

@_ZZ4mainE8l_before = internal constant [11 x i8] c"mem.before\00", align 1
@_ZZ4mainE6l_area = internal constant [14 x i8] c"cpp.rect_area\00", align 1
@_ZZ4mainE7l_total = internal constant [16 x i8] c"cpp.total_score\00", align 16
@_ZZ4mainE7l_after = internal constant [10 x i8] c"mem.after\00", align 1
@_ZTV4Rect = linkonce_odr hidden unnamed_addr constant { [6 x ptr] } { [6 x ptr] [ptr null, ptr null, ptr @_ZNK4Rect4areaEv, ptr @_ZNK4Rect9perimeterEv, ptr @_ZN5ShapeD2Ev, ptr @_ZN4RectD0Ev] }, comdat, align 4
@_ZTV6Square = linkonce_odr hidden unnamed_addr constant { [6 x ptr] } { [6 x ptr] [ptr null, ptr null, ptr @_ZNK6Square4areaEv, ptr @_ZNK6Square9perimeterEv, ptr @_ZN5ShapeD2Ev, ptr @_ZN6SquareD0Ev] }, comdat, align 4

@__main_void = hidden alias i32 (), ptr @main

; Function Attrs: mustprogress norecurse nounwind
define hidden noundef i32 @main() #0 {
  %1 = alloca [2 x ptr], align 4
  tail call void @trace_mem_stats(ptr noundef nonnull @_ZZ4mainE8l_before, i32 noundef 10) #9
  %2 = tail call dereferenceable_or_null(12) ptr @malloc(i32 noundef 12) #10
  store ptr getelementptr inbounds inrange(-8, 16) (i8, ptr @_ZTV4Rect, i32 8), ptr %2, align 4, !tbaa !2
  %3 = getelementptr inbounds i8, ptr %2, i32 4
  store i32 6, ptr %3, align 4, !tbaa !5
  %4 = getelementptr inbounds i8, ptr %2, i32 8
  store i32 7, ptr %4, align 4, !tbaa !10
  %5 = tail call dereferenceable_or_null(8) ptr @malloc(i32 noundef 8) #10
  store ptr getelementptr inbounds inrange(-8, 16) (i8, ptr @_ZTV6Square, i32 8), ptr %5, align 4, !tbaa !2
  %6 = getelementptr inbounds i8, ptr %5, i32 4
  store i32 5, ptr %6, align 4, !tbaa !11
  tail call void @trace_i32(ptr noundef nonnull @_ZZ4mainE6l_area, i32 noundef 13, i32 noundef 42) #9
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %1) #9
  store ptr %2, ptr %1, align 4, !tbaa !13
  %7 = getelementptr inbounds i8, ptr %1, i32 4
  store ptr %5, ptr %7, align 4, !tbaa !13
  %8 = call fastcc noundef i32 @_ZL10sum_shapesPKPK5Shapem(ptr noundef nonnull %1)
  tail call void @trace_i32(ptr noundef nonnull @_ZZ4mainE7l_total, i32 noundef 15, i32 noundef %8) #9
  tail call void @free(ptr noundef %5)
  tail call void @free(ptr noundef %2)
  tail call void @trace_mem_stats(ptr noundef nonnull @_ZZ4mainE7l_after, i32 noundef 9) #9
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %1) #9
  ret i32 %8
}

declare void @trace_mem_stats(ptr noundef, i32 noundef) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #2

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i32 noundef) local_unnamed_addr #3

declare void @trace_i32(ptr noundef, i32 noundef, i32 noundef) local_unnamed_addr #1

; Function Attrs: mustprogress nounwind
define linkonce_odr hidden noundef i32 @_ZNK4Rect4areaEv(ptr noundef nonnull align 4 dereferenceable(12) %0) unnamed_addr #4 comdat {
  %2 = getelementptr inbounds i8, ptr %0, i32 4
  %3 = load i32, ptr %2, align 4, !tbaa !5
  %4 = getelementptr inbounds i8, ptr %0, i32 8
  %5 = load i32, ptr %4, align 4, !tbaa !10
  %6 = mul nsw i32 %5, %3
  ret i32 %6
}

; Function Attrs: mustprogress noinline norecurse nounwind
define internal fastcc noundef i32 @_ZL10sum_shapesPKPK5Shapem(ptr nocapture noundef readonly %0) unnamed_addr #5 {
  %2 = load ptr, ptr %0, align 4, !tbaa !13
  %3 = load ptr, ptr %2, align 4, !tbaa !2
  %4 = load ptr, ptr %3, align 4
  %5 = tail call noundef i32 %4(ptr noundef nonnull align 4 dereferenceable(4) %2) #9
  %6 = load ptr, ptr %0, align 4, !tbaa !13
  %7 = load ptr, ptr %6, align 4, !tbaa !2
  %8 = getelementptr inbounds i8, ptr %7, i32 4
  %9 = load ptr, ptr %8, align 4
  %10 = tail call noundef i32 %9(ptr noundef nonnull align 4 dereferenceable(4) %6) #9
  %11 = add i32 %5, %10
  %12 = getelementptr inbounds i8, ptr %0, i32 4
  %13 = load ptr, ptr %12, align 4, !tbaa !13
  %14 = load ptr, ptr %13, align 4, !tbaa !2
  %15 = load ptr, ptr %14, align 4
  %16 = tail call noundef i32 %15(ptr noundef nonnull align 4 dereferenceable(4) %13) #9
  %17 = load ptr, ptr %12, align 4, !tbaa !13
  %18 = load ptr, ptr %17, align 4, !tbaa !2
  %19 = getelementptr inbounds i8, ptr %18, i32 4
  %20 = load ptr, ptr %19, align 4
  %21 = tail call noundef i32 %20(ptr noundef nonnull align 4 dereferenceable(4) %17) #9
  %22 = add i32 %16, %11
  %23 = add i32 %22, %21
  ret i32 %23
}

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #2

; Function Attrs: mustprogress nounwind
define linkonce_odr hidden noundef i32 @_ZNK4Rect9perimeterEv(ptr noundef nonnull align 4 dereferenceable(12) %0) unnamed_addr #4 comdat {
  %2 = getelementptr inbounds i8, ptr %0, i32 4
  %3 = load i32, ptr %2, align 4, !tbaa !5
  %4 = getelementptr inbounds i8, ptr %0, i32 8
  %5 = load i32, ptr %4, align 4, !tbaa !10
  %6 = add nsw i32 %5, %3
  %7 = shl nsw i32 %6, 1
  ret i32 %7
}

; Function Attrs: inlinehint mustprogress nounwind
define linkonce_odr hidden void @_ZN4RectD0Ev(ptr noundef nonnull align 4 dereferenceable(12) %0) unnamed_addr #7 comdat {
  tail call void @_ZdlPvm(ptr noundef nonnull %0, i32 noundef 12) #11
  ret void
}

; Function Attrs: nobuiltin nounwind
declare void @_ZdlPvm(ptr noundef, i32 noundef) local_unnamed_addr #8

; Function Attrs: mustprogress nounwind
define linkonce_odr hidden noundef i32 @_ZNK6Square4areaEv(ptr noundef nonnull align 4 dereferenceable(8) %0) unnamed_addr #4 comdat {
  %2 = getelementptr inbounds i8, ptr %0, i32 4
  %3 = load i32, ptr %2, align 4, !tbaa !11
  %4 = mul nsw i32 %3, %3
  ret i32 %4
}

; Function Attrs: mustprogress nounwind
define linkonce_odr hidden noundef i32 @_ZNK6Square9perimeterEv(ptr noundef nonnull align 4 dereferenceable(8) %0) unnamed_addr #4 comdat {
  %2 = getelementptr inbounds i8, ptr %0, i32 4
  %3 = load i32, ptr %2, align 4, !tbaa !11
  %4 = shl nsw i32 %3, 2
  ret i32 %4
}

; Function Attrs: mustprogress nounwind
define linkonce_odr hidden noundef ptr @_ZN5ShapeD2Ev(ptr noundef nonnull returned align 4 dereferenceable(4) %0) unnamed_addr #4 comdat {
  ret ptr %0
}

; Function Attrs: inlinehint mustprogress nounwind
define linkonce_odr hidden void @_ZN6SquareD0Ev(ptr noundef nonnull align 4 dereferenceable(8) %0) unnamed_addr #7 comdat {
  tail call void @_ZdlPvm(ptr noundef nonnull %0, i32 noundef 8) #11
  ret void
}

attributes #0 = { mustprogress norecurse nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" "wasm-import-module"="host" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #4 = { mustprogress nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #5 = { mustprogress noinline norecurse nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #6 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #7 = { inlinehint mustprogress nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #8 = { nobuiltin nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #9 = { nounwind }
attributes #10 = { allocsize(0) }
attributes #11 = { builtin nounwind }

!llvm.module.flags = !{!0}
!llvm.ident = !{!1}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{!"Debian clang version 19.1.7 (3+b1)"}
!2 = !{!3, !3, i64 0}
!3 = !{!"vtable pointer", !4, i64 0}
!4 = !{!"Simple C++ TBAA"}
!5 = !{!6, !8, i64 4}
!6 = !{!"_ZTS4Rect", !7, i64 0, !8, i64 4, !8, i64 8}
!7 = !{!"_ZTS5Shape"}
!8 = !{!"int", !9, i64 0}
!9 = !{!"omnipotent char", !4, i64 0}
!10 = !{!6, !8, i64 8}
!11 = !{!12, !8, i64 4}
!12 = !{!"_ZTS6Square", !7, i64 0, !8, i64 4}
!13 = !{!14, !14, i64 0}
!14 = !{!"any pointer", !9, i64 0}
