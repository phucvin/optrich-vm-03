; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_1a2b9f3efbe1a8edd339fa75af2334ed = private unnamed_addr constant [5 x i8] c"hello", align 1, !guid !0
@alloc_0f03e673adfc15661a6508c93f0aa0cf = private unnamed_addr constant [4 x i8] c"msg1", align 1, !guid !1
@alloc_8e8e0d41c4545259f5f78c9c3858cfc3 = private unnamed_addr constant [6 x i8] c"world!", align 1, !guid !2
@alloc_70028b330e13b7e9eab46c5dc0aa7bbd = private unnamed_addr constant [4 x i8] c"msg2", align 1, !guid !3
@alloc_ec25e53efb4aaa414a3b48068ceef085 = private unnamed_addr constant [13 x i8] c"total_written", align 1, !guid !4
@alloc_decea407de3debb676303f6cb9bf4ebf = private unnamed_addr constant [9 x i8] c"remaining", align 1, !guid !5
@alloc_8abeb8acaca9c7bdf4da675679bb5682 = private unnamed_addr constant [49 x i8] c"examples/llvm_rust/10_shared_ring_buffer/main.rs\00", align 1, !guid !6
@alloc_bd025b58d98869eec7195b1d59817194 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_8abeb8acaca9c7bdf4da675679bb5682, [16 x i8] c"0\00\00\00\00\00\00\00\17\00\00\00\1D\00\00\00" }>, align 8, !guid !7
@alloc_26904a5a50f32530f42cf978f4fc4eef = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_8abeb8acaca9c7bdf4da675679bb5682, [16 x i8] c"0\00\00\00\00\00\00\00\13\00\00\00\1D\00\00\00" }>, align 8, !guid !8

; Function Attrs: nounwind uwtable
define noundef range(i32 0, 17) i32 @main() unnamed_addr #0 !guid !13 {
start:
  %out = alloca [8 x i8], align 8
  %rb = alloca [48 x i8], align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %rb)
; call <ringbuf::RingBuf>::new
  call void @_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf3new(ptr noalias nofree noundef nonnull sret([48 x i8]) align 8 captures(none) dereferenceable(48) %rb, i64 noundef 8) #6
  call void @llvm.lifetime.start.p0(ptr nonnull %out)
  store i64 0, ptr %out, align 8
; call writer::write_msg
  %w1 = call noundef i64 @_RNvCs82QjSNuYtNj_6writer9write_msg(ptr noalias nofree noundef nonnull align 8 dereferenceable(48) %rb, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_1a2b9f3efbe1a8edd339fa75af2334ed, i64 noundef 5) #6
; call reader::read_msg
  %r1 = call noundef i64 @_RNvCsjPo28Ef4q2L_6reader8read_msg(ptr noalias nofree noundef nonnull align 8 dereferenceable(48) %rb, ptr noalias nofree noundef nonnull %out, i64 noundef 3) #6
  %_34 = icmp ult i64 %r1, 9
  br i1 %_34, label %bb8, label %bb9, !prof !14

bb9:                                              ; preds = %start
; call core::slice::index::slice_index_fail
  call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef 0, i64 noundef %r1, i64 noundef 8, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_26904a5a50f32530f42cf978f4fc4eef) #7
  unreachable

bb8:                                              ; preds = %start
  call void @trace_str(ptr noundef nonnull @alloc_0f03e673adfc15661a6508c93f0aa0cf, i64 noundef 4, ptr noundef nonnull %out, i64 noundef %r1) #6
; call writer::write_msg
  %w2 = call noundef i64 @_RNvCs82QjSNuYtNj_6writer9write_msg(ptr noalias nofree noundef nonnull align 8 dereferenceable(48) %rb, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_8e8e0d41c4545259f5f78c9c3858cfc3, i64 noundef 6) #6
; call reader::read_msg
  %r2 = call noundef i64 @_RNvCsjPo28Ef4q2L_6reader8read_msg(ptr noalias nofree noundef nonnull align 8 dereferenceable(48) %rb, ptr noalias nofree noundef nonnull %out, i64 noundef 8) #6
  %_48 = icmp ult i64 %r2, 9
  br i1 %_48, label %bb13, label %bb14, !prof !14

bb14:                                             ; preds = %bb8
; call core::slice::index::slice_index_fail
  call void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef 0, i64 noundef %r2, i64 noundef 8, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_bd025b58d98869eec7195b1d59817194) #7
  unreachable

bb13:                                             ; preds = %bb8
  call void @trace_str(ptr noundef nonnull @alloc_70028b330e13b7e9eab46c5dc0aa7bbd, i64 noundef 4, ptr noundef nonnull %out, i64 noundef %r2) #6
  %_23 = add i64 %w2, %w1
  %_22 = trunc i64 %_23 to i32
  call void @trace_i32(ptr noundef nonnull @alloc_ec25e53efb4aaa414a3b48068ceef085, i64 noundef 13, i32 noundef %_22) #6
; call <ringbuf::RingBuf>::len
  %_26 = call noundef i64 @_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf3len(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(48) %rb) #6
  %_25 = trunc i64 %_26 to i32
  call void @trace_i32(ptr noundef nonnull @alloc_decea407de3debb676303f6cb9bf4ebf, i64 noundef 9, i32 noundef %_25) #6
  call void @llvm.lifetime.end.p0(ptr nonnull %out)
  call void @llvm.experimental.noalias.scope.decl(metadata !15)
  call void @llvm.experimental.noalias.scope.decl(metadata !18)
  call void @llvm.experimental.noalias.scope.decl(metadata !21)
  call void @llvm.experimental.noalias.scope.decl(metadata !24)
  call void @llvm.experimental.noalias.scope.decl(metadata !27)
  %self1.i.i.i.i.i.i = load i64, ptr %rb, align 8, !range !30, !alias.scope !31, !noalias !34, !noundef !36
  %0 = icmp eq i64 %self1.i.i.i.i.i.i, 0
  br i1 %0, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCshn2MbhcT9sj_7ringbuf7RingBufECsl8Gf1O6snxx_4main.exit, label %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i

_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i: ; preds = %bb13
  %1 = getelementptr inbounds nuw i8, ptr %rb, i64 8
  %self3.i.i.i.i.i.i = load ptr, ptr %1, align 8, !alias.scope !31, !noalias !34, !nonnull !36, !noundef !36
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %self3.i.i.i.i.i.i, i64 noundef %self1.i.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775807) 1) #6, !noalias !37
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCshn2MbhcT9sj_7ringbuf7RingBufECsl8Gf1O6snxx_4main.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCshn2MbhcT9sj_7ringbuf7RingBufECsl8Gf1O6snxx_4main.exit: ; preds = %bb13, %_RNvXs1_NtCseXacos5ZgoL_5alloc5allocNtB5_6GlobalNtNtCscp9wYLKclqE_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i
  %_28 = add nuw nsw i64 %r2, %r1
  %_0 = trunc nuw nsw i64 %_28 to i32
  call void @llvm.lifetime.end.p0(ptr nonnull %rb)
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #2

; <ringbuf::RingBuf>::new
; Function Attrs: noinline nounwind uwtable
declare void @_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf3new(ptr dead_on_unwind noalias nofree noundef writable sret([48 x i8]) align 8 captures(none) dereferenceable(48), i64 noundef) unnamed_addr #3

; writer::write_msg
; Function Attrs: noinline nounwind uwtable
declare noundef i64 @_RNvCs82QjSNuYtNj_6writer9write_msg(ptr noalias nofree noundef align 8 dereferenceable(48), ptr noalias nofree noundef nonnull readonly captures(address, read_provenance), i64 noundef range(i64 0, -9223372036854775808)) unnamed_addr #3

; reader::read_msg
; Function Attrs: noinline nounwind uwtable
declare noundef i64 @_RNvCsjPo28Ef4q2L_6reader8read_msg(ptr noalias nofree noundef align 8 dereferenceable(48), ptr noalias nofree noundef nonnull, i64 noundef range(i64 0, -9223372036854775808)) unnamed_addr #3

; Function Attrs: nounwind uwtable
declare void @trace_str(ptr noundef, i64 noundef, ptr noundef, i64 noundef) unnamed_addr #0

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; <ringbuf::RingBuf>::len
; Function Attrs: noinline nounwind uwtable
declare noundef i64 @_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf3len(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(48)) unnamed_addr #3

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind uwtable
declare void @_RNvNtNtCscp9wYLKclqE_4core5slice5index16slice_index_fail(i64 noundef, i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #5

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { cold noinline noreturn nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #6 = { nounwind }
attributes #7 = { noreturn nounwind }

!llvm.module.flags = !{!9, !10, !11}
!llvm.ident = !{!12}

!0 = !{i64 1700596263256588067}
!1 = !{i64 -662974349750394725}
!2 = !{i64 7923992274156212109}
!3 = !{i64 3894007855371101921}
!4 = !{i64 80141160016957487}
!5 = !{i64 714546993560553924}
!6 = !{i64 -1966421159997340709}
!7 = !{i64 5854730536047271318}
!8 = !{i64 7885063234081485515}
!9 = !{i32 8, !"PIC Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 1}
!12 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!13 = !{i64 -2624081020897602054}
!14 = !{!"branch_weights", i32 4000000, i32 4001}
!15 = !{!16}
!16 = distinct !{!16, !17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCshn2MbhcT9sj_7ringbuf7RingBufECsl8Gf1O6snxx_4main: %_1"}
!17 = distinct !{!17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCshn2MbhcT9sj_7ringbuf7RingBufECsl8Gf1O6snxx_4main"}
!18 = !{!19}
!19 = distinct !{!19, !20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main: %_1"}
!20 = distinct !{!20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VechEECsl8Gf1O6snxx_4main"}
!21 = !{!22}
!22 = distinct !{!22, !23, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main: %_1"}
!23 = distinct !{!23, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVechEECsl8Gf1O6snxx_4main"}
!24 = !{!25}
!25 = distinct !{!25, !26, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!26 = distinct !{!26, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVechENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!27 = !{!28}
!28 = distinct !{!28, !29, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!29 = distinct !{!29, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!30 = !{i64 0, i64 -9223372036854775808}
!31 = !{!32, !28, !25, !22, !19, !16}
!32 = distinct !{!32, !33, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %self"}
!33 = distinct !{!33, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %_0"}
!36 = !{}
!37 = !{!28, !25, !22, !19, !16}
