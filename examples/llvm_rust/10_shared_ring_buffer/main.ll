; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_1a2b9f3efbe1a8edd339fa75af2334ed = private unnamed_addr constant [5 x i8] c"hello", align 1
@alloc_0f03e673adfc15661a6508c93f0aa0cf = private unnamed_addr constant [4 x i8] c"msg1", align 1
@alloc_8e8e0d41c4545259f5f78c9c3858cfc3 = private unnamed_addr constant [6 x i8] c"world!", align 1
@alloc_70028b330e13b7e9eab46c5dc0aa7bbd = private unnamed_addr constant [4 x i8] c"msg2", align 1
@alloc_ec25e53efb4aaa414a3b48068ceef085 = private unnamed_addr constant [13 x i8] c"total_written", align 1
@alloc_decea407de3debb676303f6cb9bf4ebf = private unnamed_addr constant [9 x i8] c"remaining", align 1
@alloc_8abeb8acaca9c7bdf4da675679bb5682 = private unnamed_addr constant [49 x i8] c"examples/llvm_rust/10_shared_ring_buffer/main.rs\00", align 1
@alloc_fbf0fdf5b6d22c4ad38ddb02c4327843 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_8abeb8acaca9c7bdf4da675679bb5682, [12 x i8] c"0\00\00\00\17\00\00\00\1D\00\00\00" }>, align 4
@alloc_7455c01c8477165662e4d5f28a8585db = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_8abeb8acaca9c7bdf4da675679bb5682, [12 x i8] c"0\00\00\00\13\00\00\00\1D\00\00\00" }>, align 4

; Function Attrs: nounwind
define dso_local noundef range(i32 0, 17) i32 @main() unnamed_addr #0 {
start:
  %out = alloca [8 x i8], align 8
  %rb = alloca [24 x i8], align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %rb)
; call <ringbuf::RingBuf>::new
  call void @_RNvMCs6fElbFaSsHG_7ringbufNtB2_7RingBuf3new(ptr noalias nofree noundef nonnull sret([24 x i8]) align 4 captures(none) dereferenceable(24) %rb, i32 noundef 8) #8
  call void @llvm.lifetime.start.p0(ptr nonnull %out)
  store i64 0, ptr %out, align 8
; call writer::write_msg
  %w1 = call noundef i32 @_RNvCsbXxMZ6v0MHN_6writer9write_msg(ptr noalias nofree noundef nonnull align 4 dereferenceable(24) %rb, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_1a2b9f3efbe1a8edd339fa75af2334ed, i32 noundef 5) #8
; call reader::read_msg
  %r1 = call noundef i32 @_RNvCslzjD8raroUC_6reader8read_msg(ptr noalias nofree noundef nonnull align 4 dereferenceable(24) %rb, ptr noalias nofree noundef nonnull %out, i32 noundef 3) #8
  %_34 = icmp ult i32 %r1, 9
  br i1 %_34, label %bb8, label %bb9, !prof !1

bb9:                                              ; preds = %start
; call core::slice::index::slice_index_fail
  call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef 0, i32 noundef %r1, i32 noundef 8, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_7455c01c8477165662e4d5f28a8585db) #9
  unreachable

bb8:                                              ; preds = %start
; call host::ffi::trace_str
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_str(ptr noundef nonnull @alloc_0f03e673adfc15661a6508c93f0aa0cf, i32 noundef 4, ptr noundef nonnull %out, i32 noundef %r1) #8
; call writer::write_msg
  %w2 = call noundef i32 @_RNvCsbXxMZ6v0MHN_6writer9write_msg(ptr noalias nofree noundef nonnull align 4 dereferenceable(24) %rb, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_8e8e0d41c4545259f5f78c9c3858cfc3, i32 noundef 6) #8
; call reader::read_msg
  %r2 = call noundef i32 @_RNvCslzjD8raroUC_6reader8read_msg(ptr noalias nofree noundef nonnull align 4 dereferenceable(24) %rb, ptr noalias nofree noundef nonnull %out, i32 noundef 8) #8
  %_50 = icmp ult i32 %r2, 9
  br i1 %_50, label %bb13, label %bb14, !prof !1

bb14:                                             ; preds = %bb8
; call core::slice::index::slice_index_fail
  call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef 0, i32 noundef %r2, i32 noundef 8, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_fbf0fdf5b6d22c4ad38ddb02c4327843) #9
  unreachable

bb13:                                             ; preds = %bb8
; call host::ffi::trace_str
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_str(ptr noundef nonnull @alloc_70028b330e13b7e9eab46c5dc0aa7bbd, i32 noundef 4, ptr noundef nonnull %out, i32 noundef %r2) #8
  %_23 = add i32 %w2, %w1
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_ec25e53efb4aaa414a3b48068ceef085, i32 noundef 13, i32 noundef %_23) #8
; call <ringbuf::RingBuf>::len
  %_26 = call noundef i32 @_RNvMCs6fElbFaSsHG_7ringbufNtB2_7RingBuf3len(ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable(24) %rb) #8
; call host::ffi::trace_i32
  call void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef nonnull @alloc_decea407de3debb676303f6cb9bf4ebf, i32 noundef 9, i32 noundef %_26) #8
  call void @llvm.lifetime.end.p0(ptr nonnull %out)
  call void @llvm.experimental.noalias.scope.decl(metadata !2)
  call void @llvm.experimental.noalias.scope.decl(metadata !5)
  call void @llvm.experimental.noalias.scope.decl(metadata !8)
  call void @llvm.experimental.noalias.scope.decl(metadata !11)
  call void @llvm.experimental.noalias.scope.decl(metadata !14)
  %self1.i.i.i.i.i.i = load i32, ptr %rb, align 4, !range !17, !alias.scope !18, !noalias !21, !noundef !23
  %0 = icmp eq i32 %self1.i.i.i.i.i.i, 0
  br i1 %0, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs6fElbFaSsHG_7ringbuf7RingBufECse0lensxwTFW_4main.exit, label %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i

_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i: ; preds = %bb13
  %1 = getelementptr inbounds nuw i8, ptr %rb, i32 4
  %_15.i.i.i.i.i.i = load ptr, ptr %1, align 4, !alias.scope !18, !noalias !21, !nonnull !23, !noundef !23
; call __rustc::__rust_dealloc
  call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i.i, i32 noundef %self1.i.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 1) #8, !noalias !24
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs6fElbFaSsHG_7ringbuf7RingBufECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs6fElbFaSsHG_7ringbuf7RingBufECse0lensxwTFW_4main.exit: ; preds = %bb13, %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator10deallocate.exit.i.i.i.i.i
  %_28 = add nuw nsw i32 %r2, %r1
  call void @llvm.lifetime.end.p0(ptr nonnull %rb)
  ret i32 %_28
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #2

; <ringbuf::RingBuf>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCs6fElbFaSsHG_7ringbufNtB2_7RingBuf3new(ptr dead_on_unwind noalias nofree noundef writable sret([24 x i8]) align 4 captures(none) dereferenceable(24), i32 noundef) unnamed_addr #3

; writer::write_msg
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvCsbXxMZ6v0MHN_6writer9write_msg(ptr noalias nofree noundef align 4 dereferenceable(24), ptr noalias nofree noundef nonnull readonly captures(address, read_provenance), i32 noundef range(i32 0, -2147483648)) unnamed_addr #3

; reader::read_msg
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvCslzjD8raroUC_6reader8read_msg(ptr noalias nofree noundef align 4 dereferenceable(24), ptr noalias nofree noundef nonnull, i32 noundef range(i32 0, -2147483648)) unnamed_addr #3

; host::ffi::trace_str
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_str(ptr noundef, i32 noundef, ptr noundef, i32 noundef) unnamed_addr #4

; host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCs7xKZxqRwfJo_4host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #5

; <ringbuf::RingBuf>::len
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs6fElbFaSsHG_7ringbufNtB2_7RingBuf3len(ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #3

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef, i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #7

attributes #0 = { nounwind "target-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #3 = { noinline nounwind "target-cpu"="generic" }
attributes #4 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_str" }
attributes #5 = { nounwind "target-cpu"="generic" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #6 = { cold noinline noreturn nounwind "target-cpu"="generic" }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #8 = { nounwind }
attributes #9 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{!"branch_weights", i32 4000000, i32 4001}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs6fElbFaSsHG_7ringbuf7RingBufECse0lensxwTFW_4main: %_1"}
!4 = distinct !{!4, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtCs6fElbFaSsHG_7ringbuf7RingBufECse0lensxwTFW_4main"}
!5 = !{!6}
!6 = distinct !{!6, !7, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!7 = distinct !{!7, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
!8 = !{!9}
!9 = distinct !{!9, !10, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!10 = distinct !{!10, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!11 = !{!12}
!12 = distinct !{!12, !13, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!13 = distinct !{!13, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!14 = !{!15}
!15 = distinct !{!15, !16, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!16 = distinct !{!16, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!17 = !{i32 0, i32 -2147483648}
!18 = !{!19, !15, !12, !9, !6, !3}
!19 = distinct !{!19, !20, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!20 = distinct !{!20, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!21 = !{!22}
!22 = distinct !{!22, !20, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!23 = !{}
!24 = !{!15, !12, !9, !6, !3}
