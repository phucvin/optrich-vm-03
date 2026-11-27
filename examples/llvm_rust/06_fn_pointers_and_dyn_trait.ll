; ModuleID = '06_fn_pointers_and_dyn_trait.e278cf7679d32a15-cgu.0'
source_filename = "06_fn_pointers_and_dyn_trait.e278cf7679d32a15-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@vtable.0 = private unnamed_addr constant <{ [24 x i8], ptr }> <{ [24 x i8] c"\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00", ptr @_RNvXCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_traitNtB2_5AdderNtB2_2Op5apply }>, align 8, !guid !0
@vtable.1 = private unnamed_addr constant <{ [24 x i8], ptr }> <{ [24 x i8] c"\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00", ptr @_RNvXs_Csjrvi2pudFPZ_28_06_fn_pointers_and_dyn_traitNtB4_10MultiplierNtB4_2Op5apply }>, align 8, !guid !1
@alloc_1613cfe9e04a128e4a1ce6f15db12dab = private unnamed_addr constant [7 x i8] c"fn_some", align 1, !guid !2
@alloc_27108293204b9f08a6b1ece81d5350d7 = private unnamed_addr constant [7 x i8] c"fn_none", align 1, !guid !3
@alloc_fe5850eb2fe46d47af75bdd93a21fc26 = private unnamed_addr constant [7 x i8] c"dyn_add", align 1, !guid !4
@alloc_e97b09953e5a5a1a5961439f020d35b5 = private unnamed_addr constant [7 x i8] c"dyn_mul", align 1, !guid !5

; 06_fn_pointers_and_dyn_trait::apply_opt_fn
; Function Attrs: noinline nounwind uwtable
define internal fastcc noundef i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait12apply_opt_fn(ptr nofree noundef readonly captures(address_is_null) %0) unnamed_addr #0 !guid !10 {
start:
  %.not = icmp eq ptr %0, null
  br i1 %.not, label %bb5, label %bb3

bb3:                                              ; preds = %start
  %1 = tail call noundef i32 %0(i32 noundef 15) #5, !callees !11
  br label %bb5

bb5:                                              ; preds = %start, %bb3
  %_0.sroa.0.0 = phi i32 [ %1, %bb3 ], [ 15, %start ]
  ret i32 %_0.sroa.0.0
}

; 06_fn_pointers_and_dyn_trait::double
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal noundef range(i32 0, -1) i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait6double(i32 noundef %x) unnamed_addr #1 !guid !12 {
start:
  %_0 = shl i32 %x, 1
  ret i32 %_0
}

; 06_fn_pointers_and_dyn_trait::run_dyn
; Function Attrs: noinline nounwind uwtable
define internal fastcc noundef i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait7run_dyn(ptr noundef nonnull %op.0, ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(32) %op.1, i32 noundef %x) unnamed_addr #0 !guid !13 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %op.1, i64 24
  %1 = load ptr, ptr %0, align 8, !invariant.load !14, !nonnull !14
  %_0 = tail call noundef i32 %1(ptr noundef nonnull %op.0, i32 noundef %x) #5
  ret i32 %_0
}

; <06_fn_pointers_and_dyn_trait::Adder as 06_fn_pointers_and_dyn_trait::Op>::apply
; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define internal noundef i32 @_RNvXCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_traitNtB2_5AdderNtB2_2Op5apply(ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(4) %self, i32 noundef %x) unnamed_addr #2 !guid !15 {
start:
  %_3 = load i32, ptr %self, align 4, !noundef !14
  %_0 = add i32 %_3, %x
  ret i32 %_0
}

; <06_fn_pointers_and_dyn_trait::Multiplier as 06_fn_pointers_and_dyn_trait::Op>::apply
; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define internal noundef i32 @_RNvXs_Csjrvi2pudFPZ_28_06_fn_pointers_and_dyn_traitNtB4_10MultiplierNtB4_2Op5apply(ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(4) %self, i32 noundef %x) unnamed_addr #2 !guid !16 {
start:
  %_3 = load i32, ptr %self, align 4, !noundef !14
  %_0 = mul i32 %_3, %x
  ret i32 %_0
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #3 !guid !17 {
start:
  %mul = alloca [4 x i8], align 4
  %add = alloca [4 x i8], align 4
; call 06_fn_pointers_and_dyn_trait::apply_opt_fn
  %f1 = tail call fastcc noundef i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait12apply_opt_fn(ptr noundef nonnull @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait6double) #5
; call 06_fn_pointers_and_dyn_trait::apply_opt_fn
  %f2 = tail call fastcc noundef i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait12apply_opt_fn(ptr noundef null) #5
  call void @llvm.lifetime.start.p0(ptr nonnull %add)
  store i32 10, ptr %add, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %mul)
  store i32 4, ptr %mul, align 4
; call 06_fn_pointers_and_dyn_trait::run_dyn
  %d1 = call fastcc noundef i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait7run_dyn(ptr noundef nonnull %add, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(32) @vtable.0, i32 noundef %f1) #5
; call 06_fn_pointers_and_dyn_trait::run_dyn
  %d2 = call fastcc noundef i32 @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait7run_dyn(ptr noundef nonnull %mul, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(32) @vtable.1, i32 noundef %d1) #5
  call void @trace_i32(ptr noundef nonnull @alloc_1613cfe9e04a128e4a1ce6f15db12dab, i64 noundef 7, i32 noundef %f1) #5
  call void @trace_i32(ptr noundef nonnull @alloc_27108293204b9f08a6b1ece81d5350d7, i64 noundef 7, i32 noundef %f2) #5
  call void @trace_i32(ptr noundef nonnull @alloc_fe5850eb2fe46d47af75bdd93a21fc26, i64 noundef 7, i32 noundef %d1) #5
  call void @trace_i32(ptr noundef nonnull @alloc_e97b09953e5a5a1a5961439f020d35b5, i64 noundef 7, i32 noundef %d2) #5
  %_0 = add i32 %d2, %f2
  call void @llvm.lifetime.end.p0(ptr nonnull %mul)
  call void @llvm.lifetime.end.p0(ptr nonnull %add)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #4

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nounwind }

!llvm.module.flags = !{!6, !7, !8}
!llvm.ident = !{!9}

!0 = !{i64 -7244039765276005027}
!1 = !{i64 2352958220258194639}
!2 = !{i64 -3683877825726883052}
!3 = !{i64 -2686188951895532053}
!4 = !{i64 9216836665330472664}
!5 = !{i64 -8156827461926663058}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"uwtable", i32 2}
!8 = !{i32 7, !"frame-pointer", i32 1}
!9 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!10 = !{i64 9198848969187019866}
!11 = !{ptr @_RNvCsjrvi2pudFPZ_28_06_fn_pointers_and_dyn_trait6double}
!12 = !{i64 -784539094126006686}
!13 = !{i64 2715591633267918107}
!14 = !{}
!15 = !{i64 -6111607564939060162}
!16 = !{i64 -6467220356946060740}
!17 = !{i64 -2624081020897602054}
