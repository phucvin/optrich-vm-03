; ModuleID = 'ringbuf.ca56bcecbbab36a9-cgu.0'
source_filename = "ringbuf.ca56bcecbbab36a9-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_b1c000cd4f819d38fdae04c2f4f92ae8 = private unnamed_addr constant [33 x i8] c"10_shared_ring_buffer/ringbuf.rs\00", align 1, !guid !0
@alloc_a24aab814d15c85de55e7e97cb1d4841 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_b1c000cd4f819d38fdae04c2f4f92ae8, [16 x i8] c" \00\00\00\00\00\00\00#\00\00\00\16\00\00\00" }>, align 8, !guid !1
@alloc_34198e9b4ca0f617dfa60b4e574f258c = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_b1c000cd4f819d38fdae04c2f4f92ae8, [16 x i8] c" \00\00\00\00\00\00\00\15\00\00\00\16\00\00\00" }>, align 8, !guid !2

; Function Attrs: nounwind uwtable
define noundef range(i32 -1, 256) i32 @ring_pop_byte(ptr nofree noundef captures(none) %rb) unnamed_addr #0 !guid !7 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %rb, i64 20
  %_2 = load i32, ptr %0, align 4, !noundef !8
  %1 = icmp eq i32 %_2, 0
  br i1 %1, label %bb4, label %bb2

bb2:                                              ; preds = %start
  %2 = getelementptr inbounds nuw i8, ptr %rb, i64 8
  %_9 = load i32, ptr %2, align 8, !noundef !8
  %_10 = icmp eq i32 %_9, 0
  br i1 %_10, label %panic, label %bb3

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.0.0 = phi i32 [ %6, %bb3 ], [ -1, %start ]
  ret i32 %_0.sroa.0.0

bb3:                                              ; preds = %bb2
  %3 = getelementptr inbounds nuw i8, ptr %rb, i64 12
  %head = load i32, ptr %3, align 4, !noundef !8
  %_8 = add i32 %head, 1
  %_6 = load ptr, ptr %rb, align 8, !noundef !8
  %_7 = zext i32 %head to i64
  %_5 = getelementptr inbounds nuw i8, ptr %_6, i64 %_7
  %b = load i8, ptr %_5, align 1, !noundef !8
  %4 = urem i32 %_8, %_9
  store i32 %4, ptr %3, align 4
  %5 = add i32 %_2, -1
  store i32 %5, ptr %0, align 4
  %6 = zext i8 %b to i32
  br label %bb4

panic:                                            ; preds = %bb2
; call core::panicking::panic_const::panic_const_rem_by_zero
  tail call void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const23panic_const_rem_by_zero(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_a24aab814d15c85de55e7e97cb1d4841) #2
  unreachable
}

; Function Attrs: nounwind uwtable
define noundef range(i32 0, 2) i32 @ring_push_byte(ptr nofree noundef captures(none) %rb, i8 noundef %b) unnamed_addr #0 !guid !9 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %rb, i64 20
  %_4 = load i32, ptr %0, align 4, !noundef !8
  %1 = getelementptr inbounds nuw i8, ptr %rb, i64 8
  %_5 = load i32, ptr %1, align 8, !noundef !8
  %_3 = icmp eq i32 %_4, %_5
  br i1 %_3, label %bb4, label %bb2

bb2:                                              ; preds = %start
  %2 = getelementptr inbounds nuw i8, ptr %rb, i64 16
  %tail = load i32, ptr %2, align 8, !noundef !8
  %_8 = load ptr, ptr %rb, align 8, !noundef !8
  %_9 = zext i32 %tail to i64
  %_7 = getelementptr inbounds nuw i8, ptr %_8, i64 %_9
  store i8 %b, ptr %_7, align 1
  %_11 = load i32, ptr %1, align 8, !noundef !8
  %_12 = icmp eq i32 %_11, 0
  br i1 %_12, label %panic, label %bb3

bb3:                                              ; preds = %bb2
  %_10 = add i32 %tail, 1
  %3 = urem i32 %_10, %_11
  store i32 %3, ptr %2, align 8
  %4 = load i32, ptr %0, align 4, !noundef !8
  %5 = add i32 %4, 1
  store i32 %5, ptr %0, align 4
  br label %bb4

panic:                                            ; preds = %bb2
; call core::panicking::panic_const::panic_const_rem_by_zero
  tail call void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const23panic_const_rem_by_zero(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_34198e9b4ca0f617dfa60b4e574f258c) #2
  unreachable

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.0.0 = phi i32 [ 1, %bb3 ], [ 0, %start ]
  ret i32 %_0.sroa.0.0
}

; core::panicking::panic_const::panic_const_rem_by_zero
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const23panic_const_rem_by_zero(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #1

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { noreturn nounwind }

!llvm.module.flags = !{!3, !4, !5}
!llvm.ident = !{!6}

!0 = !{i64 -1732118680942016769}
!1 = !{i64 3269880772665498631}
!2 = !{i64 -2097867979229860103}
!3 = !{i32 8, !"PIC Level", i32 2}
!4 = !{i32 7, !"uwtable", i32 2}
!5 = !{i32 7, !"frame-pointer", i32 1}
!6 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!7 = !{i64 7953330172867430721}
!8 = !{}
!9 = !{i64 6522417582969369519}
