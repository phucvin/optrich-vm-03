; ModuleID = 'main.79582e33e4ee49e4-cgu.0'
source_filename = "main.79582e33e4ee49e4-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@vtable.0 = private unnamed_addr constant <{ ptr, [16 x i8], ptr, ptr }> <{ ptr @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNvCsapUEd6f1toS_4main4main0EBF_, [16 x i8] c"\10\00\00\00\00\00\00\00\08\00\00\00\00\00\00\00", ptr @_RNSNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_once6vtableB8_, ptr @_RNCNvCsapUEd6f1toS_4main4main0B3_ }>, align 8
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

; core::ptr::drop_glue::<main::main::{closure#0}>
; Function Attrs: nounwind
define internal void @_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNvCsapUEd6f1toS_4main4main0EBF_(ptr noalias nofree noundef align 8 dereferenceable(16) %_1) unnamed_addr #0 {
start:
  tail call void @llvm.experimental.noalias.scope.decl(metadata !1)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !4)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !7)
  %_5.i.i.i = load ptr, ptr %_1, align 8, !alias.scope !10, !nonnull !11, !noundef !11
  %_7.i.i.i = load i64, ptr %_5.i.i.i, align 8, !noalias !10, !noundef !11
  %_6.i.i.i = add i64 %_7.i.i.i, -1
  store i64 %_6.i.i.i, ptr %_5.i.i.i, align 8, !noalias !10
  %0 = icmp eq i64 %_6.i.i.i, 0
  br i1 %0, label %bb1.i.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit

bb1.i.i.i:                                        ; preds = %start
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  tail call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %_1) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit: ; preds = %start, %bb1.i.i.i
  %1 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !12)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !15)
  %_5.i.i = load ptr, ptr %1, align 8, !alias.scope !18, !nonnull !11, !noundef !11
  %_7.i.i = load i64, ptr %_5.i.i, align 8, !noalias !18, !noundef !11
  %_6.i.i = add i64 %_7.i.i, -1
  store i64 %_6.i.i, ptr %_5.i.i, align 8, !noalias !18
  %2 = icmp eq i64 %_6.i.i, 0
  br i1 %2, label %bb1.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit

bb1.i.i:                                          ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit
; call <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
  tail call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef nonnull readonly align 8 dereferenceable(8) %1) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit, %bb1.i.i
  ret void
}

; main::main::{closure#0}
; Function Attrs: inlinehint nounwind
define internal void @_RNCNvCsapUEd6f1toS_4main4main0B3_(ptr noalias nofree noundef align 8 captures(address, read_provenance) dereferenceable(16) %_1) unnamed_addr #1 {
start:
; call <signals::Memo<i32>>::get
  %t = tail call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_1) #12
  %0 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %_6 = load ptr, ptr %0, align 8, !nonnull !11, !noundef !11
  %_8 = getelementptr inbounds nuw i8, ptr %_6, i64 16
  store i32 %t, ptr %_8, align 4
; call optrich_host::ffi::trace_i32
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6d3408e263c1a8b051ddc112cb74e114, i32 noundef 12, i32 noundef %t) #12
  ret void
}

; <main::main::{closure#0} as core::ops::function::FnOnce<()>>::call_once::{shim:vtable#0}
; Function Attrs: inlinehint nounwind
define internal void @_RNSNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_once6vtableB8_(ptr nofree noundef readonly captures(none) %_1) unnamed_addr #1 {
start:
  %_1.i = alloca [16 x i8], align 8
  %0 = load ptr, ptr %_1, align 8, !nonnull !11, !noundef !11
  %1 = getelementptr inbounds nuw i8, ptr %_1, i64 8
  %2 = load ptr, ptr %1, align 8, !nonnull !11, !noundef !11
  call void @llvm.lifetime.start.p0(ptr nonnull %_1.i)
  store ptr %0, ptr %_1.i, align 8
  %3 = getelementptr inbounds nuw i8, ptr %_1.i, i64 8
  store ptr %2, ptr %3, align 8
; call <signals::Memo<i32>>::get
  %t.i.i = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(16) %_1.i) #12
  %_8.i.i = getelementptr inbounds nuw i8, ptr %2, i64 16
  store i32 %t.i.i, ptr %_8.i.i, align 4
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6d3408e263c1a8b051ddc112cb74e114, i32 noundef 12, i32 noundef %t.i.i) #12
  call void @llvm.experimental.noalias.scope.decl(metadata !19)
  call void @llvm.experimental.noalias.scope.decl(metadata !22)
  call void @llvm.experimental.noalias.scope.decl(metadata !25)
  call void @llvm.experimental.noalias.scope.decl(metadata !28)
  %_5.i.i.i.i.i = load ptr, ptr %_1.i, align 8, !alias.scope !31, !nonnull !11, !noundef !11
  %_7.i.i.i.i.i = load i64, ptr %_5.i.i.i.i.i, align 8, !noalias !31, !noundef !11
  %_6.i.i.i.i.i = add i64 %_7.i.i.i.i.i, -1
  store i64 %_6.i.i.i.i.i, ptr %_5.i.i.i.i.i, align 8, !noalias !31
  %4 = icmp eq i64 %_6.i.i.i.i.i, 0
  br i1 %4, label %bb1.i.i.i.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i.i

bb1.i.i.i.i.i:                                    ; preds = %start
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %_1.i) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i.i: ; preds = %bb1.i.i.i.i.i, %start
  call void @llvm.experimental.noalias.scope.decl(metadata !32)
  call void @llvm.experimental.noalias.scope.decl(metadata !35)
  %_5.i.i.i.i = load ptr, ptr %3, align 8, !alias.scope !38, !nonnull !11, !noundef !11
  %_7.i.i.i.i = load i64, ptr %_5.i.i.i.i, align 8, !noalias !39, !noundef !11
  %_6.i.i.i.i = add i64 %_7.i.i.i.i, -1
  store i64 %_6.i.i.i.i, ptr %_5.i.i.i.i, align 8, !noalias !39
  %5 = icmp eq i64 %_6.i.i.i.i, 0
  br i1 %5, label %bb1.i.i.i.i, label %_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_onceB6_.exit

bb1.i.i.i.i:                                      ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i.i
; call <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef nonnull readonly align 8 dereferenceable(8) %3) #12
  br label %_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_onceB6_.exit

_RNvYNCNvCsapUEd6f1toS_4main4main0INtNtNtCs3BrL5760FL7_4core3ops8function6FnOnceuE9call_onceB6_.exit: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i.i, %bb1.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %_1.i)
  ret void
}

; <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
; Function Attrs: noinline nounwind
define dso_local void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(8) %self) unnamed_addr #2 {
start:
  %_3 = load ptr, ptr %self, align 8, !nonnull !11, !noundef !11
  %_11.i.i = icmp eq ptr %_3, inttoptr (i64 -1 to ptr)
  br i1 %_11.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit, label %bb7.i.i

bb7.i.i:                                          ; preds = %start
  %_18.i.i = getelementptr inbounds nuw i8, ptr %_3, i64 8
  %_22.i.i = load i64, ptr %_18.i.i, align 8, !noalias !40, !noundef !11
  %_21.i.i = add i64 %_22.i.i, -1
  store i64 %_21.i.i, ptr %_18.i.i, align 8, !noalias !40
  %0 = icmp eq i64 %_21.i.i, 0
  br i1 %0, label %bb1.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit

bb1.i.i:                                          ; preds = %bb7.i.i
; call __rustc::__rust_dealloc
  tail call void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr noundef nonnull %_3, i64 noundef 24, i64 noundef 8) #12, !noalias !40
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main.exit: ; preds = %start, %bb7.i.i, %bb1.i.i
  ret void
}

; Function Attrs: nounwind
define dso_local noundef i32 @main() unnamed_addr #0 {
start:
  %eff = alloca [8 x i8], align 8
  %last_total = alloca [8 x i8], align 8
  %model = alloca [32 x i8], align 8
  %qty = alloca [8 x i8], align 8
  %price = alloca [8 x i8], align 8
; call optrich_host::ffi::trace_mem_stats
  tail call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_e49a8dce3195009b64f9549143de050b, i32 noundef 6) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %price)
; call signals::create_signal
  %0 = tail call noundef nonnull ptr @_RNvCs9fI7AFi5XNT_7signals13create_signal(i32 noundef 10) #12
  store ptr %0, ptr %price, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %qty)
; call signals::create_signal
  %1 = tail call noundef nonnull ptr @_RNvCs9fI7AFi5XNT_7signals13create_signal(i32 noundef 5) #12
  store ptr %1, ptr %qty, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %model)
  %_66 = load i64, ptr %0, align 8, !noundef !11
  %_67 = icmp ne i64 %_66, 0
  tail call void @llvm.assume(i1 %_67)
  %_68 = add i64 %_66, 1
  store i64 %_68, ptr %0, align 8
  %2 = icmp eq i64 %_68, 0
  br i1 %2, label %bb26, label %bb28, !prof !45

bb26:                                             ; preds = %start
  tail call void @llvm.trap()
  unreachable

bb28:                                             ; preds = %start
  %_79 = load i64, ptr %1, align 8, !noundef !11
  %_80 = icmp ne i64 %_79, 0
  tail call void @llvm.assume(i1 %_80)
  %_81 = add i64 %_79, 1
  store i64 %_81, ptr %1, align 8
  %3 = icmp eq i64 %_81, 0
  br i1 %3, label %bb29, label %bb31, !prof !45

bb29:                                             ; preds = %bb28
  tail call void @llvm.trap()
  unreachable

bb31:                                             ; preds = %bb28
; call <pricing::PricingModel>::new
  call void @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new(ptr noalias nofree noundef nonnull sret([32 x i8]) align 8 captures(none) dereferenceable(32) %model, ptr noundef nonnull %0, ptr noundef nonnull %1) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %last_total)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #12
; call __rustc::__rust_alloc
  %4 = tail call noundef align 8 dereferenceable_or_null(24) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef range(i64 16, 25) 24, i64 noundef 8) #12
  %5 = icmp eq ptr %4, null
  br i1 %5, label %bb4.i.i, label %bb34, !prof !45

bb4.i.i:                                          ; preds = %bb31
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 24) #13
  unreachable

bb34:                                             ; preds = %bb31
  %_4.sroa.4.0._6.sroa_idx.i = getelementptr inbounds nuw i8, ptr %4, i64 8
  store i64 1, ptr %_4.sroa.4.0._6.sroa_idx.i, align 8
  %_4.sroa.5.0._6.sroa_idx.i = getelementptr inbounds nuw i8, ptr %4, i64 16
  store i32 0, ptr %_4.sroa.5.0._6.sroa_idx.i, align 8
  store ptr %4, ptr %last_total, align 8
  store i64 2, ptr %4, align 8
  %6 = getelementptr inbounds nuw i8, ptr %model, i64 24
  %_103 = load ptr, ptr %6, align 8, !nonnull !11, !noundef !11
  %_104 = load i64, ptr %_103, align 8, !noundef !11
  %_105 = icmp ne i64 %_104, 0
  tail call void @llvm.assume(i1 %_105)
  %_106 = add i64 %_104, 1
  store i64 %_106, ptr %_103, align 8
  %7 = icmp eq i64 %_106, 0
  br i1 %7, label %bb35, label %bb37, !prof !45

bb35:                                             ; preds = %bb34
  tail call void @llvm.trap()
  unreachable

bb37:                                             ; preds = %bb34
  call void @llvm.lifetime.start.p0(ptr nonnull %eff)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #12
; call __rustc::__rust_alloc
  %8 = tail call noundef align 8 dereferenceable_or_null(16) ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef range(i64 16, 25) 16, i64 noundef 8) #12
  %9 = icmp eq ptr %8, null
  br i1 %9, label %bb4.i.i1, label %_RINvCs9fI7AFi5XNT_7signals13create_effectNCNvCsapUEd6f1toS_4main4main0EBH_.exit, !prof !45

bb4.i.i1:                                         ; preds = %bb37
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef 8, i64 noundef 16) #13
  unreachable

_RINvCs9fI7AFi5XNT_7signals13create_effectNCNvCsapUEd6f1toS_4main4main0EBH_.exit: ; preds = %bb37
  store ptr %_103, ptr %8, align 8
  %10 = getelementptr inbounds nuw i8, ptr %8, i64 8
  store ptr %4, ptr %10, align 8
; call signals::create_effect_boxed
  %_0.i = tail call noundef nonnull ptr @_RNvCs9fI7AFi5XNT_7signals19create_effect_boxed(ptr noundef nonnull %8, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40) @vtable.0) #12
  store ptr %_0.i, ptr %eff, align 8
  %_13 = getelementptr inbounds nuw i8, ptr %model, i64 16
; call <signals::Memo<i32>>::get
  %b0 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_13) #12
; call <signals::Memo<i32>>::get
  %_15 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %6) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_6e646334eaae59325e9850d6b30e2405, i32 noundef 10, i32 noundef %_15) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_2b39cc0c9568c52f4f4b00527ba9ab14, i32 noundef 10, i32 noundef %b0) #12
; call <signals::Memo<i32>>::computes
  %_20 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_13) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_e720fba660c75ff53832a937bf4cd13f, i32 noundef 19, i32 noundef %_20) #12
; call <signals::Signal<i32>>::set
  call void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %price, i32 noundef 12) #12
; call <signals::Memo<i32>>::get
  %b1 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_13) #12
; call <signals::Memo<i32>>::get
  %_27 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_dce63287bed2728c54336d1a1502bf54, i32 noundef 14, i32 noundef %_27) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_adbd63a41972f2710b315103e4c5d10f, i32 noundef 11, i32 noundef %b1) #12
; call <signals::Memo<i32>>::computes
  %_32 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_13) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_ff94844962d49c5ef899f4981b57215c, i32 noundef 20, i32 noundef %_32) #12
; call <signals::Signal<i32>>::set
  call void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %price, i32 noundef 12) #12
; call <signals::Signal<i32>>::set
  call void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %qty, i32 noundef 10) #12
; call <signals::Memo<i32>>::get
  %b2 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_13) #12
; call <signals::Memo<i32>>::get
  %_41 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %model) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_58baa0b2dc39f811d9d958a672ca01dd, i32 noundef 14, i32 noundef %_41) #12
  %_45 = getelementptr inbounds nuw i8, ptr %model, i64 8
; call <signals::Memo<i32>>::get
  %_44 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_45) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_040a73b0c5b5683439e95a74551f3748, i32 noundef 14, i32 noundef %_44) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_b1cab02bf5acb340c36ad79d4301320e, i32 noundef 11, i32 noundef %b2) #12
; call <signals::Memo<i32>>::computes
  %_49 = call noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %_13) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_08e1ab14ab2c4f58fa4d757d303640f2, i32 noundef 20, i32 noundef %_49) #12
; call <signals::Effect>::runs
  %_53 = call noundef i32 @_RNvMs2_Cs9fI7AFi5XNT_7signalsNtB5_6Effect4runs(ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(8) %eff) #12
; call optrich_host::ffi::trace_i32
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef nonnull @alloc_11da1958ea41780cf93366540bf2eb71, i32 noundef 11, i32 noundef %_53) #12
  %final_total = load i32, ptr %_4.sroa.5.0._6.sroa_idx.i, align 8, !noundef !11
  call void @llvm.experimental.noalias.scope.decl(metadata !46)
  call void @llvm.experimental.noalias.scope.decl(metadata !49)
  call void @llvm.experimental.noalias.scope.decl(metadata !52)
  %_5.i.i.i = load ptr, ptr %eff, align 8, !alias.scope !55, !nonnull !11, !noundef !11
  %_7.i.i.i = load i64, ptr %_5.i.i.i, align 8, !noalias !55, !noundef !11
  %_6.i.i.i = add i64 %_7.i.i.i, -1
  store i64 %_6.i.i.i, ptr %_5.i.i.i, align 8, !noalias !55
  %11 = icmp eq i64 %_6.i.i.i, 0
  br i1 %11, label %bb1.i.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main.exit

bb1.i.i.i:                                        ; preds = %_RINvCs9fI7AFi5XNT_7signals13create_effectNCNvCsapUEd6f1toS_4main4main0EBH_.exit
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %eff) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main.exit: ; preds = %_RINvCs9fI7AFi5XNT_7signals13create_effectNCNvCsapUEd6f1toS_4main4main0EBH_.exit, %bb1.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %eff)
  %_7.i.i = load i64, ptr %4, align 8, !noalias !56, !noundef !11
  %_6.i.i = add i64 %_7.i.i, -1
  store i64 %_6.i.i, ptr %4, align 8, !noalias !56
  %12 = icmp eq i64 %_6.i.i, 0
  br i1 %12, label %bb1.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit

bb1.i.i:                                          ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main.exit
; call <alloc::rcs::rc::Rc<core::cell::Cell<i32>>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEE9drop_slowCsapUEd6f1toS_4main(ptr noalias nofree noundef nonnull readonly align 8 dereferenceable(8) %last_total) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main.exit, %bb1.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %last_total)
  call void @llvm.experimental.noalias.scope.decl(metadata !61)
  call void @llvm.experimental.noalias.scope.decl(metadata !64)
  call void @llvm.experimental.noalias.scope.decl(metadata !67)
  call void @llvm.experimental.noalias.scope.decl(metadata !70)
  %_5.i.i.i.i = load ptr, ptr %model, align 8, !alias.scope !73, !nonnull !11, !noundef !11
  %_7.i.i.i.i = load i64, ptr %_5.i.i.i.i, align 8, !noalias !73, !noundef !11
  %_6.i.i.i.i = add i64 %_7.i.i.i.i, -1
  store i64 %_6.i.i.i.i, ptr %_5.i.i.i.i, align 8, !noalias !73
  %13 = icmp eq i64 %_6.i.i.i.i, 0
  br i1 %13, label %bb1.i.i.i.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i

bb1.i.i.i.i:                                      ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(32) %model) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i: ; preds = %bb1.i.i.i.i, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main.exit
  call void @llvm.experimental.noalias.scope.decl(metadata !74)
  call void @llvm.experimental.noalias.scope.decl(metadata !77)
  call void @llvm.experimental.noalias.scope.decl(metadata !80)
  %_5.i.i.i1.i = load ptr, ptr %_45, align 8, !alias.scope !83, !nonnull !11, !noundef !11
  %_7.i.i.i2.i = load i64, ptr %_5.i.i.i1.i, align 8, !noalias !84, !noundef !11
  %_6.i.i.i3.i = add i64 %_7.i.i.i2.i, -1
  store i64 %_6.i.i.i3.i, ptr %_5.i.i.i1.i, align 8, !noalias !84
  %14 = icmp eq i64 %_6.i.i.i3.i, 0
  br i1 %14, label %bb1.i.i.i4.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit5.i

bb1.i.i.i4.i:                                     ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %_45) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit5.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit5.i: ; preds = %bb1.i.i.i4.i, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit.i
  call void @llvm.experimental.noalias.scope.decl(metadata !85)
  call void @llvm.experimental.noalias.scope.decl(metadata !88)
  call void @llvm.experimental.noalias.scope.decl(metadata !91)
  %_5.i.i.i6.i = load ptr, ptr %_13, align 8, !alias.scope !94, !nonnull !11, !noundef !11
  %_7.i.i.i7.i = load i64, ptr %_5.i.i.i6.i, align 8, !noalias !95, !noundef !11
  %_6.i.i.i8.i = add i64 %_7.i.i.i7.i, -1
  store i64 %_6.i.i.i8.i, ptr %_5.i.i.i6.i, align 8, !noalias !95
  %15 = icmp eq i64 %_6.i.i.i8.i, 0
  br i1 %15, label %bb1.i.i.i9.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit10.i

bb1.i.i.i9.i:                                     ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit5.i
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %_13) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit10.i

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit10.i: ; preds = %bb1.i.i.i9.i, %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit5.i
  call void @llvm.experimental.noalias.scope.decl(metadata !96)
  call void @llvm.experimental.noalias.scope.decl(metadata !99)
  call void @llvm.experimental.noalias.scope.decl(metadata !102)
  %_5.i.i.i11.i = load ptr, ptr %6, align 8, !alias.scope !105, !nonnull !11, !noundef !11
  %_7.i.i.i12.i = load i64, ptr %_5.i.i.i11.i, align 8, !noalias !106, !noundef !11
  %_6.i.i.i13.i = add i64 %_7.i.i.i12.i, -1
  store i64 %_6.i.i.i13.i, ptr %_5.i.i.i11.i, align 8, !noalias !106
  %16 = icmp eq i64 %_6.i.i.i13.i, 0
  br i1 %16, label %bb1.i.i.i14.i, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main.exit

bb1.i.i.i14.i:                                    ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit10.i
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %6) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main.exit: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main.exit10.i, %bb1.i.i.i14.i
  call void @llvm.lifetime.end.p0(ptr nonnull %model)
  call void @llvm.experimental.noalias.scope.decl(metadata !107)
  call void @llvm.experimental.noalias.scope.decl(metadata !110)
  call void @llvm.experimental.noalias.scope.decl(metadata !113)
  %_5.i.i.i2 = load ptr, ptr %qty, align 8, !alias.scope !116, !nonnull !11, !noundef !11
  %_7.i.i.i3 = load i64, ptr %_5.i.i.i2, align 8, !noalias !116, !noundef !11
  %_6.i.i.i4 = add i64 %_7.i.i.i3, -1
  store i64 %_6.i.i.i4, ptr %_5.i.i.i2, align 8, !noalias !116
  %17 = icmp eq i64 %_6.i.i.i4, 0
  br i1 %17, label %bb1.i.i.i5, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit

bb1.i.i.i5:                                       ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main.exit
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %qty) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main.exit, %bb1.i.i.i5
  call void @llvm.lifetime.end.p0(ptr nonnull %qty)
  call void @llvm.experimental.noalias.scope.decl(metadata !117)
  call void @llvm.experimental.noalias.scope.decl(metadata !120)
  call void @llvm.experimental.noalias.scope.decl(metadata !123)
  %_5.i.i.i6 = load ptr, ptr %price, align 8, !alias.scope !126, !nonnull !11, !noundef !11
  %_7.i.i.i7 = load i64, ptr %_5.i.i.i6, align 8, !noalias !126, !noundef !11
  %_6.i.i.i8 = add i64 %_7.i.i.i7, -1
  store i64 %_6.i.i.i8, ptr %_5.i.i.i6, align 8, !noalias !126
  %18 = icmp eq i64 %_6.i.i.i8, 0
  br i1 %18, label %bb1.i.i.i9, label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit10

bb1.i.i.i9:                                       ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit
; call <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
  call void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef nonnull align 8 dereferenceable(8) %price) #12
  br label %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit10

_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit10: ; preds = %_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main.exit, %bb1.i.i.i9
  call void @llvm.lifetime.end.p0(ptr nonnull %price)
; call optrich_host::ffi::trace_mem_stats
  call void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef nonnull @alloc_1b2f10f69ce73648616295f18da675ee, i32 noundef 10) #12
  ret i32 %final_total
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #3

; signals::create_effect_boxed
; Function Attrs: noinline nounwind
declare dso_local noundef nonnull ptr @_RNvCs9fI7AFi5XNT_7signals19create_effect_boxed(ptr noundef nonnull, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(40)) unnamed_addr #2

; <signals::Memo<i32>>::get
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE3get(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #2

; optrich_host::ffi::trace_i32
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32(ptr noundef, i32 noundef, i32 noundef) unnamed_addr #4

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #0

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #6

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc5alloc18handle_alloc_error(i64 noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #7

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #8

; <alloc::rcs::rc::Rc<signals::Node>>::drop_slow
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMs6_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeE9drop_slowBL_(ptr noalias nofree noundef align 8 dereferenceable(8)) unnamed_addr #2

; optrich_host::ffi::trace_mem_stats
; Function Attrs: nounwind
declare dso_local void @_RNvNtCsc89O49cxddB_12optrich_host3ffi15trace_mem_stats(ptr noundef, i32 noundef) unnamed_addr #9

; signals::create_signal
; Function Attrs: noinline nounwind
declare dso_local noundef nonnull ptr @_RNvCs9fI7AFi5XNT_7signals13create_signal(i32 noundef) unnamed_addr #2

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #10

; <pricing::PricingModel>::new
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new(ptr dead_on_unwind noalias nofree noundef writable sret([32 x i8]) align 8 captures(none) dereferenceable(32), ptr noundef nonnull, ptr noundef nonnull) unnamed_addr #2

; <signals::Memo<i32>>::computes
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMs1_Cs9fI7AFi5XNT_7signalsINtB5_4MemolE8computes(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #2

; <signals::Signal<i32>>::set
; Function Attrs: noinline nounwind
declare dso_local void @_RNvMs0_Cs9fI7AFi5XNT_7signalsINtB5_6SignallE3set(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8), i32 noundef) unnamed_addr #2

; <signals::Effect>::runs
; Function Attrs: noinline nounwind
declare dso_local noundef i32 @_RNvMs2_Cs9fI7AFi5XNT_7signalsNtB5_6Effect4runs(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(8)) unnamed_addr #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #11

attributes #0 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { inlinehint nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #4 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_i32" }
attributes #5 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #7 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #8 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #9 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" "wasm-import-module"="host" "wasm-import-name"="trace_mem_stats" }
attributes #10 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #11 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #12 = { nounwind }
attributes #13 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!1 = !{!2}
!2 = distinct !{!2, !3, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main: %_1"}
!3 = distinct !{!3, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main"}
!4 = !{!5}
!5 = distinct !{!5, !6, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!6 = distinct !{!6, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!7 = !{!8}
!8 = distinct !{!8, !9, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!9 = distinct !{!9, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!10 = !{!8, !5, !2}
!11 = !{}
!12 = !{!13}
!13 = distinct !{!13, !14, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main: %_1"}
!14 = distinct !{!14, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main"}
!15 = !{!16}
!16 = distinct !{!16, !17, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!17 = distinct !{!17, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!18 = !{!16, !13}
!19 = !{!20}
!20 = distinct !{!20, !21, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNvCsapUEd6f1toS_4main4main0EBF_: %_1"}
!21 = distinct !{!21, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNCNvCsapUEd6f1toS_4main4main0EBF_"}
!22 = !{!23}
!23 = distinct !{!23, !24, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main: %_1"}
!24 = distinct !{!24, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main"}
!25 = !{!26}
!26 = distinct !{!26, !27, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!27 = distinct !{!27, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!30 = distinct !{!30, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!31 = !{!29, !26, !23, !20}
!32 = !{!33}
!33 = distinct !{!33, !34, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main: %_1"}
!34 = distinct !{!34, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main"}
!35 = !{!36}
!36 = distinct !{!36, !37, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!37 = distinct !{!37, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!38 = !{!36, !33, !20}
!39 = !{!36, !33}
!40 = !{!41, !43}
!41 = distinct !{!41, !42, !"_RNvXs1d_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB6_4WeakINtNtCs3BrL5760FL7_4core4cell4CelllERNtNtBa_5alloc6GlobalENtNtNtBR_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!42 = distinct !{!42, !"_RNvXs1d_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB6_4WeakINtNtCs3BrL5760FL7_4core4cell4CelllERNtNtBa_5alloc6GlobalENtNtNtBR_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!43 = distinct !{!43, !44, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main: %_1"}
!44 = distinct !{!44, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc4WeakINtNtB4_4cell4CelllERNtNtBI_5alloc6GlobalEECsapUEd6f1toS_4main"}
!45 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!46 = !{!47}
!47 = distinct !{!47, !48, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main: %_1"}
!48 = distinct !{!48, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCs9fI7AFi5XNT_7signals6EffectECsapUEd6f1toS_4main"}
!49 = !{!50}
!50 = distinct !{!50, !51, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!51 = distinct !{!51, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!52 = !{!53}
!53 = distinct !{!53, !54, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!54 = distinct !{!54, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!55 = !{!53, !50, !47}
!56 = !{!57, !59}
!57 = distinct !{!57, !58, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!58 = distinct !{!58, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcINtNtCs3BrL5760FL7_4core4cell4CelllEENtNtNtBO_3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!59 = distinct !{!59, !60, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main: %_1"}
!60 = distinct !{!60, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcINtNtB4_4cell4CelllEEECsapUEd6f1toS_4main"}
!61 = !{!62}
!62 = distinct !{!62, !63, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main: %_1"}
!63 = distinct !{!63, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueNtCshRt2DG9pIpg_7pricing12PricingModelECsapUEd6f1toS_4main"}
!64 = !{!65}
!65 = distinct !{!65, !66, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main: %_1"}
!66 = distinct !{!66, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main"}
!67 = !{!68}
!68 = distinct !{!68, !69, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!69 = distinct !{!69, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!70 = !{!71}
!71 = distinct !{!71, !72, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!72 = distinct !{!72, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!73 = !{!71, !68, !65, !62}
!74 = !{!75}
!75 = distinct !{!75, !76, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main: %_1"}
!76 = distinct !{!76, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main"}
!77 = !{!78}
!78 = distinct !{!78, !79, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!79 = distinct !{!79, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!80 = !{!81}
!81 = distinct !{!81, !82, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!82 = distinct !{!82, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!83 = !{!81, !78, !75, !62}
!84 = !{!81, !78, !75}
!85 = !{!86}
!86 = distinct !{!86, !87, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main: %_1"}
!87 = distinct !{!87, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main"}
!88 = !{!89}
!89 = distinct !{!89, !90, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!90 = distinct !{!90, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!91 = !{!92}
!92 = distinct !{!92, !93, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!93 = distinct !{!93, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!94 = !{!92, !89, !86, !62}
!95 = !{!92, !89, !86}
!96 = !{!97}
!97 = distinct !{!97, !98, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main: %_1"}
!98 = distinct !{!98, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals4MemolEECsapUEd6f1toS_4main"}
!99 = !{!100}
!100 = distinct !{!100, !101, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!101 = distinct !{!101, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!102 = !{!103}
!103 = distinct !{!103, !104, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!104 = distinct !{!104, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!105 = !{!103, !100, !97, !62}
!106 = !{!103, !100, !97}
!107 = !{!108}
!108 = distinct !{!108, !109, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main: %_1"}
!109 = distinct !{!109, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main"}
!110 = !{!111}
!111 = distinct !{!111, !112, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!112 = distinct !{!112, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!113 = !{!114}
!114 = distinct !{!114, !115, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!115 = distinct !{!115, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!116 = !{!114, !111, !108}
!117 = !{!118}
!118 = distinct !{!118, !119, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main: %_1"}
!119 = distinct !{!119, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtCs9fI7AFi5XNT_7signals6SignallEECsapUEd6f1toS_4main"}
!120 = !{!121}
!121 = distinct !{!121, !122, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main: %_1"}
!122 = distinct !{!122, !"_RINvNtCs3BrL5760FL7_4core3ptr9drop_glueINtNtNtCsk3r1bwIROfw_5alloc3rcs2rc2RcNtCs9fI7AFi5XNT_7signals4NodeEECsapUEd6f1toS_4main"}
!123 = !{!124}
!124 = distinct !{!124, !125, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main: %self"}
!125 = distinct !{!125, !"_RNvXsw_NtNtCsk3r1bwIROfw_5alloc3rcs2rcINtB5_2RcNtCs9fI7AFi5XNT_7signals4NodeENtNtNtCs3BrL5760FL7_4core3ops4drop4Drop4dropCsapUEd6f1toS_4main"}
!126 = !{!124, !121, !118}
