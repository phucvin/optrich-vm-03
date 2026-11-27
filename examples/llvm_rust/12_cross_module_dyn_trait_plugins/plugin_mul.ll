; ModuleID = 'plugin_mul.b171237d31366b35-cgu.0'
source_filename = "plugin_mul.b171237d31366b35-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

@_RNvCsfewchwmSosr_10plugin_mul12MUL_INSTANCE = internal constant [4 x i8] c"\03\00\00\00", align 4, !guid !0
@vtable.0 = private unnamed_addr constant <{ [24 x i8], ptr }> <{ [24 x i8] c"\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00", ptr @_RNvXCsfewchwmSosr_10plugin_mulNtB2_9MulPluginNtB2_6Filter5apply }>, align 8, !guid !1

; <plugin_mul::MulPlugin as plugin_mul::Filter>::apply
; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define internal noundef i32 @_RNvXCsfewchwmSosr_10plugin_mulNtB2_9MulPluginNtB2_6Filter5apply(ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(4) %self, i32 noundef %x) unnamed_addr #0 !guid !6 {
start:
  %_3 = load i32, ptr %self, align 4, !noundef !7
  %_0 = mul i32 %_3, %x
  ret i32 %_0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) uwtable
define void @get_mul_plugin(ptr nofree noundef writeonly captures(none) initializes((0, 8)) %out_data, ptr nofree noundef writeonly captures(none) initializes((0, 8)) %out_vtable) unnamed_addr #1 !guid !8 {
start:
  store ptr @_RNvCsfewchwmSosr_10plugin_mul12MUL_INSTANCE, ptr %out_data, align 8
  store ptr @vtable.0, ptr %out_vtable, align 8
  ret void
}

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }

!llvm.module.flags = !{!2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i64 -8925057865281981139}
!1 = !{i64 -2638566908931153285}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 1}
!5 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!6 = !{i64 -9142318672616289923}
!7 = !{}
!8 = !{i64 3490021545223744187}
