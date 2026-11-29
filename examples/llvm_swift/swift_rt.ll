; ModuleID = 'examples/llvm_swift/swift_rt.c'
source_filename = "examples/llvm_swift/swift_rt.c"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

; Function Attrs: mustprogress nofree nounwind willreturn memory(write, argmem: none, inaccessiblemem: readwrite)
define hidden noalias noundef ptr @swift_allocObject(ptr noundef %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #0 {
  %4 = tail call ptr @malloc(i64 noundef %1) #11
  store ptr %0, ptr %4, align 8, !tbaa !2
  %5 = getelementptr inbounds i8, ptr %4, i64 8
  store i64 1, ptr %5, align 8, !tbaa !8
  ret ptr %4
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #1

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define hidden noundef ptr @swift_initStackObject(ptr noundef %0, ptr noundef returned writeonly %1) local_unnamed_addr #2 {
  store ptr %0, ptr %1, align 8, !tbaa !2
  %3 = getelementptr inbounds i8, ptr %1, i64 8
  store i64 -9223372036854775807, ptr %3, align 8, !tbaa !8
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define hidden noundef ptr @swift_initStaticObject(ptr noundef %0, ptr noundef returned writeonly %1) local_unnamed_addr #2 {
  store ptr %0, ptr %1, align 8, !tbaa !2
  %3 = getelementptr inbounds i8, ptr %1, i64 8
  store i64 -1, ptr %3, align 8, !tbaa !8
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite)
define hidden noundef ptr @swift_retain(ptr noundef returned %0) local_unnamed_addr #3 {
  %2 = icmp eq ptr %0, null
  %3 = icmp sle ptr %0, inttoptr (i64 -1 to ptr)
  %4 = or i1 %2, %3
  br i1 %4, label %12, label %5

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load i64, ptr %6, align 8, !tbaa !8
  %8 = and i64 %7, 9223372036854775807
  %9 = icmp eq i64 %8, 9223372036854775807
  br i1 %9, label %12, label %10

10:                                               ; preds = %5
  %11 = add nsw i64 %7, 1
  store i64 %11, ptr %6, align 8, !tbaa !8
  br label %12

12:                                               ; preds = %10, %5, %1
  ret ptr %0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite)
define hidden noundef ptr @swift_retain_n(ptr noundef returned %0, i32 noundef %1) local_unnamed_addr #3 {
  %3 = icmp eq ptr %0, null
  %4 = icmp sle ptr %0, inttoptr (i64 -1 to ptr)
  %5 = or i1 %3, %4
  br i1 %5, label %14, label %6

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 8
  %8 = load i64, ptr %7, align 8, !tbaa !8
  %9 = and i64 %8, 9223372036854775807
  %10 = icmp eq i64 %9, 9223372036854775807
  br i1 %10, label %14, label %11

11:                                               ; preds = %6
  %12 = zext i32 %1 to i64
  %13 = add nsw i64 %8, %12
  store i64 %13, ptr %7, align 8, !tbaa !8
  br label %14

14:                                               ; preds = %11, %6, %2
  ret ptr %0
}

; Function Attrs: nounwind
define hidden void @swift_release_n(ptr noundef %0, i32 noundef %1) local_unnamed_addr #4 {
  %3 = icmp eq ptr %0, null
  %4 = icmp sle ptr %0, inttoptr (i64 -1 to ptr)
  %5 = or i1 %3, %4
  br i1 %5, label %21, label %6

6:                                                ; preds = %2
  %7 = getelementptr inbounds i8, ptr %0, i64 8
  %8 = load i64, ptr %7, align 8, !tbaa !8
  %9 = and i64 %8, 9223372036854775807
  %10 = icmp eq i64 %9, 9223372036854775807
  br i1 %10, label %21, label %11

11:                                               ; preds = %6
  %12 = zext i32 %1 to i64
  %13 = sub nsw i64 %8, %12
  store i64 %13, ptr %7, align 8, !tbaa !8
  %14 = and i64 %13, 9223372036854775807
  %15 = icmp eq i64 %14, 0
  br i1 %15, label %16, label %21

16:                                               ; preds = %11
  %17 = or i64 %8, 9223372036854775807
  store i64 %17, ptr %7, align 8, !tbaa !8
  %18 = load ptr, ptr %0, align 8, !tbaa !2
  %19 = getelementptr inbounds i8, ptr %18, i64 8
  %20 = load ptr, ptr %19, align 8, !tbaa !9
  tail call void %20(ptr noundef nonnull %0) #12
  br label %21

21:                                               ; preds = %6, %16, %11, %2
  ret void
}

; Function Attrs: nounwind
define hidden void @swift_release(ptr noundef %0) local_unnamed_addr #4 {
  %2 = icmp eq ptr %0, null
  %3 = icmp sle ptr %0, inttoptr (i64 -1 to ptr)
  %4 = or i1 %2, %3
  br i1 %4, label %19, label %5

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load i64, ptr %6, align 8, !tbaa !8
  %8 = and i64 %7, 9223372036854775807
  %9 = icmp eq i64 %8, 9223372036854775807
  br i1 %9, label %19, label %10

10:                                               ; preds = %5
  %11 = add nsw i64 %7, -1
  store i64 %11, ptr %6, align 8, !tbaa !8
  %12 = and i64 %11, 9223372036854775807
  %13 = icmp eq i64 %12, 0
  br i1 %13, label %14, label %19

14:                                               ; preds = %10
  %15 = or i64 %7, 9223372036854775807
  store i64 %15, ptr %6, align 8, !tbaa !8
  %16 = load ptr, ptr %0, align 8, !tbaa !2
  %17 = getelementptr inbounds i8, ptr %16, i64 8
  %18 = load ptr, ptr %17, align 8, !tbaa !9
  tail call void %18(ptr noundef nonnull %0) #12
  br label %19

19:                                               ; preds = %1, %5, %10, %14
  ret void
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define hidden void @swift_deallocObject(ptr nocapture noundef %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #5 {
  tail call void @free(ptr noundef %0)
  ret void
}

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #6

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define hidden void @swift_deallocClassInstance(ptr nocapture noundef %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #5 {
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load i64, ptr %4, align 8, !tbaa !8
  %6 = icmp sgt i64 %5, -1
  br i1 %6, label %7, label %8

7:                                                ; preds = %3
  tail call void @free(ptr noundef nonnull %0)
  br label %8

8:                                                ; preds = %7, %3
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define hidden zeroext range(i8 0, 2) i8 @swift_isUniquelyReferenced_nonNull_native(ptr nocapture noundef readonly %0) local_unnamed_addr #7 {
  %2 = getelementptr inbounds i8, ptr %0, i64 8
  %3 = load i64, ptr %2, align 8, !tbaa !8
  %4 = icmp eq i64 %3, 1
  %5 = zext i1 %4 to i8
  ret i8 %5
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define hidden zeroext range(i8 0, 2) i8 @swift_isUniquelyReferenced_native(ptr noundef readonly %0) local_unnamed_addr #7 {
  %2 = icmp eq ptr %0, null
  %3 = icmp sle ptr %0, inttoptr (i64 -1 to ptr)
  %4 = or i1 %2, %3
  br i1 %4, label %10, label %5

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load i64, ptr %6, align 8, !tbaa !8
  %8 = icmp eq i64 %7, 1
  %9 = zext i1 %8 to i8
  br label %10

10:                                               ; preds = %1, %5
  %11 = phi i8 [ %9, %5 ], [ 0, %1 ]
  ret i8 %11
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define hidden range(i64 0, -9223372036854775808) i64 @swift_retainCount(ptr noundef readonly %0) local_unnamed_addr #7 {
  %2 = icmp eq ptr %0, null
  %3 = icmp sle ptr %0, inttoptr (i64 -1 to ptr)
  %4 = or i1 %2, %3
  br i1 %4, label %9, label %5

5:                                                ; preds = %1
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load i64, ptr %6, align 8, !tbaa !8
  %8 = and i64 %7, 9223372036854775807
  br label %9

9:                                                ; preds = %1, %5
  %10 = phi i64 [ %8, %5 ], [ 0, %1 ]
  ret i64 %10
}

; Function Attrs: nofree norecurse nosync nounwind memory(read, inaccessiblemem: none)
define hidden noundef ptr @swift_dynamicCastClass(ptr noundef readonly %0, ptr noundef readnone %1) local_unnamed_addr #8 {
  %3 = icmp eq ptr %0, null
  br i1 %3, label %10, label %4

4:                                                ; preds = %2, %8
  %5 = phi ptr [ %6, %8 ], [ %0, %2 ]
  %6 = load ptr, ptr %5, align 8, !tbaa !11
  %7 = icmp eq ptr %6, null
  br i1 %7, label %10, label %8

8:                                                ; preds = %4
  %9 = icmp eq ptr %6, %1
  br i1 %9, label %10, label %4, !llvm.loop !12

10:                                               ; preds = %8, %4, %2
  %11 = phi ptr [ null, %2 ], [ null, %4 ], [ %0, %8 ]
  ret ptr %11
}

; Function Attrs: mustprogress nofree nounwind willreturn memory(inaccessiblemem: readwrite)
define hidden noalias noundef ptr @swift_slowAlloc(i64 noundef %0, i64 noundef %1) local_unnamed_addr #9 {
  %3 = tail call ptr @malloc(i64 noundef %0) #11
  ret ptr %3
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define hidden void @swift_slowDealloc(ptr nocapture noundef %0, i64 noundef %1, i64 noundef %2) local_unnamed_addr #5 {
  tail call void @free(ptr noundef %0)
  ret void
}

; Function Attrs: nounwind
define hidden void @swift_once(ptr nocapture noundef %0, ptr nocapture noundef readonly %1, ptr noundef %2) local_unnamed_addr #4 {
  %4 = load i64, ptr %0, align 8, !tbaa !14
  %5 = icmp slt i64 %4, 0
  br i1 %5, label %7, label %6

6:                                                ; preds = %3
  store i64 1, ptr %0, align 8, !tbaa !14
  tail call void %1(ptr noundef %2) #12
  store i64 -1, ptr %0, align 8, !tbaa !14
  br label %7

7:                                                ; preds = %3, %6
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden void @swift_beginAccess(ptr nocapture noundef readnone %0, ptr nocapture noundef readnone %1, i64 noundef %2, ptr nocapture noundef readnone %3) local_unnamed_addr #10 {
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden void @swift_endAccess(ptr nocapture noundef readnone %0) local_unnamed_addr #10 {
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define hidden void @swift_setDeallocating(ptr nocapture noundef readnone %0) local_unnamed_addr #10 {
  ret void
}

attributes #0 = { mustprogress nofree nounwind willreturn memory(write, argmem: none, inaccessiblemem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #2 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #3 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #5 = { mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #6 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #7 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #8 = { nofree norecurse nosync nounwind memory(read, inaccessiblemem: none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #9 = { mustprogress nofree nounwind willreturn memory(inaccessiblemem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #10 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #11 = { allocsize(0) }
attributes #12 = { nounwind }

!llvm.module.flags = !{!0}
!llvm.ident = !{!1}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{!"Debian clang version 19.1.7 (3+b1)"}
!2 = !{!3, !4, i64 0}
!3 = !{!"HeapObject", !4, i64 0, !7, i64 8}
!4 = !{!"any pointer", !5, i64 0}
!5 = !{!"omnipotent char", !6, i64 0}
!6 = !{!"Simple C/C++ TBAA"}
!7 = !{!"long long", !5, i64 0}
!8 = !{!3, !7, i64 8}
!9 = !{!10, !4, i64 8}
!10 = !{!"HeapMetadata", !4, i64 0, !4, i64 8}
!11 = !{!4, !4, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = !{!7, !7, i64 0}
