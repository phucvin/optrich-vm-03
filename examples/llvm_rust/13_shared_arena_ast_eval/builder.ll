; ModuleID = 'builder.cd566ebe4d6d6226-cgu.0'
source_filename = "builder.cd566ebe4d6d6226-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; builder::make_node
; Function Attrs: noinline nounwind uwtable
define internal fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef range(i32 0, 3) %kind, i32 noundef range(i32 0, 11) %val, ptr noundef %lhs, ptr noundef %rhs) unnamed_addr #0 !guid !4 {
start:
  %_7 = tail call noundef ptr @arena_alloc(ptr noundef %a, i32 noundef 24) #2
  store i32 %kind, ptr %_7, align 8
  %0 = getelementptr inbounds nuw i8, ptr %_7, i64 4
  store i32 %val, ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %_7, i64 8
  store ptr %lhs, ptr %1, align 8
  %2 = getelementptr inbounds nuw i8, ptr %_7, i64 16
  store ptr %rhs, ptr %2, align 8
  ret ptr %_7
}

; Function Attrs: nounwind uwtable
define noundef ptr @build_sample_ast(ptr noundef %a) unnamed_addr #1 !guid !5 {
start:
; call builder::make_node
  %n3 = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 0, i32 noundef 3, ptr noundef null, ptr noundef null) #2
; call builder::make_node
  %n4 = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 0, i32 noundef 4, ptr noundef null, ptr noundef null) #2
; call builder::make_node
  %n10 = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 0, i32 noundef 10, ptr noundef null, ptr noundef null) #2
; call builder::make_node
  %n2 = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 0, i32 noundef 2, ptr noundef null, ptr noundef null) #2
; call builder::make_node
  %left = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 1, i32 noundef 0, ptr noundef %n3, ptr noundef %n4) #2
; call builder::make_node
  %right = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 1, i32 noundef 0, ptr noundef %n10, ptr noundef %n2) #2
; call builder::make_node
  %_0 = tail call fastcc noundef ptr @_RNvCshD0skVYyP7m_7builder9make_node(ptr noundef %a, i32 noundef 2, i32 noundef 0, ptr noundef %left, ptr noundef %right) #2
  ret ptr %_0
}

; Function Attrs: nounwind uwtable
declare noundef ptr @arena_alloc(ptr noundef, i32 noundef) unnamed_addr #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 2341233649750778089}
!5 = !{i64 -6103867410741381836}
