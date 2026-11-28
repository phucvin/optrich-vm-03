; ModuleID = '01_scalars_cfg_and_phi.ab5fe7740b6e9d2d-cgu.0'
source_filename = "01_scalars_cfg_and_phi.ab5fe7740b6e9d2d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_9fdaed080098daf3f5db093c87dc3bc9 = private unnamed_addr constant [45 x i8] c"examples/llvm_rust/01_scalars_cfg_and_phi.rs\00", align 1, !guid !0
@alloc_a1ff2ae8ff61cfce75c06f6cab159df6 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_9fdaed080098daf3f5db093c87dc3bc9, [16 x i8] c",\00\00\00\00\00\00\00 \00\00\00\1A\00\00\00" }>, align 8, !guid !1
@alloc_3e8127a0080dc0e15f0fe82a16145fd1 = private unnamed_addr constant [5 x i8] c"fib10", align 1, !guid !2
@alloc_117ff4180158c6cec9261fdb2b254639 = private unnamed_addr constant [6 x i8] c"op_add", align 1, !guid !3
@alloc_7ced08b9f906ae5e497da7c7ac7076c5 = private unnamed_addr constant [6 x i8] c"op_mul", align 1, !guid !4
@alloc_a8e15f605e71e0f9adb68bed591a3106 = private unnamed_addr constant [6 x i8] c"op_xor", align 1, !guid !5
@alloc_16ed8eacd08657a14856cae9c441c776 = private unnamed_addr constant [7 x i8] c"sat_sum", align 1, !guid !6
@alloc_d975bacbd8c26838f5cb26807b831b6b = private unnamed_addr constant [5 x i8] c"ratio", align 1, !guid !7

; Function Attrs: noinline nounwind uwtable
define noundef i32 @classify_op(i8 noundef %op, i32 noundef %x, i32 noundef %y) unnamed_addr #0 !guid !12 {
start:
  switch i8 %op, label %bb1 [
    i8 0, label %bb5
    i8 1, label %bb4
    i8 2, label %bb3
    i8 3, label %bb2
  ]

bb1:                                              ; preds = %start
  %_8 = xor i32 %y, %x
  %0 = and i32 %_8, 255
  br label %bb11

bb5:                                              ; preds = %start
  %1 = add i32 %y, %x
  br label %bb11

bb4:                                              ; preds = %start
  %2 = sub i32 %x, %y
  br label %bb11

bb3:                                              ; preds = %start
  %3 = mul i32 %y, %x
  br label %bb11

bb2:                                              ; preds = %start
  %4 = icmp eq i32 %y, 0
  br i1 %4, label %bb11, label %bb7

bb11:                                             ; preds = %bb2, %bb8, %bb1, %bb3, %bb4, %bb5
  %_0.sroa.0.0 = phi i32 [ %0, %bb1 ], [ %1, %bb5 ], [ %2, %bb4 ], [ %3, %bb3 ], [ %5, %bb8 ], [ -1, %bb2 ]
  ret i32 %_0.sroa.0.0

bb7:                                              ; preds = %bb2
  %_5 = icmp eq i32 %y, -1
  %_6 = icmp eq i32 %x, -2147483648
  %_7 = and i1 %_6, %_5
  br i1 %_7, label %panic1, label %bb8

bb8:                                              ; preds = %bb7
  %5 = sdiv i32 %x, %y
  br label %bb11

panic1:                                           ; preds = %bb7
; call core::panicking::panic_const::panic_const_div_overflow
  tail call void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_a1ff2ae8ff61cfce75c06f6cab159df6) #6
  unreachable
}

; Function Attrs: nofree noinline norecurse nosync nounwind memory(none) uwtable
define noundef i32 @fib(i32 noundef %n) unnamed_addr #1 !guid !13 {
start:
  %_2 = icmp slt i32 %n, 2
  br i1 %_2, label %bb6, label %bb4

bb4:                                              ; preds = %start, %bb4
  %b.sroa.0.06 = phi i32 [ %next, %bb4 ], [ 1, %start ]
  %a.sroa.0.05 = phi i32 [ %b.sroa.0.06, %bb4 ], [ 0, %start ]
  %i.sroa.0.04 = phi i32 [ %0, %bb4 ], [ 2, %start ]
  %next = add i32 %b.sroa.0.06, %a.sroa.0.05
  %0 = add i32 %i.sroa.0.04, 1
  %_5.not = icmp sgt i32 %0, %n
  br i1 %_5.not, label %bb6, label %bb4

bb6:                                              ; preds = %bb4, %start
  %b.sroa.0.1 = phi i32 [ %n, %start ], [ %next, %bb4 ]
  ret i32 %b.sroa.0.1
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #2 !guid !14 {
start:
  %f10 = tail call noundef i32 @fib(i32 noundef 10) #7
  %c0 = tail call noundef i32 @classify_op(i8 noundef 0, i32 noundef 17, i32 noundef 25) #7
  %c2 = tail call noundef i32 @classify_op(i8 noundef 2, i32 noundef 6, i32 noundef 7) #7
  %c9 = tail call noundef i32 @classify_op(i8 noundef 9, i32 noundef 53, i32 noundef 15) #7
  %sat = tail call noundef i64 @sat_casts(double noundef 1.000000e+20, double noundef -1.250000e+01) #7
  %_7 = sitofp i32 %f10 to double
  %ratio = fmul nnan double %_7, 5.000000e-01
  tail call void @trace_i32(ptr noundef nonnull @alloc_3e8127a0080dc0e15f0fe82a16145fd1, i64 noundef 5, i32 noundef %f10) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_117ff4180158c6cec9261fdb2b254639, i64 noundef 6, i32 noundef %c0) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_7ced08b9f906ae5e497da7c7ac7076c5, i64 noundef 6, i32 noundef %c2) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_a8e15f605e71e0f9adb68bed591a3106, i64 noundef 6, i32 noundef %c9) #7
  tail call void @trace_i64(ptr noundef nonnull @alloc_16ed8eacd08657a14856cae9c441c776, i64 noundef 7, i64 noundef %sat) #7
  tail call void @trace_f64(ptr noundef nonnull @alloc_d975bacbd8c26838f5cb26807b831b6b, i64 noundef 5, double noundef %ratio) #7
  %_15 = add i32 %c0, %f10
  %_14 = add i32 %_15, %c2
  %_0 = add i32 %_14, %c9
  ret i32 %_0
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef range(i64 -2147483648, 6442450943) i64 @sat_casts(double noundef %a, double noundef %b) unnamed_addr #3 !guid !15 {
start:
  %hi = tail call i32 @llvm.fptosi.sat.i32.f64(double %a)
  %lo = tail call i32 @llvm.fptoui.sat.i32.f64(double %b)
  %_5 = sext i32 %hi to i64
  %_6 = zext i32 %lo to i64
  %_0 = add nsw i64 %_6, %_5
  ret i64 %_0
}

; core::panicking::panic_const::panic_const_div_overflow
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #2

; Function Attrs: nounwind uwtable
declare void @trace_i64(ptr noundef, i64 noundef, i64 noundef) unnamed_addr #2

; Function Attrs: nounwind uwtable
declare void @trace_f64(ptr noundef, i64 noundef, double noundef) unnamed_addr #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptosi.sat.i32.f64(double) #5

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fptoui.sat.i32.f64(double) #5

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nofree noinline norecurse nosync nounwind memory(none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { noreturn nounwind }
attributes #7 = { nounwind }

!llvm.module.flags = !{!8, !9, !10}
!llvm.ident = !{!11}

!0 = !{i64 -1123436032669194998}
!1 = !{i64 8364945111273942874}
!2 = !{i64 -2946422845602905214}
!3 = !{i64 3137820884293080151}
!4 = !{i64 2825612554383407947}
!5 = !{i64 4604734654806586483}
!6 = !{i64 -1537032324873179752}
!7 = !{i64 4763709493759945213}
!8 = !{i32 8, !"PIC Level", i32 2}
!9 = !{i32 7, !"uwtable", i32 2}
!10 = !{i32 7, !"frame-pointer", i32 1}
!11 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!12 = !{i64 2104168978769727167}
!13 = !{i64 8667248078361406812}
!14 = !{i64 -2624081020897602054}
!15 = !{i64 -3098184734258408559}
