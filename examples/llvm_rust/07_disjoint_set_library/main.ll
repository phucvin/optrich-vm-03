; ModuleID = 'main.f63b1c95de48ad7d-cgu.0'
source_filename = "main.f63b1c95de48ad7d-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1, !guid !0
@alloc_05c169b89fdc8e7a56d01ab7a1ceaaad = private unnamed_addr constant [6 x i8] c"merged", align 1, !guid !1
@alloc_cd881d37be0a6f926aef82c8a72940a1 = private unnamed_addr constant [10 x i8] c"components", align 1, !guid !2
@alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c = private unnamed_addr constant [8 x i8] c"same_0_2", align 1, !guid !3
@alloc_8c3f3bf869f4e6981e9f1f1491fc0b58 = private unnamed_addr constant [8 x i8] c"same_3_7", align 1, !guid !4
@alloc_31061329f090c30a8cf28fa05dea7763 = private unnamed_addr constant [8 x i8] c"same_0_7", align 1, !guid !5
@alloc_1b2f10f69ce73648616295f18da675ee = private unnamed_addr constant [10 x i8] c"after_drop", align 1, !guid !6

; Function Attrs: nounwind uwtable
define noundef i32 @main() unnamed_addr #0 !guid !11 {
start:
  %edges = alloca [112 x i8], align 8
  %d = alloca [56 x i8], align 8
  tail call void @trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i64 noundef 6) #5
  call void @llvm.lifetime.start.p0(ptr nonnull %d)
; call <dsu::Dsu>::new
  call void @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu3new(ptr noalias nofree noundef nonnull sret([56 x i8]) align 8 captures(none) dereferenceable(56) %d, i64 noundef 8) #5
  call void @llvm.lifetime.start.p0(ptr nonnull %edges)
  store i64 0, ptr %edges, align 8
  %0 = getelementptr inbounds nuw i8, ptr %edges, i64 8
  store i64 1, ptr %0, align 8
  %1 = getelementptr inbounds nuw i8, ptr %edges, i64 16
  store i64 1, ptr %1, align 8
  %2 = getelementptr inbounds nuw i8, ptr %edges, i64 24
  store i64 2, ptr %2, align 8
  %3 = getelementptr inbounds nuw i8, ptr %edges, i64 32
  store i64 2, ptr %3, align 8
  %4 = getelementptr inbounds nuw i8, ptr %edges, i64 40
  store i64 0, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %edges, i64 48
  store i64 3, ptr %5, align 8
  %6 = getelementptr inbounds nuw i8, ptr %edges, i64 56
  store i64 4, ptr %6, align 8
  %7 = getelementptr inbounds nuw i8, ptr %edges, i64 64
  store i64 5, ptr %7, align 8
  %8 = getelementptr inbounds nuw i8, ptr %edges, i64 72
  store i64 6, ptr %8, align 8
  %9 = getelementptr inbounds nuw i8, ptr %edges, i64 80
  store i64 6, ptr %9, align 8
  %10 = getelementptr inbounds nuw i8, ptr %edges, i64 88
  store i64 7, ptr %10, align 8
  %11 = getelementptr inbounds nuw i8, ptr %edges, i64 96
  store i64 4, ptr %11, align 8
  %12 = getelementptr inbounds nuw i8, ptr %edges, i64 104
  store i64 5, ptr %12, align 8
; call <dsu::Dsu>::union_batch
  %merged = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu11union_batch(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) %edges, i64 noundef 7) #5
; call <dsu::Dsu>::components
  %comps = call noundef i32 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu10components(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(56) %d) #5
; call <dsu::Dsu>::find
  %_12 = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 0) #5
; call <dsu::Dsu>::find
  %_14 = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 2) #5
  %_11 = icmp eq i64 %_12, %_14
  %same_0_2 = zext i1 %_11 to i32
; call <dsu::Dsu>::find
  %_18 = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 3) #5
; call <dsu::Dsu>::find
  %_20 = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 7) #5
  %_17 = icmp eq i64 %_18, %_20
  %same_3_7 = zext i1 %_17 to i32
; call <dsu::Dsu>::find
  %_24 = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 0) #5
; call <dsu::Dsu>::find
  %_26 = call noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef nonnull align 8 dereferenceable(56) %d, i64 noundef 7) #5
  %_23 = icmp eq i64 %_24, %_26
  %same_0_7 = zext i1 %_23 to i32
  %merged1 = trunc i64 %merged to i32
  call void @trace_i32(ptr noundef nonnull @alloc_05c169b89fdc8e7a56d01ab7a1ceaaad, i64 noundef 6, i32 noundef %merged1) #5
  call void @trace_i32(ptr noundef nonnull @alloc_cd881d37be0a6f926aef82c8a72940a1, i64 noundef 10, i32 noundef %comps) #5
  call void @trace_i32(ptr noundef nonnull @alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c, i64 noundef 8, i32 noundef %same_0_2) #5
  call void @trace_i32(ptr noundef nonnull @alloc_8c3f3bf869f4e6981e9f1f1491fc0b58, i64 noundef 8, i32 noundef %same_3_7) #5
  call void @trace_i32(ptr noundef nonnull @alloc_31061329f090c30a8cf28fa05dea7763, i64 noundef 8, i32 noundef %same_0_7) #5
  call void @llvm.lifetime.end.p0(ptr nonnull %edges)
  call void @llvm.experimental.noalias.scope.decl(metadata !12)
  call void @llvm.experimental.noalias.scope.decl(metadata !15)
  call void @llvm.experimental.noalias.scope.decl(metadata !18)
  call void @llvm.experimental.noalias.scope.decl(metadata !21)
  call void @llvm.experimental.noalias.scope.decl(metadata !24)
  %self1.i.i.i.i.i.i = load i64, ptr %d, align 8, !range !27, !alias.scope !28, !noalias !31, !noundef !33
  %13 = icmp eq i64 %self1.i.i.i.i.i.i, 0
  br i1 %13, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main.exit.i, label %bb2.i.i.i.i.i

bb2.i.i.i.i.i:                                    ; preds = %start
  %alloc_size.i.i.i.i.i.i = shl nuw i64 %self1.i.i.i.i.i.i, 2
  %14 = getelementptr inbounds nuw i8, ptr %d, i64 8
  %self3.i.i.i.i.i.i = load ptr, ptr %14, align 8, !alias.scope !28, !noalias !31, !nonnull !33, !noundef !33
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %self3.i.i.i.i.i.i, i64 noundef %alloc_size.i.i.i.i.i.i, i64 noundef range(i64 1, -9223372036854775807) 4) #5, !noalias !34
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main.exit.i

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main.exit.i: ; preds = %bb2.i.i.i.i.i, %start
  %15 = getelementptr inbounds nuw i8, ptr %d, i64 24
  call void @llvm.experimental.noalias.scope.decl(metadata !35)
  call void @llvm.experimental.noalias.scope.decl(metadata !38)
  call void @llvm.experimental.noalias.scope.decl(metadata !41)
  call void @llvm.experimental.noalias.scope.decl(metadata !44)
  %self1.i.i.i.i.i1.i = load i64, ptr %15, align 8, !range !27, !alias.scope !47, !noalias !50, !noundef !33
  %16 = icmp eq i64 %self1.i.i.i.i.i1.i, 0
  br i1 %16, label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCslfuzh8brAd4_3dsu3DsuECsl8Gf1O6snxx_4main.exit, label %bb2.i.i.i.i2.i

bb2.i.i.i.i2.i:                                   ; preds = %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main.exit.i
  %alloc_size.i.i.i.i.i3.i = shl nuw i64 %self1.i.i.i.i.i1.i, 2
  %17 = getelementptr inbounds nuw i8, ptr %d, i64 32
  %self3.i.i.i.i.i4.i = load ptr, ptr %17, align 8, !alias.scope !47, !noalias !50, !nonnull !33, !noundef !33
; call __rustc::__rust_dealloc
  call void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr noundef nonnull %self3.i.i.i.i.i4.i, i64 noundef %alloc_size.i.i.i.i.i3.i, i64 noundef range(i64 1, -9223372036854775807) 4) #5, !noalias !52
  br label %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCslfuzh8brAd4_3dsu3DsuECsl8Gf1O6snxx_4main.exit

_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCslfuzh8brAd4_3dsu3DsuECsl8Gf1O6snxx_4main.exit: ; preds = %_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main.exit.i, %bb2.i.i.i.i2.i
  call void @llvm.lifetime.end.p0(ptr nonnull %d)
  call void @trace_mem_stats(ptr noundef nonnull @alloc_1b2f10f69ce73648616295f18da675ee, i64 noundef 10) #5
  %_36 = mul i32 %merged1, 10
  %_0 = add i32 %_36, %comps
  ret i32 %_0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free") uwtable
declare void @_RNvCs5WqGp7zLRnA_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #2

; Function Attrs: nounwind uwtable
declare void @trace_mem_stats(ptr noundef, i64 noundef) unnamed_addr #0

; <dsu::Dsu>::new
; Function Attrs: noinline nounwind uwtable
declare void @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu3new(ptr dead_on_unwind noalias nofree noundef writable sret([56 x i8]) align 8 captures(none) dereferenceable(56), i64 noundef) unnamed_addr #3

; <dsu::Dsu>::union_batch
; Function Attrs: noinline nounwind uwtable
declare noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu11union_batch(ptr noalias nofree noundef align 8 dereferenceable(56), ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance), i64 noundef range(i64 0, 576460752303423488)) unnamed_addr #3

; <dsu::Dsu>::components
; Function Attrs: noinline nounwind uwtable
declare noundef i32 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu10components(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(56)) unnamed_addr #3

; <dsu::Dsu>::find
; Function Attrs: noinline nounwind uwtable
declare noundef i64 @_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find(ptr noalias nofree noundef align 8 dereferenceable(56), i64 noundef) unnamed_addr #3

; Function Attrs: nounwind uwtable
declare void @trace_i32(ptr noundef, i64 noundef, i32 noundef) unnamed_addr #0

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #4

attributes #0 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allockind("free") uwtable "alloc-family"="__rust_alloc" "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { noinline nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #5 = { nounwind }

!llvm.module.flags = !{!7, !8, !9}
!llvm.ident = !{!10}

!0 = !{i64 4061363896469548428}
!1 = !{i64 4966294746516954789}
!2 = !{i64 -4307604980934186067}
!3 = !{i64 -8235329505734839799}
!4 = !{i64 -4999186617262021191}
!5 = !{i64 -3144762851151012816}
!6 = !{i64 -1119853744098507860}
!7 = !{i32 8, !"PIC Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{i32 7, !"frame-pointer", i32 1}
!10 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!11 = !{i64 -2624081020897602054}
!12 = !{!13}
!13 = distinct !{!13, !14, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCslfuzh8brAd4_3dsu3DsuECsl8Gf1O6snxx_4main: %_1"}
!14 = distinct !{!14, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueNtCslfuzh8brAd4_3dsu3DsuECsl8Gf1O6snxx_4main"}
!15 = !{!16}
!16 = distinct !{!16, !17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main: %_1"}
!17 = distinct !{!17, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main"}
!18 = !{!19}
!19 = distinct !{!19, !20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecmEECsl8Gf1O6snxx_4main: %_1"}
!20 = distinct !{!20, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecmEECsl8Gf1O6snxx_4main"}
!21 = !{!22}
!22 = distinct !{!22, !23, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!23 = distinct !{!23, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!24 = !{!25}
!25 = distinct !{!25, !26, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!26 = distinct !{!26, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!27 = !{i64 0, i64 -9223372036854775808}
!28 = !{!29, !25, !22, !19, !16, !13}
!29 = distinct !{!29, !30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %self"}
!30 = distinct !{!30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %_0"}
!33 = !{}
!34 = !{!25, !22, !19, !16, !13}
!35 = !{!36}
!36 = distinct !{!36, !37, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main: %_1"}
!37 = distinct !{!37, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecmEECsl8Gf1O6snxx_4main"}
!38 = !{!39}
!39 = distinct !{!39, !40, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecmEECsl8Gf1O6snxx_4main: %_1"}
!40 = distinct !{!40, !"_RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc7raw_vec6RawVecmEECsl8Gf1O6snxx_4main"}
!41 = !{!42}
!42 = distinct !{!42, !43, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main: %self"}
!43 = distinct !{!43, !"_RNvXs4_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmENtNtNtCscp9wYLKclqE_4core3ops4drop4Drop4dropCsl8Gf1O6snxx_4main"}
!44 = !{!45}
!45 = distinct !{!45, !46, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main: %self"}
!46 = distinct !{!46, !"_RNvMs6_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsl8Gf1O6snxx_4main"}
!47 = !{!48, !45, !42, !39, !36, !13}
!48 = distinct !{!48, !49, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %self"}
!49 = distinct !{!49, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main"}
!50 = !{!51}
!51 = distinct !{!51, !49, !"_RNvMs5_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsl8Gf1O6snxx_4main: %_0"}
!52 = !{!45, !42, !39, !36, !13}
