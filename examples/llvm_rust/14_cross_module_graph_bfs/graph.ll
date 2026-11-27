; ModuleID = 'graph.a41cc8d8da60b60-cgu.0'
source_filename = "graph.a41cc8d8da60b60-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@_RNvCsSB4ogwiMxM_5graph5EDGES = internal constant [24 x i8] c"\01\00\00\00\02\00\00\00\03\00\00\00\03\00\00\00\04\00\00\00\04\00\00\00", align 4, !guid !0
@_RNvCsSB4ogwiMxM_5graph7OFFSETS = internal constant [24 x i8] c"\00\00\00\00\02\00\00\00\03\00\00\00\05\00\00\00\06\00\00\00\06\00\00\00", align 4, !guid !1

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) uwtable
define void @get_sample_graph(ptr nofree noundef writeonly captures(none) initializes((0, 4), (8, 24)) %out) unnamed_addr #0 !guid !6 {
start:
  store i32 5, ptr %out, align 8
  %0 = getelementptr inbounds nuw i8, ptr %out, i64 8
  store ptr @_RNvCsSB4ogwiMxM_5graph7OFFSETS, ptr %0, align 8
  %1 = getelementptr inbounds nuw i8, ptr %out, i64 16
  store ptr @_RNvCsSB4ogwiMxM_5graph5EDGES, ptr %1, align 8
  ret void
}

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }

!llvm.module.flags = !{!2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i64 -4062604829400332123}
!1 = !{i64 -6989014660892461825}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 1}
!5 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!6 = !{i64 849538229468015956}
