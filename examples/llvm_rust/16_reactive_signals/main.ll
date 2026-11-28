; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_6d3408e263c1a8b051ddc112cb74e114 = private unnamed_addr constant [12 x i8] c"effect.total", align 1
@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_6e646334eaae59325e9850d6b30e2405 = private unnamed_addr constant [10 x i8] c"init.total", align 1
@alloc_2b39cc0c9568c52f4f4b00527ba9ab14 = private unnamed_addr constant [10 x i8] c"init.bonus", align 1
@alloc_e720fba660c75ff53832a937bf4cd13f = private unnamed_addr constant [19 x i8] c"init.bonus_computes", align 1
@alloc_dce63287bed2728c54336d1a1502bf54 = private unnamed_addr constant [14 x i8] c"step1.subtotal", align 1
@alloc_adbd63a41972f2710b315103e4c5d10f = private unnamed_addr constant [11 x i8] c"step1.bonus", align 1
@alloc_ff94844962d49c5ef899f4981b57215c = private unnamed_addr constant [20 x i8] c"step1.bonus_computes", align 1
@alloc_58baa0b2dc39f811d9d958a672ca01dd = private unnamed_addr constant [14 x i8] c"step2.subtotal", align 1
@alloc_040a73b0c5b5683439e95a74551f3748 = private unnamed_addr constant [14 x i8] c"step2.discount", align 1
@alloc_b1cab02bf5acb340c36ad79d4301320e = private unnamed_addr constant [11 x i8] c"step2.bonus", align 1
@alloc_08e1ab14ab2c4f58fa4d757d303640f2 = private unnamed_addr constant [20 x i8] c"step2.bonus_computes", align 1
@alloc_11da1958ea41780cf93366540bf2eb71 = private unnamed_addr constant [11 x i8] c"effect_runs", align 1
@alloc_1b2f10f69ce73648616295f18da675ee = private unnamed_addr constant [10 x i8] c"after_drop", align 1

; main::on_total_changed
; Function Attrs: nounwind
define internal void @_RNvCsapUEd6f1toS_4main16on_total_changed(ptr noalias nofree noundef align 8 dereferenceable(72) %rt, i64 noundef %ctx_ptr) unnamed_addr #0 {
start:
  %ctx = inttoptr i64 %ctx_ptr to ptr
  %_5 = load i64, ptr %ctx, align 8, !noundef !1
; call <signals::Runtime>::memo_get
  %t = tail call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_5) #9
  %0 = getelementptr inbounds nuw i8, ptr %ctx, i64 8
  store i32 %t, ptr %0, align 8
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6d3408e263c1a8b051ddc112cb74e114, i32 noundef 12, i32 noundef %t) #9
  ret void
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %model = alloca [8 x i8], align 8
  %rt = alloca [72 x i8], align 8
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %rt)
; call <signals::Runtime>::new
  call void @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime3new(ptr noalias nofree noundef nonnull sret([72 x i8]) align 8 captures(none) dereferenceable(72) %rt, i64 noundef 16) #9
; call <signals::Runtime>::create_signal
  %price = call noundef i64 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13create_signal(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i32 noundef 10) #9
; call <signals::Runtime>::create_signal
  %qty = call noundef i64 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13create_signal(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i32 noundef 5) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %model)
; call <pricing::PricingModel>::new
  %0 = call noundef align 8 dereferenceable(48) ptr @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %price, i64 noundef %qty) #9
  store ptr %0, ptr %model, align 8
; call <pricing::PricingModel>::total
  %_11 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel5total(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #9
; call __rustc::__rust_alloc
  %1 = call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef 16, i64 noundef 8) #9
  %2 = icmp eq ptr %1, null
  br i1 %2, label %bb4.i, label %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit, !prof !2

bb4.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 16) #10
  unreachable

_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit: ; preds = %start
  store i64 %_11, ptr %1, align 8
  %3 = getelementptr inbounds nuw i8, ptr %1, i64 8
  store i32 0, ptr %3, align 8
  %eff_raw = ptrtoint ptr %1 to i64
; call <signals::Runtime>::create_effect
  %eff = call noundef i64 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13create_effect(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %eff_raw, ptr noundef nonnull @_RNvCsapUEd6f1toS_4main16on_total_changed) #9
; call <pricing::PricingModel>::tier_bonus
  %_20 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %b0 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_20) #9
; call <pricing::PricingModel>::total
  %_25 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel5total(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %_23 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_25) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6e646334eaae59325e9850d6b30e2405, i32 noundef 10, i32 noundef %_23) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_2b39cc0c9568c52f4f4b00527ba9ab14, i32 noundef 10, i32 noundef %b0) #9
; call <pricing::PricingModel>::tier_bonus
  %_32 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_computes
  %_30 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13memo_computes(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(72) %rt, i64 noundef %_32) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_e720fba660c75ff53832a937bf4cd13f, i32 noundef 19, i32 noundef %_30) #9
; call <signals::Runtime>::signal_set
  call void @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime10signal_set(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %price, i32 noundef 12) #9
; call <pricing::PricingModel>::tier_bonus
  %_38 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %b1 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_38) #9
; call <pricing::PricingModel>::subtotal
  %_43 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel8subtotal(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %_41 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_43) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_dce63287bed2728c54336d1a1502bf54, i32 noundef 14, i32 noundef %_41) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_adbd63a41972f2710b315103e4c5d10f, i32 noundef 11, i32 noundef %b1) #9
; call <pricing::PricingModel>::tier_bonus
  %_50 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_computes
  %_48 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13memo_computes(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(72) %rt, i64 noundef %_50) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_ff94844962d49c5ef899f4981b57215c, i32 noundef 20, i32 noundef %_48) #9
; call <signals::Runtime>::signal_set
  call void @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime10signal_set(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %price, i32 noundef 12) #9
; call <signals::Runtime>::signal_set
  call void @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime10signal_set(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %qty, i32 noundef 10) #9
; call <pricing::PricingModel>::tier_bonus
  %_58 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %b2 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_58) #9
; call <pricing::PricingModel>::subtotal
  %_63 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel8subtotal(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %_61 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_63) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_58baa0b2dc39f811d9d958a672ca01dd, i32 noundef 14, i32 noundef %_61) #9
; call <pricing::PricingModel>::discount
  %_68 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel8discount(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_get
  %_66 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef nonnull align 8 dereferenceable(72) %rt, i64 noundef %_68) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_040a73b0c5b5683439e95a74551f3748, i32 noundef 14, i32 noundef %_66) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_b1cab02bf5acb340c36ad79d4301320e, i32 noundef 11, i32 noundef %b2) #9
; call <pricing::PricingModel>::tier_bonus
  %_75 = call noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #9
; call <signals::Runtime>::memo_computes
  %_73 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13memo_computes(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(72) %rt, i64 noundef %_75) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_08e1ab14ab2c4f58fa4d757d303640f2, i32 noundef 20, i32 noundef %_73) #9
; call <signals::Runtime>::effect_runs
  %_79 = call noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime11effect_runs(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(72) %rt, i64 noundef %eff) #9
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_11da1958ea41780cf93366540bf2eb71, i32 noundef 11, i32 noundef %_79) #9
  %final_total = load i32, ptr %3, align 8, !noundef !1
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %1, i64 noundef 16, i64 noundef 8) #9, !noalias !3
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %0, i64 noundef 48, i64 noundef 8) #9, !noalias !8
  call void @llvm.lifetime.end.p0(ptr nonnull %model)
  call void @llvm.experimental.noalias.scope.decl(metadata !15)
  call void @llvm.experimental.noalias.scope.decl(metadata !18)
  call void @llvm.experimental.noalias.scope.decl(metadata !21)
  %4 = getelementptr inbounds nuw i8, ptr %rt, i64 8
  %_5.i.i.i = load ptr, ptr %4, align 8, !alias.scope !24, !nonnull !1, !noundef !1
  %5 = getelementptr inbounds nuw i8, ptr %rt, i64 16
  %_4.i.i.i = load i64, ptr %5, align 8, !alias.scope !24, !noundef !1
  %_93.i.i.i = icmp eq i64 %_4.i.i.i, 0
  br i1 %_93.i.i.i, label %_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main.exit.i.i, label %bb2.i.i.i

bb2.i.i.i:                                        ; preds = %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main.exit.i.i.i
  %_7.sroa.0.04.i.i.i = phi i64 [ %6, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main.exit.i.i.i ], [ 0, %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit ]
  %_8.i.i.i = getelementptr inbounds nuw [88 x i8], ptr %_5.i.i.i, i64 %_7.sroa.0.04.i.i.i
  %6 = add nuw i64 %_7.sroa.0.04.i.i.i, 1
  call void @llvm.experimental.noalias.scope.decl(metadata !25)
  call void @llvm.experimental.noalias.scope.decl(metadata !28)
  call void @llvm.experimental.noalias.scope.decl(metadata !31)
  call void @llvm.experimental.noalias.scope.decl(metadata !34)
  call void @llvm.experimental.noalias.scope.decl(metadata !37)
  %_9.i.i.i.i.i.i.i.i = load i64, ptr %_8.i.i.i, align 8, !range !40, !alias.scope !41, !noalias !24, !noundef !1
  %7 = icmp eq i64 %_9.i.i.i.i.i.i.i.i, 0
  br i1 %7, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main.exit.i.i.i.i, label %bb6.i.i.i.i.i.i.i.i

bb6.i.i.i.i.i.i.i.i:                              ; preds = %bb2.i.i.i
  %_10.i.i.i.i.i.i.i.i = shl nuw i64 %_9.i.i.i.i.i.i.i.i, 4
  %8 = getelementptr inbounds nuw i8, ptr %_8.i.i.i, i64 8
  %_16.i.i.i.i.i.i.i.i = load ptr, ptr %8, align 8, !alias.scope !41, !noalias !24, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i.i.i.i.i, i64 noundef range(i64 8, 0) %_10.i.i.i.i.i.i.i.i, i64 noundef 8) #9, !noalias !42
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main.exit.i.i.i.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main.exit.i.i.i.i: ; preds = %bb6.i.i.i.i.i.i.i.i, %bb2.i.i.i
  %9 = getelementptr inbounds nuw i8, ptr %_8.i.i.i, i64 24
  call void @llvm.experimental.noalias.scope.decl(metadata !43)
  call void @llvm.experimental.noalias.scope.decl(metadata !46)
  call void @llvm.experimental.noalias.scope.decl(metadata !49)
  call void @llvm.experimental.noalias.scope.decl(metadata !52)
  %_9.i.i.i.i1.i.i.i.i = load i64, ptr %9, align 8, !range !40, !alias.scope !55, !noalias !24, !noundef !1
  %10 = icmp eq i64 %_9.i.i.i.i1.i.i.i.i, 0
  br i1 %10, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main.exit.i.i.i, label %bb6.i.i.i.i2.i.i.i.i

bb6.i.i.i.i2.i.i.i.i:                             ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main.exit.i.i.i.i
  %_10.i.i.i.i3.i.i.i.i = shl nuw i64 %_9.i.i.i.i1.i.i.i.i, 3
  %11 = getelementptr inbounds nuw i8, ptr %_8.i.i.i, i64 32
  %_16.i.i.i.i4.i.i.i.i = load ptr, ptr %11, align 8, !alias.scope !55, !noalias !24, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i4.i.i.i.i, i64 noundef range(i64 8, 0) %_10.i.i.i.i3.i.i.i.i, i64 noundef 8) #9, !noalias !56
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main.exit.i.i.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main.exit.i.i.i: ; preds = %bb6.i.i.i.i2.i.i.i.i, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main.exit.i.i.i.i
  %_9.i.i.i = icmp eq i64 %_4.i.i.i, %6
  br i1 %_9.i.i.i, label %_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main.exit.i.i, label %bb2.i.i.i

_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main.exit.i.i: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main.exit.i.i.i, %_RNvNtCsk3r1bwIROfw_5alloc5boxed14box_new_uninit.exit
  call void @llvm.experimental.noalias.scope.decl(metadata !57)
  call void @llvm.experimental.noalias.scope.decl(metadata !60)
  call void @llvm.experimental.noalias.scope.decl(metadata !63)
  %_9.i.i.i.i.i = load i64, ptr %rt, align 8, !range !40, !alias.scope !66, !noundef !1
  %12 = icmp eq i64 %_9.i.i.i.i.i, 0
  br i1 %12, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main.exit.i, label %bb6.i.i.i.i.i

bb6.i.i.i.i.i:                                    ; preds = %_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main.exit.i.i
  %_10.i.i.i.i.i = mul nuw i64 %_9.i.i.i.i.i, 88
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_5.i.i.i, i64 noundef range(i64 8, 0) %_10.i.i.i.i.i, i64 noundef 8) #9, !noalias !66
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main.exit.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main.exit.i: ; preds = %bb6.i.i.i.i.i, %_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main.exit.i.i
  %13 = getelementptr inbounds nuw i8, ptr %rt, i64 24
  call void @llvm.experimental.noalias.scope.decl(metadata !67)
  call void @llvm.experimental.noalias.scope.decl(metadata !70)
  call void @llvm.experimental.noalias.scope.decl(metadata !73)
  call void @llvm.experimental.noalias.scope.decl(metadata !76)
  %_9.i.i.i.i1.i = load i64, ptr %13, align 8, !range !40, !alias.scope !79, !noundef !1
  %14 = icmp eq i64 %_9.i.i.i.i1.i, 0
  br i1 %14, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main.exit.i, label %bb6.i.i.i.i2.i

bb6.i.i.i.i2.i:                                   ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main.exit.i
  %_10.i.i.i.i3.i = shl nuw i64 %_9.i.i.i.i1.i, 3
  %15 = getelementptr inbounds nuw i8, ptr %rt, i64 32
  %_16.i.i.i.i.i = load ptr, ptr %15, align 8, !alias.scope !79, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i.i, i64 noundef range(i64 8, 0) %_10.i.i.i.i3.i, i64 noundef 8) #9, !noalias !79
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main.exit.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main.exit.i: ; preds = %bb6.i.i.i.i2.i, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main.exit.i
  %16 = getelementptr inbounds nuw i8, ptr %rt, i64 48
  call void @llvm.experimental.noalias.scope.decl(metadata !80)
  call void @llvm.experimental.noalias.scope.decl(metadata !83)
  call void @llvm.experimental.noalias.scope.decl(metadata !86)
  call void @llvm.experimental.noalias.scope.decl(metadata !89)
  %_9.i.i.i.i4.i = load i64, ptr %16, align 8, !range !40, !alias.scope !92, !noundef !1
  %17 = icmp eq i64 %_9.i.i.i.i4.i, 0
  br i1 %17, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals7RuntimeECsapUEd6f1toS_4main.exit, label %bb6.i.i.i.i5.i

bb6.i.i.i.i5.i:                                   ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main.exit.i
  %_10.i.i.i.i6.i = shl nuw i64 %_9.i.i.i.i4.i, 3
  %18 = getelementptr inbounds nuw i8, ptr %rt, i64 56
  %_16.i.i.i.i7.i = load ptr, ptr %18, align 8, !alias.scope !92, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i7.i, i64 noundef range(i64 8, 0) %_10.i.i.i.i6.i, i64 noundef 8) #9, !noalias !92
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals7RuntimeECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals7RuntimeECsapUEd6f1toS_4main.exit: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main.exit.i, %bb6.i.i.i.i5.i
  call void @llvm.lifetime.end.p0(ptr nonnull %rt)
; call optrich_host::ffi::trace_mem_stats
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_1b2f10f69ce73648616295f18da675ee, i32 noundef 10) #9
  ret i32 %final_total
}

; <signals::Runtime>::memo_get
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime8memo_get(ptr noalias nofree noundef align 8 dereferenceable(72), i64 noundef) unnamed_addr #1

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #2

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #4

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #5

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #6

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #7

; <signals::Runtime>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime3new(ptr dead_on_unwind noalias nofree noundef writable sret([72 x i8]) align 8 captures(none) dereferenceable(72), i64 noundef) unnamed_addr #1

; <signals::Runtime>::create_signal
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13create_signal(ptr noalias nofree noundef align 8 dereferenceable(72), i32 noundef) unnamed_addr #1

; <pricing::PricingModel>::new
; Function Attrs: noinline nounwind
declare dso_local noundef align 8 dereferenceable(48) ptr @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new(ptr noalias nofree noundef align 8 dereferenceable(72), i64 noundef, i64 noundef) unnamed_addr #1

; <pricing::PricingModel>::total
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel5total(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #1

; <signals::Runtime>::create_effect
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13create_effect(ptr noalias nofree noundef align 8 dereferenceable(72), i64 noundef, ptr noundef nonnull) unnamed_addr #1

; <pricing::PricingModel>::tier_bonus
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel10tier_bonus(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #1

; <signals::Runtime>::memo_computes
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime13memo_computes(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(72), i64 noundef) unnamed_addr #1

; <signals::Runtime>::signal_set
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime10signal_set(ptr noalias nofree noundef align 8 dereferenceable(72), i64 noundef, i32 noundef) unnamed_addr #1

; <pricing::PricingModel>::subtotal
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel8subtotal(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #1

; <pricing::PricingModel>::discount
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel8discount(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #1

; <signals::Runtime>::effect_runs
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMCs9fI7AFi5XNT_7signalsNtB2_7Runtime11effect_runs(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(72), i64 noundef) unnamed_addr #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #8

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #3 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #9 = { nounwind }
attributes #10 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{}
!2 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!3 = !{!4, !6}
!4 = distinct !{!4, !5, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCsapUEd6f1toS_4main9EffectCtxENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_: %self"}
!5 = distinct !{!5, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCsapUEd6f1toS_4main9EffectCtxENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropBJ_"}
!6 = distinct !{!6, !7, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCsapUEd6f1toS_4main9EffectCtxEEB1c_: %_1"}
!7 = distinct !{!7, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCsapUEd6f1toS_4main9EffectCtxEEB1c_"}
!8 = !{!9, !11, !13}
!9 = distinct !{!9, !10, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCshRt2DG9pIpg_7pricing10PricingCtxENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!10 = distinct !{!10, !"_RNvXsh_NtCsk3r1bwIROfw_5alloc5boxedINtB5_3BoxNtCshRt2DG9pIpg_7pricing10PricingCtxENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!11 = distinct !{!11, !12, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCshRt2DG9pIpg_7pricing10PricingCtxEECsapUEd6f1toS_4main: %_1"}
!12 = distinct !{!12, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc5boxed3BoxNtCshRt2DG9pIpg_7pricing10PricingCtxEECsapUEd6f1toS_4main"}
!13 = distinct !{!13, !14, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main: %_1"}
!14 = distinct !{!14, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main"}
!15 = !{!16}
!16 = distinct !{!16, !17, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals7RuntimeECsapUEd6f1toS_4main: %_1"}
!17 = distinct !{!17, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals7RuntimeECsapUEd6f1toS_4main"}
!18 = !{!19}
!19 = distinct !{!19, !20, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!20 = distinct !{!20, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!21 = !{!22}
!22 = distinct !{!22, !23, !"_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!23 = distinct !{!23, !"_RNvXsq_NtCsk3r1bwIROfw_5alloc3vecINtB5_3VecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!24 = !{!22, !19, !16}
!25 = !{!26}
!26 = distinct !{!26, !27, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main: %_1"}
!27 = distinct !{!27, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals4NodeECsapUEd6f1toS_4main"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main: %_1"}
!30 = distinct !{!30, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main"}
!31 = !{!32}
!32 = distinct !{!32, !33, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main: %_1"}
!33 = distinct !{!33, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecNtCs9fI7AFi5XNT_7signals7DepEdgeEECsapUEd6f1toS_4main"}
!34 = !{!35}
!35 = distinct !{!35, !36, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecNtCs9fI7AFi5XNT_7signals7DepEdgeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!36 = distinct !{!36, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecNtCs9fI7AFi5XNT_7signals7DepEdgeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!37 = !{!38}
!38 = distinct !{!38, !39, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!39 = distinct !{!39, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!40 = !{i64 0, i64 -9223372036854775808}
!41 = !{!38, !35, !32, !29, !26}
!42 = !{!38, !35, !32, !29, !26, !22, !19, !16}
!43 = !{!44}
!44 = distinct !{!44, !45, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main: %_1"}
!45 = distinct !{!45, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main"}
!46 = !{!47}
!47 = distinct !{!47, !48, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecjEECsapUEd6f1toS_4main: %_1"}
!48 = distinct !{!48, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecjEECsapUEd6f1toS_4main"}
!49 = !{!50}
!50 = distinct !{!50, !51, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecjENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!51 = distinct !{!51, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecjENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!52 = !{!53}
!53 = distinct !{!53, !54, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!54 = distinct !{!54, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!55 = !{!53, !50, !47, !44, !26}
!56 = !{!53, !50, !47, !44, !26, !22, !19, !16}
!57 = !{!58}
!58 = distinct !{!58, !59, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!59 = distinct !{!59, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!60 = !{!61}
!61 = distinct !{!61, !62, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!62 = distinct !{!62, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!63 = !{!64}
!64 = distinct !{!64, !65, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!65 = distinct !{!65, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!66 = !{!64, !61, !58, !19, !16}
!67 = !{!68}
!68 = distinct !{!68, !69, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main: %_1"}
!69 = distinct !{!69, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main"}
!70 = !{!71}
!71 = distinct !{!71, !72, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecjEECsapUEd6f1toS_4main: %_1"}
!72 = distinct !{!72, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecjEECsapUEd6f1toS_4main"}
!73 = !{!74}
!74 = distinct !{!74, !75, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecjENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!75 = distinct !{!75, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecjENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!76 = !{!77}
!77 = distinct !{!77, !78, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!78 = distinct !{!78, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!79 = !{!77, !74, !71, !68, !16}
!80 = !{!81}
!81 = distinct !{!81, !82, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main: %_1"}
!82 = distinct !{!82, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc3vec3VecjEECsapUEd6f1toS_4main"}
!83 = !{!84}
!84 = distinct !{!84, !85, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecjEECsapUEd6f1toS_4main: %_1"}
!85 = distinct !{!85, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtCsk3r1bwIROfw_5alloc7raw_vec6RawVecjEECsapUEd6f1toS_4main"}
!86 = !{!87}
!87 = distinct !{!87, !88, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecjENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!88 = distinct !{!88, !"_RNvXs4_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecjENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!89 = !{!90}
!90 = distinct !{!90, !91, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main: %self"}
!91 = distinct !{!91, !"_RNvMs6_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsapUEd6f1toS_4main"}
!92 = !{!90, !87, !84, !81, !16}
