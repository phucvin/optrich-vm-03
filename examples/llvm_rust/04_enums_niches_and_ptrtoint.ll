; ModuleID = '04_enums_niches_and_ptrtoint.b893b9485890e22b-cgu.0'
source_filename = "04_enums_niches_and_ptrtoint.b893b9485890e22b-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_7e2ed196f3971d1bca87e55f993ccc00 = private unnamed_addr constant [32 x i8] c"04_enums_niches_and_ptrtoint.rs\00", align 1, !guid !0
@alloc_0ab1023f162e4980f89a29e44be588c0 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_7e2ed196f3971d1bca87e55f993ccc00, [16 x i8] c"\1F\00\00\00\00\00\00\00)\00\00\00&\00\00\00" }>, align 8, !guid !1
@alloc_125af81ac88d8b2d4254bab0c6fa4f63 = private unnamed_addr constant [3 x i8] c"tag", align 1, !guid !2
@alloc_e6d9f61038fd23990e7d2c096d49ff53 = private unnamed_addr constant [6 x i8] c"ptr_eq", align 1, !guid !3
@alloc_560378e2fec5a3cd7b956944922e95fe = private unnamed_addr constant [4 x i8] c"some", align 1, !guid !4
@alloc_890cb1a408d0b866810322ffa0505985 = private unnamed_addr constant [4 x i8] c"none", align 1, !guid !5
@alloc_ad5f8ebc99ee30fb8d6947864ce258c0 = private unnamed_addr constant [2 x i8] c"ok", align 1, !guid !6
@alloc_753aceb6ee79a10c747ccb31227ed98f = private unnamed_addr constant [3 x i8] c"err", align 1, !guid !7
@alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 = private unnamed_addr constant [10 x i8] c"after_free", align 1, !guid !8

; Function Attrs: noinline nounwind uwtable
define range(i64 0, -4294967295) i64 @checked_div(i32 noundef %a, i32 noundef %b) unnamed_addr #0 !guid !13 {
start:
  %0 = icmp eq i32 %b, 0
  br i1 %0, label %bb4, label %bb2

bb2:                                              ; preds = %start
  %_4 = icmp eq i32 %b, -1
  %_5 = icmp eq i32 %a, -2147483648
  %_6 = and i1 %_5, %_4
  br i1 %_6, label %panic, label %bb3

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.0.0.insert.insert = phi i64 [ %2, %bb3 ], [ -425201762303, %start ]
  ret i64 %_0.sroa.0.0.insert.insert

bb3:                                              ; preds = %bb2
  %_3 = sdiv i32 %a, %b
  %1 = zext i32 %_3 to i64
  %2 = shl nuw i64 %1, 32
  br label %bb4

panic:                                            ; preds = %bb2
; call core::panicking::panic_const::panic_const_div_overflow
  tail call void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_0ab1023f162e4980f89a29e44be588c0) #6
  unreachable
}

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #1 !guid !14 {
start:
  %_2 = tail call noundef ptr @optrich_alloc(i64 noundef 8) #7
  store i32 77, ptr %_2, align 8
  %0 = getelementptr inbounds nuw i8, ptr %_2, i64 4
  store i32 3, ptr %0, align 4
  %tagged = tail call noundef i64 @tag_ptr(ptr noundef nonnull %_2, i64 noundef 2) #7
  %ptr2 = tail call noundef ptr @untag_ptr(i64 noundef %tagged) #7
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %ptr2) ]
  %some_v = tail call noundef i32 @read_opt_ref(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable_or_null(8) %ptr2) #7
  %none_v = tail call noundef i32 @read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable_or_null(8) null) #7
  %1 = tail call i64 @checked_div(i32 noundef 84, i32 noundef 2) #7
  %2 = tail call i64 @checked_div(i32 noundef 10, i32 noundef 0) #7
  %.sroa.47.0.extract.shift = lshr i64 %2, 32
  %.sroa.47.0.extract.trunc = trunc nuw i64 %.sroa.47.0.extract.shift to i32
  %.sroa.4.0.extract.shift = lshr i64 %1, 32
  %.sroa.4.0.extract.trunc = trunc nuw i64 %.sroa.4.0.extract.shift to i32
  %_8 = icmp eq ptr %ptr2, %_2
  %same = zext i1 %_8 to i32
  %3 = trunc i64 %tagged to i32
  %recovered_tag = and i32 %3, 3
  tail call void @trace_i32(ptr noundef nonnull @alloc_125af81ac88d8b2d4254bab0c6fa4f63, i64 noundef 3, i32 noundef %recovered_tag) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_e6d9f61038fd23990e7d2c096d49ff53, i64 noundef 6, i32 noundef %same) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_560378e2fec5a3cd7b956944922e95fe, i64 noundef 4, i32 noundef %some_v) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_890cb1a408d0b866810322ffa0505985, i64 noundef 4, i32 noundef %none_v) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_ad5f8ebc99ee30fb8d6947864ce258c0, i64 noundef 2, i32 noundef %.sroa.4.0.extract.trunc) #7
  tail call void @trace_i32(ptr noundef nonnull @alloc_753aceb6ee79a10c747ccb31227ed98f, i64 noundef 3, i32 noundef %.sroa.47.0.extract.trunc) #7
  tail call void @optrich_free(ptr noundef nonnull %_2) #7
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_89e2f04d8a8ff53d9abdd48cf42b18d0, i64 noundef 10) #7
  %_42 = add i32 %some_v, %recovered_tag
  %_0 = add i32 %_42, %.sroa.4.0.extract.trunc
  ret i32 %_0
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define noundef i32 @read_opt_ref(ptr noalias nofree noundef readonly align 8 captures(address_is_null) dereferenceable_or_null(8) %0) unnamed_addr #2 !guid !15 {
start:
  %.not = icmp eq ptr %0, null
  br i1 %.not, label %bb4, label %bb3

bb3:                                              ; preds = %start
  %1 = load i32, ptr %0, align 8, !noundef !16
  br label %bb4

bb4:                                              ; preds = %start, %bb3
  %_0.sroa.0.0 = phi i32 [ %1, %bb3 ], [ -1, %start ]
  ret i32 %_0.sroa.0.0
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef i64 @tag_ptr(ptr noundef %p, i64 noundef %tag) unnamed_addr #3 !guid !17 {
start:
  %_3 = ptrtoint ptr %p to i64
  %_4 = and i64 %tag, 3
  %_0 = or i64 %_4, %_3
  ret i64 %_0
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define noundef ptr @untag_ptr(i64 noundef %tagged) unnamed_addr #3 !guid !18 {
start:
  %_2 = and i64 %tagged, -4
  %_0 = inttoptr i64 %_2 to ptr
  ret ptr %_0
}

; core::panicking::panic_const::panic_const_div_overflow
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtCscp9wYLKclqE_4core9panicking11panic_const24panic_const_div_overflow(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #5

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #1

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #1

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #6 = { noreturn nounwind }
attributes #7 = { nounwind }

!llvm.module.flags = !{!9, !10, !11}
!llvm.ident = !{!12}

!0 = !{i64 -5240650050255083387}
!1 = !{i64 8934487663099681131}
!2 = !{i64 3017329714513178002}
!3 = !{i64 6564997704506312878}
!4 = !{i64 5122485909199155540}
!5 = !{i64 -8387331970360999027}
!6 = !{i64 -6012196107111219535}
!7 = !{i64 2520155580400738881}
!8 = !{i64 1560668592663074013}
!9 = !{i32 8, !"PIC Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 1}
!12 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!13 = !{i64 6041076260925845857}
!14 = !{i64 -2624081020897602054}
!15 = !{i64 8487661143070169557}
!16 = !{}
!17 = !{i64 -2214661881401219428}
!18 = !{i64 1392650552276398621}
