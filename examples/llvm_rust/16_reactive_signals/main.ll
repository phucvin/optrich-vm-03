; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@vtable.0 = private unnamed_addr constant <{ ptr, [16 x i8], ptr, ptr }> <{ ptr @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNCNvCsapUEd6f1toS_4main4main00EBH_, [16 x i8] c"\10\00\00\00\00\00\00\00\08\00\00\00\00\00\00\00", ptr @_RNSNvYNCNCNvCsapUEd6f1toS_4main4main00INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_once6vtableBa_, ptr @_RNCNCNvCsapUEd6f1toS_4main4main00B5_ }>, align 8
@alloc_6d3408e263c1a8b051ddc112cb74e114 = private unnamed_addr constant [12 x i8] c"effect.total", align 1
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
@alloc_e49a8dce3195009b64f9549143de050b = private unnamed_addr constant [6 x i8] c"before", align 1
@alloc_1b2f10f69ce73648616295f18da675ee = private unnamed_addr constant [10 x i8] c"after_drop", align 1

; core::ptr::drop_glue::<main::main::{closure#0}::{closure#0}>
; Function Attrs: nounwind
define internal void @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNCNvCsapUEd6f1toS_4main4main00EBH_(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(16) %_1) unnamed_addr #0 {
start:
  tail call void @llvm.experimental.noalias.scope.decl(metadata !1)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !4)
  %_5.i.i = load ptr, ptr %_1, align 8, !alias.scope !7, !nonnull !8, !noundef !8
  %_7.i.i = load i64, ptr %_5.i.i, align 8, !noalias !7, !noundef !8
  %_6.i.i = add i64 %_7.i.i, -1
  store i64 %_6.i.i, ptr %_5.i.i, align 8, !noalias !7
  %0 = icmp eq i64 %_6.i.i, 0
  br i1 %0, label %bb1.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit

bb1.i.i:                                          ; preds = %start
; call <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
  tail call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef nonnull readonly align 8 dereferenceable(8) %_1) #10
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit: ; preds = %start, %bb1.i.i
  ret void
}

; main::main::{closure#0}::{closure#0}
; Function Attrs: inlinehint nounwind
define internal void @_RNCNCNvCsapUEd6f1toS_4main4main00B5_(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(16) %_1) unnamed_addr #1 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %_3 = load i64, ptr %0, align 8, !noundef !8
; call <signals::Memo<i32>>::get
  %t = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_3) #10
  %_6 = load ptr, ptr %_1, align 8, !nonnull !8, !noundef !8
  %_8 = getelementptr inbounds nuw i8, ptr %_6, i64 16
  store i32 %t, ptr %_8, align 4
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6d3408e263c1a8b051ddc112cb74e114, i32 noundef 12, i32 noundef %t) #10
  ret void
}

; <main::main::{closure#0}::{closure#0} as core::ops::function::FnOnce<()>>::call_once::{shim:vtable#0}
; Function Attrs: inlinehint nounwind
define internal void @_RNSNvYNCNCNvCsapUEd6f1toS_4main4main00INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_once6vtableBa_(ptr nofree noundef readonly captures(none) %_1) unnamed_addr #1 {
start:
  %_1.i = alloca [16 x i8], align 8
  %0 = load ptr, ptr %_1, align 8, !nonnull !8, !noundef !8
  %1 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %2 = load i64, ptr %1, align 8, !noundef !8
  call void @llvm.lifetime.start.p0(ptr nonnull %_1.i)
  store ptr %0, ptr %_1.i, align 8
  %3 = getelementptr inbounds nuw i8, ptr %_1.i, i64 8
  store i64 %2, ptr %3, align 8
; call <signals::Memo<i32>>::get
  %t.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %2) #10, !noalias !9
  %_8.i.i = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i32 %t.i.i, ptr %_8.i.i, align 4, !noalias !9
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6d3408e263c1a8b051ddc112cb74e114, i32 noundef 12, i32 noundef %t.i.i) #10, !noalias !9
  %_7.i.i.i.i = load i64, ptr %0, align 8, !noalias !12, !noundef !8
  %_6.i.i.i.i = add i64 %_7.i.i.i.i, -1
  store i64 %_6.i.i.i.i, ptr %0, align 8, !noalias !12
  %4 = icmp eq i64 %_6.i.i.i.i, 0
  br i1 %4, label %bb1.i.i.i.i, label %_RNvYNCNCNvCsapUEd6f1toS_4main4main00INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_onceB8_.exit

bb1.i.i.i.i:                                      ; preds = %start
; call <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef nonnull readonly align 8 dereferenceable(16) %_1.i) #10
  br label %_RNvYNCNCNvCsapUEd6f1toS_4main4main00INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_onceB8_.exit

_RNvYNCNCNvCsapUEd6f1toS_4main4main00INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_onceB8_.exit: ; preds = %start, %bb1.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %_1.i)
  ret void
}

; <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
; Function Attrs: noinline nounwind
define dso_local void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(8) %self) unnamed_addr #2 {
start:
  %_3 = load ptr, ptr %self, align 8, !nonnull !8, !noundef !8
  %_11.i.i = icmp eq ptr %_3, inttoptr (i64 -1 to ptr)
  br i1 %_11.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit, label %bb7.i.i

bb7.i.i:                                          ; preds = %start
  %_18.i.i = getelementptr inbounds nuw i8, ptr %_3, i64 8
  %_22.i.i = load i64, ptr %_18.i.i, align 8, !noalias !19, !noundef !8
  %_21.i.i = add i64 %_22.i.i, -1
  store i64 %_21.i.i, ptr %_18.i.i, align 8, !noalias !19
  %0 = icmp eq i64 %_21.i.i, 0
  br i1 %0, label %bb1.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit

bb1.i.i:                                          ; preds = %bb7.i.i
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_3, i64 noundef 24, i64 noundef 8) #10, !noalias !19
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit: ; preds = %start, %bb7.i.i, %bb1.i.i
  ret void
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %last_total.i.i = alloca [8 x i8], align 8
  %model.i.i = alloca [32 x i8], align 8
  %_guard.i = alloca [8 x i8], align 8
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #10
; call signals::enter_runtime
  %prev.i = tail call noundef i64 @_RNvCs9fI7AFi5XNT_7signals13enter_runtime(i64 noundef 16) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %_guard.i)
  store i64 %prev.i, ptr %_guard.i, align 8
; call signals::create_signal
  %price.i.i = tail call noundef i64 @_RNvCs9fI7AFi5XNT_7signals13create_signal(i32 noundef 10) #10
; call signals::create_signal
  %qty.i.i = tail call noundef i64 @_RNvCs9fI7AFi5XNT_7signals13create_signal(i32 noundef 5) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %model.i.i)
; call <pricing::PricingModel>::new
  call void @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new(ptr noalias nofree noundef nonnull sret([32 x i8]) align 8 captures(none) dereferenceable(32) %model.i.i, i64 noundef %price.i.i, i64 noundef %qty.i.i) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %last_total.i.i)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #10
; call __rustc::__rust_alloc
  %0 = tail call noundef align 8 dereferenceable_or_null(24) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef range(i64 16, 25) 24, i64 noundef 8) #10
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb4.i.i.i.i, label %bb23.i.i, !prof !24

bb4.i.i.i.i:                                      ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 24) #11
  unreachable

bb23.i.i:                                         ; preds = %start
  %_4.sroa.4.0._6.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i64 1, ptr %_4.sroa.4.0._6.sroa_idx.i.i.i, align 8
  %_4.sroa.5.0._6.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i32 0, ptr %_4.sroa.5.0._6.sroa_idx.i.i.i, align 8
  store ptr %0, ptr %last_total.i.i, align 8
  store i64 2, ptr %0, align 8
  %2 = getelementptr inbounds nuw i8, ptr %model.i.i, i64 24
  %total.i.i = load i64, ptr %2, align 8, !noundef !8
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #10
; call __rustc::__rust_alloc
  %3 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef range(i64 16, 25) 16, i64 noundef 8) #10
  %4 = icmp eq ptr %3, null
  br i1 %4, label %bb4.i.i1.i.i, label %_RINvCs9fI7AFi5XNT_7signals13create_effectNCNCNvCsapUEd6f1toS_4main4main00EBJ_.exit.i.i, !prof !24

bb4.i.i1.i.i:                                     ; preds = %bb23.i.i
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 16) #11
  unreachable

_RINvCs9fI7AFi5XNT_7signals13create_effectNCNCNvCsapUEd6f1toS_4main4main00EBJ_.exit.i.i: ; preds = %bb23.i.i
  store ptr %0, ptr %3, align 8
  %5 = getelementptr inbounds nuw i8, ptr %3, i64 8
  store i64 %total.i.i, ptr %5, align 8
; call signals::create_effect_boxed
  %_0.i.i.i = tail call noundef i64 @_RNvCs9fI7AFi5XNT_7signals19create_effect_boxed(ptr noundef nonnull %3, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40) @vtable.0) #10
  %6 = getelementptr inbounds nuw i8, ptr %model.i.i, i64 16
  %_11.i.i = load i64, ptr %6, align 8, !noundef !8
; call <signals::Memo<i32>>::get
  %b0.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_11.i.i) #10
; call <signals::Memo<i32>>::get
  %_13.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %total.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6e646334eaae59325e9850d6b30e2405, i32 noundef 10, i32 noundef %_13.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_2b39cc0c9568c52f4f4b00527ba9ab14, i32 noundef 10, i32 noundef %b0.i.i) #10
; call <signals::Memo<i32>>::computes
  %_17.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(i64 noundef %_11.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_e720fba660c75ff53832a937bf4cd13f, i32 noundef 19, i32 noundef %_17.i.i) #10
; call <signals::Signal<i32>>::set
  tail call void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(i64 noundef %price.i.i, i32 noundef 12) #10
; call <signals::Memo<i32>>::get
  %b1.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_11.i.i) #10
  %_22.i.i = load i64, ptr %model.i.i, align 8, !noundef !8
; call <signals::Memo<i32>>::get
  %_21.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_22.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_dce63287bed2728c54336d1a1502bf54, i32 noundef 14, i32 noundef %_21.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_adbd63a41972f2710b315103e4c5d10f, i32 noundef 11, i32 noundef %b1.i.i) #10
; call <signals::Memo<i32>>::computes
  %_26.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(i64 noundef %_11.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_ff94844962d49c5ef899f4981b57215c, i32 noundef 20, i32 noundef %_26.i.i) #10
; call <signals::Signal<i32>>::set
  tail call void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(i64 noundef %price.i.i, i32 noundef 12) #10
; call <signals::Signal<i32>>::set
  tail call void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(i64 noundef %qty.i.i, i32 noundef 10) #10
; call <signals::Memo<i32>>::get
  %b2.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_11.i.i) #10
; call <signals::Memo<i32>>::get
  %_31.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_22.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_58baa0b2dc39f811d9d958a672ca01dd, i32 noundef 14, i32 noundef %_31.i.i) #10
  %7 = getelementptr inbounds nuw i8, ptr %model.i.i, i64 8
  %_34.i.i = load i64, ptr %7, align 8, !noundef !8
; call <signals::Memo<i32>>::get
  %_33.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef %_34.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_040a73b0c5b5683439e95a74551f3748, i32 noundef 14, i32 noundef %_33.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_b1cab02bf5acb340c36ad79d4301320e, i32 noundef 11, i32 noundef %b2.i.i) #10
; call <signals::Memo<i32>>::computes
  %_38.i.i = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(i64 noundef %_11.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_08e1ab14ab2c4f58fa4d757d303640f2, i32 noundef 20, i32 noundef %_38.i.i) #10
; call <signals::Effect>::runs
  %_41.i.i = tail call noundef i32 @_RNvMs2_Cs9fI7AFi5XNT_7signalsNtB5_6Effect4runs(i64 noundef %_0.i.i.i) #10
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_11da1958ea41780cf93366540bf2eb71, i32 noundef 11, i32 noundef %_41.i.i) #10
  %_0.i.i = load i32, ptr %_4.sroa.5.0._6.sroa_idx.i.i.i, align 8, !noundef !8
  %_7.i.i.i.i = load i64, ptr %0, align 8, !noalias !25, !noundef !8
  %_6.i.i.i.i = add i64 %_7.i.i.i.i, -1
  store i64 %_6.i.i.i.i, ptr %0, align 8, !noalias !25
  %8 = icmp eq i64 %_6.i.i.i.i, 0
  br i1 %8, label %bb1.i.i.i.i, label %_RINvCs9fI7AFi5XNT_7signals12with_runtimelNCNvCsapUEd6f1toS_4main4main0EBH_.exit

bb1.i.i.i.i:                                      ; preds = %_RINvCs9fI7AFi5XNT_7signals13create_effectNCNCNvCsapUEd6f1toS_4main4main00EBJ_.exit.i.i
; call <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef nonnull readonly align 8 dereferenceable(8) %last_total.i.i) #10
  br label %_RINvCs9fI7AFi5XNT_7signals12with_runtimelNCNvCsapUEd6f1toS_4main4main0EBH_.exit

_RINvCs9fI7AFi5XNT_7signals12with_runtimelNCNvCsapUEd6f1toS_4main4main0EBH_.exit: ; preds = %_RINvCs9fI7AFi5XNT_7signals13create_effectNCNCNvCsapUEd6f1toS_4main4main00EBJ_.exit.i.i, %bb1.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %last_total.i.i)
  call void @llvm.lifetime.end.p0(ptr nonnull %model.i.i)
; call <signals::with_runtime::Guard as core::ops::drop::Drop>::drop
  call void @_RNvXNvCs9fI7AFi5XNT_7signals12with_runtimeNtB2_5GuardNtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4drop(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %_guard.i) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %_guard.i)
; call optrich_host::ffi::trace_mem_stats
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_1b2f10f69ce73648616295f18da675ee, i32 noundef 10) #10
  ret i32 %_0.i.i
}

; signals::enter_runtime
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvCs9fI7AFi5XNT_7signals13enter_runtime(i64 noundef) unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; signals::create_effect_boxed
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvCs9fI7AFi5XNT_7signals19create_effect_boxed(ptr noundef nonnull, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40)) unnamed_addr #2

; <signals::with_runtime::Guard as core::ops::drop::Drop>::drop
; Function Attrs: nounwind
declare dso_local void @_RNvXNvCs9fI7AFi5XNT_7signals12with_runtimeNtB2_5GuardNtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4drop(ptr noalias nofree noundef align 8 dereferenceable(8)) unnamed_addr #0

; <signals::Memo<i32>>::get
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(i64 noundef) unnamed_addr #2

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #4

; signals::create_signal
; Function Attrs: noinline nounwind
declare dso_local noundef i64 @_RNvCs9fI7AFi5XNT_7signals13create_signal(i32 noundef) unnamed_addr #2

; <pricing::PricingModel>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new(ptr dead_on_unwind noalias nofree noundef writable sret([32 x i8]) align 8 captures(none) dereferenceable(32), i64 noundef, i64 noundef) unnamed_addr #2

; <signals::Memo<i32>>::computes
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(i64 noundef) unnamed_addr #2

; <signals::Signal<i32>>::set
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(i64 noundef, i32 noundef) unnamed_addr #2

; <signals::Effect>::runs
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMs2_Cs9fI7AFi5XNT_7signalsNtB5_6Effect4runs(i64 noundef) unnamed_addr #2

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #5

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #6

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #7

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #9

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { inlinehint nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #5 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #8 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #10 = { nounwind }
attributes #11 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main: %_1"}
!3 = distinct !{!3, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main"}
!4 = !{!5}
!5 = distinct !{!5, !6, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!6 = distinct !{!6, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!7 = !{!5, !2}
!8 = !{}
!9 = !{!10}
!10 = distinct !{!10, !11, !"_RNCNCNvCsapUEd6f1toS_4main4main00B5_: %_1"}
!11 = distinct !{!11, !"_RNCNCNvCsapUEd6f1toS_4main4main00B5_"}
!12 = !{!13, !15, !17}
!13 = distinct !{!13, !14, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!14 = distinct !{!14, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!15 = distinct !{!15, !16, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main: %_1"}
!16 = distinct !{!16, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main"}
!17 = distinct !{!17, !18, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNCNvCsapUEd6f1toS_4main4main00EBH_: %_1"}
!18 = distinct !{!18, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNCNvCsapUEd6f1toS_4main4main00EBH_"}
!19 = !{!20, !22}
!20 = distinct !{!20, !21, !"_RNvXs1d_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB6_4WeakINtNtCs3BrL5760FL7_4core4cell4CelllERNtNtBa_5alloc6GlobalENtNtNtBR_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!21 = distinct !{!21, !"_RNvXs1d_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB6_4WeakINtNtCs3BrL5760FL7_4core4cell4CelllERNtNtBa_5alloc6GlobalENtNtNtBR_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!22 = distinct !{!22, !23, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main: %_1"}
!23 = distinct !{!23, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main"}
!24 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!25 = !{!26, !28}
!26 = distinct !{!26, !27, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!27 = distinct !{!27, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!28 = distinct !{!28, !29, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main: %_1"}
!29 = distinct !{!29, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main"}
