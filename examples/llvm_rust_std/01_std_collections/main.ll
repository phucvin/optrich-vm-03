; ModuleID = 'main.a32188c90ec26556-cgu.0'
source_filename = "main.a32188c90ec26556-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_7a66c448f2b27c31fd0a360c1b14370c = private unnamed_addr constant [129 x i8] c"/home/user/.rustup/toolchains/nightly-aarch64-unknown-linux-gnu/lib/rustlib/src/rust/library/alloc/src/collections/btree/node.rs\00", align 1
@alloc_819cf37b5601fea97ee522c7ed4bf906 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_7a66c448f2b27c31fd0a360c1b14370c, [12 x i8] c"\80\00\00\00\F0\00\00\00M\00\00\00" }>, align 4
@alloc_f9ac716bb21fe95dea147a575da0cd2c = private unnamed_addr constant [53 x i8] c"assertion failed: edge.height == self.node.height - 1", align 1
@alloc_8979323672ab936e97c6de1368d0b283 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_7a66c448f2b27c31fd0a360c1b14370c, [12 x i8] c"\80\00\00\00J\04\00\00\09\00\00\00" }>, align 4
@alloc_84fe0a2df5c1ee90f20d1450a2652895 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_7a66c448f2b27c31fd0a360c1b14370c, [12 x i8] c"\80\00\00\00l\05\00\00$\00\00\00" }>, align 4
@alloc_a48736f782ce01888cde2ce41f6badc9 = private unnamed_addr constant [8 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF", align 8
@0 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_a48736f782ce01888cde2ce41f6badc9, [12 x i8] zeroinitializer }>, align 8
@alloc_22794c9e885e7be50a2f0fb5a9de1d25 = private unnamed_addr constant [133 x i8] c"/home/user/.rustup/toolchains/nightly-aarch64-unknown-linux-gnu/lib/rustlib/src/rust/library/alloc/src/collections/btree/navigate.rs\00", align 1
@alloc_930f3883875d82d5043e839301ab22e6 = private unnamed_addr constant [40 x i8] c"assertion failed: src.len() == dst.len()", align 1
@alloc_2dc502a37368b4915dfa8d6f18e22384 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_7a66c448f2b27c31fd0a360c1b14370c, [12 x i8] c"\80\00\00\00\C1\07\00\00\05\00\00\00" }>, align 4
@alloc_b9666ed0999289aa45741652a2293693 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_22794c9e885e7be50a2f0fb5a9de1d25, [12 x i8] c"\84\00\00\00b\02\00\003\00\00\00" }>, align 4
@_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL = external dso_local local_unnamed_addr global [24 x i8]
@alloc_49a1e817e911805af64bbc7efb390101 = private unnamed_addr constant [1 x i8] c"\0A", align 1
@alloc_65cf888836a8a53c9238d6d577587731 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_7a66c448f2b27c31fd0a360c1b14370c, [12 x i8] c"\80\00\00\00'\05\00\00#\00\00\00" }>, align 4
@alloc_50679f783fca94dab7457816f752eff0 = private unnamed_addr constant [48 x i8] c"assertion failed: edge.height == self.height - 1", align 1
@alloc_a6f7743ccac06a79d7d22567d1a7dd40 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_7a66c448f2b27c31fd0a360c1b14370c, [12 x i8] c"\80\00\00\00\F0\02\00\00\09\00\00\00" }>, align 4
@alloc_b46c5cec89594cb7b39cbc8e7bbec550 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_22794c9e885e7be50a2f0fb5a9de1d25, [12 x i8] c"\84\00\00\00\9E\00\00\00$\00\00\00" }>, align 4
@alloc_19bb968bf87d97aa8122af4bb473a80f = private unnamed_addr constant [5 x i8] c"alpha", align 1
@alloc_92cb8dbd9048800436c95cf5749d0776 = private unnamed_addr constant [4 x i8] c"beta", align 1
@alloc_216b5aca98fdf70e80bac0db88a04971 = private unnamed_addr constant [5 x i8] c"gamma", align 1
@alloc_9ec781e5f4652ef19b80ba44adc0d852 = private unnamed_addr constant [20 x i8] c"hello from Rust std!", align 1
@alloc_a2659c5021878aed34626b763eded5ec = private unnamed_addr constant [16 x i8] c"segmem zero-copy", align 1
@alloc_66e0d902dc5512250b9d4edb026cbbeb = private unnamed_addr constant [4 x i8] c"\01\00\00\00", align 4
@alloc_2e38410fced2c310c68bdf2d45d0c3bd = private unnamed_addr constant [4 x i8] c"\02\00\00\00", align 4

; <hashbrown::map::HashMap<u32, alloc::string::String, std::hash::random::RandomState>>::get::<u32>
; Function Attrs: inlinehint nofree norecurse nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none)
define internal fastcc noundef align 4 dereferenceable_or_null(12) ptr @_RINvMs1_NtCshZb6EhJY62j_9hashbrown3mapINtB6_7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE3getmECse0lensxwTFW_4main(ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(32) %self, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(4) %k) unnamed_addr #0 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %self, i32 12
  %_12 = load i32, ptr %0, align 4, !noundef !1
  %_3 = icmp eq i32 %_12, 0
  br i1 %_3, label %bb5, label %bb2

bb2:                                              ; preds = %start
  %hash_builder = getelementptr inbounds nuw i8, ptr %self, i32 16
  tail call void @llvm.experimental.noalias.scope.decl(metadata !2)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !5)
  %key0.i.i = load i64, ptr %hash_builder, align 8, !alias.scope !7, !noalias !10, !noundef !1
  %1 = getelementptr inbounds nuw i8, ptr %self, i32 24
  %key1.i.i = load i64, ptr %1, align 8, !alias.scope !7, !noalias !10, !noundef !1
  %2 = xor i64 %key0.i.i, 8317987319222330741
  %3 = xor i64 %key1.i.i, 7237128888997146477
  %4 = xor i64 %key0.i.i, 7816392313619706465
  %_3.i.i.i = load i32, ptr %k, align 4, !alias.scope !12, !noalias !15, !noundef !1
  %5 = zext i32 %_3.i.i.i to i64
  %b.i.i.i = or disjoint i64 %5, 288230376151711744
  %6 = xor i64 %key1.i.i, %b.i.i.i
  %7 = xor i64 %6, 8387220255154660723
  %_2.i.i.i.i = add i64 %3, %2
  %_5.i.i.i1.i = add i64 %7, %4
  %_0.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %3, i64 %3, i64 13)
  %8 = xor i64 %_0.i.i.i.i.i, %_2.i.i.i.i
  %_0.i13.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %7, i64 %7, i64 16)
  %9 = xor i64 %_0.i13.i.i.i.i, %_5.i.i.i1.i
  %_0.i14.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i.i.i.i, i64 %_2.i.i.i.i, i64 32)
  %_16.i.i.i.i = add i64 %_5.i.i.i1.i, %8
  %_19.i.i.i.i = add i64 %9, %_0.i14.i.i.i.i
  %_0.i15.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %8, i64 %8, i64 17)
  %10 = xor i64 %_16.i.i.i.i, %_0.i15.i.i.i.i
  %_0.i16.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %9, i64 %9, i64 21)
  %11 = xor i64 %_0.i16.i.i.i.i, %_19.i.i.i.i
  %_0.i17.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i.i.i.i, i64 %_16.i.i.i.i, i64 32)
  %12 = xor i64 %_19.i.i.i.i, %b.i.i.i
  %13 = xor i64 %_0.i17.i.i.i.i, 255
  %_2.i3.i.i.i = add i64 %12, %10
  %_5.i6.i.i.i = add i64 %11, %13
  %_0.i.i7.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %10, i64 %10, i64 13)
  %14 = xor i64 %_2.i3.i.i.i, %_0.i.i7.i.i.i
  %_0.i41.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %11, i64 %11, i64 16)
  %15 = xor i64 %_0.i41.i.i.i.i, %_5.i6.i.i.i
  %_0.i42.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i3.i.i.i, i64 %_2.i3.i.i.i, i64 32)
  %_16.i8.i.i.i = add i64 %14, %_5.i6.i.i.i
  %_19.i9.i.i.i = add i64 %15, %_0.i42.i.i.i.i
  %_0.i43.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %14, i64 %14, i64 17)
  %16 = xor i64 %_16.i8.i.i.i, %_0.i43.i.i.i.i
  %_0.i44.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %15, i64 %15, i64 21)
  %17 = xor i64 %_0.i44.i.i.i.i, %_19.i9.i.i.i
  %_0.i45.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i8.i.i.i, i64 %_16.i8.i.i.i, i64 32)
  %_30.i.i.i.i = add i64 %16, %_19.i9.i.i.i
  %_33.i.i.i.i = add i64 %17, %_0.i45.i.i.i.i
  %_0.i46.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %16, i64 %16, i64 13)
  %18 = xor i64 %_0.i46.i.i.i.i, %_30.i.i.i.i
  %_0.i47.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %17, i64 %17, i64 16)
  %19 = xor i64 %_0.i47.i.i.i.i, %_33.i.i.i.i
  %_0.i48.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_30.i.i.i.i, i64 %_30.i.i.i.i, i64 32)
  %_44.i.i.i.i = add i64 %18, %_33.i.i.i.i
  %_47.i.i.i.i = add i64 %19, %_0.i48.i.i.i.i
  %_0.i49.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %18, i64 %18, i64 17)
  %20 = xor i64 %_0.i49.i.i.i.i, %_44.i.i.i.i
  %_0.i50.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %19, i64 %19, i64 21)
  %21 = xor i64 %_0.i50.i.i.i.i, %_47.i.i.i.i
  %_0.i51.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_44.i.i.i.i, i64 %_44.i.i.i.i, i64 32)
  %_58.i.i.i.i = add i64 %20, %_47.i.i.i.i
  %_61.i.i.i.i = add i64 %21, %_0.i51.i.i.i.i
  %_0.i52.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %20, i64 %20, i64 13)
  %22 = xor i64 %_0.i52.i.i.i.i, %_58.i.i.i.i
  %_0.i53.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %21, i64 %21, i64 16)
  %23 = xor i64 %_0.i53.i.i.i.i, %_61.i.i.i.i
  %_72.i.i.i.i = add i64 %22, %_61.i.i.i.i
  %_0.i55.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %22, i64 %22, i64 17)
  %_0.i56.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %23, i64 %23, i64 21)
  %_0.i57.i.i.i.i = lshr i64 %_72.i.i.i.i, 32
  %24 = xor i64 %_0.i56.i.i.i.i, %_0.i55.i.i.i.i
  %25 = xor i64 %24, %_0.i57.i.i.i.i
  %_0.i.i.i = xor i64 %25, %_72.i.i.i.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !20)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !23)
  %_21.i.i = lshr i64 %_0.i.i.i, 25
  %tag_hash.i.i = and i64 %_21.i.i, 127
  %_25.i.i = trunc i64 %_0.i.i.i to i32
  %26 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_26.i.i = load i32, ptr %26, align 4, !alias.scope !26, !noalias !27, !noundef !1
  %_24.i.i = and i32 %_26.i.i, %_25.i.i
  %_29.i.i = load ptr, ptr %self, align 8, !alias.scope !26, !noalias !27, !nonnull !1, !noundef !1
  %_41.sroa.0.0.isplat.i.i = mul nuw nsw i64 %tag_hash.i.i, 72340172838076673
  br label %bb1.i.i

bb1.i.i:                                          ; preds = %bb13.i.i, %bb2
  %probe_seq.sroa.9.0.i.i = phi i32 [ 0, %bb2 ], [ %32, %bb13.i.i ]
  %probe_seq.sroa.0.0.i.i = phi i32 [ %_24.i.i, %bb2 ], [ %34, %bb13.i.i ]
  %_27.i.i = getelementptr inbounds nuw i8, ptr %_29.i.i, i32 %probe_seq.sroa.0.0.i.i
  %_32.sroa.0.0.copyload.i.i = load i64, ptr %_27.i.i, align 1, !noalias !29
  %_33.i.i = xor i64 %_32.sroa.0.0.copyload.i.i, %_41.sroa.0.0.isplat.i.i
  %_37.i.i = add i64 %_33.i.i, -72340172838076673
  %_39.i.i = and i64 %_33.i.i, -9187201950435737472
  %_36.i.i = xor i64 %_39.i.i, -9187201950435737472
  %_35.i.i = and i64 %_36.i.i, %_37.i.i
  %.not.i.not8.i = icmp eq i64 %_35.i.i, 0
  br i1 %.not.i.not8.i, label %bb7.i.i, label %bb6.i.i

bb6.i.i:                                          ; preds = %bb1.i.i, %bb10.i.i
  %iter.sroa.0.0.i9.i = phi i64 [ %_59.i.i, %bb10.i.i ], [ %_35.i.i, %bb1.i.i ]
  %27 = tail call range(i64 1, 65) i64 @llvm.cttz.i64(i64 %iter.sroa.0.0.i9.i, i1 true)
  %_53.i.i = trunc nuw nsw i64 %27 to i32
  %_4914.i.i = lshr i32 %_53.i.i, 3
  %_13.i.i = add i32 %_4914.i.i, %probe_seq.sroa.0.0.i.i
  %index5.i.i = and i32 %_13.i.i, %_26.i.i
  %_18.i.i = sub nsw i32 0, %index5.i.i
  %28 = getelementptr inbounds [16 x i8], ptr %_29.i.i, i32 %_18.i.i
  %29 = getelementptr inbounds i8, ptr %28, i32 -16
  %_4.i.i.i.i.i = load i32, ptr %29, align 4, !alias.scope !30, !noalias !37, !noundef !1
  %_0.i.i.i.i.i1 = icmp eq i32 %_3.i.i.i, %_4.i.i.i.i.i
  br i1 %_0.i.i.i.i.i1, label %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main.exit, label %bb10.i.i, !prof !43

bb7.i.i:                                          ; preds = %bb10.i.i, %bb1.i.i
  %_65.i.i = shl i64 %_32.sroa.0.0.copyload.i.i, 1
  %_64.i.i = and i64 %_32.sroa.0.0.copyload.i.i, -9187201950435737472
  %self6.i.i = and i64 %_64.i.i, %_65.i.i
  %30 = icmp eq i64 %self6.i.i, 0
  br i1 %30, label %bb13.i.i, label %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main.exit, !prof !44

bb10.i.i:                                         ; preds = %bb6.i.i
  %31 = add i64 %iter.sroa.0.0.i9.i, -2
  %_59.i.i = and i64 %31, %iter.sroa.0.0.i9.i
  %.not.i.not.i = icmp eq i64 %_59.i.i, 0
  br i1 %.not.i.not.i, label %bb7.i.i, label %bb6.i.i

bb13.i.i:                                         ; preds = %bb7.i.i
  %32 = add i32 %probe_seq.sroa.9.0.i.i, 8
  %33 = add i32 %probe_seq.sroa.0.0.i.i, %32
  %34 = and i32 %33, %_26.i.i
  br label %bb1.i.i

_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main.exit: ; preds = %bb7.i.i, %bb6.i.i
  %35 = phi ptr [ %28, %bb6.i.i ], [ null, %bb7.i.i ]
  %.not = icmp eq ptr %35, null
  %v = getelementptr inbounds i8, ptr %35, i32 -12
  %_0.sroa.0.0 = select i1 %.not, ptr null, ptr %v
  br label %bb5

bb5:                                              ; preds = %start, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main.exit
  %_0.sroa.0.1 = phi ptr [ %_0.sroa.0.0, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main.exit ], [ null, %start ]
  ret ptr %_0.sroa.0.1
}

; <hashbrown::raw::RawTable<(u32, alloc::string::String)>>::reserve_rehash::<hashbrown::map::make_hasher<u32, alloc::string::String, std::hash::random::RandomState>::{closure#0}>
; Function Attrs: cold noinline nounwind
define dso_local { i32, i32 } @_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main(ptr noalias nofree noundef align 4 captures(none) dereferenceable(16) %self, i32 noundef %additional, ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(16) %0, i1 noundef zeroext %fallibility) unnamed_addr #1 {
start:
  tail call void @llvm.experimental.noalias.scope.decl(metadata !45)
  %1 = getelementptr inbounds nuw i8, ptr %self, i32 12
  %self1.i = load i32, ptr %1, align 4, !alias.scope !45, !noalias !48, !noundef !1
  %_21.0.i = add i32 %self1.i, %additional
  %_21.1.i = icmp ult i32 %_21.0.i, %additional
  br i1 %_21.1.i, label %bb8.i, label %bb10.i, !prof !44

bb10.i:                                           ; preds = %start
  %2 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %3 = load i32, ptr %2, align 4, !alias.scope !45, !noalias !48, !noundef !1
  %_24.i = icmp ult i32 %3, 8
  %_26.i = add i32 %3, 1
  %_255.i = lshr i32 %_26.i, 3
  %4 = mul nuw i32 %_255.i, 7
  %full_capacity.sroa.0.0.i = select i1 %_24.i, i32 %3, i32 %4
  %_146.i = lshr i32 %full_capacity.sroa.0.0.i, 1
  %_13.not.i = icmp ugt i32 %_21.0.i, %_146.i
  br i1 %_13.not.i, label %bb4.i, label %bb2.i

bb8.i:                                            ; preds = %start
; call <hashbrown::raw::Fallibility>::capacity_overflow
  %5 = tail call { i32, i32 } @_RNvMNtCshZb6EhJY62j_9hashbrown3rawNtB2_11Fallibility17capacity_overflow(i1 noundef zeroext %fallibility) #19, !noalias !50
  %_8.0.i = extractvalue { i32, i32 } %5, 0
  %_8.1.i = extractvalue { i32, i32 } %5, 1
  br label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit

bb4.i:                                            ; preds = %bb10.i
  %other.i = add nuw i32 %full_capacity.sroa.0.0.i, 1
  %_18.i = tail call i32 @llvm.umax.i32(i32 %_21.0.i, i32 %other.i)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !51)
  %_6.i.i = icmp ult i32 %_18.i, 15
  br i1 %_6.i.i, label %bb10.thread.i, label %bb12.i.i2

bb12.i.i2:                                        ; preds = %bb4.i
  %_30.1.i.i = icmp ugt i32 %_18.i, 536870911
  br i1 %_30.1.i.i, label %bb9.i, label %bb10.i3, !prof !44

bb10.thread.i:                                    ; preds = %bb4.i
  %_13.i.i = icmp samesign ult i32 %_18.i, 4
  %6 = and i32 %_18.i, 8
  %..i.i = add nuw nsw i32 %6, 8
  %buckets.sroa.0.0.i.i = select i1 %_13.i.i, i32 4, i32 %..i.i
  br label %bb12.i.i.i

bb10.i3:                                          ; preds = %bb12.i.i2
  %_30.0.i.i = shl nuw i32 %_18.i, 3
  %adjusted_cap.i.i = udiv i32 %_30.0.i.i, 7
  %m18.i.i = add nsw i32 %adjusted_cap.i.i, -1
  %_40.i.i = tail call range(i32 2, 33) i32 @llvm.ctlz.i32(i32 %m18.i.i, i1 false)
  %exp.i.i = sub nuw nsw i32 32, %_40.i.i
  %7 = shl nuw nsw i32 1, %exp.i.i
  %_25.1.i.i.i = icmp samesign ugt i32 %_18.i, 117440512
  br i1 %_25.1.i.i.i, label %bb4.i.i5, label %bb12.i.i.i, !prof !54

bb12.i.i.i:                                       ; preds = %bb10.i3, %bb10.thread.i
  %_0.sroa.4.0.i.ph23.i = phi i32 [ %buckets.sroa.0.0.i.i, %bb10.thread.i ], [ %7, %bb10.i3 ]
  %_25.0.i.i.i = shl nuw i32 %_0.sroa.4.0.i.ph23.i, 4
  %rhs5.i.i.i = add nuw nsw i32 %_0.sroa.4.0.i.ph23.i, 8
  %_37.0.i.i.i = add i32 %rhs5.i.i.i, %_25.0.i.i.i
  %_37.1.i.i.i = icmp ult i32 %_37.0.i.i.i, %_25.0.i.i.i
  %_19.i.i.i = icmp ugt i32 %_37.0.i.i.i, 2147483640
  %or.cond.i.i = or i1 %_37.1.i.i.i, %_19.i.i.i
  br i1 %or.cond.i.i, label %bb4.i.i5, label %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i.i, !prof !55

_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i.i: ; preds = %bb12.i.i.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19, !noalias !56
; call __rustc::__rust_alloc
  %8 = tail call noundef align 8 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef %_37.0.i.i.i, i32 noundef range(i32 1, -2147483647) 8) #19, !noalias !56
  %9 = icmp eq ptr %8, null
  br i1 %9, label %bb13.i.i, label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner22fallible_with_capacityNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit

bb4.i.i5:                                         ; preds = %bb12.i.i.i, %bb10.i3
; call <hashbrown::raw::Fallibility>::capacity_overflow
  %10 = tail call { i32, i32 } @_RNvMNtCshZb6EhJY62j_9hashbrown3rawNtB2_11Fallibility17capacity_overflow(i1 noundef zeroext %fallibility) #19, !noalias !56
  br label %bb12.i

bb13.i.i:                                         ; preds = %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i.i
; call <hashbrown::raw::Fallibility>::alloc_err
  %11 = tail call { i32, i32 } @_RNvMNtCshZb6EhJY62j_9hashbrown3rawNtB2_11Fallibility9alloc_err(i1 noundef zeroext %fallibility, i32 noundef 8, i32 noundef %_37.0.i.i.i) #19, !noalias !56
  br label %bb12.i

bb9.i:                                            ; preds = %bb12.i.i2
; call <hashbrown::raw::Fallibility>::capacity_overflow
  %12 = tail call { i32, i32 } @_RNvMNtCshZb6EhJY62j_9hashbrown3rawNtB2_11Fallibility17capacity_overflow(i1 noundef zeroext %fallibility) #19, !noalias !61
  %_19.0.i = extractvalue { i32, i32 } %12, 0
  %_19.1.i = extractvalue { i32, i32 } %12, 1
  br label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit

bb12.i:                                           ; preds = %bb13.i.i, %bb4.i.i5
  %.pn.i = phi { i32, i32 } [ %10, %bb4.i.i5 ], [ %11, %bb13.i.i ]
  %self2.sroa.12.027.i = extractvalue { i32, i32 } %.pn.i, 1
  %self2.sroa.7.028.i = extractvalue { i32, i32 } %.pn.i, 0
  br label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit

_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner22fallible_with_capacityNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit: ; preds = %_RNvXs1_NtCs8wZRT1VDkY0_5alloc5allocNtB5_6GlobalNtNtCsif6UbKzGJsO_4core5alloc9Allocator8allocate.exit.i.i
  %_43.i.i = icmp samesign ult i32 %_0.sroa.4.0.i.ph23.i, 9
  %_26.i.i = add nsw i32 %_0.sroa.4.0.i.ph23.i, -1
  %_447.i.i = lshr i32 %_0.sroa.4.0.i.ph23.i, 3
  %13 = mul nuw nsw i32 %_447.i.i, 7
  %bucket_mask.sroa.0.0.i.i = select i1 %_43.i.i, i32 %_26.i.i, i32 %13
  %ptr.i.i = getelementptr inbounds nuw i8, ptr %8, i32 %_25.0.i.i.i
  tail call void @llvm.memset.p0.i32(ptr noundef nonnull align 8 dereferenceable(1) %ptr.i.i, i8 -1, i32 %rhs5.i.i.i, i1 false), !noalias !61
  %14 = ptrtoint ptr %ptr.i.i to i32
  %_54.i.i = load ptr, ptr %self, align 4, !alias.scope !62, !noalias !63, !nonnull !1, !noundef !1
  %15 = icmp eq i32 %self1.i, 0
  br i1 %15, label %bb4.i.i, label %bb1.i.preheader.lr.ph

bb1.i.preheader.lr.ph:                            ; preds = %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner22fallible_with_capacityNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit
  %_55.i.i = load i64, ptr %_54.i.i, align 8, !noalias !62, !noundef !1
  %_58.i.i = and i64 %_55.i.i, -9187201950435737472
  %_57.i.i = xor i64 %_58.i.i, -9187201950435737472
  %key0.i.i.i.i = load i64, ptr %0, align 8, !alias.scope !65, !noalias !70, !noundef !1
  %16 = getelementptr inbounds nuw i8, ptr %0, i32 8
  %key1.i.i.i.i = load i64, ptr %16, align 8, !alias.scope !65, !noalias !70, !noundef !1
  %17 = xor i64 %key0.i.i.i.i, 8317987319222330741
  %18 = xor i64 %key1.i.i.i.i, 7237128888997146477
  %19 = xor i64 %key0.i.i.i.i, 7816392313619706465
  %_2.i.i.i.i.i.i = add i64 %18, %17
  %_0.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %18, i64 %18, i64 13)
  %20 = xor i64 %_0.i.i.i.i.i.i.i, %_2.i.i.i.i.i.i
  %_0.i14.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i.i.i.i.i.i, i64 %_2.i.i.i.i.i.i, i64 32)
  %_0.i15.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %20, i64 %20, i64 17)
  %invariant.op64 = xor i64 %key1.i.i.i.i, 8387220255154660723
  br label %bb1.i.preheader

bb1.i.preheader:                                  ; preds = %bb1.i.preheader.lr.ph, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit
  %iter.i.i.sroa.14.042 = phi ptr [ %_54.i.i, %bb1.i.preheader.lr.ph ], [ %iter.i.i.sroa.14.1.lcssa, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit ]
  %iter.i.i.sroa.0.041 = phi i64 [ %_57.i.i, %bb1.i.preheader.lr.ph ], [ %_31.i, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit ]
  %iter.i.i.sroa.6.040 = phi i32 [ 0, %bb1.i.preheader.lr.ph ], [ %iter.i.i.sroa.6.1.lcssa, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit ]
  %iter.i.i.sroa.10.039 = phi i32 [ %self1.i, %bb1.i.preheader.lr.ph ], [ %24, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit ]
  %.not.i34 = icmp eq i64 %iter.i.i.sroa.0.041, 0
  br i1 %.not.i34, label %bb4.i1, label %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit

bb4.i1:                                           ; preds = %bb1.i.preheader, %bb4.i1
  %iter.i.i.sroa.14.136 = phi ptr [ %ptr.i, %bb4.i1 ], [ %iter.i.i.sroa.14.042, %bb1.i.preheader ]
  %iter.i.i.sroa.6.135 = phi i32 [ %21, %bb4.i1 ], [ %iter.i.i.sroa.6.040, %bb1.i.preheader ]
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %iter.i.i.sroa.14.136) ]
  %ptr.i = getelementptr inbounds nuw i8, ptr %iter.i.i.sroa.14.136, i32 8
  %self6.i = load i64, ptr %ptr.i, align 8, !noalias !79, !noundef !1
  %_38.i = and i64 %self6.i, -9187201950435737472
  %21 = add i32 %iter.i.i.sroa.6.135, 8
  %.not.i = icmp eq i64 %_38.i, -9187201950435737472
  br i1 %.not.i, label %bb4.i1, label %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit.loopexit

_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit.loopexit: ; preds = %bb4.i1
  %_37.i = xor i64 %_38.i, -9187201950435737472
  br label %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit

_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit: ; preds = %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit.loopexit, %bb1.i.preheader
  %iter.i.i.sroa.6.1.lcssa = phi i32 [ %iter.i.i.sroa.6.040, %bb1.i.preheader ], [ %21, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit.loopexit ]
  %iter.i.i.sroa.0.1.lcssa = phi i64 [ %iter.i.i.sroa.0.041, %bb1.i.preheader ], [ %_37.i, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit.loopexit ]
  %iter.i.i.sroa.14.1.lcssa = phi ptr [ %iter.i.i.sroa.14.042, %bb1.i.preheader ], [ %ptr.i, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit.loopexit ]
  %22 = add i64 %iter.i.i.sroa.0.1.lcssa, -1
  %23 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %iter.i.i.sroa.0.1.lcssa, i1 true)
  %_25.i = trunc nuw nsw i64 %23 to i32
  %_218.i = lshr i32 %_25.i, 3
  %_31.i = and i64 %22, %iter.i.i.sroa.0.1.lcssa
  %_5.i = add i32 %_218.i, %iter.i.i.sroa.6.1.lcssa
  %24 = add i32 %iter.i.i.sroa.10.039, -1
  %_18.i6 = sub nsw i32 0, %_5.i
  %25 = getelementptr inbounds [16 x i8], ptr %_54.i.i, i32 %_18.i6
  %26 = getelementptr inbounds i8, ptr %25, i32 -16
  tail call void @llvm.experimental.noalias.scope.decl(metadata !82)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !83)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !84)
  %_3.i.i.i.i.i = load i32, ptr %26, align 4, !alias.scope !85, !noalias !88, !noundef !1
  %27 = zext i32 %_3.i.i.i.i.i to i64
  %b.i.i.i.i.i = or disjoint i64 %27, 288230376151711744
  %.reass53.reass = xor i64 %b.i.i.i.i.i, %invariant.op64
  %_5.i.i.i1.i.i.i = add i64 %.reass53.reass, %19
  %_0.i13.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %.reass53.reass, i64 %.reass53.reass, i64 16)
  %28 = xor i64 %_0.i13.i.i.i.i.i.i, %_5.i.i.i1.i.i.i
  %_16.i.i.i.i.i.i = add i64 %_5.i.i.i1.i.i.i, %20
  %_19.i.i.i.i.i.i = add i64 %28, %_0.i14.i.i.i.i.i.i
  %29 = xor i64 %_16.i.i.i.i.i.i, %_0.i15.i.i.i.i.i.i
  %_0.i16.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %28, i64 %28, i64 21)
  %30 = xor i64 %_0.i16.i.i.i.i.i.i, %_19.i.i.i.i.i.i
  %_0.i17.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i.i.i.i.i.i, i64 %_16.i.i.i.i.i.i, i64 32)
  %31 = xor i64 %_19.i.i.i.i.i.i, %b.i.i.i.i.i
  %32 = xor i64 %_0.i17.i.i.i.i.i.i, 255
  %_2.i3.i.i.i.i.i = add i64 %31, %29
  %_5.i6.i.i.i.i.i = add i64 %30, %32
  %_0.i.i7.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %29, i64 %29, i64 13)
  %33 = xor i64 %_2.i3.i.i.i.i.i, %_0.i.i7.i.i.i.i.i
  %_0.i41.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %30, i64 %30, i64 16)
  %34 = xor i64 %_0.i41.i.i.i.i.i.i, %_5.i6.i.i.i.i.i
  %_0.i42.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i3.i.i.i.i.i, i64 %_2.i3.i.i.i.i.i, i64 32)
  %_16.i8.i.i.i.i.i = add i64 %33, %_5.i6.i.i.i.i.i
  %_19.i9.i.i.i.i.i = add i64 %34, %_0.i42.i.i.i.i.i.i
  %_0.i43.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %33, i64 %33, i64 17)
  %35 = xor i64 %_16.i8.i.i.i.i.i, %_0.i43.i.i.i.i.i.i
  %_0.i44.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %34, i64 %34, i64 21)
  %36 = xor i64 %_0.i44.i.i.i.i.i.i, %_19.i9.i.i.i.i.i
  %_0.i45.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i8.i.i.i.i.i, i64 %_16.i8.i.i.i.i.i, i64 32)
  %_30.i.i.i.i.i.i = add i64 %35, %_19.i9.i.i.i.i.i
  %_33.i.i.i.i.i.i = add i64 %36, %_0.i45.i.i.i.i.i.i
  %_0.i46.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %35, i64 %35, i64 13)
  %37 = xor i64 %_0.i46.i.i.i.i.i.i, %_30.i.i.i.i.i.i
  %_0.i47.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %36, i64 %36, i64 16)
  %38 = xor i64 %_0.i47.i.i.i.i.i.i, %_33.i.i.i.i.i.i
  %_0.i48.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_30.i.i.i.i.i.i, i64 %_30.i.i.i.i.i.i, i64 32)
  %_44.i.i.i.i.i.i = add i64 %37, %_33.i.i.i.i.i.i
  %_47.i.i.i.i.i.i = add i64 %38, %_0.i48.i.i.i.i.i.i
  %_0.i49.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %37, i64 %37, i64 17)
  %39 = xor i64 %_0.i49.i.i.i.i.i.i, %_44.i.i.i.i.i.i
  %_0.i50.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %38, i64 %38, i64 21)
  %40 = xor i64 %_0.i50.i.i.i.i.i.i, %_47.i.i.i.i.i.i
  %_0.i51.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_44.i.i.i.i.i.i, i64 %_44.i.i.i.i.i.i, i64 32)
  %_58.i.i.i.i.i.i = add i64 %39, %_47.i.i.i.i.i.i
  %_61.i.i.i.i.i.i = add i64 %40, %_0.i51.i.i.i.i.i.i
  %_0.i52.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %39, i64 %39, i64 13)
  %41 = xor i64 %_0.i52.i.i.i.i.i.i, %_58.i.i.i.i.i.i
  %_0.i53.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %40, i64 %40, i64 16)
  %42 = xor i64 %_0.i53.i.i.i.i.i.i, %_61.i.i.i.i.i.i
  %_72.i.i.i.i.i.i = add i64 %41, %_61.i.i.i.i.i.i
  %_0.i55.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %41, i64 %41, i64 17)
  %_0.i56.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %42, i64 %42, i64 21)
  %_0.i57.i.i.i.i.i.i = lshr i64 %_72.i.i.i.i.i.i, 32
  %43 = xor i64 %_0.i56.i.i.i.i.i.i, %_0.i55.i.i.i.i.i.i
  %44 = xor i64 %43, %_0.i57.i.i.i.i.i.i
  %_0.i.i.i.i.i = xor i64 %44, %_72.i.i.i.i.i.i
  %_16.i = trunc i64 %_0.i.i.i.i.i to i32
  %_15.i = and i32 %_26.i.i, %_16.i
  %_1810.i = getelementptr inbounds nuw i8, ptr %ptr.i.i, i32 %_15.i
  %_23.sroa.0.0.copyload11.i = load i64, ptr %_1810.i, align 1, !noalias !93
  %self2.i12.i = and i64 %_23.sroa.0.0.copyload11.i, -9187201950435737472
  %.not.i13.i = icmp eq i64 %self2.i12.i, 0
  br i1 %.not.i13.i, label %bb5.i, label %bb4.i7, !prof !96

bb4.i7:                                           ; preds = %bb5.i, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit
  %probe_seq.sroa.0.0.lcssa.i = phi i32 [ %_15.i, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit ], [ %50, %bb5.i ]
  %self2.i.lcssa.i = phi i64 [ %self2.i12.i, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit ], [ %self2.i.i, %bb5.i ]
  %45 = tail call range(i64 7, 65) i64 @llvm.cttz.i64(i64 %self2.i.lcssa.i, i1 true)
  %_22.i.i = trunc nuw nsw i64 %45 to i32
  %_188.i.i = lshr i32 %_22.i.i, 3
  %_8.i.i = add nuw nsw i32 %_188.i.i, %probe_seq.sroa.0.0.lcssa.i
  %_7.i.i = and i32 %_8.i.i, %_26.i.i
  %_8.i4.i = getelementptr inbounds nuw i8, ptr %ptr.i.i, i32 %_7.i.i
  %_12.i.i = load i8, ptr %_8.i4.i, align 1, !noalias !97, !noundef !1
  %b.i.i = icmp sgt i8 %_12.i.i, -1
  br i1 %b.i.i, label %bb2.i5.i, label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit, !prof !44

bb2.i5.i:                                         ; preds = %bb4.i7
  %self3.i.i8 = load i64, ptr %ptr.i.i, align 8, !noalias !97, !noundef !1
  %self4.i.i = and i64 %self3.i.i8, -9187201950435737472
  %.not.i6.i = icmp ne i64 %self4.i.i, 0
  %46 = tail call range(i64 7, 65) i64 @llvm.cttz.i64(i64 %self4.i.i, i1 true)
  %_27.i.i = trunc nuw nsw i64 %46 to i32
  %_238.i.i = lshr i32 %_27.i.i, 3
  tail call void @llvm.assume(i1 %.not.i6.i)
  br label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit

bb5.i:                                            ; preds = %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit, %bb5.i
  %47 = phi i32 [ %48, %bb5.i ], [ 0, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit ]
  %probe_seq.sroa.0.014.i = phi i32 [ %50, %bb5.i ], [ %_15.i, %_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl.exit ]
  %48 = add i32 %47, 8
  %49 = add i32 %48, %probe_seq.sroa.0.014.i
  %50 = and i32 %49, %_26.i.i
  %_18.i9 = getelementptr inbounds nuw i8, ptr %ptr.i.i, i32 %50
  %_23.sroa.0.0.copyload.i = load i64, ptr %_18.i9, align 1, !noalias !93
  %self2.i.i = and i64 %_23.sroa.0.0.copyload.i, -9187201950435737472
  %.not.i.i = icmp eq i64 %self2.i.i, 0
  br i1 %.not.i.i, label %bb5.i, label %bb4.i7, !prof !100

_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit: ; preds = %bb4.i7, %bb2.i5.i
  %index.sroa.0.0.i.i = phi i32 [ %_238.i.i, %bb2.i5.i ], [ %_7.i.i, %bb4.i7 ]
  %_69.i.i = getelementptr inbounds nuw i8, ptr %ptr.i.i, i32 %index.sroa.0.0.i.i
  %_73.i.i = lshr i64 %_0.i.i.i.i.i, 25
  %51 = trunc i64 %_73.i.i to i8
  %_74.i.i = and i8 %51, 127
  %_78.i.i = add nsw i32 %index.sroa.0.0.i.i, -8
  %_77.i.i = and i32 %_78.i.i, %_26.i.i
  store i8 %_74.i.i, ptr %_69.i.i, align 1
  %52 = getelementptr i8, ptr %ptr.i.i, i32 %_77.i.i
  %_85.i.i = getelementptr i8, ptr %52, i32 8
  store i8 %_74.i.i, ptr %_85.i.i, align 1
  %_90.i.i = shl i32 %_5.i, 4
  %_92.i.i = sub nuw nsw i32 -16, %_90.i.i
  %_23.i.i = getelementptr inbounds i8, ptr %_54.i.i, i32 %_92.i.i
  %_96.i.i = shl i32 %index.sroa.0.0.i.i, 4
  %_98.i.i = sub nuw nsw i32 -16, %_96.i.i
  %dst.i.i = getelementptr inbounds i8, ptr %ptr.i.i, i32 %_98.i.i
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 8 dereferenceable(16) %dst.i.i, ptr noundef nonnull align 1 dereferenceable(16) %_23.i.i, i32 16, i1 false)
  %53 = icmp eq i32 %24, 0
  br i1 %53, label %bb4.i.i, label %bb1.i.preheader

bb4.i.i:                                          ; preds = %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit, %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner22fallible_with_capacityNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit
  %54 = sub i32 %bucket_mask.sroa.0.0.i.i, %self1.i
  store i32 %14, ptr %self, align 4, !alias.scope !101, !noalias !104
  store i32 %_26.i.i, ptr %2, align 4, !alias.scope !106, !noalias !108
  %_11.2.i.i.i.i = getelementptr inbounds nuw i8, ptr %self, i32 8
  store i32 %54, ptr %_11.2.i.i.i.i, align 4, !alias.scope !110, !noalias !112
  %_3.i.i.i = icmp eq i32 %3, 0
  br i1 %_3.i.i.i, label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit, label %bb2.i.i.i

bb2.i.i.i:                                        ; preds = %bb4.i.i
  %55 = shl nuw i32 %_26.i, 4
  %rhs5.i.i.i.i = add i32 %3, 9
  %_37.0.i.i.i.i = add i32 %rhs5.i.i.i.i, %55
  %_37.1.i.i.i.i = icmp uge i32 %_37.0.i.i.i.i, %55
  %_19.i.i.i.i = icmp ult i32 %_37.0.i.i.i.i, 2147483641
  tail call void @llvm.assume(i1 %_37.1.i.i.i.i)
  tail call void @llvm.assume(i1 %_19.i.i.i.i)
  %56 = icmp eq i32 %_37.0.i.i.i.i, 0
  br i1 %56, label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit, label %bb2.i1.i.i.i

bb2.i1.i.i.i:                                     ; preds = %bb2.i.i.i
  %_18.i.i.i = sub nsw i32 0, %55
  %ptr.i.i.i = getelementptr inbounds i8, ptr %_54.i.i, i32 %_18.i.i.i
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %ptr.i.i.i, i32 noundef %_37.0.i.i.i.i, i32 noundef range(i32 1, -2147483647) 8) #19, !noalias !114
  br label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit

bb2.i:                                            ; preds = %bb10.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !122)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !125), !noalias !48
  %_27.not4.i.i = icmp eq i32 %_26.i, 0
  %_52.i.pre.i = load ptr, ptr %self, align 4, !alias.scope !128, !noalias !48
  br i1 %_27.not4.i.i, label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place.exit, label %bb4.lr.ph.i.i

bb4.lr.ph.i.i:                                    ; preds = %bb2.i
  %r2.i.i.i = and i32 %_26.i, 7
  %_20.not.i.i.i = icmp ne i32 %r2.i.i.i, 0
  %57 = zext i1 %_20.not.i.i.i to i32
  %yield_count.sroa.0.0.i.i.i = add nuw nsw i32 %_255.i, %57
  %xtraiter = and i32 %yield_count.sroa.0.0.i.i.i, 1
  %58 = icmp eq i32 %yield_count.sroa.0.0.i.i.i, 1
  br i1 %58, label %bb4.i.i10.epil.preheader, label %bb4.lr.ph.i.i.new

bb4.lr.ph.i.i.new:                                ; preds = %bb4.lr.ph.i.i
  %unroll_iter = and i32 %yield_count.sroa.0.0.i.i.i, 1073741822
  br label %bb4.i.i10

bb5.i.i.unr-lcssa:                                ; preds = %bb4.i.i10
  %lcmp.mod.not = icmp eq i32 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb5.i.i, label %bb4.i.i10.epil.preheader

bb4.i.i10.epil.preheader:                         ; preds = %bb5.i.i.unr-lcssa, %bb4.lr.ph.i.i
  %iter.sroa.0.06.i.i.epil.init = phi i32 [ 0, %bb4.lr.ph.i.i ], [ %_29.i.i.1, %bb5.i.i.unr-lcssa ]
  %lcmp.mod60 = trunc i32 %yield_count.sroa.0.0.i.i.i to i1
  tail call void @llvm.assume(i1 %lcmp.mod60)
  %_34.i.i.epil = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %iter.sroa.0.06.i.i.epil.init
  %group.i.i.epil = load i64, ptr %_34.i.i.epil, align 8, !noalias !129, !noundef !1
  %_44.i.i.epil = or i64 %group.i.i.epil, 9187201950435737471
  %_41.i.i.epil = lshr i64 %group.i.i.epil, 7
  %_40.i.i11.epil = and i64 %_41.i.i.epil, 72340172838076673
  %_45.i.i.epil = xor i64 %_40.i.i11.epil, 72340172838076673
  %group2.i.i.epil = add i64 %_45.i.i.epil, %_44.i.i.epil
  store i64 %group2.i.i.epil, ptr %_34.i.i.epil, align 8, !noalias !129
  br label %bb5.i.i

bb5.i.i:                                          ; preds = %bb5.i.i.unr-lcssa, %bb4.i.i10.epil.preheader
  %b.i.i12 = icmp ult i32 %_26.i, 8
  br i1 %b.i.i12, label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place.exit.i, label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place.exit.thread.i, !prof !130

bb4.i.i10:                                        ; preds = %bb4.i.i10, %bb4.lr.ph.i.i.new
  %iter.sroa.0.06.i.i = phi i32 [ 0, %bb4.lr.ph.i.i.new ], [ %_29.i.i.1, %bb4.i.i10 ]
  %niter = phi i32 [ 0, %bb4.lr.ph.i.i.new ], [ %niter.next.1, %bb4.i.i10 ]
  %_34.i.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %iter.sroa.0.06.i.i
  %group.i.i = load i64, ptr %_34.i.i, align 8, !noalias !129, !noundef !1
  %_44.i.i = or i64 %group.i.i, 9187201950435737471
  %_41.i.i = lshr i64 %group.i.i, 7
  %_40.i.i11 = and i64 %_41.i.i, 72340172838076673
  %_45.i.i = xor i64 %_40.i.i11, 72340172838076673
  %group2.i.i = add i64 %_45.i.i, %_44.i.i
  store i64 %group2.i.i, ptr %_34.i.i, align 8, !noalias !129
  %_29.i.i.1 = add i32 %iter.sroa.0.06.i.i, 16
  %59 = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %iter.sroa.0.06.i.i
  %_34.i.i.1 = getelementptr inbounds nuw i8, ptr %59, i32 8
  %group.i.i.1 = load i64, ptr %_34.i.i.1, align 8, !noalias !129, !noundef !1
  %_44.i.i.1 = or i64 %group.i.i.1, 9187201950435737471
  %_41.i.i.1 = lshr i64 %group.i.i.1, 7
  %_40.i.i11.1 = and i64 %_41.i.i.1, 72340172838076673
  %_45.i.i.1 = xor i64 %_40.i.i11.1, 72340172838076673
  %group2.i.i.1 = add i64 %_45.i.i.1, %_44.i.i.1
  store i64 %group2.i.i.1, ptr %_34.i.i.1, align 8, !noalias !129
  %niter.next.1 = add i32 %niter, 2
  %niter.ncmp.1 = icmp eq i32 %niter.next.1, %unroll_iter
  br i1 %niter.ncmp.1, label %bb5.i.i.unr-lcssa, label %bb4.i.i10

_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place.exit.thread.i: ; preds = %bb5.i.i
  %_60.i.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %_26.i
  %60 = load i64, ptr %_52.i.pre.i, align 1, !noalias !129
  store i64 %60, ptr %_60.i.i, align 1, !noalias !129
  br label %bb13.lr.ph.i

_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place.exit.i: ; preds = %bb5.i.i
  %_53.i.i18 = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 8
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 1 %_53.i.i18, ptr nonnull align 1 %_52.i.pre.i, i32 %_26.i, i1 false), !noalias !129
  br label %bb13.lr.ph.i

bb13.lr.ph.i:                                     ; preds = %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place.exit.i, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place.exit.thread.i
  %key0.i.i.i.i.i = load i64, ptr %0, align 8
  %61 = getelementptr inbounds nuw i8, ptr %0, i32 8
  %key1.i.i.i.i.i = load i64, ptr %61, align 8
  %62 = xor i64 %key0.i.i.i.i.i, 8317987319222330741
  %63 = xor i64 %key1.i.i.i.i.i, 7237128888997146477
  %64 = xor i64 %key0.i.i.i.i.i, 7816392313619706465
  %_2.i.i.i.i.i.i.i = add i64 %63, %62
  %_0.i.i.i.i.i.i.i.i = tail call i64 @llvm.fshl.i64(i64 %63, i64 %63, i64 13)
  %65 = xor i64 %_0.i.i.i.i.i.i.i.i, %_2.i.i.i.i.i.i.i
  %_0.i14.i.i.i.i.i.i.i = tail call i64 @llvm.fshl.i64(i64 %_2.i.i.i.i.i.i.i, i64 %_2.i.i.i.i.i.i.i, i64 32)
  %_0.i15.i.i.i.i.i.i.i = tail call i64 @llvm.fshl.i64(i64 %65, i64 %65, i64 17)
  %invariant.op = xor i64 %key1.i.i.i.i.i, 8387220255154660723
  br label %bb13.i13

bb13.i13:                                         ; preds = %bb12.i14, %bb13.lr.ph.i
  %iter.sroa.0.016.i = phi i32 [ 0, %bb13.lr.ph.i ], [ %_51.i, %bb12.i14 ]
  %_51.i = add nuw i32 %iter.sroa.0.016.i, 1
  %_54.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %iter.sroa.0.016.i
  %_58.i = load i8, ptr %_54.i, align 1, !noalias !131, !noundef !1
  %_57.not.i = icmp eq i8 %_58.i, -128
  br i1 %_57.not.i, label %bb5.i15, label %bb12.i14

bb5.i15:                                          ; preds = %bb13.i13
  %_51.neg.i = xor i32 %iter.sroa.0.016.i, -1
  %_60.neg.i = shl i32 %_51.neg.i, 4
  %i_p.i = getelementptr inbounds i8, ptr %_52.i.pre.i, i32 %_60.neg.i
  %_18.i.i = sub nsw i32 0, %iter.sroa.0.016.i
  %66 = getelementptr inbounds [16 x i8], ptr %_52.i.pre.i, i32 %_18.i.i
  %67 = getelementptr inbounds i8, ptr %66, i32 -16
  %_11.1.i.i.i = getelementptr inbounds nuw i8, ptr %i_p.i, i32 4
  %_11.2.i.i.i = getelementptr inbounds nuw i8, ptr %i_p.i, i32 8
  %_11.3.i.i.i = getelementptr inbounds nuw i8, ptr %i_p.i, i32 12
  br label %bb6.i

bb6.i:                                            ; preds = %bb18.i, %bb5.i15
  %_3.i.i.i.i.i.i = load i32, ptr %67, align 4, !alias.scope !132, !noalias !139, !noundef !1
  %68 = zext i32 %_3.i.i.i.i.i.i to i64
  %b.i.i.i.i.i.i = or disjoint i64 %68, 288230376151711744
  %.reass.reass = xor i64 %b.i.i.i.i.i.i, %invariant.op
  %_5.i.i.i1.i.i.i.i = add i64 %.reass.reass, %64
  %_0.i13.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %.reass.reass, i64 %.reass.reass, i64 16)
  %69 = xor i64 %_0.i13.i.i.i.i.i.i.i, %_5.i.i.i1.i.i.i.i
  %_16.i.i.i.i.i.i.i = add i64 %_5.i.i.i1.i.i.i.i, %65
  %_19.i.i.i.i.i.i.i = add i64 %69, %_0.i14.i.i.i.i.i.i.i
  %70 = xor i64 %_16.i.i.i.i.i.i.i, %_0.i15.i.i.i.i.i.i.i
  %_0.i16.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %69, i64 %69, i64 21)
  %71 = xor i64 %_0.i16.i.i.i.i.i.i.i, %_19.i.i.i.i.i.i.i
  %_0.i17.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i.i.i.i.i.i.i, i64 %_16.i.i.i.i.i.i.i, i64 32)
  %72 = xor i64 %_19.i.i.i.i.i.i.i, %b.i.i.i.i.i.i
  %73 = xor i64 %_0.i17.i.i.i.i.i.i.i, 255
  %_2.i3.i.i.i.i.i.i = add i64 %72, %70
  %_5.i6.i.i.i.i.i.i = add i64 %71, %73
  %_0.i.i7.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %70, i64 %70, i64 13)
  %74 = xor i64 %_2.i3.i.i.i.i.i.i, %_0.i.i7.i.i.i.i.i.i
  %_0.i41.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %71, i64 %71, i64 16)
  %75 = xor i64 %_0.i41.i.i.i.i.i.i.i, %_5.i6.i.i.i.i.i.i
  %_0.i42.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i3.i.i.i.i.i.i, i64 %_2.i3.i.i.i.i.i.i, i64 32)
  %_16.i8.i.i.i.i.i.i = add i64 %74, %_5.i6.i.i.i.i.i.i
  %_19.i9.i.i.i.i.i.i = add i64 %75, %_0.i42.i.i.i.i.i.i.i
  %_0.i43.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %74, i64 %74, i64 17)
  %76 = xor i64 %_16.i8.i.i.i.i.i.i, %_0.i43.i.i.i.i.i.i.i
  %_0.i44.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %75, i64 %75, i64 21)
  %77 = xor i64 %_0.i44.i.i.i.i.i.i.i, %_19.i9.i.i.i.i.i.i
  %_0.i45.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i8.i.i.i.i.i.i, i64 %_16.i8.i.i.i.i.i.i, i64 32)
  %_30.i.i.i.i.i.i.i = add i64 %76, %_19.i9.i.i.i.i.i.i
  %_33.i.i.i.i.i.i.i = add i64 %77, %_0.i45.i.i.i.i.i.i.i
  %_0.i46.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %76, i64 %76, i64 13)
  %78 = xor i64 %_0.i46.i.i.i.i.i.i.i, %_30.i.i.i.i.i.i.i
  %_0.i47.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %77, i64 %77, i64 16)
  %79 = xor i64 %_0.i47.i.i.i.i.i.i.i, %_33.i.i.i.i.i.i.i
  %_0.i48.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_30.i.i.i.i.i.i.i, i64 %_30.i.i.i.i.i.i.i, i64 32)
  %_44.i.i.i.i.i.i.i = add i64 %78, %_33.i.i.i.i.i.i.i
  %_47.i.i.i.i.i.i.i = add i64 %79, %_0.i48.i.i.i.i.i.i.i
  %_0.i49.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %78, i64 %78, i64 17)
  %80 = xor i64 %_0.i49.i.i.i.i.i.i.i, %_44.i.i.i.i.i.i.i
  %_0.i50.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %79, i64 %79, i64 21)
  %81 = xor i64 %_0.i50.i.i.i.i.i.i.i, %_47.i.i.i.i.i.i.i
  %_0.i51.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_44.i.i.i.i.i.i.i, i64 %_44.i.i.i.i.i.i.i, i64 32)
  %_58.i.i.i.i.i.i.i = add i64 %80, %_47.i.i.i.i.i.i.i
  %_61.i.i.i.i.i.i.i = add i64 %81, %_0.i51.i.i.i.i.i.i.i
  %_0.i52.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %80, i64 %80, i64 13)
  %82 = xor i64 %_0.i52.i.i.i.i.i.i.i, %_58.i.i.i.i.i.i.i
  %_0.i53.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %81, i64 %81, i64 16)
  %83 = xor i64 %_0.i53.i.i.i.i.i.i.i, %_61.i.i.i.i.i.i.i
  %_72.i.i.i.i.i.i.i = add i64 %82, %_61.i.i.i.i.i.i.i
  %_0.i55.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %82, i64 %82, i64 17)
  %_0.i56.i.i.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %83, i64 %83, i64 21)
  %_0.i57.i.i.i.i.i.i.i = lshr i64 %_72.i.i.i.i.i.i.i, 32
  %84 = xor i64 %_0.i56.i.i.i.i.i.i.i, %_0.i55.i.i.i.i.i.i.i
  %85 = xor i64 %84, %_0.i57.i.i.i.i.i.i.i
  %_0.i.i.i.i.i.i = xor i64 %85, %_72.i.i.i.i.i.i.i
  %_16.i.i = trunc i64 %_0.i.i.i.i.i.i to i32
  %_15.i.i = and i32 %3, %_16.i.i
  %_1810.i.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %_15.i.i
  %_23.sroa.0.0.copyload11.i.i = load i64, ptr %_1810.i.i, align 1, !noalias !149
  %self2.i12.i.i = and i64 %_23.sroa.0.0.copyload11.i.i, -9187201950435737472
  %.not.i13.i.i = icmp eq i64 %self2.i12.i.i, 0
  br i1 %.not.i13.i.i, label %bb5.i12.i, label %bb4.i11.i, !prof !96

bb4.i11.i:                                        ; preds = %bb5.i12.i, %bb6.i
  %probe_seq.sroa.0.0.lcssa.i.i = phi i32 [ %_15.i.i, %bb6.i ], [ %91, %bb5.i12.i ]
  %self2.i.lcssa.i.i = phi i64 [ %self2.i12.i.i, %bb6.i ], [ %self2.i.i.i, %bb5.i12.i ]
  %86 = tail call range(i64 7, 65) i64 @llvm.cttz.i64(i64 %self2.i.lcssa.i.i, i1 true)
  %_22.i.i.i = trunc nuw nsw i64 %86 to i32
  %_188.i.i.i = lshr i32 %_22.i.i.i, 3
  %_8.i.i.i = add i32 %_188.i.i.i, %probe_seq.sroa.0.0.lcssa.i.i
  %_7.i.i.i = and i32 %_8.i.i.i, %3
  %_8.i4.i.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %_7.i.i.i
  %_12.i.i.i = load i8, ptr %_8.i4.i.i, align 1, !noalias !152, !noundef !1
  %b.i.i.i = icmp sgt i8 %_12.i.i.i, -1
  br i1 %b.i.i.i, label %bb2.i5.i.i, label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit.i, !prof !44

bb2.i5.i.i:                                       ; preds = %bb4.i11.i
  %self3.i.i.i = load i64, ptr %_52.i.pre.i, align 8, !noalias !152, !noundef !1
  %self4.i.i.i = and i64 %self3.i.i.i, -9187201950435737472
  %.not.i6.i.i = icmp ne i64 %self4.i.i.i, 0
  %87 = tail call range(i64 7, 65) i64 @llvm.cttz.i64(i64 %self4.i.i.i, i1 true)
  %_27.i.i.i = trunc nuw nsw i64 %87 to i32
  %_238.i.i.i = lshr i32 %_27.i.i.i, 3
  tail call void @llvm.assume(i1 %.not.i6.i.i), !noalias !48
  br label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit.i

bb5.i12.i:                                        ; preds = %bb6.i, %bb5.i12.i
  %88 = phi i32 [ %89, %bb5.i12.i ], [ 0, %bb6.i ]
  %probe_seq.sroa.0.014.i.i = phi i32 [ %91, %bb5.i12.i ], [ %_15.i.i, %bb6.i ]
  %89 = add i32 %88, 8
  %90 = add i32 %89, %probe_seq.sroa.0.014.i.i
  %91 = and i32 %90, %3
  %_18.i13.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %91
  %_23.sroa.0.0.copyload.i.i = load i64, ptr %_18.i13.i, align 1, !noalias !149
  %self2.i.i.i = and i64 %_23.sroa.0.0.copyload.i.i, -9187201950435737472
  %.not.i.i.i = icmp eq i64 %self2.i.i.i, 0
  br i1 %.not.i.i.i, label %bb5.i12.i, label %bb4.i11.i, !prof !100

_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit.i: ; preds = %bb2.i5.i.i, %bb4.i11.i
  %index.sroa.0.0.i.i.i = phi i32 [ %_238.i.i.i, %bb2.i5.i.i ], [ %_7.i.i.i, %bb4.i11.i ]
  %_71.i = sub i32 %iter.sroa.0.016.i, %_15.i.i
  %_74.i = sub i32 %index.sroa.0.0.i.i.i, %_15.i.i
  %_709.i = xor i32 %_74.i, %_71.i
  %b.unshifted.i = and i32 %_709.i, %3
  %b.i = icmp ult i32 %b.unshifted.i, 8
  br i1 %b.i, label %bb15.i, label %bb16.i, !prof !43

bb16.i:                                           ; preds = %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit.i
  %_95.i = shl i32 %index.sroa.0.0.i.i.i, 4
  %_97.i = sub nuw nsw i32 -16, %_95.i
  %new_i_p.i = getelementptr inbounds i8, ptr %_52.i.pre.i, i32 %_97.i
  %_100.i = getelementptr inbounds nuw i8, ptr %_52.i.pre.i, i32 %index.sroa.0.0.i.i.i
  %prev_ctrl.i = load i8, ptr %_100.i, align 1, !noalias !131, !noundef !1
  %_104.i = lshr i64 %_0.i.i.i.i.i.i, 25
  %92 = trunc i64 %_104.i to i8
  %_105.i = and i8 %92, 127
  %_109.i = add i32 %index.sroa.0.0.i.i.i, -8
  %_108.i = and i32 %_109.i, %3
  store i8 %_105.i, ptr %_100.i, align 1, !noalias !131
  %93 = getelementptr i8, ptr %_52.i.pre.i, i32 %_108.i
  %_116.i = getelementptr i8, ptr %93, i32 8
  store i8 %_105.i, ptr %_116.i, align 1, !noalias !131
  %_32.i = icmp eq i8 %prev_ctrl.i, -1
  br i1 %_32.i, label %bb9.i17, label %bb18.i

bb15.i:                                           ; preds = %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index.exit.i
  %_78.i = lshr i64 %_0.i.i.i.i.i.i, 25
  %94 = trunc i64 %_78.i to i8
  %_79.i = and i8 %94, 127
  %_83.i = add i32 %iter.sroa.0.016.i, -8
  %_82.i = and i32 %_83.i, %3
  store i8 %_79.i, ptr %_54.i, align 1, !noalias !131
  %95 = getelementptr i8, ptr %_52.i.pre.i, i32 %_82.i
  %_90.i = getelementptr i8, ptr %95, i32 8
  store i8 %_79.i, ptr %_90.i, align 1, !noalias !131
  br label %bb12.i14

bb9.i17:                                          ; preds = %bb16.i
  %_122.i = add i32 %iter.sroa.0.016.i, -8
  %_121.i = and i32 %_122.i, %3
  store i8 -1, ptr %_54.i, align 1, !noalias !131
  %96 = getelementptr i8, ptr %_52.i.pre.i, i32 %_121.i
  %_129.i = getelementptr i8, ptr %96, i32 8
  store i8 -1, ptr %_129.i, align 1, !noalias !131
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(16) %new_i_p.i, ptr noundef nonnull align 1 dereferenceable(16) %i_p.i, i32 16, i1 false), !noalias !131
  br label %bb12.i14

bb18.i:                                           ; preds = %bb16.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !155), !noalias !48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !158), !noalias !48
  %_3.sroa.0.0.copyload.i.i.i.i = load i32, ptr %i_p.i, align 1, !alias.scope !155, !noalias !160
  %_4.sroa.0.0.copyload.i.i.i.i = load i32, ptr %new_i_p.i, align 1, !alias.scope !158, !noalias !161
  store i32 %_4.sroa.0.0.copyload.i.i.i.i, ptr %i_p.i, align 1, !alias.scope !155, !noalias !160
  store i32 %_3.sroa.0.0.copyload.i.i.i.i, ptr %new_i_p.i, align 1, !alias.scope !158, !noalias !161
  %_13.1.i.i.i = getelementptr inbounds nuw i8, ptr %new_i_p.i, i32 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !162), !noalias !48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !164), !noalias !48
  %_3.sroa.0.0.copyload.i.1.i.i.i = load i32, ptr %_11.1.i.i.i, align 1, !alias.scope !162, !noalias !166
  %_4.sroa.0.0.copyload.i.1.i.i.i = load i32, ptr %_13.1.i.i.i, align 1, !alias.scope !164, !noalias !167
  store i32 %_4.sroa.0.0.copyload.i.1.i.i.i, ptr %_11.1.i.i.i, align 1, !alias.scope !162, !noalias !166
  store i32 %_3.sroa.0.0.copyload.i.1.i.i.i, ptr %_13.1.i.i.i, align 1, !alias.scope !164, !noalias !167
  %_13.2.i.i.i = getelementptr inbounds nuw i8, ptr %new_i_p.i, i32 8
  tail call void @llvm.experimental.noalias.scope.decl(metadata !168), !noalias !48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !170), !noalias !48
  %_3.sroa.0.0.copyload.i.2.i.i.i = load i32, ptr %_11.2.i.i.i, align 1, !alias.scope !168, !noalias !172
  %_4.sroa.0.0.copyload.i.2.i.i.i = load i32, ptr %_13.2.i.i.i, align 1, !alias.scope !170, !noalias !173
  store i32 %_4.sroa.0.0.copyload.i.2.i.i.i, ptr %_11.2.i.i.i, align 1, !alias.scope !168, !noalias !172
  store i32 %_3.sroa.0.0.copyload.i.2.i.i.i, ptr %_13.2.i.i.i, align 1, !alias.scope !170, !noalias !173
  %_13.3.i.i.i = getelementptr inbounds nuw i8, ptr %new_i_p.i, i32 12
  tail call void @llvm.experimental.noalias.scope.decl(metadata !174), !noalias !48
  tail call void @llvm.experimental.noalias.scope.decl(metadata !176), !noalias !48
  %_3.sroa.0.0.copyload.i.3.i.i.i = load i32, ptr %_11.3.i.i.i, align 1, !alias.scope !174, !noalias !178
  %_4.sroa.0.0.copyload.i.3.i.i.i = load i32, ptr %_13.3.i.i.i, align 1, !alias.scope !176, !noalias !179
  store i32 %_4.sroa.0.0.copyload.i.3.i.i.i, ptr %_11.3.i.i.i, align 1, !alias.scope !174, !noalias !178
  store i32 %_3.sroa.0.0.copyload.i.3.i.i.i, ptr %_13.3.i.i.i, align 1, !alias.scope !176, !noalias !179
  br label %bb6.i

bb12.i14:                                         ; preds = %bb9.i17, %bb15.i, %bb13.i13
  %exitcond.not.i = icmp eq i32 %iter.sroa.0.016.i, %3
  br i1 %exitcond.not.i, label %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place.exit, label %bb13.i13

_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place.exit: ; preds = %bb12.i14, %bb2.i
  %97 = getelementptr inbounds nuw i8, ptr %self, i32 8
  %98 = sub i32 %full_capacity.sroa.0.0.i, %self1.i
  store i32 %98, ptr %97, align 4, !alias.scope !122, !noalias !48
  br label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit

_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main.exit: ; preds = %bb4.i.i, %bb2.i.i.i, %bb2.i1.i.i.i, %bb12.i, %bb9.i, %bb8.i, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place.exit
  %_0.sroa.4.0.i = phi i32 [ %_8.1.i, %bb8.i ], [ undef, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place.exit ], [ %self2.sroa.12.027.i, %bb12.i ], [ undef, %bb2.i1.i.i.i ], [ undef, %bb4.i.i ], [ undef, %bb2.i.i.i ], [ %_19.1.i, %bb9.i ]
  %_0.sroa.0.0.i = phi i32 [ %_8.0.i, %bb8.i ], [ -1, %_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place.exit ], [ %self2.sroa.7.028.i, %bb12.i ], [ -1, %bb2.i1.i.i.i ], [ -1, %bb4.i.i ], [ -1, %bb2.i.i.i ], [ %_19.0.i, %bb9.i ]
  %99 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.0.i, 0
  %100 = insertvalue { i32, i32 } %99, i32 %_0.sroa.4.0.i, 1
  ret { i32, i32 } %100
}

; <alloc::collections::btree::node::Handle<alloc::collections::btree::node::NodeRef<alloc::collections::btree::node::marker::Mut, &str, i32, alloc::collections::btree::node::marker::Leaf>, alloc::collections::btree::node::marker::KV>>::split::<alloc::alloc::Global>
; Function Attrs: nounwind
define internal fastcc void @_RINvMsV_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_2KVE5splitNtNtBc_5alloc6GlobalECse0lensxwTFW_4main(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([28 x i8]) align 4 captures(none) dereferenceable(28) %_0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dead_on_return dereferenceable(12) %self) unnamed_addr #2 {
start:
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19
; call __rustc::__rust_alloc
  %0 = tail call noalias noundef align 4 dereferenceable_or_null(140) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 140, i32 noundef range(i32 1, -2147483647) 4) #19
  %1 = icmp eq ptr %0, null
  br i1 %1, label %bb3.i, label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node8LeafNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit, !prof !44

bb3.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef 4, i32 noundef 140) #20
  unreachable

_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node8LeafNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit: ; preds = %start
  %2 = getelementptr inbounds nuw i8, ptr %0, i32 88
  store ptr null, ptr %2, align 4
  %3 = getelementptr inbounds nuw i8, ptr %0, i32 138
  tail call void @llvm.experimental.noalias.scope.decl(metadata !180)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !183)
  %_33.i = load ptr, ptr %self, align 4, !alias.scope !180, !noalias !185, !nonnull !1, !noundef !1
  %4 = getelementptr inbounds nuw i8, ptr %_33.i, i32 138
  %_31.i = load i16, ptr %4, align 2, !noalias !187, !noundef !1
  %old_len.i = zext i16 %_31.i to i32
  %5 = getelementptr inbounds nuw i8, ptr %self, i32 8
  %_8.i = load i32, ptr %5, align 4, !alias.scope !180, !noalias !185, !noundef !1
  %6 = xor i32 %_8.i, -1
  %new_len.i = add i32 %6, %old_len.i
  %7 = trunc i32 %new_len.i to i16
  store i16 %7, ptr %3, align 2, !alias.scope !183, !noalias !188
  %_65.i = icmp ult i32 %new_len.i, 12
  br i1 %_65.i, label %_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main.exit, label %bb13.i, !prof !189

bb13.i:                                           ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node8LeafNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef 0, i32 noundef %new_len.i, i32 noundef 11, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_65cf888836a8a53c9238d6d577587731) #20, !noalias !187
  unreachable

_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main.exit: ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node8LeafNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit
  %self3.i = getelementptr inbounds nuw i8, ptr %_33.i, i32 92
  %self4.i = getelementptr inbounds nuw [4 x i8], ptr %self3.i, i32 %_8.i
  %v.i = load i32, ptr %self4.i, align 4, !noalias !187, !noundef !1
  %self1.i = getelementptr inbounds nuw [8 x i8], ptr %_33.i, i32 %_8.i
  %8 = getelementptr inbounds nuw i8, ptr %self1.i, i32 4
  %k.1.i = load i32, ptr %8, align 4, !noalias !187, !noundef !1
  %k.0.i = load ptr, ptr %self1.i, align 4, !noalias !187, !nonnull !1, !noundef !1
  %index5.i = add i32 %_8.i, 1
  %_63.i = getelementptr inbounds nuw [8 x i8], ptr %_33.i, i32 %index5.i
  %9 = shl nuw nsw i32 %new_len.i, 3
  tail call void @llvm.memcpy.p0.p0.i32(ptr nonnull align 4 dereferenceable(140) %0, ptr nonnull readonly align 4 %_63.i, i32 %9, i1 false), !alias.scope !190, !noalias !188
  %_80.i = getelementptr inbounds nuw [4 x i8], ptr %self3.i, i32 %index5.i
  %self10.i = getelementptr inbounds nuw i8, ptr %0, i32 92
  %10 = shl nuw nsw i32 %new_len.i, 2
  tail call void @llvm.memcpy.p0.p0.i32(ptr nonnull align 4 %self10.i, ptr nonnull readonly align 4 %_80.i, i32 %10, i1 false), !alias.scope !194, !noalias !188
  %11 = trunc i32 %_8.i to i16
  store i16 %11, ptr %4, align 2, !noalias !187
  %12 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_8.1 = load i32, ptr %12, align 4, !noundef !1
  store ptr %_33.i, ptr %_0, align 4
  %13 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  store i32 %_8.1, ptr %13, align 4
  %14 = getelementptr inbounds nuw i8, ptr %_0, i32 8
  store ptr %k.0.i, ptr %14, align 4
  %kv.sroa.4.0..sroa_idx = getelementptr inbounds nuw i8, ptr %_0, i32 12
  store i32 %k.1.i, ptr %kv.sroa.4.0..sroa_idx, align 4
  %kv.sroa.5.0..sroa_idx = getelementptr inbounds nuw i8, ptr %_0, i32 16
  store i32 %v.i, ptr %kv.sroa.5.0..sroa_idx, align 4
  %15 = getelementptr inbounds nuw i8, ptr %_0, i32 20
  store ptr %0, ptr %15, align 4
  %16 = getelementptr inbounds nuw i8, ptr %_0, i32 24
  store i32 0, ptr %16, align 4
  ret void
}

; <alloc::collections::btree::node::Handle<alloc::collections::btree::node::NodeRef<alloc::collections::btree::node::marker::Mut, &str, i32, alloc::collections::btree::node::marker::Internal>, alloc::collections::btree::node::marker::KV>>::split::<alloc::alloc::Global>
; Function Attrs: nounwind
define internal fastcc void @_RINvMsW_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_2KVE5splitNtNtBc_5alloc6GlobalECse0lensxwTFW_4main(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([28 x i8]) align 4 captures(none) dereferenceable(28) %_0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dead_on_return dereferenceable(12) %self) unnamed_addr #2 {
start:
  %_27 = load ptr, ptr %self, align 4, !nonnull !1, !noundef !1
  %0 = getelementptr inbounds nuw i8, ptr %_27, i32 138
  %_25 = load i16, ptr %0, align 2, !noundef !1
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19
; call __rustc::__rust_alloc
  %1 = tail call noalias noundef align 4 dereferenceable_or_null(188) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 188, i32 noundef range(i32 1, -2147483647) 4) #19
  %2 = icmp eq ptr %1, null
  br i1 %2, label %bb3.i, label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit, !prof !44

bb3.i:                                            ; preds = %start
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef 4, i32 noundef 188) #20
  unreachable

_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit: ; preds = %start
  %3 = getelementptr inbounds nuw i8, ptr %1, i32 88
  store ptr null, ptr %3, align 4
  %4 = getelementptr inbounds nuw i8, ptr %1, i32 138
  tail call void @llvm.experimental.noalias.scope.decl(metadata !198)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !201)
  %_31.i = load i16, ptr %0, align 2, !noalias !203, !noundef !1
  %old_len.i = zext i16 %_31.i to i32
  %5 = getelementptr inbounds nuw i8, ptr %self, i32 8
  %_8.i = load i32, ptr %5, align 4, !alias.scope !198, !noalias !205, !noundef !1
  %6 = xor i32 %_8.i, -1
  %new_len.i = add i32 %6, %old_len.i
  %7 = trunc i32 %new_len.i to i16
  store i16 %7, ptr %4, align 2, !alias.scope !201, !noalias !206
  %_65.i = icmp ult i32 %new_len.i, 12
  br i1 %_65.i, label %_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main.exit, label %bb13.i, !prof !189

bb13.i:                                           ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef 0, i32 noundef %new_len.i, i32 noundef 11, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_65cf888836a8a53c9238d6d577587731) #20, !noalias !203
  unreachable

_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main.exit: ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit
  %self3.i = getelementptr inbounds nuw i8, ptr %_27, i32 92
  %self4.i = getelementptr inbounds nuw [4 x i8], ptr %self3.i, i32 %_8.i
  %v.i = load i32, ptr %self4.i, align 4, !noalias !203, !noundef !1
  %self1.i = getelementptr inbounds nuw [8 x i8], ptr %_27, i32 %_8.i
  %8 = getelementptr inbounds nuw i8, ptr %self1.i, i32 4
  %k.1.i = load i32, ptr %8, align 4, !noalias !203, !noundef !1
  %k.0.i = load ptr, ptr %self1.i, align 4, !noalias !203, !nonnull !1, !noundef !1
  %index5.i = add i32 %_8.i, 1
  %_63.i = getelementptr inbounds nuw [8 x i8], ptr %_27, i32 %index5.i
  %9 = shl nuw nsw i32 %new_len.i, 3
  tail call void @llvm.memcpy.p0.p0.i32(ptr nonnull align 4 dereferenceable(140) %1, ptr nonnull readonly align 4 %_63.i, i32 %9, i1 false), !alias.scope !207, !noalias !206
  %_80.i = getelementptr inbounds nuw [4 x i8], ptr %self3.i, i32 %index5.i
  %self10.i = getelementptr inbounds nuw i8, ptr %1, i32 92
  %10 = shl nuw nsw i32 %new_len.i, 2
  tail call void @llvm.memcpy.p0.p0.i32(ptr nonnull align 4 %self10.i, ptr nonnull readonly align 4 %_80.i, i32 %10, i1 false), !alias.scope !211, !noalias !206
  %11 = trunc i32 %_8.i to i16
  store i16 %11, ptr %0, align 2, !noalias !203
  %small = load i16, ptr %4, align 2, !noundef !1
  %new_len = zext i16 %small to i32
  %index5 = add nuw nsw i32 %new_len, 1
  %_44 = icmp ult i16 %small, 12
  br i1 %_44, label %bb7, label %bb9, !prof !189

bb7:                                              ; preds = %_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main.exit
  %self4 = getelementptr inbounds nuw i8, ptr %1, i32 140
  %old_len = zext i16 %_25 to i32
  %new_len3 = sub i32 %old_len, %_8.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !215)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !218)
  %_3.i = icmp eq i32 %new_len3, %index5
  br i1 %_3.i, label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit, label %bb2.i, !prof !43

bb2.i:                                            ; preds = %bb7
; call core::panicking::panic
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking5panic(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_930f3883875d82d5043e839301ab22e6, i32 noundef 40, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_2dc502a37368b4915dfa8d6f18e22384) #20, !noalias !220
  unreachable

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit: ; preds = %bb7
  %12 = getelementptr i8, ptr %_27, i32 144
  %_42 = getelementptr [4 x i8], ptr %12, i32 %_8.i
  %13 = shl nuw nsw i32 %index5, 2
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 4 dereferenceable(1) %self4, ptr noundef nonnull readonly align 4 dereferenceable(1) %_42, i32 %13, i1 false), !alias.scope !220
  %14 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %n = load i32, ptr %14, align 4, !noundef !1
  %15 = icmp ne i32 %n, 0
  tail call void @llvm.assume(i1 %15)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !221)
  %xtraiter = and i32 %index5, 3
  %16 = icmp ult i16 %small, 3
  br i1 %16, label %bb4.i.i.epil.preheader, label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.new

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.new: ; preds = %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit
  %unroll_iter = and i32 %index5, 28
  br label %bb4.i.i

bb4.i.i:                                          ; preds = %bb4.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.new
  %iter.sroa.0.08.i.i = phi i32 [ 0, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.new ], [ %_5.0.i.i.i.i.3, %bb4.i.i ]
  %niter = phi i32 [ 0, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.new ], [ %niter.next.3, %bb4.i.i ]
  %_5.0.i.i.i.i = or disjoint i32 %iter.sroa.0.08.i.i, 1
  %self3.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self4, i32 %iter.sroa.0.08.i.i
  %node.i.i.i = load ptr, ptr %self3.i.i.i, align 4, !alias.scope !221, !noalias !224, !nonnull !1, !noundef !1
  %17 = getelementptr inbounds nuw i8, ptr %node.i.i.i, i32 88
  store ptr %1, ptr %17, align 4, !noalias !230
  %_22.i.i.i = trunc nuw nsw i32 %iter.sroa.0.08.i.i to i16
  %18 = getelementptr inbounds nuw i8, ptr %node.i.i.i, i32 136
  store i16 %_22.i.i.i, ptr %18, align 4, !noalias !224
  %_5.0.i.i.i.i.1 = or disjoint i32 %iter.sroa.0.08.i.i, 2
  %self3.i.i.i.1 = getelementptr inbounds nuw [4 x i8], ptr %self4, i32 %_5.0.i.i.i.i
  %node.i.i.i.1 = load ptr, ptr %self3.i.i.i.1, align 4, !alias.scope !221, !noalias !224, !nonnull !1, !noundef !1
  %19 = getelementptr inbounds nuw i8, ptr %node.i.i.i.1, i32 88
  store ptr %1, ptr %19, align 4, !noalias !230
  %_22.i.i.i.1 = trunc nuw nsw i32 %_5.0.i.i.i.i to i16
  %20 = getelementptr inbounds nuw i8, ptr %node.i.i.i.1, i32 136
  store i16 %_22.i.i.i.1, ptr %20, align 4, !noalias !224
  %_5.0.i.i.i.i.2 = or disjoint i32 %iter.sroa.0.08.i.i, 3
  %self3.i.i.i.2 = getelementptr inbounds nuw [4 x i8], ptr %self4, i32 %_5.0.i.i.i.i.1
  %node.i.i.i.2 = load ptr, ptr %self3.i.i.i.2, align 4, !alias.scope !221, !noalias !224, !nonnull !1, !noundef !1
  %21 = getelementptr inbounds nuw i8, ptr %node.i.i.i.2, i32 88
  store ptr %1, ptr %21, align 4, !noalias !230
  %_22.i.i.i.2 = trunc nuw nsw i32 %_5.0.i.i.i.i.1 to i16
  %22 = getelementptr inbounds nuw i8, ptr %node.i.i.i.2, i32 136
  store i16 %_22.i.i.i.2, ptr %22, align 4, !noalias !224
  %_5.0.i.i.i.i.3 = add nuw nsw i32 %iter.sroa.0.08.i.i, 4
  %self3.i.i.i.3 = getelementptr inbounds nuw [4 x i8], ptr %self4, i32 %_5.0.i.i.i.i.2
  %node.i.i.i.3 = load ptr, ptr %self3.i.i.i.3, align 4, !alias.scope !221, !noalias !224, !nonnull !1, !noundef !1
  %23 = getelementptr inbounds nuw i8, ptr %node.i.i.i.3, i32 88
  store ptr %1, ptr %23, align 4, !noalias !230
  %_22.i.i.i.3 = trunc nuw nsw i32 %_5.0.i.i.i.i.2 to i16
  %24 = getelementptr inbounds nuw i8, ptr %node.i.i.i.3, i32 136
  store i16 %_22.i.i.i.3, ptr %24, align 4, !noalias !224
  %niter.next.3 = add nuw i32 %niter, 4
  %niter.ncmp.3 = icmp eq i32 %niter.next.3, %unroll_iter
  br i1 %niter.ncmp.3, label %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.unr-lcssa, label %bb4.i.i

_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.unr-lcssa: ; preds = %bb4.i.i
  %lcmp.mod.not = icmp eq i32 %xtraiter, 0
  br i1 %lcmp.mod.not, label %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit, label %bb4.i.i.epil.preheader

bb4.i.i.epil.preheader:                           ; preds = %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.unr-lcssa, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit
  %iter.sroa.0.08.i.i.epil.init = phi i32 [ 0, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit ], [ %_5.0.i.i.i.i.3, %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.unr-lcssa ]
  %lcmp.mod7 = icmp ne i32 %xtraiter, 0
  tail call void @llvm.assume(i1 %lcmp.mod7)
  br label %bb4.i.i.epil

bb4.i.i.epil:                                     ; preds = %bb4.i.i.epil, %bb4.i.i.epil.preheader
  %iter.sroa.0.08.i.i.epil = phi i32 [ %iter.sroa.0.08.i.i.epil.init, %bb4.i.i.epil.preheader ], [ %_5.0.i.i.i.i.epil, %bb4.i.i.epil ]
  %epil.iter = phi i32 [ 0, %bb4.i.i.epil.preheader ], [ %epil.iter.next, %bb4.i.i.epil ]
  %_5.0.i.i.i.i.epil = add nuw nsw i32 %iter.sroa.0.08.i.i.epil, 1
  %self3.i.i.i.epil = getelementptr inbounds nuw [4 x i8], ptr %self4, i32 %iter.sroa.0.08.i.i.epil
  %node.i.i.i.epil = load ptr, ptr %self3.i.i.i.epil, align 4, !alias.scope !221, !noalias !224, !nonnull !1, !noundef !1
  %25 = getelementptr inbounds nuw i8, ptr %node.i.i.i.epil, i32 88
  store ptr %1, ptr %25, align 4, !noalias !230
  %_22.i.i.i.epil = trunc nuw nsw i32 %iter.sroa.0.08.i.i.epil to i16
  %26 = getelementptr inbounds nuw i8, ptr %node.i.i.i.epil, i32 136
  store i16 %_22.i.i.i.epil, ptr %26, align 4, !noalias !224
  %epil.iter.next = add i32 %epil.iter, 1
  %epil.iter.cmp.not = icmp eq i32 %epil.iter.next, %xtraiter
  br i1 %epil.iter.cmp.not, label %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit, label %bb4.i.i.epil, !llvm.loop !231

_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit: ; preds = %bb4.i.i.epil, %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.unr-lcssa
  store ptr %_27, ptr %_0, align 4
  %27 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  store i32 %n, ptr %27, align 4
  %28 = getelementptr inbounds nuw i8, ptr %_0, i32 8
  store ptr %k.0.i, ptr %28, align 4
  %kv.sroa.4.0..sroa_idx = getelementptr inbounds nuw i8, ptr %_0, i32 12
  store i32 %k.1.i, ptr %kv.sroa.4.0..sroa_idx, align 4
  %kv.sroa.5.0..sroa_idx = getelementptr inbounds nuw i8, ptr %_0, i32 16
  store i32 %v.i, ptr %kv.sroa.5.0..sroa_idx, align 4
  %29 = getelementptr inbounds nuw i8, ptr %_0, i32 20
  store ptr %1, ptr %29, align 4
  %30 = getelementptr inbounds nuw i8, ptr %_0, i32 24
  store i32 %n, ptr %30, align 4
  ret void

bb9:                                              ; preds = %_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main.exit
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef 0, i32 noundef %index5, i32 noundef 12, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_84fe0a2df5c1ee90f20d1450a2652895) #20
  unreachable
}

; <std::sys::thread_local::no_threads::LazyStorage<core::cell::Cell<(u64, u64)>>>::initialize::<<std::hash::random::RandomState>::new::KEYS::{closure#0}::{closure#0}>
; Function Attrs: cold nounwind
define internal fastcc void @_RINvMs_NtNtNtCslVYDnSXaCdR_3std3sys12thread_local10no_threadsINtB5_11LazyStorageINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE10initializeNCNCNvNvMNtNtBb_4hash6randomNtB2f_11RandomState3new4KEYS00ECse0lensxwTFW_4main(ptr noalias nofree noundef align 8 captures(address_is_null) dereferenceable_or_null(24) %0) unnamed_addr #3 {
start:
  %1 = alloca [16 x i8], align 8
  %.not = icmp eq ptr %0, null
  br i1 %.not, label %bb10, label %bb8

bb8:                                              ; preds = %start
  %self1.sroa.0.0.copyload = load i64, ptr %0, align 8
  %self1.sroa.5.0.i.sroa.0.0.x.sroa_idx = getelementptr inbounds nuw i8, ptr %0, i32 8
  %self1.sroa.5.0.copyload = load i64, ptr %self1.sroa.5.0.i.sroa.0.0.x.sroa_idx, align 8
  %self1.sroa.6.0.i.sroa.0.0.x.sroa_idx = getelementptr inbounds nuw i8, ptr %0, i32 16
  %self1.sroa.6.0.copyload = load i64, ptr %self1.sroa.6.0.i.sroa.0.0.x.sroa_idx, align 8
  store i64 0, ptr %0, align 8
  %2 = trunc i64 %self1.sroa.0.0.copyload to i1
  br i1 %2, label %bb9, label %bb10

bb10:                                             ; preds = %start, %bb8
  call void @llvm.lifetime.start.p0(ptr nonnull %1), !noalias !233
; call std::sys::random::unsupported::hashmap_random_keys
  call void @_RNvNtNtNtCslVYDnSXaCdR_3std3sys6random11unsupported19hashmap_random_keys(ptr noalias nofree noundef nonnull sret([16 x i8]) align 8 captures(none) dereferenceable(16) %1) #19, !noalias !233
  %value.0.i = load i64, ptr %1, align 8, !noalias !233, !noundef !1
  %3 = getelementptr inbounds nuw i8, ptr %1, i32 8
  %value.1.i = load i64, ptr %3, align 8, !noalias !233, !noundef !1
  call void @llvm.lifetime.end.p0(ptr nonnull %1), !noalias !233
  br label %bb9

bb9:                                              ; preds = %bb8, %bb10
  %value.sroa.3.0 = phi i64 [ %value.1.i, %bb10 ], [ %self1.sroa.6.0.copyload, %bb8 ]
  %value.sroa.0.0 = phi i64 [ %value.0.i, %bb10 ], [ %self1.sroa.5.0.copyload, %bb8 ]
  %_9 = load i8, ptr getelementptr inbounds nuw (i8, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, i32 16), align 1, !range !236, !noundef !1
  %cond = icmp eq i8 %_9, 2
  br i1 %cond, label %bb4, label %bb5, !prof !237

bb5:                                              ; preds = %bb9
  store i64 %value.sroa.0.0, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, align 8
  store i64 %value.sroa.3.0, ptr getelementptr inbounds nuw (i8, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, i32 8), align 8
  store i8 1, ptr getelementptr inbounds nuw (i8, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, i32 16), align 8
  ret void

bb4:                                              ; preds = %bb9
  tail call void @llvm.trap()
  unreachable
}

; <hashbrown::map::HashMap<u32, alloc::string::String, std::hash::random::RandomState>>::insert
; Function Attrs: nounwind
define internal fastcc void @_RNvMs1_NtCshZb6EhJY62j_9hashbrown3mapINtB5_7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE6insertCse0lensxwTFW_4main(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([12 x i8]) align 4 captures(none) dereferenceable(12) %_0, ptr noalias nofree noundef nonnull align 8 captures(none) dereferenceable(32) %self, i32 noundef range(i32 1, 3) %0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dead_on_return dereferenceable(12) %v) unnamed_addr #2 {
start:
  %hash_builder = getelementptr inbounds nuw i8, ptr %self, i32 16
  %key0.i.i = load i64, ptr %hash_builder, align 8, !alias.scope !238, !noalias !243, !noundef !1
  %1 = getelementptr inbounds nuw i8, ptr %self, i32 24
  %key1.i.i = load i64, ptr %1, align 8, !alias.scope !238, !noalias !243, !noundef !1
  %2 = xor i64 %key0.i.i, 8317987319222330741
  %3 = xor i64 %key1.i.i, 7237128888997146477
  %4 = xor i64 %key0.i.i, 7816392313619706465
  %5 = zext nneg i32 %0 to i64
  %b.i.i.i = or disjoint i64 %5, 288230376151711744
  %6 = xor i64 %key1.i.i, %5
  %7 = xor i64 %6, 8098989879002948979
  %_2.i.i.i.i = add i64 %3, %2
  %_5.i.i.i1.i = add i64 %7, %4
  %_0.i.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %3, i64 %3, i64 13)
  %8 = xor i64 %_0.i.i.i.i.i, %_2.i.i.i.i
  %_0.i13.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %7, i64 %7, i64 16)
  %9 = xor i64 %_0.i13.i.i.i.i, %_5.i.i.i1.i
  %_0.i14.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i.i.i.i, i64 %_2.i.i.i.i, i64 32)
  %_16.i.i.i.i = add i64 %8, %_5.i.i.i1.i
  %_19.i.i.i.i = add i64 %9, %_0.i14.i.i.i.i
  %_0.i15.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %8, i64 %8, i64 17)
  %10 = xor i64 %_16.i.i.i.i, %_0.i15.i.i.i.i
  %_0.i16.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %9, i64 %9, i64 21)
  %11 = xor i64 %_0.i16.i.i.i.i, %_19.i.i.i.i
  %_0.i17.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i.i.i.i, i64 %_16.i.i.i.i, i64 32)
  %12 = xor i64 %_19.i.i.i.i, %b.i.i.i
  %13 = xor i64 %_0.i17.i.i.i.i, 255
  %_2.i3.i.i.i = add i64 %12, %10
  %_5.i6.i.i.i = add i64 %13, %11
  %_0.i.i7.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %10, i64 %10, i64 13)
  %14 = xor i64 %_2.i3.i.i.i, %_0.i.i7.i.i.i
  %_0.i41.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %11, i64 %11, i64 16)
  %15 = xor i64 %_5.i6.i.i.i, %_0.i41.i.i.i.i
  %_0.i42.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_2.i3.i.i.i, i64 %_2.i3.i.i.i, i64 32)
  %_16.i8.i.i.i = add i64 %14, %_5.i6.i.i.i
  %_19.i9.i.i.i = add i64 %15, %_0.i42.i.i.i.i
  %_0.i43.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %14, i64 %14, i64 17)
  %16 = xor i64 %_16.i8.i.i.i, %_0.i43.i.i.i.i
  %_0.i44.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %15, i64 %15, i64 21)
  %17 = xor i64 %_0.i44.i.i.i.i, %_19.i9.i.i.i
  %_0.i45.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_16.i8.i.i.i, i64 %_16.i8.i.i.i, i64 32)
  %_30.i.i.i.i = add i64 %16, %_19.i9.i.i.i
  %_33.i.i.i.i = add i64 %17, %_0.i45.i.i.i.i
  %_0.i46.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %16, i64 %16, i64 13)
  %18 = xor i64 %_0.i46.i.i.i.i, %_30.i.i.i.i
  %_0.i47.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %17, i64 %17, i64 16)
  %19 = xor i64 %_0.i47.i.i.i.i, %_33.i.i.i.i
  %_0.i48.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_30.i.i.i.i, i64 %_30.i.i.i.i, i64 32)
  %_44.i.i.i.i = add i64 %18, %_33.i.i.i.i
  %_47.i.i.i.i = add i64 %19, %_0.i48.i.i.i.i
  %_0.i49.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %18, i64 %18, i64 17)
  %20 = xor i64 %_0.i49.i.i.i.i, %_44.i.i.i.i
  %_0.i50.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %19, i64 %19, i64 21)
  %21 = xor i64 %_0.i50.i.i.i.i, %_47.i.i.i.i
  %_0.i51.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %_44.i.i.i.i, i64 %_44.i.i.i.i, i64 32)
  %_58.i.i.i.i = add i64 %20, %_47.i.i.i.i
  %_61.i.i.i.i = add i64 %21, %_0.i51.i.i.i.i
  %_0.i52.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %20, i64 %20, i64 13)
  %22 = xor i64 %_0.i52.i.i.i.i, %_58.i.i.i.i
  %_0.i53.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %21, i64 %21, i64 16)
  %23 = xor i64 %_0.i53.i.i.i.i, %_61.i.i.i.i
  %_72.i.i.i.i = add i64 %22, %_61.i.i.i.i
  %_0.i55.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %22, i64 %22, i64 17)
  %_0.i56.i.i.i.i = tail call noundef i64 @llvm.fshl.i64(i64 %23, i64 %23, i64 21)
  %_0.i57.i.i.i.i = lshr i64 %_72.i.i.i.i, 32
  %24 = xor i64 %_0.i55.i.i.i.i, %_0.i56.i.i.i.i
  %25 = xor i64 %24, %_0.i57.i.i.i.i
  %_0.i.i.i = xor i64 %25, %_72.i.i.i.i
  tail call void @llvm.experimental.noalias.scope.decl(metadata !246)
  %26 = getelementptr inbounds nuw i8, ptr %self, i32 8
  %_5.i.i = load i32, ptr %26, align 8, !alias.scope !249, !noalias !252, !noundef !1
  %b.i.i = icmp eq i32 %_5.i.i, 0
  br i1 %b.i.i, label %bb3.i.i, label %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i, !prof !44

bb3.i.i:                                          ; preds = %start
; call <hashbrown::raw::RawTable<(u32, alloc::string::String)>>::reserve_rehash::<hashbrown::map::make_hasher<u32, alloc::string::String, std::hash::random::RandomState>::{closure#0}>
  %27 = tail call { i32, i32 } @_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 dereferenceable(16) %self, i32 noundef 1, ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(16) %hash_builder, i1 noundef zeroext true) #19, !noalias !256
  br label %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i

_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i: ; preds = %bb3.i.i, %start
  tail call void @llvm.experimental.noalias.scope.decl(metadata !257)
  %_30.i.i = lshr i64 %_0.i.i.i, 25
  %tag_hash.i.i = and i64 %_30.i.i, 127
  %_34.i.i = trunc i64 %_0.i.i.i to i32
  %28 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_35.i.i = load i32, ptr %28, align 4, !alias.scope !260, !noalias !261, !noundef !1
  %_33.i.i = and i32 %_35.i.i, %_34.i.i
  %_38.i.i = load ptr, ptr %self, align 8, !alias.scope !260, !noalias !261, !nonnull !1, !noundef !1
  %_50.sroa.0.0.isplat.i.i = mul nuw nsw i64 %tag_hash.i.i, 72340172838076673
  br label %bb1.i.i

bb1.i.i:                                          ; preds = %bb9.i.i, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i
  %probe_seq.sroa.0.0.i.i = phi i32 [ %_33.i.i, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i ], [ %38, %bb9.i.i ]
  %insert_index.sroa.4.0.i.i = phi i32 [ undef, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i ], [ %insert_index.sroa.4.123.i.i, %bb9.i.i ]
  %insert_index.sroa.0.0.i.i = phi i32 [ 0, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i ], [ %insert_index.sroa.0.125.i.i, %bb9.i.i ]
  %29 = phi i32 [ 0, %_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main.exit.i ], [ %36, %bb9.i.i ]
  %_36.i.i = getelementptr inbounds nuw i8, ptr %_38.i.i, i32 %probe_seq.sroa.0.0.i.i
  %_41.sroa.0.0.copyload.i.i = load i64, ptr %_36.i.i, align 1, !noalias !262
  %_42.i.i = xor i64 %_41.sroa.0.0.copyload.i.i, %_50.sroa.0.0.isplat.i.i
  %_46.i.i = add i64 %_42.i.i, -72340172838076673
  %_48.i.i = and i64 %_42.i.i, -9187201950435737472
  %_45.i.i = xor i64 %_48.i.i, -9187201950435737472
  %_44.i.i = and i64 %_45.i.i, %_46.i.i
  %.not31.i.i = icmp eq i64 %_44.i.i, 0
  br i1 %.not31.i.i, label %bb12.i.i, label %bb11.i.i

bb11.i.i:                                         ; preds = %bb1.i.i, %bb15.i.i
  %iter.sroa.0.032.i.i = phi i64 [ %_68.i.i, %bb15.i.i ], [ %_44.i.i, %bb1.i.i ]
  %30 = tail call range(i64 1, 65) i64 @llvm.cttz.i64(i64 %iter.sroa.0.032.i.i, i1 true)
  %_62.i.i = trunc nuw nsw i64 %30 to i32
  %_5817.i.i = lshr i32 %_62.i.i, 3
  %_14.i.i = add i32 %_5817.i.i, %probe_seq.sroa.0.0.i.i
  %index6.i.i = and i32 %_14.i.i, %_35.i.i
  %_18.i.i.i = sub nsw i32 0, %index6.i.i
  %31 = getelementptr inbounds [16 x i8], ptr %_38.i.i, i32 %_18.i.i.i
  %32 = getelementptr inbounds i8, ptr %31, i32 -16
  %_4.i.i.i.i.i.i = load i32, ptr %32, align 4, !alias.scope !263, !noalias !270, !noundef !1
  %_0.i.i.i.i.i.i = icmp eq i32 %0, %_4.i.i.i.i.i.i
  br i1 %_0.i.i.i.i.i.i, label %bb4, label %bb15.i.i, !prof !43

bb12.i.i:                                         ; preds = %bb15.i.i, %bb1.i.i
  %_72.not.i.i = icmp eq i32 %insert_index.sroa.0.0.i.i, 1
  %.pre.i.i = and i64 %_41.sroa.0.0.copyload.i.i, -9187201950435737472
  br i1 %_72.not.i.i, label %bb7.i.i, label %bb17.i.i, !prof !44

bb15.i.i:                                         ; preds = %bb11.i.i
  %33 = add i64 %iter.sroa.0.032.i.i, -2
  %_68.i.i = and i64 %33, %iter.sroa.0.032.i.i
  %.not.i.i = icmp eq i64 %_68.i.i, 0
  br i1 %.not.i.i, label %bb12.i.i, label %bb11.i.i

bb17.i.i:                                         ; preds = %bb12.i.i
  %.not.i.i.i = icmp eq i64 %.pre.i.i, 0
  br i1 %.not.i.i.i, label %bb9.i.i, label %bb6.thread27.i.i, !prof !44

bb6.thread27.i.i:                                 ; preds = %bb17.i.i
  %34 = tail call range(i64 7, 65) i64 @llvm.cttz.i64(i64 %.pre.i.i, i1 true)
  %_22.i.i.i = trunc nuw nsw i64 %34 to i32
  %_188.i.i.i = lshr i32 %_22.i.i.i, 3
  %_8.i.i.i = add i32 %_188.i.i.i, %probe_seq.sroa.0.0.i.i
  %_7.i.i.i = and i32 %_8.i.i.i, %_35.i.i
  br label %bb7.i.i

bb7.i.i:                                          ; preds = %bb6.thread27.i.i, %bb12.i.i
  %insert_index.sroa.4.124.i.i = phi i32 [ %_7.i.i.i, %bb6.thread27.i.i ], [ %insert_index.sroa.4.0.i.i, %bb12.i.i ]
  %_78.i.i = shl i64 %_41.sroa.0.0.copyload.i.i, 1
  %self9.i.i = and i64 %.pre.i.i, %_78.i.i
  %35 = icmp eq i64 %self9.i.i, 0
  br i1 %35, label %bb9.i.i, label %bb20.i.i, !prof !44

bb9.i.i:                                          ; preds = %bb7.i.i, %bb17.i.i
  %insert_index.sroa.0.125.i.i = phi i32 [ 1, %bb7.i.i ], [ 0, %bb17.i.i ]
  %insert_index.sroa.4.123.i.i = phi i32 [ %insert_index.sroa.4.124.i.i, %bb7.i.i ], [ undef, %bb17.i.i ]
  %36 = add i32 %29, 8
  %37 = add i32 %36, %probe_seq.sroa.0.0.i.i
  %38 = and i32 %37, %_35.i.i
  br label %bb1.i.i

bb20.i.i:                                         ; preds = %bb7.i.i
  %_8.i18.i.i = getelementptr inbounds nuw i8, ptr %_38.i.i, i32 %insert_index.sroa.4.124.i.i
  %_12.i.i.i = load i8, ptr %_8.i18.i.i, align 1, !noalias !276, !noundef !1
  %b.i.i.i2 = icmp sgt i8 %_12.i.i.i, -1
  br i1 %b.i.i.i2, label %bb2.i19.i.i, label %bb3, !prof !44

bb2.i19.i.i:                                      ; preds = %bb20.i.i
  %self3.i.i.i = load i64, ptr %_38.i.i, align 8, !noalias !276, !noundef !1
  %self4.i.i.i = and i64 %self3.i.i.i, -9187201950435737472
  %.not.i20.i.i = icmp ne i64 %self4.i.i.i, 0
  %39 = tail call range(i64 7, 65) i64 @llvm.cttz.i64(i64 %self4.i.i.i, i1 true)
  %_27.i.i.i = trunc nuw nsw i64 %39 to i32
  %_238.i.i.i = lshr i32 %_27.i.i.i, 3
  tail call void @llvm.assume(i1 %.not.i20.i.i)
  %_9.i.phi.trans.insert = getelementptr inbounds nuw i8, ptr %_38.i.i, i32 %_238.i.i.i
  %old_ctrl.i.pre = load i8, ptr %_9.i.phi.trans.insert, align 1, !noalias !279
  br label %bb3

bb3:                                              ; preds = %bb20.i.i, %bb2.i19.i.i
  %old_ctrl.i = phi i8 [ %old_ctrl.i.pre, %bb2.i19.i.i ], [ %_12.i.i.i, %bb20.i.i ]
  %_0.sroa.3.0.i.ph.i = phi i32 [ %_238.i.i.i, %bb2.i19.i.i ], [ %insert_index.sroa.4.124.i.i, %bb20.i.i ]
  %40 = trunc i64 %_30.i.i to i8
  %_26 = and i8 %40, 127
  tail call void @llvm.experimental.noalias.scope.decl(metadata !283)
  %_9.i = getelementptr inbounds nuw i8, ptr %_38.i.i, i32 %_0.sroa.3.0.i.ph.i
  %41 = and i8 %old_ctrl.i, 1
  %_12.i = zext nneg i8 %41 to i32
  %42 = load i32, ptr %26, align 8, !alias.scope !283, !noalias !284, !noundef !1
  %43 = sub i32 %42, %_12.i
  store i32 %43, ptr %26, align 8, !alias.scope !283, !noalias !284
  %_17.i = add i32 %_0.sroa.3.0.i.ph.i, -8
  %_16.i = and i32 %_17.i, %_35.i.i
  store i8 %_26, ptr %_9.i, align 1, !noalias !279
  %44 = getelementptr i8, ptr %_38.i.i, i32 %_16.i
  %_24.i = getelementptr i8, ptr %44, i32 8
  store i8 %_26, ptr %_24.i, align 1, !noalias !279
  %45 = getelementptr inbounds nuw i8, ptr %self, i32 12
  %46 = load i32, ptr %45, align 4, !alias.scope !283, !noalias !284, !noundef !1
  %47 = add i32 %46, 1
  store i32 %47, ptr %45, align 4, !alias.scope !283, !noalias !284
  %_37.i = sub nsw i32 0, %_0.sroa.3.0.i.ph.i
  %48 = getelementptr inbounds [16 x i8], ptr %_38.i.i, i32 %_37.i
  %49 = getelementptr inbounds i8, ptr %48, i32 -16
  store i32 %0, ptr %49, align 4, !noalias !283
  %value.sroa.4.0..sroa_idx = getelementptr inbounds i8, ptr %48, i32 -12
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 4 dereferenceable(12) %value.sroa.4.0..sroa_idx, ptr noundef nonnull align 4 dereferenceable(12) %v, i32 12, i1 false), !noalias !283
  store i32 -1, ptr %_0, align 4
  br label %bb5

bb4:                                              ; preds = %bb11.i.i
  %50 = getelementptr inbounds i8, ptr %31, i32 -12
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 4 dereferenceable(12) %_0, ptr noundef nonnull align 4 dereferenceable(12) %50, i32 12, i1 false)
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 4 dereferenceable(12) %50, ptr noundef nonnull align 4 dereferenceable(12) %v, i32 12, i1 false)
  br label %bb5

bb5:                                              ; preds = %bb3, %bb4
  ret void
}

; <alloc::raw_vec::RawVec<i32>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCse0lensxwTFW_4main(ptr noalias nofree noundef align 4 captures(none) dereferenceable(8) %self) unnamed_addr #1 {
start:
  %self1 = load i32, ptr %self, align 4, !range !285, !noundef !1
; call <alloc::raw_vec::RawVecInner>::grow_amortized
  %0 = tail call fastcc { i32, i32 } @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCse0lensxwTFW_4main(ptr noalias nofree noundef align 4 dereferenceable(8) %self, i32 noundef %self1) #19
  %1 = extractvalue { i32, i32 } %0, 0
  %.not = icmp eq i32 %1, -1
  br i1 %.not, label %bb3, label %bb2, !prof !43

bb2:                                              ; preds = %start
  %2 = extractvalue { i32, i32 } %0, 1
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %1, i32 %2) #20
  unreachable

bb3:                                              ; preds = %start
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCse0lensxwTFW_4main(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([12 x i8]) align 4 captures(none) dereferenceable(12) initializes((0, 8)) %_0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 4, -1) %cap) unnamed_addr #3 {
start:
  %_32.0 = shl i32 %cap, 2
  %_32.1 = icmp ult i32 %cap, 1073741824
  %_37 = icmp ult i32 %_32.0, 2147483645
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !286

bb12:                                             ; preds = %start
  %self1.i = load i32, ptr %self, align 4, !range !285, !alias.scope !287, !noalias !290, !noundef !1
  %0 = icmp eq i32 %self1.i, 0
  br i1 %0, label %bb4.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  store i32 0, ptr %1, align 4
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i32 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_15.i = load ptr, ptr %2, align 4, !alias.scope !287, !noalias !290, !nonnull !1, !noundef !1
  %cond.i.i = icmp ule i32 %alloc_size.i, %_32.0
  tail call void @llvm.assume(i1 %cond.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr noundef nonnull %_15.i, i32 noundef %alloc_size.i, i32 noundef 4, i32 noundef range(i32 0, 2147483645) %_32.0) #19
  br label %bb7

bb4.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef %_32.0, i32 noundef range(i32 1, -2147483647) 4) #19
  br label %bb7

bb7:                                              ; preds = %bb4.i.i, %bb3
  %raw_ptr.i.i.pn = phi ptr [ %raw_ptr.i.i, %bb3 ], [ %3, %bb4.i.i ]
  %4 = icmp eq ptr %raw_ptr.i.i.pn, null
  %5 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  %6 = getelementptr inbounds nuw i8, ptr %_0, i32 8
  br i1 %4, label %bb18, label %bb19

bb18:                                             ; preds = %bb7
  store i32 4, ptr %5, align 4
  store i32 %_32.0, ptr %6, align 4
  br label %bb8

bb19:                                             ; preds = %bb7
  store ptr %raw_ptr.i.i.pn, ptr %5, align 4
  store i32 %_32.0, ptr %6, align 4
  br label %bb8

bb8:                                              ; preds = %bb19, %bb18, %bb14
  %.sink = phi i32 [ 0, %bb19 ], [ 1, %bb18 ], [ 1, %bb14 ]
  store i32 %.sink, ptr %_0, align 4
  ret void
}

; <alloc::raw_vec::RawVecInner>::grow_amortized
; Function Attrs: cold nounwind
define internal fastcc { i32, i32 } @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 0, -2147483648) %len) unnamed_addr #3 {
start:
  %self3 = alloca [12 x i8], align 4
  %_25.0 = add nuw i32 %len, 1
  %self5 = load i32, ptr %self, align 4, !range !285, !noundef !1
  %v16 = shl nuw i32 %self5, 1
  %cap = tail call i32 @llvm.umax.i32(i32 %v16, i32 %_25.0)
  %cap7 = tail call i32 @llvm.umax.i32(i32 %cap, i32 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3)
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCse0lensxwTFW_4main(ptr noalias nofree noundef sret([12 x i8]) align 4 captures(none) dereferenceable(12) %self3, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(8) %self, i32 noundef %cap7) #19
  %_37 = load i32, ptr %self3, align 4, !range !292, !noundef !1
  %0 = trunc nuw i32 %_37 to i1
  %1 = getelementptr inbounds nuw i8, ptr %self3, i32 4
  br i1 %0, label %bb18, label %bb19

bb6:                                              ; preds = %bb18, %bb19
  %_0.sroa.5.0 = phi i32 [ undef, %bb19 ], [ %e.1, %bb18 ]
  %_0.sroa.0.0 = phi i32 [ -1, %bb19 ], [ %e.0, %bb18 ]
  %2 = insertvalue { i32, i32 } poison, i32 %_0.sroa.0.0, 0
  %3 = insertvalue { i32, i32 } %2, i32 %_0.sroa.5.0, 1
  ret { i32, i32 } %3

bb18:                                             ; preds = %start
  %e.0 = load i32, ptr %1, align 4, !range !293, !noundef !1
  %4 = getelementptr inbounds nuw i8, ptr %self3, i32 8
  %e.1 = load i32, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  br label %bb6

bb19:                                             ; preds = %start
  %v.0 = load ptr, ptr %1, align 4, !nonnull !1, !noundef !1
  call void @llvm.lifetime.end.p0(ptr nonnull %self3)
  %5 = getelementptr inbounds nuw i8, ptr %self, i32 4
  store ptr %v.0, ptr %5, align 4
  %6 = icmp sgt i32 %cap7, -1
  tail call void @llvm.assume(i1 %6)
  store i32 %cap7, ptr %self, align 4
  br label %bb6
}

; <alloc::collections::btree::map::BTreeMap<&str, i32>>::insert
; Function Attrs: nounwind
define internal fastcc void @_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE6insertCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 captures(none) dereferenceable(12) %self, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) %key.0, i32 noundef range(i32 4, 6) %key.1, i32 noundef range(i32 10, 31) %value) unnamed_addr #2 {
start:
  %result.i31.i.i.i = alloca [28 x i8], align 4
  %middle.i32.i.i.i = alloca [12 x i8], align 4
  %result.i.i.i.i = alloca [28 x i8], align 4
  %middle.i.i.i.i = alloca [12 x i8], align 4
  tail call void @llvm.experimental.noalias.scope.decl(metadata !294)
  %0 = load ptr, ptr %self, align 4, !alias.scope !294, !noalias !297, !noundef !1
  %.not.i = icmp eq ptr %0, null
  br i1 %.not.i, label %bb3.i.i, label %bb2.i

bb2.i:                                            ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_32.i = load i32, ptr %1, align 4, !alias.scope !294, !noalias !297, !noundef !1
  br label %bb1.i.i

bb1.i.i:                                          ; preds = %bb8.i.i, %bb2.i
  %self.sroa.3.0.i.i = phi i32 [ %_32.i, %bb2.i ], [ %_27.i.i, %bb8.i.i ]
  %self.sroa.0.0.i.i = phi ptr [ %0, %bb2.i ], [ %node.i.i, %bb8.i.i ]
  %2 = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 138
  %small.i.i.i = load i16, ptr %2, align 2, !noalias !300, !noundef !1
  %index.i.i.i = zext i16 %small.i.i.i to i32
  %_40.i.i.i.idx = shl nuw nsw i32 %index.i.i.i, 3
  %_40.i.i.i = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 %_40.i.i.i.idx
  %_6.i.i.i.i.i38 = icmp eq i16 %small.i.i.i, 0
  br i1 %_6.i.i.i.i.i38, label %bb5.i.i, label %bb4.i.i.i

bb1.i.i.i:                                        ; preds = %bb4.i.i.i
  %_16.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %iter.sroa.0.0.i.i.i40, i32 8
  %_7.0.i.i.i.i = add nuw nsw i32 %iter.sroa.8.0.i.i.i39, 1
  %_6.i.i.i.i.i = icmp eq ptr %_16.i.i.i.i.i, %_40.i.i.i
  br i1 %_6.i.i.i.i.i, label %bb5.i.i, label %bb4.i.i.i

bb4.i.i.i:                                        ; preds = %bb1.i.i, %bb1.i.i.i
  %iter.sroa.0.0.i.i.i40 = phi ptr [ %_16.i.i.i.i.i, %bb1.i.i.i ], [ %self.sroa.0.0.i.i, %bb1.i.i ]
  %iter.sroa.8.0.i.i.i39 = phi i32 [ %_7.0.i.i.i.i, %bb1.i.i.i ], [ 0, %bb1.i.i ]
  tail call void @llvm.experimental.noalias.scope.decl(metadata !307)
  %_4.0.i.i.i.i = load ptr, ptr %iter.sroa.0.0.i.i.i40, align 4, !alias.scope !307, !noalias !310, !nonnull !1, !noundef !1
  %3 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.0.i.i.i40, i32 4
  %_4.1.i.i.i.i = load i32, ptr %3, align 4, !alias.scope !307, !noalias !310, !noundef !1
  %spec.store.select.i.i.i.i.i = tail call i32 @llvm.umin.i32(i32 range(i32 4, 6) %key.1, i32 %_4.1.i.i.i.i)
  %_14.i.i.i.i.i = tail call i32 @memcmp(ptr nonnull readonly %key.0, ptr nonnull readonly %_4.0.i.i.i.i, i32 %spec.store.select.i.i.i.i.i), !alias.scope !312, !noalias !316
  %4 = icmp eq i32 %_14.i.i.i.i.i, 0
  %diff.i.i.i.i.i = sub i32 %key.1, %_4.1.i.i.i.i
  %spec.select.i.i.i.i.i = select i1 %4, i32 %diff.i.i.i.i.i, i32 %_14.i.i.i.i.i
  %_0.i.i.i.i.i = tail call noundef range(i8 -1, 2) i8 @llvm.scmp.i8.i32(i32 %spec.select.i.i.i.i.i, i32 0)
  switch i8 %_0.i.i.i.i.i, label %bb3.i.i.i [
    i8 -1, label %bb5.i.i
    i8 0, label %bb4
    i8 1, label %bb1.i.i.i
  ]

bb3.i.i.i:                                        ; preds = %bb4.i.i.i
  unreachable

bb5.i.i:                                          ; preds = %bb1.i.i.i, %bb4.i.i.i, %bb1.i.i
  %_0.sroa.4.0.i.ph.i.i = phi i32 [ %index.i.i.i, %bb1.i.i ], [ %index.i.i.i, %bb1.i.i.i ], [ %iter.sroa.8.0.i.i.i39, %bb4.i.i.i ]
  %5 = icmp eq i32 %self.sroa.3.0.i.i, 0
  br i1 %5, label %bb2.i.i, label %bb8.i.i

bb8.i.i:                                          ; preds = %bb5.i.i
  %_26.i.i = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 140
  %_30.i.i = icmp samesign ult i32 %_0.sroa.4.0.i.ph.i.i, 12
  tail call void @llvm.assume(i1 %_30.i.i)
  %self10.i.i = getelementptr inbounds nuw [4 x i8], ptr %_26.i.i, i32 %_0.sroa.4.0.i.ph.i.i
  %node.i.i = load ptr, ptr %self10.i.i, align 4, !noalias !317, !nonnull !1, !noundef !1
  %_27.i.i = add i32 %self.sroa.3.0.i.i, -1
  br label %bb1.i.i

bb4:                                              ; preds = %bb4.i.i.i
  %_10.i = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 92
  %self3.i = getelementptr inbounds nuw [4 x i8], ptr %_10.i, i32 %iter.sroa.8.0.i.i.i39
  store i32 %value, ptr %self3.i, align 4
  br label %bb7

bb2.i.i:                                          ; preds = %bb5.i.i
  %6 = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 138
  call void @llvm.lifetime.start.p0(ptr nonnull %result.i.i.i.i), !noalias !318
  %_5.i.i.i.i = icmp ult i16 %small.i.i.i, 11
  br i1 %_5.i.i.i.i, label %bb1.i.i.i.i, label %bb3.i.i.i.i

bb3.i.i.i.i:                                      ; preds = %bb2.i.i
  %_37.i.i.i.i = icmp samesign ult i32 %_0.sroa.4.0.i.ph.i.i, 5
  br i1 %_37.i.i.i.i, label %bb13.i.i.i.i, label %bb9.i.i.i.i

bb1.i.i.i.i:                                      ; preds = %bb2.i.i
  %_6.i.not.i.i.i.i.i.not = icmp samesign ult i32 %_0.sroa.4.0.i.ph.i.i, %index.i.i.i
  %self.i.i.i.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %self.sroa.0.0.i.i, i32 %_0.sroa.4.0.i.ph.i.i
  br i1 %_6.i.not.i.i.i.i.i.not, label %bb1.i5.i.i.i.i.i, label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main.exit.i.i.i.i.i

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main.exit.i.i.i.i.i: ; preds = %bb1.i.i.i.i
  store ptr %key.0, ptr %self.i.i.i.i.i.i, align 4, !alias.scope !329, !noalias !332
  %7 = getelementptr inbounds nuw i8, ptr %self.i.i.i.i.i.i, i32 4
  store i32 %key.1, ptr %7, align 4, !alias.scope !329, !noalias !342
  br label %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.thread.i.i.i

bb1.i5.i.i.i.i.i:                                 ; preds = %bb1.i.i.i.i
  %count.i.i.i.i.i.i = add nuw nsw i32 %_0.sroa.4.0.i.ph.i.i, 1
  %dst.i.i.i.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %self.sroa.0.0.i.i, i32 %count.i.i.i.i.i.i
  %count1.i.i.i.i.i.i = sub nuw nsw i32 %index.i.i.i, %_0.sroa.4.0.i.ph.i.i
  %8 = shl nuw nsw i32 %count1.i.i.i.i.i.i, 3
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i.i.i.i.i.i, ptr nonnull align 4 %self.i.i.i.i.i.i, i32 %8, i1 false), !alias.scope !329, !noalias !332
  store ptr %key.0, ptr %self.i.i.i.i.i.i, align 4, !alias.scope !329, !noalias !332
  %9 = getelementptr inbounds nuw i8, ptr %self.i.i.i.i.i.i, i32 4
  store i32 %key.1, ptr %9, align 4, !alias.scope !329, !noalias !342
  %self110.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 92
  %_10.i6.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self110.i.i.i.i.i, i32 %_0.sroa.4.0.i.ph.i.i
  %dst.i7.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self110.i.i.i.i.i, i32 %count.i.i.i.i.i.i
  %10 = shl nuw nsw i32 %count1.i.i.i.i.i.i, 2
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i7.i.i.i.i.i, ptr nonnull align 4 %_10.i6.i.i.i.i.i, i32 %10, i1 false), !alias.scope !343, !noalias !346
  br label %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.thread.i.i.i

_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.thread.i.i.i: ; preds = %bb1.i5.i.i.i.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main.exit.i.i.i.i.i
  %11 = getelementptr inbounds nuw i8, ptr %self.sroa.0.0.i.i, i32 92
  %new_len.i.i.i.i.i = add nuw nsw i16 %small.i.i.i, 1
  %self.i4.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %11, i32 %_0.sroa.4.0.i.ph.i.i
  store i32 %value, ptr %self.i4.i.i.i.i.i, align 4, !alias.scope !343, !noalias !346
  store i16 %new_len.i.i.i.i.i, ptr %6, align 2, !noalias !346
  call void @llvm.lifetime.end.p0(ptr nonnull %result.i.i.i.i), !noalias !318
  br label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit

bb9.i.i.i.i:                                      ; preds = %bb3.i.i.i.i
  switch i32 %_0.sroa.4.0.i.ph.i.i, label %bb7.i.i.i.i [
    i32 5, label %bb13.i.i.i.i
    i32 6, label %bb15.i.i.i.i
  ]

bb7.i.i.i.i:                                      ; preds = %bb9.i.i.i.i
  %_39.i.i.i.i = add nsw i32 %_0.sroa.4.0.i.ph.i.i, -7
  br label %bb15.i.i.i.i

bb13.i.i.i.i:                                     ; preds = %bb9.i.i.i.i, %bb3.i.i.i.i
  %middle_kv_idx.sroa.0.0.i.i.i.i = phi i32 [ 4, %bb3.i.i.i.i ], [ %_0.sroa.4.0.i.ph.i.i, %bb9.i.i.i.i ]
  call void @llvm.lifetime.start.p0(ptr nonnull %middle.i.i.i.i), !noalias !347
  store ptr %self.sroa.0.0.i.i, ptr %middle.i.i.i.i, align 4, !noalias !347
  %12 = getelementptr inbounds nuw i8, ptr %middle.i.i.i.i, i32 4
  store i32 0, ptr %12, align 4, !noalias !347
  %13 = getelementptr inbounds nuw i8, ptr %middle.i.i.i.i, i32 8
  store i32 %middle_kv_idx.sroa.0.0.i.i.i.i, ptr %13, align 4, !noalias !347
; call <alloc::collections::btree::node::Handle<alloc::collections::btree::node::NodeRef<alloc::collections::btree::node::marker::Mut, &str, i32, alloc::collections::btree::node::marker::Leaf>, alloc::collections::btree::node::marker::KV>>::split::<alloc::alloc::Global>
  call fastcc void @_RINvMsV_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_2KVE5splitNtNtBc_5alloc6GlobalECse0lensxwTFW_4main(ptr noalias nofree noundef sret([28 x i8]) align 4 captures(none) dereferenceable(28) %result.i.i.i.i, ptr noalias nofree noundef align 4 captures(address) dereferenceable(12) %middle.i.i.i.i) #19, !noalias !348
  %_43.i.i.i.i = load ptr, ptr %result.i.i.i.i, align 4, !noalias !347, !nonnull !1, !noundef !1
  br label %bb4.i.i.i.i

bb15.i.i.i.i:                                     ; preds = %bb7.i.i.i.i, %bb9.i.i.i.i
  %insertion.sroa.4.1.i.i.i.i = phi i32 [ %_39.i.i.i.i, %bb7.i.i.i.i ], [ 0, %bb9.i.i.i.i ]
  %middle_kv_idx.sroa.0.1.i.i.i.i = phi i32 [ 6, %bb7.i.i.i.i ], [ 5, %bb9.i.i.i.i ]
  call void @llvm.lifetime.start.p0(ptr nonnull %middle.i.i.i.i), !noalias !347
  store ptr %self.sroa.0.0.i.i, ptr %middle.i.i.i.i, align 4, !noalias !347
  %14 = getelementptr inbounds nuw i8, ptr %middle.i.i.i.i, i32 4
  store i32 0, ptr %14, align 4, !noalias !347
  %15 = getelementptr inbounds nuw i8, ptr %middle.i.i.i.i, i32 8
  store i32 %middle_kv_idx.sroa.0.1.i.i.i.i, ptr %15, align 4, !noalias !347
; call <alloc::collections::btree::node::Handle<alloc::collections::btree::node::NodeRef<alloc::collections::btree::node::marker::Mut, &str, i32, alloc::collections::btree::node::marker::Leaf>, alloc::collections::btree::node::marker::KV>>::split::<alloc::alloc::Global>
  call fastcc void @_RINvMsV_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_2KVE5splitNtNtBc_5alloc6GlobalECse0lensxwTFW_4main(ptr noalias nofree noundef sret([28 x i8]) align 4 captures(none) dereferenceable(28) %result.i.i.i.i, ptr noalias nofree noundef align 4 captures(address) dereferenceable(12) %middle.i.i.i.i) #19, !noalias !348
  %16 = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 20
  %_41.i.i.i.i = load ptr, ptr %16, align 4, !noalias !347, !nonnull !1, !noundef !1
  br label %bb4.i.i.i.i

bb4.i.i.i.i:                                      ; preds = %bb15.i.i.i.i, %bb13.i.i.i.i
  %insertion_edge.sroa.0.0.i.i.i.i = phi ptr [ %_43.i.i.i.i, %bb13.i.i.i.i ], [ %_41.i.i.i.i, %bb15.i.i.i.i ]
  %insertion_edge.sroa.6.0.i.i.i.i = phi i32 [ %_0.sroa.4.0.i.ph.i.i, %bb13.i.i.i.i ], [ %insertion.sroa.4.1.i.i.i.i, %bb15.i.i.i.i ]
  %17 = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i.i.i.i, i32 138
  %_17.i10.i.i.i.i = load i16, ptr %17, align 2, !noalias !349, !noundef !1
  %_6.i11.i.i.i.i = zext i16 %_17.i10.i.i.i.i to i32
  %_6.i.not.i14.not.i.i.i.i = icmp ult i32 %insertion_edge.sroa.6.0.i.i.i.i, %_6.i11.i.i.i.i
  %self.i.i15.i.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %insertion_edge.sroa.0.0.i.i.i.i, i32 %insertion_edge.sroa.6.0.i.i.i.i
  br i1 %_6.i.not.i14.not.i.i.i.i, label %bb1.i5.i16.i.i.i.i, label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main.exit.i25.i.i.i.i

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main.exit.i25.i.i.i.i: ; preds = %bb4.i.i.i.i
  store ptr %key.0, ptr %self.i.i15.i.i.i.i, align 4, !alias.scope !354, !noalias !357
  %18 = getelementptr inbounds nuw i8, ptr %self.i.i15.i.i.i.i, i32 4
  store i32 %key.1, ptr %18, align 4, !alias.scope !354, !noalias !359
  br label %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i

bb1.i5.i16.i.i.i.i:                               ; preds = %bb4.i.i.i.i
  %count.i.i13.i.i.i.i = add nuw nsw i32 %insertion_edge.sroa.6.0.i.i.i.i, 1
  %dst.i.i17.i.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %insertion_edge.sroa.0.0.i.i.i.i, i32 %count.i.i13.i.i.i.i
  %count1.i.i18.i.i.i.i = sub nuw nsw i32 %_6.i11.i.i.i.i, %insertion_edge.sroa.6.0.i.i.i.i
  %19 = shl nuw nsw i32 %count1.i.i18.i.i.i.i, 3
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i.i17.i.i.i.i, ptr nonnull align 4 %self.i.i15.i.i.i.i, i32 %19, i1 false), !alias.scope !354, !noalias !357
  store ptr %key.0, ptr %self.i.i15.i.i.i.i, align 4, !alias.scope !354, !noalias !357
  %20 = getelementptr inbounds nuw i8, ptr %self.i.i15.i.i.i.i, i32 4
  store i32 %key.1, ptr %20, align 4, !alias.scope !354, !noalias !359
  %self110.i19.i.i.i.i = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i.i.i.i, i32 92
  %_10.i6.i20.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self110.i19.i.i.i.i, i32 %insertion_edge.sroa.6.0.i.i.i.i
  %dst.i7.i21.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self110.i19.i.i.i.i, i32 %count.i.i13.i.i.i.i
  %21 = shl nuw nsw i32 %count1.i.i18.i.i.i.i, 2
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i7.i21.i.i.i.i, ptr nonnull align 4 %_10.i6.i20.i.i.i.i, i32 %21, i1 false), !alias.scope !360, !noalias !363
  br label %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i

_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i: ; preds = %bb1.i5.i16.i.i.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main.exit.i25.i.i.i.i
  %22 = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i.i.i.i, i32 92
  %new_len.i22.i.i.i.i = add i16 %_17.i10.i.i.i.i, 1
  %self.i4.i23.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %22, i32 %insertion_edge.sroa.6.0.i.i.i.i
  store i32 %value, ptr %self.i4.i23.i.i.i.i, align 4, !alias.scope !360, !noalias !363
  store i16 %new_len.i22.i.i.i.i, ptr %17, align 2, !noalias !363
  %_6.sroa.0.0.copyload.i.i.i = load ptr, ptr %result.i.i.i.i, align 4, !noalias !364
  %_6.sroa.6.0.result.i.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 4
  %_6.sroa.6.0.copyload.i.i.i = load i32, ptr %_6.sroa.6.0.result.i.sroa_idx.i.i.i, align 4, !noalias !364
  %_6.sroa.7.0.result.i.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 8
  %_6.sroa.7.0.copyload.i.i.i = load ptr, ptr %_6.sroa.7.0.result.i.sroa_idx.i.i.i, align 4, !noalias !364
  %_6.sroa.8.0.result.i.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 12
  %_6.sroa.8.0.copyload.i.i.i = load i32, ptr %_6.sroa.8.0.result.i.sroa_idx.i.i.i, align 4, !noalias !364
  %_6.sroa.9.0.result.i.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 16
  %_6.sroa.9.0.copyload.i.i.i = load i32, ptr %_6.sroa.9.0.result.i.sroa_idx.i.i.i, align 4, !noalias !364
  %_6.sroa.10.0.result.i.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 20
  %_6.sroa.10.0.copyload.i.i.i = load ptr, ptr %_6.sroa.10.0.result.i.sroa_idx.i.i.i, align 4, !noalias !364
  %_6.sroa.11.0.result.i.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i.i.i.i, i32 24
  %_6.sroa.11.0.copyload.i.i.i = load i32, ptr %_6.sroa.11.0.result.i.sroa_idx.i.i.i, align 4, !noalias !364
  call void @llvm.lifetime.end.p0(ptr nonnull %middle.i.i.i.i), !noalias !347
  call void @llvm.lifetime.end.p0(ptr nonnull %result.i.i.i.i), !noalias !318
  %.not.i.i.i = icmp eq ptr %_6.sroa.0.0.copyload.i.i.i, null
  br i1 %.not.i.i.i, label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit, label %bb4.i.i.i2

bb4.i.i.i2:                                       ; preds = %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %_6.sroa.10.0.copyload.i.i.i) ]
  %23 = getelementptr inbounds nuw i8, ptr %_6.sroa.0.0.copyload.i.i.i, i32 88
  %24 = load ptr, ptr %23, align 4, !noalias !365, !noundef !1
  %.not.i117.i.i.i = icmp eq ptr %24, null
  br i1 %.not.i117.i.i.i, label %bb5.i.i.i.i, label %bb9.lr.ph.i.i.i

bb9.lr.ph.i.i.i:                                  ; preds = %bb4.i.i.i2
  %25 = getelementptr inbounds nuw i8, ptr %middle.i32.i.i.i, i32 4
  %26 = getelementptr inbounds nuw i8, ptr %middle.i32.i.i.i, i32 8
  %27 = getelementptr inbounds nuw i8, ptr %result.i31.i.i.i, i32 20
  %_13.sroa.6.0.result.i31.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i31.i.i.i, i32 4
  %_13.sroa.7.0.result.i31.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i31.i.i.i, i32 8
  %_13.sroa.8.0.result.i31.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i31.i.i.i, i32 12
  %_13.sroa.9.0.result.i31.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i31.i.i.i, i32 16
  %_13.sroa.11.0.result.i31.sroa_idx.i.i.i = getelementptr inbounds nuw i8, ptr %result.i31.i.i.i, i32 24
  br label %bb9.i.i.i

bb5.i.i.i.i:                                      ; preds = %bb12.i.i.i, %bb4.i.i.i2
  %split1.sroa.0.0.lcssa.i.i.i = phi ptr [ %_6.sroa.10.0.copyload.i.i.i, %bb4.i.i.i2 ], [ %_13.sroa.10.0.copyload.i.i.i, %bb12.i.i.i ]
  %split1.sroa.4.0.lcssa.i.i.i = phi i32 [ %_6.sroa.11.0.copyload.i.i.i, %bb4.i.i.i2 ], [ %_13.sroa.11.0.copyload.i.i.i, %bb12.i.i.i ]
  %split2.sroa.0.0.lcssa.i.i.i = phi ptr [ %_6.sroa.7.0.copyload.i.i.i, %bb4.i.i.i2 ], [ %_13.sroa.7.0.copyload.i.i.i, %bb12.i.i.i ]
  %split2.sroa.4.0.lcssa.i.i.i = phi i32 [ %_6.sroa.8.0.copyload.i.i.i, %bb4.i.i.i2 ], [ %_13.sroa.8.0.copyload.i.i.i, %bb12.i.i.i ]
  %split2.sroa.5.0.lcssa.i.i.i = phi i32 [ %_6.sroa.9.0.copyload.i.i.i, %bb4.i.i.i2 ], [ %_13.sroa.9.0.copyload.i.i.i, %bb12.i.i.i ]
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19, !noalias !368
; call __rustc::__rust_alloc
  %28 = tail call noalias noundef align 4 dereferenceable_or_null(188) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 188, i32 noundef range(i32 1, -2147483647) 4) #19, !noalias !368
  %29 = icmp eq ptr %28, null
  br i1 %29, label %bb3.i.i.i.i.i.i, label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit.i.i.i.i.i, !prof !44

bb3.i.i.i.i.i.i:                                  ; preds = %bb5.i.i.i.i
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef 4, i32 noundef 188) #20, !noalias !368
  unreachable

_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit.i.i.i.i.i: ; preds = %bb5.i.i.i.i
  %30 = getelementptr inbounds nuw i8, ptr %28, i32 88
  store ptr null, ptr %30, align 4, !noalias !368
  %31 = getelementptr inbounds nuw i8, ptr %28, i32 138
  store i16 0, ptr %31, align 2, !noalias !368
  %32 = getelementptr inbounds nuw i8, ptr %28, i32 140
  store ptr %0, ptr %32, align 4, !noalias !368
  %n.i.i.i.i.i = add i32 %_32.i, 1
  %.not.i.i.i.i.i = icmp eq i32 %n.i.i.i.i.i, 0
  br i1 %.not.i.i.i.i.i, label %bb4.i.i.i.i.i, label %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE12new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i.i, !prof !44

bb4.i.i.i.i.i:                                    ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit.i.i.i.i.i
; call core::option::unwrap_failed
  tail call void @_RNvNtCsif6UbKzGJsO_4core6option13unwrap_failed(ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_819cf37b5601fea97ee522c7ed4bf906) #20, !noalias !368
  unreachable

_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE12new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i.i: ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc5boxedINtB5_3BoxINtNtNtNtB7_11collections5btree4node12InternalNodeRelEE13new_uninit_inCse0lensxwTFW_4main.exit.i.i.i.i.i
  %33 = getelementptr inbounds nuw i8, ptr %0, i32 88
  store ptr %28, ptr %33, align 4, !noalias !372
  %34 = getelementptr inbounds nuw i8, ptr %0, i32 136
  store i16 0, ptr %34, align 4, !noalias !380
  store ptr %28, ptr %self, align 4, !noalias !368
  store i32 %n.i.i.i.i.i, ptr %1, align 4, !noalias !368
  %_5.i.i.i.i.i = icmp eq i32 %split1.sroa.4.0.lcssa.i.i.i, %_32.i
  br i1 %_5.i.i.i.i.i, label %_RNCNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB7_11VacantEntryRelE12insert_entry0Cse0lensxwTFW_4main.exit.i.i.i, label %bb2.i.i.i.i.i, !prof !43

bb2.i.i.i.i.i:                                    ; preds = %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE12new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i.i
; call core::panicking::panic
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking5panic(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_50679f783fca94dab7457816f752eff0, i32 noundef 48, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_a6f7743ccac06a79d7d22567d1a7dd40) #20, !noalias !381
  unreachable

_RNCNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB7_11VacantEntryRelE12insert_entry0Cse0lensxwTFW_4main.exit.i.i.i: ; preds = %_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE12new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i.i
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %split2.sroa.0.0.lcssa.i.i.i) ]
  store i16 1, ptr %31, align 2, !noalias !381
  store ptr %split2.sroa.0.0.lcssa.i.i.i, ptr %28, align 4, !noalias !381
  %35 = getelementptr inbounds nuw i8, ptr %28, i32 4
  store i32 %split2.sroa.4.0.lcssa.i.i.i, ptr %35, align 4, !noalias !385
  %self2.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %28, i32 92
  store i32 %split2.sroa.5.0.lcssa.i.i.i, ptr %self2.i.i.i.i.i, align 4, !noalias !385
  %self5.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %28, i32 144
  store ptr %split1.sroa.0.0.lcssa.i.i.i, ptr %self5.i.i.i.i.i, align 4, !noalias !385
  %36 = getelementptr inbounds nuw i8, ptr %split1.sroa.0.0.lcssa.i.i.i, i32 88
  store ptr %28, ptr %36, align 4, !noalias !386
  %37 = getelementptr inbounds nuw i8, ptr %split1.sroa.0.0.lcssa.i.i.i, i32 136
  store i16 1, ptr %37, align 4, !noalias !386
  br label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit

bb9.i.i.i:                                        ; preds = %bb12.i.i.i, %bb9.lr.ph.i.i.i
  %38 = phi ptr [ %24, %bb9.lr.ph.i.i.i ], [ %86, %bb12.i.i.i ]
  %split2.sroa.5.0124.i.i.i = phi i32 [ %_6.sroa.9.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.9.0.copyload.i.i.i, %bb12.i.i.i ]
  %split2.sroa.4.0123.i.i.i = phi i32 [ %_6.sroa.8.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.8.0.copyload.i.i.i, %bb12.i.i.i ]
  %split2.sroa.0.0122.i.i.i = phi ptr [ %_6.sroa.7.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.7.0.copyload.i.i.i, %bb12.i.i.i ]
  %split1.sroa.4.0121.i.i.i = phi i32 [ %_6.sroa.11.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.11.0.copyload.i.i.i, %bb12.i.i.i ]
  %split.sroa.0.0120.i.i.i = phi ptr [ %_6.sroa.0.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.0.0.copyload.i.i.i, %bb12.i.i.i ]
  %split.sroa.3.0119.i.i.i = phi i32 [ %_6.sroa.6.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.6.0.copyload.i.i.i, %bb12.i.i.i ]
  %split1.sroa.0.0118.i.i.i = phi ptr [ %_6.sroa.10.0.copyload.i.i.i, %bb9.lr.ph.i.i.i ], [ %_13.sroa.10.0.copyload.i.i.i, %bb12.i.i.i ]
  %_18.i.i.i.i = add i32 %split.sroa.3.0119.i.i.i, 1
  %39 = getelementptr inbounds nuw i8, ptr %split.sroa.0.0120.i.i.i, i32 136
  %_22.i.i.i.i = load i16, ptr %39, align 4, !noalias !365
  %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i = zext i16 %_22.i.i.i.i to i32
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %split2.sroa.0.0122.i.i.i) ]
  %_6.i.i.i.i = icmp eq i32 %split1.sroa.4.0121.i.i.i, %split.sroa.3.0119.i.i.i
  br i1 %_6.i.i.i.i, label %bb1.i34.i.i.i, label %bb2.i33.i.i.i, !prof !43

bb2.i33.i.i.i:                                    ; preds = %bb9.i.i.i
; call core::panicking::panic
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking5panic(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_f9ac716bb21fe95dea147a575da0cd2c, i32 noundef 53, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_8979323672ab936e97c6de1368d0b283) #20, !noalias !389
  unreachable

bb1.i34.i.i.i:                                    ; preds = %bb9.i.i.i
  %40 = getelementptr inbounds nuw i8, ptr %38, i32 138
  %_31.i35.i.i.i = load i16, ptr %40, align 2, !noalias !389, !noundef !1
  %_11.i.i.i.i = icmp ult i16 %_31.i35.i.i.i, 11
  br i1 %_11.i.i.i.i, label %bb3.i52.i.i.i, label %bb5.i36.i.i.i

bb5.i36.i.i.i:                                    ; preds = %bb1.i34.i.i.i
  %_35.i.i.i.i = icmp ult i16 %_22.i.i.i.i, 5
  br i1 %_35.i.i.i.i, label %bb15.i47.i.i.i, label %bb11.i.i.i.i

bb3.i52.i.i.i:                                    ; preds = %bb1.i34.i.i.i
  %41 = getelementptr inbounds nuw i8, ptr %38, i32 138
  %_7.i.i.i.i.i = zext nneg i16 %_31.i35.i.i.i to i32
  %new_len.i.i53.i.i.i = add nuw nsw i16 %_31.i35.i.i.i, 1
  %count.i.i.i54.i.i.i = add nuw nsw i32 %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i, 1
  %_6.i.not.i.i55.not.i.i.i = icmp ult i16 %_22.i.i.i.i, %_31.i35.i.i.i
  %self.i.i.i56.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %38, i32 %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  br i1 %_6.i.not.i.i55.not.i.i.i, label %bb1.i13.i.i.i.i.i, label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main.exit.i.i.i.i.i

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main.exit.i.i.i.i.i: ; preds = %bb3.i52.i.i.i
  store ptr %split2.sroa.0.0122.i.i.i, ptr %self.i.i.i56.i.i.i, align 4, !alias.scope !394, !noalias !397
  %42 = getelementptr inbounds nuw i8, ptr %self.i.i.i56.i.i.i, i32 4
  store i32 %split2.sroa.4.0123.i.i.i, ptr %42, align 4, !alias.scope !394, !noalias !402
  %43 = getelementptr inbounds nuw i8, ptr %38, i32 92
  %self.i5.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %43, i32 %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  store i32 %split2.sroa.5.0124.i.i.i, ptr %self.i5.i.i.i.i.i, align 4, !alias.scope !403, !noalias !406
  br label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i.i.i.i.i

bb1.i13.i.i.i.i.i:                                ; preds = %bb3.i52.i.i.i
  %dst.i.i.i57.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %38, i32 %count.i.i.i54.i.i.i
  %count1.i.i.i58.i.i.i = sub nsw i32 %_7.i.i.i.i.i, %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  %44 = shl nuw nsw i32 %count1.i.i.i58.i.i.i, 3
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i.i.i57.i.i.i, ptr nonnull align 4 %self.i.i.i56.i.i.i, i32 %44, i1 false), !alias.scope !394, !noalias !397
  store ptr %split2.sroa.0.0122.i.i.i, ptr %self.i.i.i56.i.i.i, align 4, !alias.scope !394, !noalias !397
  %45 = getelementptr inbounds nuw i8, ptr %self.i.i.i56.i.i.i, i32 4
  store i32 %split2.sroa.4.0123.i.i.i, ptr %45, align 4, !alias.scope !394, !noalias !402
  %self118.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %38, i32 92
  %_10.i7.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self118.i.i.i.i.i, i32 %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  %dst.i8.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self118.i.i.i.i.i, i32 %count.i.i.i54.i.i.i
  %46 = shl nuw nsw i32 %count1.i.i.i58.i.i.i, 2
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i8.i.i.i.i.i, ptr nonnull align 4 %_10.i7.i.i.i.i.i, i32 %46, i1 false), !alias.scope !403, !noalias !406
  store i32 %split2.sroa.5.0124.i.i.i, ptr %_10.i7.i.i.i.i.i, align 4, !alias.scope !403, !noalias !406
  %self2.i.i59163.i.i.i = getelementptr inbounds nuw i8, ptr %38, i32 140
  %_10.i14.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self2.i.i59163.i.i.i, i32 %count.i.i.i54.i.i.i
  %47 = getelementptr inbounds nuw [4 x i8], ptr %self2.i.i59163.i.i.i, i32 %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  %dst.i15.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %47, i32 8
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i15.i.i.i.i.i, ptr nonnull align 4 %_10.i14.i.i.i.i.i, i32 %46, i1 false), !alias.scope !407, !noalias !406
  br label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i.i.i.i.i

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i.i.i.i.i: ; preds = %bb1.i13.i.i.i.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main.exit.i.i.i.i.i
  %48 = getelementptr inbounds nuw i8, ptr %38, i32 140
  %index.i.i164.i.i.i = add nuw nsw i32 %_7.i.i.i.i.i, 2
  %self.i12.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %48, i32 %count.i.i.i54.i.i.i
  store ptr %split1.sroa.0.0118.i.i.i, ptr %self.i12.i.i.i.i.i, align 4, !alias.scope !407, !noalias !406
  store i16 %new_len.i.i53.i.i.i, ptr %41, align 2, !noalias !406
  %_0.i.i.i5.i.i.i.i.i.i = icmp samesign ult i32 %count.i.i.i54.i.i.i, %index.i.i164.i.i.i
  br i1 %_0.i.i.i5.i.i.i.i.i.i, label %bb4.i.i.i.i.i.i.preheader, label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit

bb4.i.i.i.i.i.i.preheader:                        ; preds = %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i.i.i.i.i
  %49 = add nuw nsw i32 %_7.i.i.i.i.i, 1
  %50 = sub nsw i32 %49, %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  %51 = sub nsw i32 %_7.i.i.i.i.i, %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i
  %xtraiter79 = and i32 %50, 3
  %lcmp.mod80.not = icmp eq i32 %xtraiter79, 0
  br i1 %lcmp.mod80.not, label %bb4.i.i.i.i.i.i.prol.loopexit, label %bb4.i.i.i.i.i.i.prol

bb4.i.i.i.i.i.i.prol:                             ; preds = %bb4.i.i.i.i.i.i.preheader, %bb4.i.i.i.i.i.i.prol
  %iter.sroa.0.06.i.i.i.i.i.i.prol = phi i32 [ %_0.i1.i.i.i.i.i.i.i.i.prol, %bb4.i.i.i.i.i.i.prol ], [ %count.i.i.i54.i.i.i, %bb4.i.i.i.i.i.i.preheader ]
  %prol.iter81 = phi i32 [ %prol.iter81.next, %bb4.i.i.i.i.i.i.prol ], [ 0, %bb4.i.i.i.i.i.i.preheader ]
  %_0.i1.i.i.i.i.i.i.i.i.prol = add nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i.prol, 1
  %_18.i.i.i.i.i.i.i.prol = icmp samesign ult i32 %iter.sroa.0.06.i.i.i.i.i.i.prol, 12
  tail call void @llvm.assume(i1 %_18.i.i.i.i.i.i.i.prol)
  %self3.i.i.i.i.i.i.i.prol = getelementptr inbounds nuw [4 x i8], ptr %48, i32 %iter.sroa.0.06.i.i.i.i.i.i.prol
  %node.i.i.i.i.i.i.i.prol = load ptr, ptr %self3.i.i.i.i.i.i.i.prol, align 4, !noalias !410, !nonnull !1, !noundef !1
  %52 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.prol, i32 88
  store ptr %38, ptr %52, align 4, !noalias !410
  %_22.i.i.i.i.i.i.i.prol = trunc nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i.prol to i16
  %53 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.prol, i32 136
  store i16 %_22.i.i.i.i.i.i.i.prol, ptr %53, align 4, !noalias !410
  %prol.iter81.next = add i32 %prol.iter81, 1
  %prol.iter81.cmp.not = icmp eq i32 %prol.iter81.next, %xtraiter79
  br i1 %prol.iter81.cmp.not, label %bb4.i.i.i.i.i.i.prol.loopexit, label %bb4.i.i.i.i.i.i.prol, !llvm.loop !415

bb4.i.i.i.i.i.i.prol.loopexit:                    ; preds = %bb4.i.i.i.i.i.i.prol, %bb4.i.i.i.i.i.i.preheader
  %iter.sroa.0.06.i.i.i.i.i.i.unr = phi i32 [ %count.i.i.i54.i.i.i, %bb4.i.i.i.i.i.i.preheader ], [ %_0.i1.i.i.i.i.i.i.i.i.prol, %bb4.i.i.i.i.i.i.prol ]
  %54 = icmp ult i32 %51, 3
  br i1 %54, label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit, label %bb4.i.i.i.i.i.i

bb4.i.i.i.i.i.i:                                  ; preds = %bb4.i.i.i.i.i.i.prol.loopexit, %bb4.i.i.i.i.i.i
  %iter.sroa.0.06.i.i.i.i.i.i = phi i32 [ %_0.i1.i.i.i.i.i.i.i.i.3, %bb4.i.i.i.i.i.i ], [ %iter.sroa.0.06.i.i.i.i.i.i.unr, %bb4.i.i.i.i.i.i.prol.loopexit ]
  %_0.i1.i.i.i.i.i.i.i.i = add nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i, 1
  %self3.i.i.i.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %48, i32 %iter.sroa.0.06.i.i.i.i.i.i
  %node.i.i.i.i.i.i.i = load ptr, ptr %self3.i.i.i.i.i.i.i, align 4, !noalias !410, !nonnull !1, !noundef !1
  %55 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i, i32 88
  store ptr %38, ptr %55, align 4, !noalias !410
  %_22.i.i.i.i.i.i.i = trunc nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i to i16
  %56 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i, i32 136
  store i16 %_22.i.i.i.i.i.i.i, ptr %56, align 4, !noalias !410
  %_0.i1.i.i.i.i.i.i.i.i.1 = add nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i, 2
  %self3.i.i.i.i.i.i.i.1 = getelementptr inbounds nuw [4 x i8], ptr %48, i32 %_0.i1.i.i.i.i.i.i.i.i
  %node.i.i.i.i.i.i.i.1 = load ptr, ptr %self3.i.i.i.i.i.i.i.1, align 4, !noalias !410, !nonnull !1, !noundef !1
  %57 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.1, i32 88
  store ptr %38, ptr %57, align 4, !noalias !410
  %_22.i.i.i.i.i.i.i.1 = trunc nuw nsw i32 %_0.i1.i.i.i.i.i.i.i.i to i16
  %58 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.1, i32 136
  store i16 %_22.i.i.i.i.i.i.i.1, ptr %58, align 4, !noalias !410
  %_0.i1.i.i.i.i.i.i.i.i.2 = add nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i, 3
  %self3.i.i.i.i.i.i.i.2 = getelementptr inbounds nuw [4 x i8], ptr %48, i32 %_0.i1.i.i.i.i.i.i.i.i.1
  %node.i.i.i.i.i.i.i.2 = load ptr, ptr %self3.i.i.i.i.i.i.i.2, align 4, !noalias !410, !nonnull !1, !noundef !1
  %59 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.2, i32 88
  store ptr %38, ptr %59, align 4, !noalias !410
  %_22.i.i.i.i.i.i.i.2 = trunc nuw nsw i32 %_0.i1.i.i.i.i.i.i.i.i.1 to i16
  %60 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.2, i32 136
  store i16 %_22.i.i.i.i.i.i.i.2, ptr %60, align 4, !noalias !410
  %_0.i1.i.i.i.i.i.i.i.i.3 = add nuw nsw i32 %iter.sroa.0.06.i.i.i.i.i.i, 4
  %_18.i.i.i.i.i.i.i.3 = icmp ult i32 %iter.sroa.0.06.i.i.i.i.i.i, 9
  tail call void @llvm.assume(i1 %_18.i.i.i.i.i.i.i.3)
  %self3.i.i.i.i.i.i.i.3 = getelementptr inbounds nuw [4 x i8], ptr %48, i32 %_0.i1.i.i.i.i.i.i.i.i.2
  %node.i.i.i.i.i.i.i.3 = load ptr, ptr %self3.i.i.i.i.i.i.i.3, align 4, !noalias !410, !nonnull !1, !noundef !1
  %61 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.3, i32 88
  store ptr %38, ptr %61, align 4, !noalias !410
  %_22.i.i.i.i.i.i.i.3 = trunc nuw nsw i32 %_0.i1.i.i.i.i.i.i.i.i.2 to i16
  %62 = getelementptr inbounds nuw i8, ptr %node.i.i.i.i.i.i.i.3, i32 136
  store i16 %_22.i.i.i.i.i.i.i.3, ptr %62, align 4, !noalias !410
  %exitcond.not.i.i.i.i.i.i.3 = icmp eq i32 %_0.i1.i.i.i.i.i.i.i.i.3, %index.i.i164.i.i.i
  br i1 %exitcond.not.i.i.i.i.i.i.3, label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit, label %bb4.i.i.i.i.i.i

bb11.i.i.i.i:                                     ; preds = %bb5.i36.i.i.i
  switch i16 %_22.i.i.i.i, label %bb9.i50.i.i.i [
    i16 5, label %bb15.i47.i.i.i
    i16 6, label %bb17.i.i.i.i
  ]

bb9.i50.i.i.i:                                    ; preds = %bb11.i.i.i.i
  %_37.i51.i.i.i = add nsw i32 %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i, -7
  br label %bb17.i.i.i.i

bb15.i47.i.i.i:                                   ; preds = %bb11.i.i.i.i, %bb5.i36.i.i.i
  %middle_kv_idx.sroa.0.0.i48.i.i.i = phi i32 [ 4, %bb5.i36.i.i.i ], [ 5, %bb11.i.i.i.i ]
  call void @llvm.lifetime.start.p0(ptr nonnull %middle.i32.i.i.i), !noalias !416
  store ptr %38, ptr %middle.i32.i.i.i, align 4, !noalias !416
  store i32 %_18.i.i.i.i, ptr %25, align 4, !noalias !416
  store i32 %middle_kv_idx.sroa.0.0.i48.i.i.i, ptr %26, align 4, !noalias !416
  call void @llvm.lifetime.start.p0(ptr nonnull %result.i31.i.i.i), !noalias !416
; call <alloc::collections::btree::node::Handle<alloc::collections::btree::node::NodeRef<alloc::collections::btree::node::marker::Mut, &str, i32, alloc::collections::btree::node::marker::Internal>, alloc::collections::btree::node::marker::KV>>::split::<alloc::alloc::Global>
  call fastcc void @_RINvMsW_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_2KVE5splitNtNtBc_5alloc6GlobalECse0lensxwTFW_4main(ptr noalias nofree noundef sret([28 x i8]) align 4 captures(none) dereferenceable(28) %result.i31.i.i.i, ptr noalias nofree noundef align 4 captures(address) dereferenceable(12) %middle.i32.i.i.i) #19, !noalias !389
  %_41.i49.i.i.i = load ptr, ptr %result.i31.i.i.i, align 4, !noalias !416, !nonnull !1, !noundef !1
  br label %bb6.i.i.i.i

bb17.i.i.i.i:                                     ; preds = %bb9.i50.i.i.i, %bb11.i.i.i.i
  %middle_kv_idx.sroa.0.1.i38.i.i.i = phi i32 [ 6, %bb9.i50.i.i.i ], [ 5, %bb11.i.i.i.i ]
  %insertion.sroa.4.1.i39.i.i.i = phi i32 [ %_37.i51.i.i.i, %bb9.i50.i.i.i ], [ 0, %bb11.i.i.i.i ]
  call void @llvm.lifetime.start.p0(ptr nonnull %middle.i32.i.i.i), !noalias !416
  store ptr %38, ptr %middle.i32.i.i.i, align 4, !noalias !416
  store i32 %_18.i.i.i.i, ptr %25, align 4, !noalias !416
  store i32 %middle_kv_idx.sroa.0.1.i38.i.i.i, ptr %26, align 4, !noalias !416
  call void @llvm.lifetime.start.p0(ptr nonnull %result.i31.i.i.i), !noalias !416
; call <alloc::collections::btree::node::Handle<alloc::collections::btree::node::NodeRef<alloc::collections::btree::node::marker::Mut, &str, i32, alloc::collections::btree::node::marker::Internal>, alloc::collections::btree::node::marker::KV>>::split::<alloc::alloc::Global>
  call fastcc void @_RINvMsW_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_2KVE5splitNtNtBc_5alloc6GlobalECse0lensxwTFW_4main(ptr noalias nofree noundef sret([28 x i8]) align 4 captures(none) dereferenceable(28) %result.i31.i.i.i, ptr noalias nofree noundef align 4 captures(address) dereferenceable(12) %middle.i32.i.i.i) #19, !noalias !389
  %_39.i40.i.i.i = load ptr, ptr %27, align 4, !noalias !416, !nonnull !1, !noundef !1
  br label %bb6.i.i.i.i

bb6.i.i.i.i:                                      ; preds = %bb17.i.i.i.i, %bb15.i47.i.i.i
  %insertion_edge.sroa.8.0.i.i.i.i = phi i32 [ %_10.sroa.7.sroa.8.0.extract.trunc.i.i.i, %bb15.i47.i.i.i ], [ %insertion.sroa.4.1.i39.i.i.i, %bb17.i.i.i.i ]
  %insertion_edge.sroa.0.0.i41.i.i.i = phi ptr [ %_41.i49.i.i.i, %bb15.i47.i.i.i ], [ %_39.i40.i.i.i, %bb17.i.i.i.i ]
  %63 = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 138
  %_30.i9.i.i.i.i = load i16, ptr %63, align 2, !noalias !417, !noundef !1
  %_7.i10.i.i.i.i = zext i16 %_30.i9.i.i.i.i to i32
  %new_len.i11.i.i.i.i = add i16 %_30.i9.i.i.i.i, 1
  %count.i.i13.i42.i.i.i = add nuw nsw i32 %insertion_edge.sroa.8.0.i.i.i.i, 1
  %_6.i.not.i14.not.i43.i.i.i = icmp samesign ult i32 %insertion_edge.sroa.8.0.i.i.i.i, %_7.i10.i.i.i.i
  %self.i.i15.i44.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 %insertion_edge.sroa.8.0.i.i.i.i
  br i1 %_6.i.not.i14.not.i43.i.i.i, label %bb1.i13.i39.i.i.i.i, label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main.exit.i22.i.i.i.i

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main.exit.i22.i.i.i.i: ; preds = %bb6.i.i.i.i
  store ptr %split2.sroa.0.0122.i.i.i, ptr %self.i.i15.i44.i.i.i, align 4, !alias.scope !421, !noalias !424
  %64 = getelementptr inbounds nuw i8, ptr %self.i.i15.i44.i.i.i, i32 4
  store i32 %split2.sroa.4.0123.i.i.i, ptr %64, align 4, !alias.scope !421, !noalias !426
  %65 = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 92
  %self.i5.i23.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %65, i32 %insertion_edge.sroa.8.0.i.i.i.i
  store i32 %split2.sroa.5.0124.i.i.i, ptr %self.i5.i23.i.i.i.i, align 4, !alias.scope !427, !noalias !430
  br label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i28.i.i.i.i

bb1.i13.i39.i.i.i.i:                              ; preds = %bb6.i.i.i.i
  %dst.i.i17.i45.i.i.i = getelementptr inbounds nuw [8 x i8], ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 %count.i.i13.i42.i.i.i
  %count1.i.i18.i46.i.i.i = sub nuw nsw i32 %_7.i10.i.i.i.i, %insertion_edge.sroa.8.0.i.i.i.i
  %66 = shl nuw nsw i32 %count1.i.i18.i46.i.i.i, 3
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i.i17.i45.i.i.i, ptr nonnull align 4 %self.i.i15.i44.i.i.i, i32 %66, i1 false), !alias.scope !421, !noalias !424
  store ptr %split2.sroa.0.0122.i.i.i, ptr %self.i.i15.i44.i.i.i, align 4, !alias.scope !421, !noalias !424
  %67 = getelementptr inbounds nuw i8, ptr %self.i.i15.i44.i.i.i, i32 4
  store i32 %split2.sroa.4.0123.i.i.i, ptr %67, align 4, !alias.scope !421, !noalias !426
  %self118.i19.i.i.i.i = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 92
  %_10.i7.i20.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self118.i19.i.i.i.i, i32 %insertion_edge.sroa.8.0.i.i.i.i
  %dst.i8.i21.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self118.i19.i.i.i.i, i32 %count.i.i13.i42.i.i.i
  %68 = shl nuw nsw i32 %count1.i.i18.i46.i.i.i, 2
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i8.i21.i.i.i.i, ptr nonnull align 4 %_10.i7.i20.i.i.i.i, i32 %68, i1 false), !alias.scope !427, !noalias !430
  store i32 %split2.sroa.5.0124.i.i.i, ptr %_10.i7.i20.i.i.i.i, align 4, !alias.scope !427, !noalias !430
  %self2.i2546.i.i.i.i = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 140
  %_10.i14.i40.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %self2.i2546.i.i.i.i, i32 %count.i.i13.i42.i.i.i
  %69 = getelementptr inbounds nuw [4 x i8], ptr %self2.i2546.i.i.i.i, i32 %insertion_edge.sroa.8.0.i.i.i.i
  %dst.i15.i41.i.i.i.i = getelementptr inbounds nuw i8, ptr %69, i32 8
  tail call void @llvm.memmove.p0.p0.i32(ptr nonnull align 4 %dst.i15.i41.i.i.i.i, ptr nonnull align 4 %_10.i14.i40.i.i.i.i, i32 %68, i1 false), !alias.scope !431, !noalias !430
  br label %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i28.i.i.i.i

_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i28.i.i.i.i: ; preds = %bb1.i13.i39.i.i.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main.exit.i22.i.i.i.i
  %70 = getelementptr inbounds nuw i8, ptr %insertion_edge.sroa.0.0.i41.i.i.i, i32 140
  %index.i2447.i.i.i.i = add nuw nsw i32 %_7.i10.i.i.i.i, 2
  %self.i12.i29.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %70, i32 %count.i.i13.i42.i.i.i
  store ptr %split1.sroa.0.0118.i.i.i, ptr %self.i12.i29.i.i.i.i, align 4, !alias.scope !431, !noalias !430
  store i16 %new_len.i11.i.i.i.i, ptr %63, align 2, !noalias !430
  %_0.i.i.i5.i.i30.i.i.i.i = icmp samesign ult i32 %count.i.i13.i42.i.i.i, %index.i2447.i.i.i.i
  br i1 %_0.i.i.i5.i.i30.i.i.i.i, label %bb4.i.i31.i.i.i.i.preheader, label %_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i

bb4.i.i31.i.i.i.i.preheader:                      ; preds = %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i28.i.i.i.i
  %71 = add nuw nsw i32 %_7.i10.i.i.i.i, 1
  %72 = sub nsw i32 %71, %insertion_edge.sroa.8.0.i.i.i.i
  %73 = sub nsw i32 %_7.i10.i.i.i.i, %insertion_edge.sroa.8.0.i.i.i.i
  %xtraiter = and i32 %72, 3
  %lcmp.mod.not = icmp eq i32 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb4.i.i31.i.i.i.i.prol.loopexit, label %bb4.i.i31.i.i.i.i.prol

bb4.i.i31.i.i.i.i.prol:                           ; preds = %bb4.i.i31.i.i.i.i.preheader, %bb4.i.i31.i.i.i.i.prol
  %iter.sroa.0.06.i.i32.i.i.i.i.prol = phi i32 [ %_0.i1.i.i.i.i33.i.i.i.i.prol, %bb4.i.i31.i.i.i.i.prol ], [ %count.i.i13.i42.i.i.i, %bb4.i.i31.i.i.i.i.preheader ]
  %prol.iter = phi i32 [ %prol.iter.next, %bb4.i.i31.i.i.i.i.prol ], [ 0, %bb4.i.i31.i.i.i.i.preheader ]
  %_0.i1.i.i.i.i33.i.i.i.i.prol = add nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i.prol, 1
  %_18.i.i.i34.i.i.i.i.prol = icmp samesign ult i32 %iter.sroa.0.06.i.i32.i.i.i.i.prol, 12
  tail call void @llvm.assume(i1 %_18.i.i.i34.i.i.i.i.prol)
  %self3.i.i.i35.i.i.i.i.prol = getelementptr inbounds nuw [4 x i8], ptr %70, i32 %iter.sroa.0.06.i.i32.i.i.i.i.prol
  %node.i.i.i36.i.i.i.i.prol = load ptr, ptr %self3.i.i.i35.i.i.i.i.prol, align 4, !noalias !434, !nonnull !1, !noundef !1
  %74 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.prol, i32 88
  store ptr %insertion_edge.sroa.0.0.i41.i.i.i, ptr %74, align 4, !noalias !434
  %_22.i.i.i37.i.i.i.i.prol = trunc nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i.prol to i16
  %75 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.prol, i32 136
  store i16 %_22.i.i.i37.i.i.i.i.prol, ptr %75, align 4, !noalias !434
  %prol.iter.next = add i32 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i32 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %bb4.i.i31.i.i.i.i.prol.loopexit, label %bb4.i.i31.i.i.i.i.prol, !llvm.loop !439

bb4.i.i31.i.i.i.i.prol.loopexit:                  ; preds = %bb4.i.i31.i.i.i.i.prol, %bb4.i.i31.i.i.i.i.preheader
  %iter.sroa.0.06.i.i32.i.i.i.i.unr = phi i32 [ %count.i.i13.i42.i.i.i, %bb4.i.i31.i.i.i.i.preheader ], [ %_0.i1.i.i.i.i33.i.i.i.i.prol, %bb4.i.i31.i.i.i.i.prol ]
  %76 = icmp ult i32 %73, 3
  br i1 %76, label %_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i, label %bb4.i.i31.i.i.i.i

bb4.i.i31.i.i.i.i:                                ; preds = %bb4.i.i31.i.i.i.i.prol.loopexit, %bb4.i.i31.i.i.i.i
  %iter.sroa.0.06.i.i32.i.i.i.i = phi i32 [ %_0.i1.i.i.i.i33.i.i.i.i.3, %bb4.i.i31.i.i.i.i ], [ %iter.sroa.0.06.i.i32.i.i.i.i.unr, %bb4.i.i31.i.i.i.i.prol.loopexit ]
  %_0.i1.i.i.i.i33.i.i.i.i = add nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i, 1
  %self3.i.i.i35.i.i.i.i = getelementptr inbounds nuw [4 x i8], ptr %70, i32 %iter.sroa.0.06.i.i32.i.i.i.i
  %node.i.i.i36.i.i.i.i = load ptr, ptr %self3.i.i.i35.i.i.i.i, align 4, !noalias !434, !nonnull !1, !noundef !1
  %77 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i, i32 88
  store ptr %insertion_edge.sroa.0.0.i41.i.i.i, ptr %77, align 4, !noalias !434
  %_22.i.i.i37.i.i.i.i = trunc nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i to i16
  %78 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i, i32 136
  store i16 %_22.i.i.i37.i.i.i.i, ptr %78, align 4, !noalias !434
  %_0.i1.i.i.i.i33.i.i.i.i.1 = add nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i, 2
  %self3.i.i.i35.i.i.i.i.1 = getelementptr inbounds nuw [4 x i8], ptr %70, i32 %_0.i1.i.i.i.i33.i.i.i.i
  %node.i.i.i36.i.i.i.i.1 = load ptr, ptr %self3.i.i.i35.i.i.i.i.1, align 4, !noalias !434, !nonnull !1, !noundef !1
  %79 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.1, i32 88
  store ptr %insertion_edge.sroa.0.0.i41.i.i.i, ptr %79, align 4, !noalias !434
  %_22.i.i.i37.i.i.i.i.1 = trunc nuw nsw i32 %_0.i1.i.i.i.i33.i.i.i.i to i16
  %80 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.1, i32 136
  store i16 %_22.i.i.i37.i.i.i.i.1, ptr %80, align 4, !noalias !434
  %_0.i1.i.i.i.i33.i.i.i.i.2 = add nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i, 3
  %self3.i.i.i35.i.i.i.i.2 = getelementptr inbounds nuw [4 x i8], ptr %70, i32 %_0.i1.i.i.i.i33.i.i.i.i.1
  %node.i.i.i36.i.i.i.i.2 = load ptr, ptr %self3.i.i.i35.i.i.i.i.2, align 4, !noalias !434, !nonnull !1, !noundef !1
  %81 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.2, i32 88
  store ptr %insertion_edge.sroa.0.0.i41.i.i.i, ptr %81, align 4, !noalias !434
  %_22.i.i.i37.i.i.i.i.2 = trunc nuw nsw i32 %_0.i1.i.i.i.i33.i.i.i.i.1 to i16
  %82 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.2, i32 136
  store i16 %_22.i.i.i37.i.i.i.i.2, ptr %82, align 4, !noalias !434
  %_0.i1.i.i.i.i33.i.i.i.i.3 = add nuw nsw i32 %iter.sroa.0.06.i.i32.i.i.i.i, 4
  %_18.i.i.i34.i.i.i.i.3 = icmp ult i32 %iter.sroa.0.06.i.i32.i.i.i.i, 9
  tail call void @llvm.assume(i1 %_18.i.i.i34.i.i.i.i.3)
  %self3.i.i.i35.i.i.i.i.3 = getelementptr inbounds nuw [4 x i8], ptr %70, i32 %_0.i1.i.i.i.i33.i.i.i.i.2
  %node.i.i.i36.i.i.i.i.3 = load ptr, ptr %self3.i.i.i35.i.i.i.i.3, align 4, !noalias !434, !nonnull !1, !noundef !1
  %83 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.3, i32 88
  store ptr %insertion_edge.sroa.0.0.i41.i.i.i, ptr %83, align 4, !noalias !434
  %_22.i.i.i37.i.i.i.i.3 = trunc nuw nsw i32 %_0.i1.i.i.i.i33.i.i.i.i.2 to i16
  %84 = getelementptr inbounds nuw i8, ptr %node.i.i.i36.i.i.i.i.3, i32 136
  store i16 %_22.i.i.i37.i.i.i.i.3, ptr %84, align 4, !noalias !434
  %exitcond.not.i.i38.i.i.i.i.3 = icmp eq i32 %_0.i1.i.i.i.i33.i.i.i.i.3, %index.i2447.i.i.i.i
  br i1 %exitcond.not.i.i38.i.i.i.i.3, label %_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i, label %bb4.i.i31.i.i.i.i

_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i: ; preds = %bb4.i.i31.i.i.i.i.prol.loopexit, %bb4.i.i31.i.i.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i28.i.i.i.i
  %_13.sroa.0.0.copyload.i.i.i = load ptr, ptr %result.i31.i.i.i, align 4, !noalias !440
  %_13.sroa.6.0.copyload.i.i.i = load i32, ptr %_13.sroa.6.0.result.i31.sroa_idx.i.i.i, align 4, !noalias !440
  %_13.sroa.7.0.copyload.i.i.i = load ptr, ptr %_13.sroa.7.0.result.i31.sroa_idx.i.i.i, align 4, !noalias !440
  %_13.sroa.8.0.copyload.i.i.i = load i32, ptr %_13.sroa.8.0.result.i31.sroa_idx.i.i.i, align 4, !noalias !440
  %_13.sroa.9.0.copyload.i.i.i = load i32, ptr %_13.sroa.9.0.result.i31.sroa_idx.i.i.i, align 4, !noalias !440
  %_13.sroa.10.0.copyload.i.i.i = load ptr, ptr %27, align 4, !noalias !440
  %_13.sroa.11.0.copyload.i.i.i = load i32, ptr %_13.sroa.11.0.result.i31.sroa_idx.i.i.i, align 4, !noalias !440
  call void @llvm.lifetime.end.p0(ptr nonnull %result.i31.i.i.i), !noalias !416
  call void @llvm.lifetime.end.p0(ptr nonnull %middle.i32.i.i.i), !noalias !416
  %.not26.i.i.i = icmp eq ptr %_13.sroa.0.0.copyload.i.i.i, null
  br i1 %.not26.i.i.i, label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit, label %bb12.i.i.i

bb12.i.i.i:                                       ; preds = %_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i
  call void @llvm.assume(i1 true) [ "nonnull"(ptr %_13.sroa.10.0.copyload.i.i.i) ]
  %85 = getelementptr inbounds nuw i8, ptr %_13.sroa.0.0.copyload.i.i.i, i32 88
  %86 = load ptr, ptr %85, align 4, !noalias !365, !noundef !1
  %.not.i.i.i.i = icmp eq ptr %86, null
  br i1 %.not.i.i.i.i, label %bb5.i.i.i.i, label %bb9.i.i.i

bb3.i.i:                                          ; preds = %start
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19, !noalias !441
; call __rustc::__rust_alloc
  %87 = tail call noalias noundef align 4 dereferenceable_or_null(140) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 140, i32 noundef range(i32 1, -2147483647) 4) #19, !noalias !441
  %88 = icmp eq ptr %87, null
  br i1 %88, label %bb3.i.i8.i.i, label %_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main.exit.i.i, !prof !44

bb3.i.i8.i.i:                                     ; preds = %bb3.i.i
; call alloc::alloc::handle_alloc_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef 4, i32 noundef 140) #20, !noalias !441
  unreachable

_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main.exit.i.i: ; preds = %bb3.i.i
  %89 = getelementptr inbounds nuw i8, ptr %87, i32 88
  store ptr null, ptr %89, align 4, !noalias !441
  %90 = getelementptr inbounds nuw i8, ptr %87, i32 138
  store ptr %87, ptr %self, align 4, !noalias !441
  %91 = getelementptr inbounds nuw i8, ptr %self, i32 4
  store i32 0, ptr %91, align 4, !noalias !441
  store i16 1, ptr %90, align 2, !noalias !442
  store ptr %key.0, ptr %87, align 4, !noalias !442
  %92 = getelementptr inbounds nuw i8, ptr %87, i32 4
  store i32 %key.1, ptr %92, align 4, !noalias !447
  %self2.i.i.i = getelementptr inbounds nuw i8, ptr %87, i32 92
  store i32 %value, ptr %self2.i.i.i, align 4, !noalias !447
  br label %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit

_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit: ; preds = %_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i, %bb4.i.i.i.i.i.i.prol.loopexit, %bb4.i.i.i.i.i.i, %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.thread.i.i.i, %_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i.i, %_RNCNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB7_11VacantEntryRelE12insert_entry0Cse0lensxwTFW_4main.exit.i.i.i, %_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main.exit.i.i.i.i.i, %_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main.exit.i.i
  %93 = getelementptr inbounds nuw i8, ptr %self, i32 8
  %94 = load i32, ptr %93, align 4, !noalias !441, !noundef !1
  %95 = add i32 %94, 1
  store i32 %95, ptr %93, align 4, !noalias !441
  br label %bb7

bb7:                                              ; preds = %bb4, %_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main.exit
  ret void
}

; Function Attrs: cold nounwind
define dso_local noundef i32 @main() unnamed_addr #3 {
bb28:
  %_21 = alloca [12 x i8], align 4
  %_20 = alloca [12 x i8], align 4
  %_19 = alloca [12 x i8], align 4
  %_18 = alloca [12 x i8], align 4
  %hmap = alloca [32 x i8], align 8
  %btree = alloca [12 x i8], align 4
  %v = alloca [12 x i8], align 4
; call main::monotonic_time_ns
  %t0 = tail call noundef i64 @_RNvCse0lensxwTFW_4main17monotonic_time_ns() #19
  call void @llvm.lifetime.start.p0(ptr nonnull %v)
  store i32 0, ptr %v, align 4
  %0 = getelementptr inbounds nuw i8, ptr %v, i32 4
  store ptr inttoptr (i32 4 to ptr), ptr %0, align 4
  %1 = getelementptr inbounds nuw i8, ptr %v, i32 8
  store i32 0, ptr %1, align 4
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %v) #19
  %_49.1.pre = load i32, ptr %v, align 4, !range !285
  %_50.pre = load ptr, ptr %0, align 4
  store i32 10, ptr %_50.pre, align 4
  store i32 1, ptr %1, align 4
  %_43.1 = icmp eq i32 %_49.1.pre, 1
  br i1 %_43.1, label %bb25.1, label %bb28.1

bb3.i.i.i.i:                                      ; preds = %bb28.4
; call <std::sys::thread_local::no_threads::LazyStorage<core::cell::Cell<(u64, u64)>>>::initialize::<<std::hash::random::RandomState>::new::KEYS::{closure#0}::{closure#0}>
  tail call fastcc void @_RINvMs_NtNtNtCslVYDnSXaCdR_3std3sys12thread_local10no_threadsINtB5_11LazyStorageINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE10initializeNCNCNvNvMNtNtBb_4hash6randomNtB2f_11RandomState3new4KEYS00ECse0lensxwTFW_4main(ptr noalias nofree noundef align 8 dereferenceable_or_null(24) null) #19
  br label %_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main.exit

_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main.exit: ; preds = %bb28.4, %bb3.i.i.i.i
  %_9.i.i.i = load i64, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, align 8, !noalias !448, !noundef !1
  %_10.i.i.i = load i64, ptr getelementptr inbounds nuw (i8, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, i32 8), align 8, !noalias !448, !noundef !1
  %_4.i.i.i = add i64 %_9.i.i.i, 1
  store i64 %_4.i.i.i, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, align 8, !noalias !448
  call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 8 dereferenceable(16) %hmap, ptr noundef nonnull align 8 dereferenceable(16) @0, i32 16, i1 false)
  %_52.sroa.4.0.hmap.sroa_idx = getelementptr inbounds nuw i8, ptr %hmap, i32 16
  store i64 %_9.i.i.i, ptr %_52.sroa.4.0.hmap.sroa_idx, align 8
  %_52.sroa.5.0.hmap.sroa_idx = getelementptr inbounds nuw i8, ptr %hmap, i32 24
  store i64 %_10.i.i.i, ptr %_52.sroa.5.0.hmap.sroa_idx, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %_18)
  call void @llvm.lifetime.start.p0(ptr nonnull %_19)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19, !noalias !455
; call __rustc::__rust_alloc
  %2 = tail call noundef dereferenceable_or_null(20) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 20, i32 noundef range(i32 1, -2147483647) 1) #19, !noalias !455
  %3 = icmp eq ptr %2, null
  br i1 %3, label %bb33, label %bb34, !prof !44

bb33:                                             ; preds = %_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main.exit
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef 1, i32 20) #20
  unreachable

bb34:                                             ; preds = %_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main.exit
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(20) %2, ptr noundef nonnull align 1 dereferenceable(20) @alloc_9ec781e5f4652ef19b80ba44adc0d852, i32 20, i1 false)
  store i32 20, ptr %_19, align 4
  %_54.sroa.4.0._19.sroa_idx = getelementptr inbounds nuw i8, ptr %_19, i32 4
  store ptr %2, ptr %_54.sroa.4.0._19.sroa_idx, align 4
  %_54.sroa.6.0._19.sroa_idx = getelementptr inbounds nuw i8, ptr %_19, i32 8
  store i32 20, ptr %_54.sroa.6.0._19.sroa_idx, align 4
; call <hashbrown::map::HashMap<u32, alloc::string::String, std::hash::random::RandomState>>::insert
  call fastcc void @_RNvMs1_NtCshZb6EhJY62j_9hashbrown3mapINtB5_7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE6insertCse0lensxwTFW_4main(ptr noalias nofree noundef sret([12 x i8]) align 4 captures(none) dereferenceable(12) %_18, ptr noalias nofree noundef align 8 dereferenceable(32) %hmap, i32 noundef 1, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(12) %_19) #19
  call void @llvm.lifetime.end.p0(ptr nonnull %_19)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !458)
  %4 = load i32, ptr %_18, align 4, !range !461, !alias.scope !458, !noundef !1
  %5 = icmp eq i32 %4, -1
  br i1 %5, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit, label %bb2.i21

bb2.i21:                                          ; preds = %bb34
  tail call void @llvm.experimental.noalias.scope.decl(metadata !462)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !465)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !468)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !471)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !474)
  %6 = icmp eq i32 %4, 0
  br i1 %6, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit, label %bb2.i.i.i.i.i.i

bb2.i.i.i.i.i.i:                                  ; preds = %bb2.i21
  %7 = getelementptr inbounds nuw i8, ptr %_18, i32 4
  %_15.i.i.i.i.i.i.i = load ptr, ptr %7, align 4, !alias.scope !477, !noalias !480, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i.i.i, i32 noundef %4, i32 noundef range(i32 1, -2147483647) 1) #19, !noalias !482
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit: ; preds = %bb34, %bb2.i21, %bb2.i.i.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %_18)
  call void @llvm.lifetime.start.p0(ptr nonnull %_20)
  call void @llvm.lifetime.start.p0(ptr nonnull %_21)
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #19, !noalias !483
; call __rustc::__rust_alloc
  %8 = tail call noundef dereferenceable_or_null(16) ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef 16, i32 noundef range(i32 1, -2147483647) 1) #19, !noalias !483
  %9 = icmp eq ptr %8, null
  br i1 %9, label %bb39, label %bb40, !prof !44

bb39:                                             ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef 1, i32 16) #20
  unreachable

bb40:                                             ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit
  tail call void @llvm.memcpy.p0.p0.i32(ptr noundef nonnull align 1 dereferenceable(16) %8, ptr noundef nonnull align 1 dereferenceable(16) @alloc_a2659c5021878aed34626b763eded5ec, i32 16, i1 false)
  store i32 16, ptr %_21, align 4
  %_74.sroa.4.0._21.sroa_idx = getelementptr inbounds nuw i8, ptr %_21, i32 4
  store ptr %8, ptr %_74.sroa.4.0._21.sroa_idx, align 4
  %_74.sroa.6.0._21.sroa_idx = getelementptr inbounds nuw i8, ptr %_21, i32 8
  store i32 16, ptr %_74.sroa.6.0._21.sroa_idx, align 4
; call <hashbrown::map::HashMap<u32, alloc::string::String, std::hash::random::RandomState>>::insert
  call fastcc void @_RNvMs1_NtCshZb6EhJY62j_9hashbrown3mapINtB5_7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE6insertCse0lensxwTFW_4main(ptr noalias nofree noundef sret([12 x i8]) align 4 captures(none) dereferenceable(12) %_20, ptr noalias nofree noundef align 8 dereferenceable(32) %hmap, i32 noundef 2, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(12) %_21) #19
  call void @llvm.lifetime.end.p0(ptr nonnull %_21)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !486)
  %10 = load i32, ptr %_20, align 4, !range !461, !alias.scope !486, !noundef !1
  %11 = icmp eq i32 %10, -1
  br i1 %11, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit28, label %bb2.i25

bb2.i25:                                          ; preds = %bb40
  tail call void @llvm.experimental.noalias.scope.decl(metadata !489)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !492)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !495)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !498)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !501)
  %12 = icmp eq i32 %10, 0
  br i1 %12, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit28, label %bb2.i.i.i.i.i.i26

bb2.i.i.i.i.i.i26:                                ; preds = %bb2.i25
  %13 = getelementptr inbounds nuw i8, ptr %_20, i32 4
  %_15.i.i.i.i.i.i.i27 = load ptr, ptr %13, align 4, !alias.scope !504, !noalias !507, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i.i.i27, i32 noundef %10, i32 noundef range(i32 1, -2147483647) 1) #19, !noalias !509
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit28

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit28: ; preds = %bb40, %bb2.i25, %bb2.i.i.i.i.i.i26
  call void @llvm.lifetime.end.p0(ptr nonnull %_20)
; call <hashbrown::map::HashMap<u32, alloc::string::String, std::hash::random::RandomState>>::get::<u32>
  %14 = call fastcc noundef align 4 dereferenceable_or_null(12) ptr @_RINvMs1_NtCshZb6EhJY62j_9hashbrown3mapINtB6_7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE3getmECse0lensxwTFW_4main(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(32) %hmap, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(4) @alloc_66e0d902dc5512250b9d4edb026cbbeb) #19
  %.not = icmp eq ptr %14, null
  br i1 %.not, label %bb14, label %bb12

bb12:                                             ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit28
  %15 = getelementptr inbounds nuw i8, ptr %14, i32 4
  %_99 = load ptr, ptr %15, align 4, !nonnull !1, !noundef !1
  %16 = getelementptr inbounds nuw i8, ptr %14, i32 8
  %_98 = load i32, ptr %16, align 4, !noundef !1
; call main::write_stdout
  %_2.i = tail call noundef i32 @_RNvCse0lensxwTFW_4main12write_stdout(ptr noundef nonnull readonly %_99, i32 noundef %_98) #19
; call main::write_stdout
  %_6.i = tail call noundef i32 @_RNvCse0lensxwTFW_4main12write_stdout(ptr noundef nonnull @alloc_49a1e817e911805af64bbc7efb390101, i32 noundef 1) #19
  br label %bb14

bb14:                                             ; preds = %bb12, %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit28
; call <hashbrown::map::HashMap<u32, alloc::string::String, std::hash::random::RandomState>>::get::<u32>
  %17 = call fastcc noundef align 4 dereferenceable_or_null(12) ptr @_RINvMs1_NtCshZb6EhJY62j_9hashbrown3mapINtB6_7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE3getmECse0lensxwTFW_4main(ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(32) %hmap, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(4) @alloc_2e38410fced2c310c68bdf2d45d0c3bd) #19
  %.not18 = icmp eq ptr %17, null
  br i1 %.not18, label %bb8.i.preheader, label %bb15

bb15:                                             ; preds = %bb14
  %18 = getelementptr inbounds nuw i8, ptr %17, i32 4
  %_105 = load ptr, ptr %18, align 4, !nonnull !1, !noundef !1
  %19 = getelementptr inbounds nuw i8, ptr %17, i32 8
  %_104 = load i32, ptr %19, align 4, !noundef !1
; call main::write_stdout
  %_2.i29 = tail call noundef i32 @_RNvCse0lensxwTFW_4main12write_stdout(ptr noundef nonnull readonly %_105, i32 noundef %_104) #19
; call main::write_stdout
  %_6.i30 = tail call noundef i32 @_RNvCse0lensxwTFW_4main12write_stdout(ptr noundef nonnull @alloc_49a1e817e911805af64bbc7efb390101, i32 noundef 1) #19
  br label %bb8.i.preheader

bb8.i.preheader:                                  ; preds = %bb14, %bb15
; call main::monotonic_time_ns
  %t1 = tail call noundef i64 @_RNvCse0lensxwTFW_4main17monotonic_time_ns() #19
  %other.i.i = load i32, ptr %_15.i.i.i.i.i, align 4, !alias.scope !510, !noundef !1
  %_40.i.1 = getelementptr inbounds nuw i8, ptr %_15.i.i.i.i.i, i32 4
  %other.i.i.1 = load i32, ptr %_40.i.1, align 4, !alias.scope !510, !noundef !1
  %_40.i.2 = getelementptr inbounds nuw i8, ptr %_15.i.i.i.i.i, i32 8
  %other.i.i.2 = load i32, ptr %_40.i.2, align 4, !alias.scope !510, !noundef !1
  %_40.i.3 = getelementptr inbounds nuw i8, ptr %_15.i.i.i.i.i, i32 12
  %other.i.i.3 = load i32, ptr %_40.i.3, align 4, !alias.scope !510, !noundef !1
  %_40.i.4 = getelementptr inbounds nuw i8, ptr %_15.i.i.i.i.i, i32 16
  %other.i.i.4 = load i32, ptr %_40.i.4, align 4, !alias.scope !510, !noundef !1
  %20 = load ptr, ptr %btree, align 4, !noundef !1
  %.not19 = icmp ne ptr %20, null
  %_124 = load i32, ptr %83, align 4
  %_122 = load i32, ptr %84, align 4
  %21 = icmp ne i32 %_122, 0
  %.not104 = select i1 %.not19, i1 %21, i1 false
  br i1 %.not104, label %bb2.i33.preheader, label %bb50

bb2.i33.preheader:                                ; preds = %bb8.i.preheader
  %22 = ptrtoint ptr %20 to i32
  br label %bb2.i33

bb2.i33:                                          ; preds = %bb2.i33.preheader, %bb51
  %bsum.sroa.0.078 = phi i32 [ %_137.0, %bb51 ], [ 0, %bb2.i33.preheader ]
  %_37.sroa.24.077 = phi i32 [ %23, %bb51 ], [ %_122, %bb2.i33.preheader ]
  %_37.sroa.14.076 = phi i32 [ %_37.sroa.14.2113, %bb51 ], [ %_124, %bb2.i33.preheader ]
  %_37.sroa.0.075 = phi i1 [ true, %bb51 ], [ %.not19, %bb2.i33.preheader ]
  %_37.sroa.5.074 = phi ptr [ %_37.sroa.5.2112, %bb51 ], [ null, %bb2.i33.preheader ]
  %_37.sroa.9.073 = phi i32 [ %_37.sroa.9.2111, %bb51 ], [ %22, %bb2.i33.preheader ]
  %23 = add i32 %_37.sroa.24.077, -1
  br i1 %_37.sroa.0.075, label %bb1.i.i, label %bb6.i

bb1.i.i:                                          ; preds = %bb2.i33
  %.not.i.i = icmp eq ptr %_37.sroa.5.074, null
  br i1 %.not.i.i, label %bb2.i.i, label %bb7.i35

bb2.i.i:                                          ; preds = %bb1.i.i
  %24 = inttoptr i32 %_37.sroa.9.073 to ptr
  %25 = icmp eq i32 %_37.sroa.14.076, 0
  br i1 %25, label %bb7.i35, label %bb12.i.i.preheader

bb12.i.i.preheader:                               ; preds = %bb2.i.i
  %xtraiter = and i32 %_37.sroa.14.076, 7
  %lcmp.mod.not = icmp eq i32 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb12.i.i.prol.loopexit, label %bb12.i.i.prol

bb12.i.i.prol:                                    ; preds = %bb12.i.i.preheader, %bb12.i.i.prol
  %self2.sroa.0.09.i.i.prol = phi ptr [ %self2.sroa.0.0.i.i.prol, %bb12.i.i.prol ], [ %24, %bb12.i.i.preheader ]
  %self1.sroa.0.08.i.i.prol = phi i32 [ %26, %bb12.i.i.prol ], [ %_37.sroa.14.076, %bb12.i.i.preheader ]
  %prol.iter = phi i32 [ %prol.iter.next, %bb12.i.i.prol ], [ 0, %bb12.i.i.preheader ]
  %_19.i.i.prol = getelementptr inbounds nuw i8, ptr %self2.sroa.0.09.i.i.prol, i32 140
  %26 = add i32 %self1.sroa.0.08.i.i.prol, -1
  %self2.sroa.0.0.i.i.prol = load ptr, ptr %_19.i.i.prol, align 4, !noalias !513, !nonnull !1, !noundef !1
  %prol.iter.next = add i32 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i32 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %bb12.i.i.prol.loopexit, label %bb12.i.i.prol, !llvm.loop !518

bb12.i.i.prol.loopexit:                           ; preds = %bb12.i.i.prol, %bb12.i.i.preheader
  %self2.sroa.0.0.i.i.lcssa.unr = phi ptr [ poison, %bb12.i.i.preheader ], [ %self2.sroa.0.0.i.i.prol, %bb12.i.i.prol ]
  %self2.sroa.0.09.i.i.unr = phi ptr [ %24, %bb12.i.i.preheader ], [ %self2.sroa.0.0.i.i.prol, %bb12.i.i.prol ]
  %self1.sroa.0.08.i.i.unr = phi i32 [ %_37.sroa.14.076, %bb12.i.i.preheader ], [ %26, %bb12.i.i.prol ]
  %27 = icmp ult i32 %_37.sroa.14.076, 8
  br i1 %27, label %bb7.i35, label %bb12.i.i

bb12.i.i:                                         ; preds = %bb12.i.i.prol.loopexit, %bb12.i.i
  %self2.sroa.0.09.i.i = phi ptr [ %self2.sroa.0.0.i.i.7, %bb12.i.i ], [ %self2.sroa.0.09.i.i.unr, %bb12.i.i.prol.loopexit ]
  %self1.sroa.0.08.i.i = phi i32 [ %28, %bb12.i.i ], [ %self1.sroa.0.08.i.i.unr, %bb12.i.i.prol.loopexit ]
  %_19.i.i = getelementptr inbounds nuw i8, ptr %self2.sroa.0.09.i.i, i32 140
  %self2.sroa.0.0.i.i = load ptr, ptr %_19.i.i, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.1 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i, i32 140
  %self2.sroa.0.0.i.i.1 = load ptr, ptr %_19.i.i.1, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.2 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i.1, i32 140
  %self2.sroa.0.0.i.i.2 = load ptr, ptr %_19.i.i.2, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.3 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i.2, i32 140
  %self2.sroa.0.0.i.i.3 = load ptr, ptr %_19.i.i.3, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.4 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i.3, i32 140
  %self2.sroa.0.0.i.i.4 = load ptr, ptr %_19.i.i.4, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.5 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i.4, i32 140
  %self2.sroa.0.0.i.i.5 = load ptr, ptr %_19.i.i.5, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.6 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i.5, i32 140
  %self2.sroa.0.0.i.i.6 = load ptr, ptr %_19.i.i.6, align 4, !noalias !513, !nonnull !1, !noundef !1
  %_19.i.i.7 = getelementptr inbounds nuw i8, ptr %self2.sroa.0.0.i.i.6, i32 140
  %28 = add i32 %self1.sroa.0.08.i.i, -8
  %self2.sroa.0.0.i.i.7 = load ptr, ptr %_19.i.i.7, align 4, !noalias !513, !nonnull !1, !noundef !1
  %29 = icmp eq i32 %28, 0
  br i1 %29, label %bb7.i35, label %bb12.i.i

bb7.i35:                                          ; preds = %bb12.i.i.prol.loopexit, %bb12.i.i, %bb2.i.i, %bb1.i.i
  %_37.sroa.9.1 = phi i32 [ %_37.sroa.9.073, %bb1.i.i ], [ 0, %bb2.i.i ], [ 0, %bb12.i.i ], [ 0, %bb12.i.i.prol.loopexit ]
  %_37.sroa.5.1 = phi ptr [ %_37.sroa.5.074, %bb1.i.i ], [ %24, %bb2.i.i ], [ %self2.sroa.0.0.i.i.lcssa.unr, %bb12.i.i.prol.loopexit ], [ %self2.sroa.0.0.i.i.7, %bb12.i.i ]
  %_37.sroa.14.1 = phi i32 [ %_37.sroa.14.076, %bb1.i.i ], [ 0, %bb2.i.i ], [ 0, %bb12.i.i ], [ 0, %bb12.i.i.prol.loopexit ]
  %30 = getelementptr inbounds nuw i8, ptr %_37.sroa.5.1, i32 138
  %_24.i.i = load i16, ptr %30, align 2, !noalias !519, !noundef !1
  %len.i.i = zext i16 %_24.i.i to i32
  %_6.i.i = icmp ult i32 %_37.sroa.14.1, %len.i.i
  br i1 %_6.i.i, label %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit, label %bb8.i.i.i.i

bb8.i.i.i.i:                                      ; preds = %bb7.i35, %bb5.i.i.i.i
  %indvar = phi i32 [ %indvar.next, %bb5.i.i.i.i ], [ 0, %bb7.i35 ]
  %edge.sroa.0.022.i.i.i.i = phi ptr [ %32, %bb5.i.i.i.i ], [ %_37.sroa.5.1, %bb7.i35 ]
  %edge.sroa.5.021.i.i.i.i = phi i32 [ %_18.i.i.i.i.i, %bb5.i.i.i.i ], [ %_37.sroa.9.1, %bb7.i35 ]
  %31 = getelementptr inbounds nuw i8, ptr %edge.sroa.0.022.i.i.i.i, i32 88
  %32 = load ptr, ptr %31, align 4, !noalias !522, !noundef !1
  %.not.i.i.i.i.i = icmp eq ptr %32, null
  br i1 %.not.i.i.i.i.i, label %bb4.i.i.i, label %bb5.i.i.i.i

bb5.i.i.i.i:                                      ; preds = %bb8.i.i.i.i
  %_18.i.i.i.i.i = add i32 %edge.sroa.5.021.i.i.i.i, 1
  %33 = getelementptr inbounds nuw i8, ptr %edge.sroa.0.022.i.i.i.i, i32 136
  %_22.i.i.i.i.i = load i16, ptr %33, align 4, !noalias !522
  %34 = getelementptr inbounds nuw i8, ptr %32, i32 138
  %_15.i.i.i.i = load i16, ptr %34, align 2, !noalias !531, !noundef !1
  %_9.i.i.i.i = icmp ult i16 %_22.i.i.i.i.i, %_15.i.i.i.i
  %indvar.next = add i32 %indvar, 1
  br i1 %_9.i.i.i.i, label %bb5.i.i.i, label %bb8.i.i.i.i

bb4.i.i.i:                                        ; preds = %bb8.i.i.i.i
; call core::option::unwrap_failed
  tail call void @_RNvNtCsif6UbKzGJsO_4core6option13unwrap_failed(ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_b9666ed0999289aa45741652a2293693) #20, !noalias !532
  unreachable

bb5.i.i.i:                                        ; preds = %bb5.i.i.i.i
  %_5.sroa.5.sroa.7.0.extract.trunc.i.i.i.i = zext i16 %_22.i.i.i.i.i to i32
  %35 = icmp eq i32 %_18.i.i.i.i.i, 0
  br i1 %35, label %bb2.i.i.i.i, label %bb3.i.i.i.i36

bb2.i.i.i.i:                                      ; preds = %bb5.i.i.i
  %_11.i.i.i.i = add nuw nsw i32 %_5.sroa.5.sroa.7.0.extract.trunc.i.i.i.i, 1
  br label %bb51

bb3.i.i.i.i36:                                    ; preds = %bb5.i.i.i
  %_20.i.i.i.i = icmp ult i16 %_22.i.i.i.i.i, 11
  tail call void @llvm.assume(i1 %_20.i.i.i.i)
  %36 = getelementptr i8, ptr %32, i32 144
  %self9.i.i.i.i = getelementptr [4 x i8], ptr %36, i32 %_5.sroa.5.sroa.7.0.extract.trunc.i.i.i.i
  %37 = add i32 %_37.sroa.9.1, %indvar
  %xtraiter126 = and i32 %_18.i.i.i.i.i, 7
  %lcmp.mod127.not = icmp eq i32 %xtraiter126, 0
  br i1 %lcmp.mod127.not, label %bb6.i.i.i.i.prol.loopexit, label %bb6.i.i.i.i.prol

bb6.i.i.i.i.prol:                                 ; preds = %bb3.i.i.i.i36, %bb6.i.i.i.i.prol
  %node.sroa.0.0.in.i.i.i.i.prol = phi ptr [ %_29.i.i.i.i.prol, %bb6.i.i.i.i.prol ], [ %self9.i.i.i.i, %bb3.i.i.i.i36 ]
  %self1.sroa.0.0.in.i.i.i.i.prol = phi i32 [ %self1.sroa.0.0.i.i.i.i.prol, %bb6.i.i.i.i.prol ], [ %_18.i.i.i.i.i, %bb3.i.i.i.i36 ]
  %prol.iter128 = phi i32 [ %prol.iter128.next, %bb6.i.i.i.i.prol ], [ 0, %bb3.i.i.i.i36 ]
  %self1.sroa.0.0.i.i.i.i.prol = add i32 %self1.sroa.0.0.in.i.i.i.i.prol, -1
  %node.sroa.0.0.i.i.i.i.prol = load ptr, ptr %node.sroa.0.0.in.i.i.i.i.prol, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.prol = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.prol, i32 140
  %prol.iter128.next = add i32 %prol.iter128, 1
  %prol.iter128.cmp.not = icmp eq i32 %prol.iter128.next, %xtraiter126
  br i1 %prol.iter128.cmp.not, label %bb6.i.i.i.i.prol.loopexit, label %bb6.i.i.i.i.prol, !llvm.loop !537

bb6.i.i.i.i.prol.loopexit:                        ; preds = %bb6.i.i.i.i.prol, %bb3.i.i.i.i36
  %node.sroa.0.0.i.i.i.i.lcssa.unr = phi ptr [ poison, %bb3.i.i.i.i36 ], [ %node.sroa.0.0.i.i.i.i.prol, %bb6.i.i.i.i.prol ]
  %node.sroa.0.0.in.i.i.i.i.unr = phi ptr [ %self9.i.i.i.i, %bb3.i.i.i.i36 ], [ %_29.i.i.i.i.prol, %bb6.i.i.i.i.prol ]
  %self1.sroa.0.0.in.i.i.i.i.unr = phi i32 [ %_18.i.i.i.i.i, %bb3.i.i.i.i36 ], [ %self1.sroa.0.0.i.i.i.i.prol, %bb6.i.i.i.i.prol ]
  %38 = icmp ult i32 %37, 7
  br i1 %38, label %bb51, label %bb6.i.i.i.i

bb6.i.i.i.i:                                      ; preds = %bb6.i.i.i.i.prol.loopexit, %bb6.i.i.i.i
  %node.sroa.0.0.in.i.i.i.i = phi ptr [ %_29.i.i.i.i.7, %bb6.i.i.i.i ], [ %node.sroa.0.0.in.i.i.i.i.unr, %bb6.i.i.i.i.prol.loopexit ]
  %self1.sroa.0.0.in.i.i.i.i = phi i32 [ %self1.sroa.0.0.i.i.i.i.7, %bb6.i.i.i.i ], [ %self1.sroa.0.0.in.i.i.i.i.unr, %bb6.i.i.i.i.prol.loopexit ]
  %node.sroa.0.0.i.i.i.i = load ptr, ptr %node.sroa.0.0.in.i.i.i.i, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i, i32 140
  %node.sroa.0.0.i.i.i.i.1 = load ptr, ptr %_29.i.i.i.i, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.1 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.1, i32 140
  %node.sroa.0.0.i.i.i.i.2 = load ptr, ptr %_29.i.i.i.i.1, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.2 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.2, i32 140
  %node.sroa.0.0.i.i.i.i.3 = load ptr, ptr %_29.i.i.i.i.2, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.3 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.3, i32 140
  %node.sroa.0.0.i.i.i.i.4 = load ptr, ptr %_29.i.i.i.i.3, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.4 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.4, i32 140
  %node.sroa.0.0.i.i.i.i.5 = load ptr, ptr %_29.i.i.i.i.4, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.5 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.5, i32 140
  %node.sroa.0.0.i.i.i.i.6 = load ptr, ptr %_29.i.i.i.i.5, align 4, !noalias !533, !nonnull !1, !noundef !1
  %_29.i.i.i.i.6 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.6, i32 140
  %self1.sroa.0.0.i.i.i.i.7 = add i32 %self1.sroa.0.0.in.i.i.i.i, -8
  %node.sroa.0.0.i.i.i.i.7 = load ptr, ptr %_29.i.i.i.i.6, align 4, !noalias !533, !nonnull !1, !noundef !1
  %39 = icmp eq i32 %self1.sroa.0.0.i.i.i.i.7, 0
  %_29.i.i.i.i.7 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i.7, i32 140
  br i1 %39, label %bb51, label %bb6.i.i.i.i

bb6.i:                                            ; preds = %bb2.i33
; call core::option::unwrap_failed
  tail call void @_RNvNtCsif6UbKzGJsO_4core6option13unwrap_failed(ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_b46c5cec89594cb7b39cbc8e7bbec550) #20, !noalias !538
  unreachable

_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit: ; preds = %bb7.i35
  %idx3.i.i = add nuw nsw i32 %_37.sroa.14.1, 1
  br label %bb51

bb51:                                             ; preds = %bb6.i.i.i.i.prol.loopexit, %bb6.i.i.i.i, %bb2.i.i.i.i, %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit
  %idx.sink.i.i115 = phi i32 [ %_37.sroa.14.1, %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit ], [ %_5.sroa.5.sroa.7.0.extract.trunc.i.i.i.i, %bb2.i.i.i.i ], [ %_5.sroa.5.sroa.7.0.extract.trunc.i.i.i.i, %bb6.i.i.i.i ], [ %_5.sroa.5.sroa.7.0.extract.trunc.i.i.i.i, %bb6.i.i.i.i.prol.loopexit ]
  %_23.sink.i.i114 = phi ptr [ %_37.sroa.5.1, %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit ], [ %32, %bb2.i.i.i.i ], [ %32, %bb6.i.i.i.i ], [ %32, %bb6.i.i.i.i.prol.loopexit ]
  %_37.sroa.14.2113 = phi i32 [ %idx3.i.i, %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit ], [ %_11.i.i.i.i, %bb2.i.i.i.i ], [ 0, %bb6.i.i.i.i ], [ 0, %bb6.i.i.i.i.prol.loopexit ]
  %_37.sroa.5.2112 = phi ptr [ %_37.sroa.5.1, %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit ], [ %32, %bb2.i.i.i.i ], [ %node.sroa.0.0.i.i.i.i.lcssa.unr, %bb6.i.i.i.i.prol.loopexit ], [ %node.sroa.0.0.i.i.i.i.7, %bb6.i.i.i.i ]
  %_37.sroa.9.2111 = phi i32 [ %_37.sroa.9.1, %_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main.exit ], [ 0, %bb2.i.i.i.i ], [ 0, %bb6.i.i.i.i ], [ 0, %bb6.i.i.i.i.prol.loopexit ]
  %_9.i.i15.i.i = getelementptr inbounds nuw i8, ptr %_23.sink.i.i114, i32 92
  %self4.i.i16.i.i = getelementptr inbounds nuw [4 x i8], ptr %_9.i.i15.i.i, i32 %idx.sink.i.i115
  %_136 = load i32, ptr %self4.i.i16.i.i, align 4, !noundef !1
  %_137.0 = add i32 %_136, %bsum.sroa.0.078
  %40 = icmp eq i32 %23, 0
  br i1 %40, label %bb50, label %bb2.i33

bb50:                                             ; preds = %bb51, %bb8.i.preheader
  %bsum.sroa.0.0.lcssa = phi i32 [ 0, %bb8.i.preheader ], [ %_137.0, %bb51 ]
  %41 = getelementptr inbounds nuw i8, ptr %hmap, i32 12
  %_41 = load i32, ptr %41, align 4, !noundef !1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !539)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !542)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !545)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !548)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !551)
  %42 = getelementptr inbounds nuw i8, ptr %hmap, i32 4
  %_6.i.i.i.i.i = load i32, ptr %42, align 4, !alias.scope !554, !noundef !1
  %_4.i.i.i.i.i = icmp eq i32 %_6.i.i.i.i.i, 0
  br i1 %_4.i.i.i.i.i, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit, label %bb2.i.i.i.i.i

bb2.i.i.i.i.i:                                    ; preds = %bb50
  tail call void @llvm.experimental.noalias.scope.decl(metadata !555)
  %43 = icmp eq i32 %_41, 0
  br i1 %43, label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i, label %bb2.i.i.i.i.i.i39

bb2.i.i.i.i.i.i39:                                ; preds = %bb2.i.i.i.i.i
  %_17.i.i.i.i.i.i = load ptr, ptr %hmap, align 8, !alias.scope !558, !nonnull !1, !noundef !1
  %_25.i.i.i.i.i.i = load i64, ptr %_17.i.i.i.i.i.i, align 8, !noalias !558, !noundef !1
  %_28.i.i.i.i.i.i = and i64 %_25.i.i.i.i.i.i, -9187201950435737472
  %_27.i.i.i.i.i.i = xor i64 %_28.i.i.i.i.i.i, -9187201950435737472
  %_23.i.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %_17.i.i.i.i.i.i, i32 8
  br label %bb14.i.i.i.i.i.i

bb14.i.i.i.i.i.i:                                 ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i, %bb2.i.i.i.i.i.i39
  %iter.sroa.0.09.i.i.i.i.i.i = phi i64 [ %_27.i.i.i.i.i.i, %bb2.i.i.i.i.i.i39 ], [ %_33.i.i.i.i.i.i.i, %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i ]
  %iter.sroa.5.08.i.i.i.i.i.i = phi ptr [ %_23.i.i.i.i.i.i, %bb2.i.i.i.i.i.i39 ], [ %iter.sroa.5.1.i.i.i.i.i.i, %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i ]
  %iter.sroa.134.07.i.i.i.i.i.i = phi i32 [ %_41, %bb2.i.i.i.i.i.i39 ], [ %49, %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i ]
  %iter.sroa.9.06.i.i.i.i.i.i = phi ptr [ %_17.i.i.i.i.i.i, %bb2.i.i.i.i.i.i39 ], [ %iter.sroa.9.1.i.i.i.i.i.i, %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i ]
  %.not13.i.i.i.i.i.i.i = icmp eq i64 %iter.sroa.0.09.i.i.i.i.i.i, 0
  br i1 %.not13.i.i.i.i.i.i.i, label %bb9.i.i.i.i.i.i.i, label %_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main.exit.i.i.i.i.i.i

bb1.bb8_crit_edge.i.i.i.i.i.i.i:                  ; preds = %bb9.i.i.i.i.i.i.i
  %_49.i.i.i.i.i.i.i = xor i64 %_50.i.i.i.i.i.i.i, -9187201950435737472
  br label %_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main.exit.i.i.i.i.i.i

bb9.i.i.i.i.i.i.i:                                ; preds = %bb14.i.i.i.i.i.i, %bb9.i.i.i.i.i.i.i
  %44 = phi ptr [ %45, %bb9.i.i.i.i.i.i.i ], [ %iter.sroa.9.06.i.i.i.i.i.i, %bb14.i.i.i.i.i.i ]
  %_1614.i.i.i.i.i.i.i = phi ptr [ %_16.i.i.i.i.i.i.i, %bb9.i.i.i.i.i.i.i ], [ %iter.sroa.5.08.i.i.i.i.i.i, %bb14.i.i.i.i.i.i ]
  %self7.i.i.i.i.i.i.i = load i64, ptr %_1614.i.i.i.i.i.i.i, align 8, !noalias !559, !noundef !1
  %_50.i.i.i.i.i.i.i = and i64 %self7.i.i.i.i.i.i.i, -9187201950435737472
  %45 = getelementptr inbounds i8, ptr %44, i32 -128
  %_16.i.i.i.i.i.i.i = getelementptr inbounds nuw i8, ptr %_1614.i.i.i.i.i.i.i, i32 8
  %.not.i.i.i.i.i.i.i = icmp eq i64 %_50.i.i.i.i.i.i.i, -9187201950435737472
  br i1 %.not.i.i.i.i.i.i.i, label %bb9.i.i.i.i.i.i.i, label %bb1.bb8_crit_edge.i.i.i.i.i.i.i

_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main.exit.i.i.i.i.i.i: ; preds = %bb1.bb8_crit_edge.i.i.i.i.i.i.i, %bb14.i.i.i.i.i.i
  %iter.sroa.9.1.i.i.i.i.i.i = phi ptr [ %45, %bb1.bb8_crit_edge.i.i.i.i.i.i.i ], [ %iter.sroa.9.06.i.i.i.i.i.i, %bb14.i.i.i.i.i.i ]
  %iter.sroa.5.1.i.i.i.i.i.i = phi ptr [ %_16.i.i.i.i.i.i.i, %bb1.bb8_crit_edge.i.i.i.i.i.i.i ], [ %iter.sroa.5.08.i.i.i.i.i.i, %bb14.i.i.i.i.i.i ]
  %self3.lcssa.i.i.i.i.i.i.i = phi i64 [ %_49.i.i.i.i.i.i.i, %bb1.bb8_crit_edge.i.i.i.i.i.i.i ], [ %iter.sroa.0.09.i.i.i.i.i.i, %bb14.i.i.i.i.i.i ]
  %46 = add i64 %self3.lcssa.i.i.i.i.i.i.i, -1
  %47 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %self3.lcssa.i.i.i.i.i.i.i, i1 true)
  %_27.i.i.i.i.i.i.i = trunc nuw nsw i64 %47 to i32
  %_2311.i.i.i.i.i.i.i = lshr i32 %_27.i.i.i.i.i.i.i, 3
  %_33.i.i.i.i.i.i.i = and i64 %46, %self3.lcssa.i.i.i.i.i.i.i
  %_45.i.i.i.i.i.i.i = sub nsw i32 0, %_2311.i.i.i.i.i.i.i
  %48 = getelementptr inbounds [16 x i8], ptr %iter.sroa.9.1.i.i.i.i.i.i, i32 %_45.i.i.i.i.i.i.i
  %49 = add i32 %iter.sroa.134.07.i.i.i.i.i.i, -1
  tail call void @llvm.experimental.noalias.scope.decl(metadata !562)
  %50 = getelementptr inbounds i8, ptr %48, i32 -12
  tail call void @llvm.experimental.noalias.scope.decl(metadata !565)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !568)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !571)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !574)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !577)
  %self1.i.i.i.i.i.i.i.i.i.i.i.i.i = load i32, ptr %50, align 4, !range !285, !alias.scope !580, !noalias !583, !noundef !1
  %51 = icmp eq i32 %self1.i.i.i.i.i.i.i.i.i.i.i.i.i, 0
  br i1 %51, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i, label %bb2.i.i.i.i.i.i.i.i.i.i.i.i

bb2.i.i.i.i.i.i.i.i.i.i.i.i:                      ; preds = %_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main.exit.i.i.i.i.i.i
  %52 = getelementptr inbounds i8, ptr %48, i32 -8
  %_15.i.i.i.i.i.i.i.i.i.i.i.i.i = load ptr, ptr %52, align 4, !alias.scope !580, !noalias !583, !nonnull !1, !noundef !1
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i.i.i.i.i.i.i.i.i, i32 noundef %self1.i.i.i.i.i.i.i.i.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 1) #19, !noalias !585
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i: ; preds = %bb2.i.i.i.i.i.i.i.i.i.i.i.i, %_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main.exit.i.i.i.i.i.i
  %53 = icmp eq i32 %49, 0
  br i1 %53, label %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i, label %bb14.i.i.i.i.i.i

_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i: ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i.i, %bb2.i.i.i.i.i
  %_10.i.i.i.i.i = shl i32 %_6.i.i.i.i.i, 4
  %54 = add i32 %_10.i.i.i.i.i, 16
  %rhs5.i.i.i.i.i.i = add i32 %_6.i.i.i.i.i, 9
  %_37.0.i.i.i.i.i.i = add i32 %rhs5.i.i.i.i.i.i, %54
  %_37.1.i.i.i.i.i.i = icmp uge i32 %_37.0.i.i.i.i.i.i, %54
  %_19.i.i.i.i.i.i = icmp ult i32 %_37.0.i.i.i.i.i.i, 2147483641
  tail call void @llvm.assume(i1 %_37.1.i.i.i.i.i.i)
  tail call void @llvm.assume(i1 %_19.i.i.i.i.i.i)
  %55 = icmp eq i32 %_37.0.i.i.i.i.i.i, 0
  br i1 %55, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit, label %bb2.i3.i.i.i.i.i

bb2.i3.i.i.i.i.i:                                 ; preds = %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i
  %self1.i.i.i.i.i = load ptr, ptr %hmap, align 8, !alias.scope !554, !nonnull !1, !noundef !1
  %_18.i.i.i.i.i40 = sub nuw nsw i32 -16, %_10.i.i.i.i.i
  %ptr.i.i.i.i.i = getelementptr inbounds i8, ptr %self1.i.i.i.i.i, i32 %_18.i.i.i.i.i40
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %ptr.i.i.i.i.i, i32 noundef %_37.0.i.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 8) #19, !noalias !554
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit: ; preds = %bb50, %_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit.i.i.i.i.i, %bb2.i3.i.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %hmap)
  br i1 %.not19, label %bb1.i.i42, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main.exit

bb1.i.i42:                                        ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit
  %56 = icmp eq i32 %_124, 0
  br i1 %56, label %bb17.preheader.i.i.i, label %bb10.i.i.i.preheader

bb10.i.i.i.preheader:                             ; preds = %bb1.i.i42
  %xtraiter129 = and i32 %_124, 7
  %lcmp.mod130.not = icmp eq i32 %xtraiter129, 0
  br i1 %lcmp.mod130.not, label %bb10.i.i.i.prol.loopexit, label %bb10.i.i.i.prol

bb10.i.i.i.prol:                                  ; preds = %bb10.i.i.i.preheader, %bb10.i.i.i.prol
  %self3.sroa.0.024.i.i.i.prol = phi ptr [ %57, %bb10.i.i.i.prol ], [ %20, %bb10.i.i.i.preheader ]
  %self2.sroa.0.023.i.i.i.prol = phi i32 [ %58, %bb10.i.i.i.prol ], [ %_124, %bb10.i.i.i.preheader ]
  %prol.iter131 = phi i32 [ %prol.iter131.next, %bb10.i.i.i.prol ], [ 0, %bb10.i.i.i.preheader ]
  %_24.i.i.i.prol = getelementptr inbounds nuw i8, ptr %self3.sroa.0.024.i.i.i.prol, i32 140
  %57 = load ptr, ptr %_24.i.i.i.prol, align 4, !noalias !586, !nonnull !1, !noundef !1
  %58 = add i32 %self2.sroa.0.023.i.i.i.prol, -1
  %prol.iter131.next = add i32 %prol.iter131, 1
  %prol.iter131.cmp.not = icmp eq i32 %prol.iter131.next, %xtraiter129
  br i1 %prol.iter131.cmp.not, label %bb10.i.i.i.prol.loopexit, label %bb10.i.i.i.prol, !llvm.loop !591

bb10.i.i.i.prol.loopexit:                         ; preds = %bb10.i.i.i.prol, %bb10.i.i.i.preheader
  %.lcssa.unr = phi ptr [ poison, %bb10.i.i.i.preheader ], [ %57, %bb10.i.i.i.prol ]
  %self3.sroa.0.024.i.i.i.unr = phi ptr [ %20, %bb10.i.i.i.preheader ], [ %57, %bb10.i.i.i.prol ]
  %self2.sroa.0.023.i.i.i.unr = phi i32 [ %_124, %bb10.i.i.i.preheader ], [ %58, %bb10.i.i.i.prol ]
  %59 = icmp ult i32 %_124, 8
  br i1 %59, label %bb17.preheader.i.i.i, label %bb10.i.i.i

bb17.preheader.i.i.i:                             ; preds = %bb10.i.i.i.prol.loopexit, %bb10.i.i.i, %bb1.i.i42
  %self3.sroa.0.0.lcssa.i.i.i = phi ptr [ %20, %bb1.i.i42 ], [ %.lcssa.unr, %bb10.i.i.i.prol.loopexit ], [ %69, %bb10.i.i.i ]
  %60 = getelementptr inbounds nuw i8, ptr %self3.sroa.0.0.lcssa.i.i.i, i32 88
  %61 = load ptr, ptr %60, align 4, !noalias !592, !noundef !1
  %.not.i.i.i25.i.i.i = icmp eq ptr %61, null
  br i1 %.not.i.i.i25.i.i.i, label %_RINvMss_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB8_4node7NodeRefNtNtB11_6marker5DyingRelNtB1l_14LeafOrInternalE9drop_treeNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i, label %bb6.i.i.i.i43

bb10.i.i.i:                                       ; preds = %bb10.i.i.i.prol.loopexit, %bb10.i.i.i
  %self3.sroa.0.024.i.i.i = phi ptr [ %69, %bb10.i.i.i ], [ %self3.sroa.0.024.i.i.i.unr, %bb10.i.i.i.prol.loopexit ]
  %self2.sroa.0.023.i.i.i = phi i32 [ %70, %bb10.i.i.i ], [ %self2.sroa.0.023.i.i.i.unr, %bb10.i.i.i.prol.loopexit ]
  %_24.i.i.i = getelementptr inbounds nuw i8, ptr %self3.sroa.0.024.i.i.i, i32 140
  %62 = load ptr, ptr %_24.i.i.i, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.1 = getelementptr inbounds nuw i8, ptr %62, i32 140
  %63 = load ptr, ptr %_24.i.i.i.1, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.2 = getelementptr inbounds nuw i8, ptr %63, i32 140
  %64 = load ptr, ptr %_24.i.i.i.2, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.3 = getelementptr inbounds nuw i8, ptr %64, i32 140
  %65 = load ptr, ptr %_24.i.i.i.3, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.4 = getelementptr inbounds nuw i8, ptr %65, i32 140
  %66 = load ptr, ptr %_24.i.i.i.4, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.5 = getelementptr inbounds nuw i8, ptr %66, i32 140
  %67 = load ptr, ptr %_24.i.i.i.5, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.6 = getelementptr inbounds nuw i8, ptr %67, i32 140
  %68 = load ptr, ptr %_24.i.i.i.6, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_24.i.i.i.7 = getelementptr inbounds nuw i8, ptr %68, i32 140
  %69 = load ptr, ptr %_24.i.i.i.7, align 4, !noalias !586, !nonnull !1, !noundef !1
  %70 = add i32 %self2.sroa.0.023.i.i.i, -8
  %71 = icmp eq i32 %70, 0
  br i1 %71, label %bb17.preheader.i.i.i, label %bb10.i.i.i

bb6.i.i.i.i43:                                    ; preds = %bb17.preheader.i.i.i, %bb5.i.i.i44
  %72 = phi ptr [ %79, %bb5.i.i.i44 ], [ %61, %bb17.preheader.i.i.i ]
  %storemerge27.i.i.i = phi i32 [ %_0.sroa.3.0.i.ph.i.i.i, %bb5.i.i.i44 ], [ 0, %bb17.preheader.i.i.i ]
  %guard.sroa.0.026.i.i.i = phi ptr [ %_0.sroa.0.0.i.ph.i.i.i, %bb5.i.i.i44 ], [ %self3.sroa.0.0.lcssa.i.i.i, %bb17.preheader.i.i.i ]
  %_18.i.i.i.i.i.i = add i32 %storemerge27.i.i.i, 1
  %73 = getelementptr inbounds nuw i8, ptr %guard.sroa.0.026.i.i.i, i32 136
  %_22.i.i.i.i.i.i = load i16, ptr %73, align 4, !noalias !592
  %_10.not.i.i.i.i.i = icmp eq i32 %storemerge27.i.i.i, 0
  %..i.i.i.i.i = select i1 %_10.not.i.i.i.i.i, i32 140, i32 188
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %guard.sroa.0.026.i.i.i, i32 noundef %..i.i.i.i.i, i32 noundef 4) #19, !noalias !597
  %74 = getelementptr inbounds nuw i8, ptr %72, i32 138
  %_16.i.i.i.i = load i16, ptr %74, align 2, !noalias !586, !noundef !1
  %_10.i.i.i.i = icmp ult i16 %_22.i.i.i.i.i.i, %_16.i.i.i.i
  br i1 %_10.i.i.i.i, label %bb7.i.i.i.i, label %bb5.i.i.i44

bb7.i.i.i.i:                                      ; preds = %bb6.i.i.i.i43
  %self.sroa.5.sroa.5.0.extract.trunc.i.i.i.i.i = zext nneg i16 %_22.i.i.i.i.i.i to i32
  %_28.i.i.i.i = icmp ult i16 %_22.i.i.i.i.i.i, 11
  tail call void @llvm.assume(i1 %_28.i.i.i.i)
  %75 = getelementptr inbounds nuw i8, ptr %72, i32 144
  %self9.i.i.i.i45 = getelementptr inbounds nuw [4 x i8], ptr %75, i32 %self.sroa.5.sroa.5.0.extract.trunc.i.i.i.i.i
  %xtraiter132 = and i32 %_18.i.i.i.i.i.i, 7
  %lcmp.mod133.not = icmp eq i32 %xtraiter132, 0
  br i1 %lcmp.mod133.not, label %bb11.i.i.i.i.prol.loopexit, label %bb11.i.i.i.i.prol

bb11.i.i.i.i.prol:                                ; preds = %bb7.i.i.i.i, %bb11.i.i.i.i.prol
  %node.sroa.0.0.in.i.i.i.i46.prol = phi ptr [ %_36.i.i.i.i.prol, %bb11.i.i.i.i.prol ], [ %self9.i.i.i.i45, %bb7.i.i.i.i ]
  %self1.sroa.0.0.in.i.i.i.i47.prol = phi i32 [ %self1.sroa.0.0.i.i.i.i48.prol, %bb11.i.i.i.i.prol ], [ %_18.i.i.i.i.i.i, %bb7.i.i.i.i ]
  %prol.iter134 = phi i32 [ %prol.iter134.next, %bb11.i.i.i.i.prol ], [ 0, %bb7.i.i.i.i ]
  %self1.sroa.0.0.i.i.i.i48.prol = add i32 %self1.sroa.0.0.in.i.i.i.i47.prol, -1
  %node.sroa.0.0.i.i.i.i49.prol = load ptr, ptr %node.sroa.0.0.in.i.i.i.i46.prol, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.prol = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.prol, i32 140
  %prol.iter134.next = add i32 %prol.iter134, 1
  %prol.iter134.cmp.not = icmp eq i32 %prol.iter134.next, %xtraiter132
  br i1 %prol.iter134.cmp.not, label %bb11.i.i.i.i.prol.loopexit, label %bb11.i.i.i.i.prol, !llvm.loop !598

bb11.i.i.i.i.prol.loopexit:                       ; preds = %bb11.i.i.i.i.prol, %bb7.i.i.i.i
  %node.sroa.0.0.i.i.i.i49.lcssa.unr = phi ptr [ poison, %bb7.i.i.i.i ], [ %node.sroa.0.0.i.i.i.i49.prol, %bb11.i.i.i.i.prol ]
  %node.sroa.0.0.in.i.i.i.i46.unr = phi ptr [ %self9.i.i.i.i45, %bb7.i.i.i.i ], [ %_36.i.i.i.i.prol, %bb11.i.i.i.i.prol ]
  %self1.sroa.0.0.in.i.i.i.i47.unr = phi i32 [ %_18.i.i.i.i.i.i, %bb7.i.i.i.i ], [ %self1.sroa.0.0.i.i.i.i48.prol, %bb11.i.i.i.i.prol ]
  %76 = icmp ult i32 %storemerge27.i.i.i, 7
  br i1 %76, label %bb5.i.i.i44, label %bb11.i.i.i.i

bb11.i.i.i.i:                                     ; preds = %bb11.i.i.i.i.prol.loopexit, %bb11.i.i.i.i
  %node.sroa.0.0.in.i.i.i.i46 = phi ptr [ %_36.i.i.i.i.7, %bb11.i.i.i.i ], [ %node.sroa.0.0.in.i.i.i.i46.unr, %bb11.i.i.i.i.prol.loopexit ]
  %self1.sroa.0.0.in.i.i.i.i47 = phi i32 [ %self1.sroa.0.0.i.i.i.i48.7, %bb11.i.i.i.i ], [ %self1.sroa.0.0.in.i.i.i.i47.unr, %bb11.i.i.i.i.prol.loopexit ]
  %node.sroa.0.0.i.i.i.i49 = load ptr, ptr %node.sroa.0.0.in.i.i.i.i46, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49, i32 140
  %node.sroa.0.0.i.i.i.i49.1 = load ptr, ptr %_36.i.i.i.i, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.1 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.1, i32 140
  %node.sroa.0.0.i.i.i.i49.2 = load ptr, ptr %_36.i.i.i.i.1, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.2 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.2, i32 140
  %node.sroa.0.0.i.i.i.i49.3 = load ptr, ptr %_36.i.i.i.i.2, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.3 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.3, i32 140
  %node.sroa.0.0.i.i.i.i49.4 = load ptr, ptr %_36.i.i.i.i.3, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.4 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.4, i32 140
  %node.sroa.0.0.i.i.i.i49.5 = load ptr, ptr %_36.i.i.i.i.4, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.5 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.5, i32 140
  %node.sroa.0.0.i.i.i.i49.6 = load ptr, ptr %_36.i.i.i.i.5, align 4, !noalias !586, !nonnull !1, !noundef !1
  %_36.i.i.i.i.6 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.6, i32 140
  %self1.sroa.0.0.i.i.i.i48.7 = add i32 %self1.sroa.0.0.in.i.i.i.i47, -8
  %node.sroa.0.0.i.i.i.i49.7 = load ptr, ptr %_36.i.i.i.i.6, align 4, !noalias !586, !nonnull !1, !noundef !1
  %77 = icmp eq i32 %self1.sroa.0.0.i.i.i.i48.7, 0
  %_36.i.i.i.i.7 = getelementptr inbounds nuw i8, ptr %node.sroa.0.0.i.i.i.i49.7, i32 140
  br i1 %77, label %bb5.i.i.i44, label %bb11.i.i.i.i

bb5.i.i.i44:                                      ; preds = %bb11.i.i.i.i.prol.loopexit, %bb11.i.i.i.i, %bb6.i.i.i.i43
  %_0.sroa.3.0.i.ph.i.i.i = phi i32 [ %_18.i.i.i.i.i.i, %bb6.i.i.i.i43 ], [ 0, %bb11.i.i.i.i ], [ 0, %bb11.i.i.i.i.prol.loopexit ]
  %_0.sroa.0.0.i.ph.i.i.i = phi ptr [ %72, %bb6.i.i.i.i43 ], [ %node.sroa.0.0.i.i.i.i49.lcssa.unr, %bb11.i.i.i.i.prol.loopexit ], [ %node.sroa.0.0.i.i.i.i49.7, %bb11.i.i.i.i ]
  %78 = getelementptr inbounds nuw i8, ptr %_0.sroa.0.0.i.ph.i.i.i, i32 88
  %79 = load ptr, ptr %78, align 4, !noalias !592, !noundef !1
  %.not.i.i.i.i.i.i = icmp eq ptr %79, null
  br i1 %.not.i.i.i.i.i.i, label %bb6.loopexit.i.i.i, label %bb6.i.i.i.i43

bb6.loopexit.i.i.i:                               ; preds = %bb5.i.i.i44
  %80 = icmp eq i32 %_0.sroa.3.0.i.ph.i.i.i, 0
  %81 = select i1 %80, i32 140, i32 188
  br label %_RINvMss_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB8_4node7NodeRefNtNtB11_6marker5DyingRelNtB1l_14LeafOrInternalE9drop_treeNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i

_RINvMss_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB8_4node7NodeRefNtNtB11_6marker5DyingRelNtB1l_14LeafOrInternalE9drop_treeNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i: ; preds = %bb6.loopexit.i.i.i, %bb17.preheader.i.i.i
  %guard.sroa.0.0.lcssa.i.i.i = phi ptr [ %self3.sroa.0.0.lcssa.i.i.i, %bb17.preheader.i.i.i ], [ %_0.sroa.0.0.i.ph.i.i.i, %bb6.loopexit.i.i.i ]
  %storemerge.lcssa.i.i.i = phi i32 [ 140, %bb17.preheader.i.i.i ], [ %81, %bb6.loopexit.i.i.i ]
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %guard.sroa.0.0.lcssa.i.i.i, i32 noundef %storemerge.lcssa.i.i.i, i32 noundef 4) #19, !noalias !597
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main.exit: ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main.exit, %_RINvMss_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB8_4node7NodeRefNtNtB11_6marker5DyingRelNtB1l_14LeafOrInternalE9drop_treeNtNtBc_5alloc6GlobalECse0lensxwTFW_4main.exit.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %btree)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !599)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !602)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !605)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !608)
  %self1.i.i.i.i.i50 = load i32, ptr %v, align 4, !range !285, !alias.scope !611, !noalias !614, !noundef !1
  %82 = icmp eq i32 %self1.i.i.i.i.i50, 0
  br i1 %82, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main.exit, label %bb2.i.i.i.i51

bb2.i.i.i.i51:                                    ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main.exit
  %alloc_size.i.i.i.i.i = shl nuw i32 %self1.i.i.i.i.i50, 2
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i, i32 noundef %alloc_size.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #19, !noalias !616
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main.exit: ; preds = %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main.exit, %bb2.i.i.i.i51
  %_5.0.i.i.1 = add i32 %other.i.i.1, %other.i.i
  %_5.0.i.i.2 = add i32 %other.i.i.2, %_5.0.i.i.1
  %_5.0.i.i.3 = add i32 %other.i.i.3, %_5.0.i.i.2
  %_5.0.i.i.4 = add i32 %other.i.i.4, %_5.0.i.i.3
  %_34.not = icmp sle i64 %t0, %t1
  %. = zext i1 %_34.not to i32
  %_39 = add i32 %_5.0.i.i.4, %.
  %_38 = add i32 %_39, %bsum.sroa.0.0.lcssa
  %_0 = add i32 %_38, %_41
  call void @llvm.lifetime.end.p0(ptr nonnull %v)
  ret i32 %_0

bb25.1:                                           ; preds = %bb28
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %v) #19
  %_50.1.pre = load ptr, ptr %0, align 4
  %_49.2.pre = load i32, ptr %v, align 4, !range !285
  br label %bb28.1

bb28.1:                                           ; preds = %bb25.1, %bb28
  %_49.2 = phi i32 [ %_49.2.pre, %bb25.1 ], [ %_49.1.pre, %bb28 ]
  %_50.1 = phi ptr [ %_50.1.pre, %bb25.1 ], [ %_50.pre, %bb28 ]
  %_47.1 = getelementptr inbounds nuw i8, ptr %_50.1, i32 4
  store i32 20, ptr %_47.1, align 4
  store i32 2, ptr %1, align 4
  %_43.2 = icmp eq i32 %_49.2, 2
  br i1 %_43.2, label %bb25.2, label %bb28.2

bb25.2:                                           ; preds = %bb28.1
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %v) #19
  %_49.3.pre = load i32, ptr %v, align 4, !range !285
  br label %bb28.2

bb28.2:                                           ; preds = %bb25.2, %bb28.1
  %_49.3 = phi i32 [ %_49.3.pre, %bb25.2 ], [ %_49.2, %bb28.1 ]
  %_50.2 = load ptr, ptr %0, align 4, !nonnull !1, !noundef !1
  %_47.2 = getelementptr inbounds nuw i8, ptr %_50.2, i32 8
  store i32 30, ptr %_47.2, align 4
  store i32 3, ptr %1, align 4
  %_43.3 = icmp eq i32 %_49.3, 3
  br i1 %_43.3, label %bb25.3, label %bb28.3

bb25.3:                                           ; preds = %bb28.2
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %v) #19
  %_50.3.pre = load ptr, ptr %0, align 4
  %_49.4.pre = load i32, ptr %v, align 4, !range !285
  br label %bb28.3

bb28.3:                                           ; preds = %bb25.3, %bb28.2
  %_49.4 = phi i32 [ %_49.4.pre, %bb25.3 ], [ %_49.3, %bb28.2 ]
  %_50.3 = phi ptr [ %_50.3.pre, %bb25.3 ], [ %_50.2, %bb28.2 ]
  %_47.3 = getelementptr inbounds nuw i8, ptr %_50.3, i32 12
  store i32 40, ptr %_47.3, align 4
  store i32 4, ptr %1, align 4
  %_43.4 = icmp eq i32 %_49.4, 4
  br i1 %_43.4, label %bb25.4, label %bb28.4

bb25.4:                                           ; preds = %bb28.3
; call <alloc::raw_vec::RawVec<i32>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclE8grow_oneCse0lensxwTFW_4main(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %v) #19
  %_50.4.pre = load ptr, ptr %0, align 4
  br label %bb28.4

bb28.4:                                           ; preds = %bb25.4, %bb28.3
  %_15.i.i.i.i.i = phi ptr [ %_50.4.pre, %bb25.4 ], [ %_50.3, %bb28.3 ]
  %_47.4 = getelementptr inbounds nuw i8, ptr %_15.i.i.i.i.i, i32 16
  store i32 50, ptr %_47.4, align 4
  store i32 5, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %btree)
  store ptr null, ptr %btree, align 4
  %83 = getelementptr inbounds nuw i8, ptr %btree, i32 4
  %84 = getelementptr inbounds nuw i8, ptr %btree, i32 8
  store i32 0, ptr %84, align 4
; call <alloc::collections::btree::map::BTreeMap<&str, i32>>::insert
  call fastcc void @_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE6insertCse0lensxwTFW_4main(ptr noalias nofree noundef align 4 dereferenceable(12) %btree, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_19bb968bf87d97aa8122af4bb473a80f, i32 noundef 5, i32 noundef 10) #19
; call <alloc::collections::btree::map::BTreeMap<&str, i32>>::insert
  call fastcc void @_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE6insertCse0lensxwTFW_4main(ptr noalias nofree noundef align 4 dereferenceable(12) %btree, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_92cb8dbd9048800436c95cf5749d0776, i32 noundef 4, i32 noundef 20) #19
; call <alloc::collections::btree::map::BTreeMap<&str, i32>>::insert
  call fastcc void @_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE6insertCse0lensxwTFW_4main(ptr noalias nofree noundef align 4 dereferenceable(12) %btree, ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) @alloc_216b5aca98fdf70e80bac0db88a04971, i32 noundef 5, i32 noundef 30) #19
  call void @llvm.lifetime.start.p0(ptr nonnull %hmap)
  %_6.i.i.i.i = load i8, ptr getelementptr inbounds nuw (i8, ptr @_RNvNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS023___RUST_STD_INTERNAL_VAL, i32 16), align 1, !range !236, !noalias !617, !noundef !1
  %_4.i.i.i.i = icmp eq i8 %_6.i.i.i.i, 1
  br i1 %_4.i.i.i.i, label %_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main.exit, label %bb3.i.i.i.i, !prof !43
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i32(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i32, i1 immarg) #5

; core::option::unwrap_failed
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtCsif6UbKzGJsO_4core6option13unwrap_failed(ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #6

; core::panicking::panic
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtCsif6UbKzGJsO_4core9panicking5panic(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance), i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #6

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef, i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i32(ptr writeonly captures(none), i8, i32, i1 immarg) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #8

; <hashbrown::raw::Fallibility>::alloc_err
; Function Attrs: nounwind
declare dso_local { i32, i32 } @_RNvMNtCshZb6EhJY62j_9hashbrown3rawNtB2_11Fallibility9alloc_err(i1 noundef zeroext, i32 noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #2

; <hashbrown::raw::Fallibility>::capacity_overflow
; Function Attrs: nounwind
declare dso_local { i32, i32 } @_RNvMNtCshZb6EhJY62j_9hashbrown3rawNtB2_11Fallibility17capacity_overflow(i1 noundef zeroext) unnamed_addr #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #9

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #8

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #9

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i32(ptr writeonly captures(none), ptr readonly captures(none), i32, i1 immarg) #5

; std::sys::random::unsupported::hashmap_random_keys
; Function Attrs: nounwind
declare dso_local void @_RNvNtNtNtCslVYDnSXaCdR_3std3sys6random11unsupported19hashmap_random_keys(ptr dead_on_unwind noalias nofree noundef writable sret([16 x i8]) align 8 captures(none) dereferenceable(16)) unnamed_addr #2

; main::write_stdout
; Function Attrs: nounwind
declare dso_local noundef i32 @_RNvCse0lensxwTFW_4main12write_stdout(ptr noundef, i32 noundef) unnamed_addr #10

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #11

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i32 noundef, i32 allocalign noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #12

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #2

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef, i32 allocalign noundef range(i32 1, -2147483647)) unnamed_addr #13

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef range(i32 0, -2147483647), i32) unnamed_addr #14

; alloc::alloc::handle_alloc_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc5alloc18handle_alloc_error(i32 noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #14

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #15

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @memcmp(ptr captures(none), ptr captures(none), i32) local_unnamed_addr #16

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare range(i8 -1, 2) i8 @llvm.scmp.i8.i32(i32, i32) #9

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #9

; main::monotonic_time_ns
; Function Attrs: nounwind
declare dso_local noundef i64 @_RNvCse0lensxwTFW_4main17monotonic_time_ns() unnamed_addr #17

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #18

attributes #0 = { inlinehint nofree norecurse nosync nounwind memory(read, inaccessiblemem: readwrite, target_mem: none) "target-cpu"="generic" }
attributes #1 = { cold noinline nounwind "target-cpu"="generic" }
attributes #2 = { nounwind "target-cpu"="generic" }
attributes #3 = { cold nounwind "target-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #6 = { cold noinline noreturn nounwind "target-cpu"="generic" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { nounwind "target-cpu"="generic" "wasm-import-module"="std_pal" "wasm-import-name"="write_stdout" }
attributes #11 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #12 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #13 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" }
attributes #14 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" }
attributes #15 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #16 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #17 = { nounwind "target-cpu"="generic" "wasm-import-module"="std_pal" "wasm-import-name"="monotonic_time_ns" }
attributes #18 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #19 = { nounwind }
attributes #20 = { noreturn nounwind }

!llvm.ident = !{!0}

!0 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!1 = !{}
!2 = !{!3}
!3 = distinct !{!3, !4, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: %self"}
!4 = distinct !{!4, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main"}
!5 = !{!6}
!6 = distinct !{!6, !4, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: argument 1"}
!7 = !{!8, !3}
!8 = distinct !{!8, !9, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher: %self"}
!9 = distinct !{!9, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher"}
!10 = !{!11, !6}
!11 = distinct !{!11, !9, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher: %_0"}
!12 = !{!13, !6}
!13 = distinct !{!13, !14, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %self"}
!14 = distinct !{!14, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main"}
!15 = !{!16, !17, !19, !3}
!16 = distinct !{!16, !14, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %state"}
!17 = distinct !{!17, !18, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %self"}
!18 = distinct !{!18, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main"}
!19 = distinct !{!19, !18, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %state"}
!20 = !{!21}
!21 = distinct !{!21, !22, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main: %self"}
!22 = distinct !{!22, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner10find_inner: %self"}
!25 = distinct !{!25, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner10find_inner"}
!26 = !{!24, !21}
!27 = !{!28}
!28 = distinct !{!28, !22, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtB8_3map14equivalent_keymmBR_E0ECse0lensxwTFW_4main: argument 1"}
!29 = !{!24, !21, !28}
!30 = !{!31, !33, !35}
!31 = distinct !{!31, !32, !"_RNvXsm_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB7_9PartialEq2eq: %other"}
!32 = distinct !{!32, !"_RNvXsm_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB7_9PartialEq2eq"}
!33 = distinct !{!33, !34, !"_RNvXCshZb6EhJY62j_9hashbrownmINtB2_10EquivalentmE10equivalentCse0lensxwTFW_4main: %key"}
!34 = distinct !{!34, !"_RNvXCshZb6EhJY62j_9hashbrownmINtB2_10EquivalentmE10equivalentCse0lensxwTFW_4main"}
!35 = distinct !{!35, !36, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map14equivalent_keymmNtNtCs8wZRT1VDkY0_5alloc6string6StringE0Cse0lensxwTFW_4main: %x"}
!36 = distinct !{!36, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map14equivalent_keymmNtNtCs8wZRT1VDkY0_5alloc6string6StringE0Cse0lensxwTFW_4main"}
!37 = !{!38, !39, !40, !41, !24, !21, !28}
!38 = distinct !{!38, !32, !"_RNvXsm_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB7_9PartialEq2eq: %self"}
!39 = distinct !{!39, !34, !"_RNvXCshZb6EhJY62j_9hashbrownmINtB2_10EquivalentmE10equivalentCse0lensxwTFW_4main: %self"}
!40 = distinct !{!40, !36, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map14equivalent_keymmNtNtCs8wZRT1VDkY0_5alloc6string6StringE0Cse0lensxwTFW_4main: %_1"}
!41 = distinct !{!41, !42, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtBa_3map14equivalent_keymmBT_E0E0Cse0lensxwTFW_4main: %_1"}
!42 = distinct !{!42, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE4findNCINvNtBa_3map14equivalent_keymmBT_E0E0Cse0lensxwTFW_4main"}
!43 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!44 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!45 = !{!46}
!46 = distinct !{!46, !47, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main: %self"}
!47 = distinct !{!47, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main"}
!48 = !{!49}
!49 = distinct !{!49, !47, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner20reserve_rehash_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main: %alloc"}
!50 = !{!46, !49}
!51 = !{!52}
!52 = distinct !{!52, !53, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner12resize_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main: %self"}
!53 = distinct !{!53, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner12resize_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main"}
!54 = !{!"branch_weights", !"expected", i32 2146946, i32 2145336702}
!55 = !{!"branch_weights", i32 2002, i32 2000}
!56 = !{!57, !59, !52, !46}
!57 = distinct !{!57, !58, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner17new_uninitializedNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main: %_0"}
!58 = distinct !{!58, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner17new_uninitializedNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main"}
!59 = distinct !{!59, !60, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner22fallible_with_capacityNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main: %_0"}
!60 = distinct !{!60, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner22fallible_with_capacityNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main"}
!61 = !{!59, !52, !46}
!62 = !{!52, !46}
!63 = !{!64, !49}
!64 = distinct !{!64, !53, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner12resize_innerNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalECse0lensxwTFW_4main: %alloc"}
!65 = !{!66, !68}
!66 = distinct !{!66, !67, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher: %self"}
!67 = distinct !{!67, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher"}
!68 = distinct !{!68, !69, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: %self"}
!69 = distinct !{!69, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main"}
!70 = !{!71, !72, !73, !75, !76, !78}
!71 = distinct !{!71, !67, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher: %_0"}
!72 = distinct !{!72, !69, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: argument 1"}
!73 = distinct !{!73, !74, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map11make_hashermNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0Cse0lensxwTFW_4main: %_1"}
!74 = distinct !{!74, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map11make_hashermNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0Cse0lensxwTFW_4main"}
!75 = distinct !{!75, !74, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map11make_hashermNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0Cse0lensxwTFW_4main: %val"}
!76 = distinct !{!76, !77, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtBa_3map11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main: %_1"}
!77 = distinct !{!77, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtBa_3map11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main"}
!78 = distinct !{!78, !77, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtBa_3map11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main: %table"}
!79 = !{!80}
!80 = distinct !{!80, !81, !"_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl: %self"}
!81 = distinct !{!81, !"_RNvMsv_NtCshZb6EhJY62j_9hashbrown3rawNtB5_18FullBucketsIndices9next_impl"}
!82 = !{!75}
!83 = !{!68}
!84 = !{!72}
!85 = !{!86, !72, !75}
!86 = distinct !{!86, !87, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %self"}
!87 = distinct !{!87, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main"}
!88 = !{!89, !90, !92, !68, !73, !76, !78}
!89 = distinct !{!89, !87, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %state"}
!90 = distinct !{!90, !91, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %self"}
!91 = distinct !{!91, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main"}
!92 = distinct !{!92, !91, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %state"}
!93 = !{!94}
!94 = distinct !{!94, !95, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index: %self"}
!95 = distinct !{!95, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index"}
!96 = !{!"branch_weights", i32 1, i32 1999}
!97 = !{!98, !94}
!98 = distinct !{!98, !99, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner16fix_insert_index: %self"}
!99 = distinct !{!99, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner16fix_insert_index"}
!100 = !{!"branch_weights", i32 0, i32 1}
!101 = !{!102}
!102 = distinct !{!102, !103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x"}
!103 = distinct !{!103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main"}
!104 = !{!105}
!105 = distinct !{!105, !103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y"}
!106 = !{!107}
!107 = distinct !{!107, !103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x:It1"}
!108 = !{!109}
!109 = distinct !{!109, !103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y:It1"}
!110 = !{!111}
!111 = distinct !{!111, !103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x:It2"}
!112 = !{!113}
!113 = distinct !{!113, !103, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y:It2"}
!114 = !{!115, !117, !118, !120}
!115 = distinct !{!115, !116, !"_RNCINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB8_13RawTableInner14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0Cse0lensxwTFW_4main: %_1"}
!116 = distinct !{!116, !"_RNCINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB8_13RawTableInner14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0Cse0lensxwTFW_4main"}
!117 = distinct !{!117, !116, !"_RNCINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB8_13RawTableInner14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0Cse0lensxwTFW_4main: %self_"}
!118 = distinct !{!118, !119, !"_RNvXs1_NtCshZb6EhJY62j_9hashbrown10scopeguardINtB5_10ScopeGuardNtNtB7_3raw13RawTableInnerNCINvMsa_B11_BZ_14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0ENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!119 = distinct !{!119, !"_RNvXs1_NtCshZb6EhJY62j_9hashbrown10scopeguardINtB5_10ScopeGuardNtNtB7_3raw13RawTableInnerNCINvMsa_B11_BZ_14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0ENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!120 = distinct !{!120, !121, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCshZb6EhJY62j_9hashbrown10scopeguard10ScopeGuardNtNtBG_3raw13RawTableInnerNCINvMsa_B1u_B1s_14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0EECse0lensxwTFW_4main: %_1"}
!121 = distinct !{!121, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCshZb6EhJY62j_9hashbrown10scopeguard10ScopeGuardNtNtBG_3raw13RawTableInnerNCINvMsa_B1u_B1s_14prepare_resizeNtNtCs8wZRT1VDkY0_5alloc5alloc6GlobalE0EECse0lensxwTFW_4main"}
!122 = !{!123}
!123 = distinct !{!123, !124, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place: %self"}
!124 = distinct !{!124, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner15rehash_in_place"}
!125 = !{!126}
!126 = distinct !{!126, !127, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place: %self"}
!127 = distinct !{!127, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner23prepare_rehash_in_place"}
!128 = !{!126, !123}
!129 = !{!126, !123, !49}
!130 = !{!"branch_weights", !"expected", i32 0, i32 -2147483648}
!131 = !{!123, !49}
!132 = !{!133, !135, !137}
!133 = distinct !{!133, !134, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %self"}
!134 = distinct !{!134, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main"}
!135 = distinct !{!135, !136, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: argument 1"}
!136 = distinct !{!136, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main"}
!137 = distinct !{!137, !138, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map11make_hashermNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0Cse0lensxwTFW_4main: %val"}
!138 = distinct !{!138, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map11make_hashermNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0Cse0lensxwTFW_4main"}
!139 = !{!140, !141, !143, !144, !145, !146, !148, !123, !49}
!140 = distinct !{!140, !134, !"_RINvXs9_NtNtCsif6UbKzGJsO_4core4hash5implsmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %state"}
!141 = distinct !{!141, !142, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %self"}
!142 = distinct !{!142, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main"}
!143 = distinct !{!143, !142, !"_RINvXs3_NtNtCsif6UbKzGJsO_4core4hash5implsRmNtB8_4Hash4hashNtNtNtCslVYDnSXaCdR_3std4hash6random13DefaultHasherECse0lensxwTFW_4main: %state"}
!144 = distinct !{!144, !136, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: %self"}
!145 = distinct !{!145, !138, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map11make_hashermNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0Cse0lensxwTFW_4main: %_1"}
!146 = distinct !{!146, !147, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtBa_3map11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main: %_1"}
!147 = distinct !{!147, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtBa_3map11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main"}
!148 = distinct !{!148, !147, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE14reserve_rehashNCINvNtBa_3map11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main: %table"}
!149 = !{!150, !123, !49}
!150 = distinct !{!150, !151, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index: %self"}
!151 = distinct !{!151, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner17find_insert_index"}
!152 = !{!153, !150, !123, !49}
!153 = distinct !{!153, !154, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner16fix_insert_index: %self"}
!154 = distinct !{!154, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner16fix_insert_index"}
!155 = !{!156}
!156 = distinct !{!156, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x"}
!157 = distinct !{!157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main"}
!158 = !{!159}
!159 = distinct !{!159, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y"}
!160 = !{!159, !123, !49}
!161 = !{!156, !123, !49}
!162 = !{!163}
!163 = distinct !{!163, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x:It1"}
!164 = !{!165}
!165 = distinct !{!165, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y:It1"}
!166 = !{!165, !123, !49}
!167 = !{!163, !123, !49}
!168 = !{!169}
!169 = distinct !{!169, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x:It2"}
!170 = !{!171}
!171 = distinct !{!171, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y:It2"}
!172 = !{!171, !123, !49}
!173 = !{!169, !123, !49}
!174 = !{!175}
!175 = distinct !{!175, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %x:It3"}
!176 = !{!177}
!177 = distinct !{!177, !157, !"_RINvNtCsif6UbKzGJsO_4core3ptr10swap_chunkKj4_ECse0lensxwTFW_4main: %y:It3"}
!178 = !{!177, !123, !49}
!179 = !{!175, !123, !49}
!180 = !{!181}
!181 = distinct !{!181, !182, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main: %self"}
!182 = distinct !{!182, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main"}
!183 = !{!184}
!184 = distinct !{!184, !182, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main: %new_node"}
!185 = !{!186, !184}
!186 = distinct !{!186, !182, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main: %_0"}
!187 = !{!186, !181, !184}
!188 = !{!186, !181}
!189 = !{!"branch_weights", i32 4000000, i32 4001}
!190 = !{!191, !193}
!191 = distinct !{!191, !192, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceReECse0lensxwTFW_4main: %src.0"}
!192 = distinct !{!192, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceReECse0lensxwTFW_4main"}
!193 = distinct !{!193, !192, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceReECse0lensxwTFW_4main: %dst.0"}
!194 = !{!195, !197}
!195 = distinct !{!195, !196, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_slicelECse0lensxwTFW_4main: %src.0"}
!196 = distinct !{!196, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_slicelECse0lensxwTFW_4main"}
!197 = distinct !{!197, !196, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_slicelECse0lensxwTFW_4main: %dst.0"}
!198 = !{!199}
!199 = distinct !{!199, !200, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main: %self"}
!200 = distinct !{!200, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main"}
!201 = !{!202}
!202 = distinct !{!202, !200, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main: %new_node"}
!203 = !{!204, !199, !202}
!204 = distinct !{!204, !200, !"_RNvMsU_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_2KVE15split_leaf_dataCse0lensxwTFW_4main: %_0"}
!205 = !{!204, !202}
!206 = !{!204, !199}
!207 = !{!208, !210}
!208 = distinct !{!208, !209, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceReECse0lensxwTFW_4main: %src.0"}
!209 = distinct !{!209, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceReECse0lensxwTFW_4main"}
!210 = distinct !{!210, !209, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceReECse0lensxwTFW_4main: %dst.0"}
!211 = !{!212, !214}
!212 = distinct !{!212, !213, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_slicelECse0lensxwTFW_4main: %src.0"}
!213 = distinct !{!213, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_slicelECse0lensxwTFW_4main"}
!214 = distinct !{!214, !213, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_slicelECse0lensxwTFW_4main: %dst.0"}
!215 = !{!216}
!216 = distinct !{!216, !217, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main: %src.0"}
!217 = distinct !{!217, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main"}
!218 = !{!219}
!219 = distinct !{!219, !217, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node13move_to_sliceINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main: %dst.0"}
!220 = !{!216, !219}
!221 = !{!222}
!222 = distinct !{!222, !223, !"_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %internal"}
!223 = distinct !{!223, !"_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main"}
!224 = !{!225, !227, !229}
!225 = distinct !{!225, !226, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main: %self"}
!226 = distinct !{!226, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main"}
!227 = distinct !{!227, !228, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range14RangeInclusivejEECse0lensxwTFW_4main: %self"}
!228 = distinct !{!228, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range14RangeInclusivejEECse0lensxwTFW_4main"}
!229 = distinct !{!229, !228, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range14RangeInclusivejEECse0lensxwTFW_4main: %range"}
!230 = !{!225, !227, !229, !222}
!231 = distinct !{!231, !232}
!232 = !{!"llvm.loop.unroll.disable"}
!233 = !{!234}
!234 = distinct !{!234, !235, !"_RNCNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS00Cse0lensxwTFW_4main: %_0"}
!235 = distinct !{!235, !"_RNCNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB8_11RandomState3new4KEYS00Cse0lensxwTFW_4main"}
!236 = !{i8 0, i8 3}
!237 = !{!"branch_weights", i32 2146410, i32 -2146410}
!238 = !{!239, !241}
!239 = distinct !{!239, !240, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher: %self"}
!240 = distinct !{!240, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher"}
!241 = distinct !{!241, !242, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: %self"}
!242 = distinct !{!242, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main"}
!243 = !{!244, !245}
!244 = distinct !{!244, !240, !"_RNvXs_NtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher12build_hasher: %_0"}
!245 = distinct !{!245, !242, !"_RINvYNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateNtNtCsif6UbKzGJsO_4core4hash11BuildHasher8hash_oneRmECse0lensxwTFW_4main: argument 1"}
!246 = !{!247}
!247 = distinct !{!247, !248, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE25find_or_find_insert_indexNCINvNtB8_3map14equivalent_keymmBR_E0NCINvB21_11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main: %self"}
!248 = distinct !{!248, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE25find_or_find_insert_indexNCINvNtB8_3map14equivalent_keymmBR_E0NCINvB21_11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main"}
!249 = !{!250, !247}
!250 = distinct !{!250, !251, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main: %self"}
!251 = distinct !{!251, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main"}
!252 = !{!253, !254, !255}
!253 = distinct !{!253, !251, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE7reserveNCINvNtB8_3map11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main: %hasher"}
!254 = distinct !{!254, !248, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE25find_or_find_insert_indexNCINvNtB8_3map14equivalent_keymmBR_E0NCINvB21_11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main: argument 1"}
!255 = distinct !{!255, !248, !"_RINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB6_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE25find_or_find_insert_indexNCINvNtB8_3map14equivalent_keymmBR_E0NCINvB21_11make_hashermBR_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0ECse0lensxwTFW_4main: %hasher"}
!256 = !{!254}
!257 = !{!258}
!258 = distinct !{!258, !259, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner31find_or_find_insert_index_inner: %self"}
!259 = distinct !{!259, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner31find_or_find_insert_index_inner"}
!260 = !{!258, !247}
!261 = !{!254, !255}
!262 = !{!258, !247, !254, !255}
!263 = !{!264, !266, !268}
!264 = distinct !{!264, !265, !"_RNvXsm_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB7_9PartialEq2eq: %other"}
!265 = distinct !{!265, !"_RNvXsm_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB7_9PartialEq2eq"}
!266 = distinct !{!266, !267, !"_RNvXCshZb6EhJY62j_9hashbrownmINtB2_10EquivalentmE10equivalentCse0lensxwTFW_4main: %key"}
!267 = distinct !{!267, !"_RNvXCshZb6EhJY62j_9hashbrownmINtB2_10EquivalentmE10equivalentCse0lensxwTFW_4main"}
!268 = distinct !{!268, !269, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map14equivalent_keymmNtNtCs8wZRT1VDkY0_5alloc6string6StringE0Cse0lensxwTFW_4main: %x"}
!269 = distinct !{!269, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map14equivalent_keymmNtNtCs8wZRT1VDkY0_5alloc6string6StringE0Cse0lensxwTFW_4main"}
!270 = !{!271, !272, !273, !274, !258, !247, !254, !255}
!271 = distinct !{!271, !265, !"_RNvXsm_NtNtCsif6UbKzGJsO_4core3cmp5implsmNtB7_9PartialEq2eq: %self"}
!272 = distinct !{!272, !267, !"_RNvXCshZb6EhJY62j_9hashbrownmINtB2_10EquivalentmE10equivalentCse0lensxwTFW_4main: %self"}
!273 = distinct !{!273, !269, !"_RNCINvNtCshZb6EhJY62j_9hashbrown3map14equivalent_keymmNtNtCs8wZRT1VDkY0_5alloc6string6StringE0Cse0lensxwTFW_4main: %_1"}
!274 = distinct !{!274, !275, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE25find_or_find_insert_indexNCINvNtBa_3map14equivalent_keymmBT_E0NCINvB23_11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main: %_1"}
!275 = distinct !{!275, !"_RNCINvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB8_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE25find_or_find_insert_indexNCINvNtBa_3map14equivalent_keymmBT_E0NCINvB23_11make_hashermBT_NtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateE0E0Cse0lensxwTFW_4main"}
!276 = !{!277, !258, !247, !254, !255}
!277 = distinct !{!277, !278, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner16fix_insert_index: %self"}
!278 = distinct !{!278, !"_RNvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB5_13RawTableInner16fix_insert_index"}
!279 = !{!280, !282}
!280 = distinct !{!280, !281, !"_RNvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB5_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE22insert_tagged_at_indexCse0lensxwTFW_4main: %self"}
!281 = distinct !{!281, !"_RNvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB5_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE22insert_tagged_at_indexCse0lensxwTFW_4main"}
!282 = distinct !{!282, !281, !"_RNvMs6_NtCshZb6EhJY62j_9hashbrown3rawINtB5_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE22insert_tagged_at_indexCse0lensxwTFW_4main: %value"}
!283 = !{!280}
!284 = !{!282}
!285 = !{i32 0, i32 -2147483648}
!286 = !{!"branch_weights", i32 2000, i32 2002}
!287 = !{!288}
!288 = distinct !{!288, !289, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!289 = distinct !{!289, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!290 = !{!291}
!291 = distinct !{!291, !289, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!292 = !{i32 0, i32 2}
!293 = !{i32 0, i32 -2147483647}
!294 = !{!295}
!295 = distinct !{!295, !296, !"_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE5entryCse0lensxwTFW_4main: %self"}
!296 = distinct !{!296, !"_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE5entryCse0lensxwTFW_4main"}
!297 = !{!298, !299}
!298 = distinct !{!298, !296, !"_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE5entryCse0lensxwTFW_4main: %_0"}
!299 = distinct !{!299, !296, !"_RNvMsi_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_8BTreeMapRelE5entryCse0lensxwTFW_4main: argument 2"}
!300 = !{!301, !303, !304, !306, !298, !295, !299}
!301 = distinct !{!301, !302, !"_RINvMs0_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree6searchINtNtB8_4node7NodeRefNtNtBZ_6marker3MutRelNtB1j_14LeafOrInternalE14find_key_indexB1z_ECse0lensxwTFW_4main: %self"}
!302 = distinct !{!302, !"_RINvMs0_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree6searchINtNtB8_4node7NodeRefNtNtBZ_6marker3MutRelNtB1j_14LeafOrInternalE14find_key_indexB1z_ECse0lensxwTFW_4main"}
!303 = distinct !{!303, !302, !"_RINvMs0_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree6searchINtNtB8_4node7NodeRefNtNtBZ_6marker3MutRelNtB1j_14LeafOrInternalE14find_key_indexB1z_ECse0lensxwTFW_4main: %key"}
!304 = distinct !{!304, !305, !"_RINvMs_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree6searchINtNtB7_4node7NodeRefNtNtBY_6marker3MutRelNtB1i_14LeafOrInternalE11search_treeB1y_ECse0lensxwTFW_4main: %_0"}
!305 = distinct !{!305, !"_RINvMs_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree6searchINtNtB7_4node7NodeRefNtNtBY_6marker3MutRelNtB1i_14LeafOrInternalE11search_treeB1y_ECse0lensxwTFW_4main"}
!306 = distinct !{!306, !305, !"_RINvMs_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree6searchINtNtB7_4node7NodeRefNtNtBY_6marker3MutRelNtB1i_14LeafOrInternalE11search_treeB1y_ECse0lensxwTFW_4main: %key"}
!307 = !{!308}
!308 = distinct !{!308, !309, !"_RNvXs9_NtNtCsif6UbKzGJsO_4core3cmp5implsReNtB7_3Ord3cmpCse0lensxwTFW_4main: %other"}
!309 = distinct !{!309, !"_RNvXs9_NtNtCsif6UbKzGJsO_4core3cmp5implsReNtB7_3Ord3cmpCse0lensxwTFW_4main"}
!310 = !{!311, !301, !303, !304, !306, !298, !295, !299}
!311 = distinct !{!311, !309, !"_RNvXs9_NtNtCsif6UbKzGJsO_4core3cmp5implsReNtB7_3Ord3cmpCse0lensxwTFW_4main: %self"}
!312 = !{!313, !315}
!313 = distinct !{!313, !314, !"_RNvXNtNtCsif6UbKzGJsO_4core3str6traitseNtNtB6_3cmp3Ord3cmp: %self.0"}
!314 = distinct !{!314, !"_RNvXNtNtCsif6UbKzGJsO_4core3str6traitseNtNtB6_3cmp3Ord3cmp"}
!315 = distinct !{!315, !314, !"_RNvXNtNtCsif6UbKzGJsO_4core3str6traitseNtNtB6_3cmp3Ord3cmp: %other.0"}
!316 = !{!311, !308, !301, !303, !304, !306, !298, !295}
!317 = !{!304, !306, !298, !295, !299}
!318 = !{!319, !321, !322, !323, !324, !326, !327}
!319 = distinct !{!319, !320, !"_RINvMsN_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE16insert_recursingNtNtBc_5alloc6GlobalNCNvMs4_NtNtB8_3map5entryINtB2O_11VacantEntryB1D_lE12insert_entry0ECse0lensxwTFW_4main: %_0"}
!320 = distinct !{!320, !"_RINvMsN_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE16insert_recursingNtNtBc_5alloc6GlobalNCNvMs4_NtNtB8_3map5entryINtB2O_11VacantEntryB1D_lE12insert_entry0ECse0lensxwTFW_4main"}
!321 = distinct !{!321, !320, !"_RINvMsN_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE16insert_recursingNtNtBc_5alloc6GlobalNCNvMs4_NtNtB8_3map5entryINtB2O_11VacantEntryB1D_lE12insert_entry0ECse0lensxwTFW_4main: %self"}
!322 = distinct !{!322, !320, !"_RINvMsN_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE16insert_recursingNtNtBc_5alloc6GlobalNCNvMs4_NtNtB8_3map5entryINtB2O_11VacantEntryB1D_lE12insert_entry0ECse0lensxwTFW_4main: %key.0"}
!323 = distinct !{!323, !320, !"_RINvMsN_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE16insert_recursingNtNtBc_5alloc6GlobalNCNvMs4_NtNtB8_3map5entryINtB2O_11VacantEntryB1D_lE12insert_entry0ECse0lensxwTFW_4main: %split_root.0"}
!324 = distinct !{!324, !325, !"_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE12insert_entryCse0lensxwTFW_4main: %_0"}
!325 = distinct !{!325, !"_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE12insert_entryCse0lensxwTFW_4main"}
!326 = distinct !{!326, !325, !"_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE12insert_entryCse0lensxwTFW_4main: %self"}
!327 = distinct !{!327, !328, !"_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main: %self"}
!328 = distinct !{!328, !"_RNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB5_11VacantEntryRelE6insertCse0lensxwTFW_4main"}
!329 = !{!330}
!330 = distinct !{!330, !331, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %slice.0"}
!331 = distinct !{!331, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main"}
!332 = !{!333, !334, !336, !337, !338, !340, !341, !319, !321, !323, !324, !326, !327}
!333 = distinct !{!333, !331, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %val.0"}
!334 = distinct !{!334, !335, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %_0"}
!335 = distinct !{!335, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main"}
!336 = distinct !{!336, !335, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %self"}
!337 = distinct !{!337, !335, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %key.0"}
!338 = distinct !{!338, !339, !"_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %_0"}
!339 = distinct !{!339, !"_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main"}
!340 = distinct !{!340, !339, !"_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %self"}
!341 = distinct !{!341, !339, !"_RINvMsK_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_4LeafENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %key.0"}
!342 = !{!333, !334, !336, !338, !340, !319, !321, !323, !324, !326, !327}
!343 = !{!344}
!344 = distinct !{!344, !345, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main: %slice.0"}
!345 = distinct !{!345, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main"}
!346 = !{!334, !336, !338, !340, !319, !321, !323, !324, !326, !327}
!347 = !{!338, !340, !341, !319, !321, !322, !323, !324, !326, !327}
!348 = !{!338, !340, !341, !319, !321, !323, !324, !326, !327}
!349 = !{!350, !352, !353, !338, !340, !341, !319, !321, !323, !324, !326, !327}
!350 = distinct !{!350, !351, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %_0"}
!351 = distinct !{!351, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main"}
!352 = distinct !{!352, !351, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %self"}
!353 = distinct !{!353, !351, !"_RNvMsJ_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_4LeafENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %key.0"}
!354 = !{!355}
!355 = distinct !{!355, !356, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %slice.0"}
!356 = distinct !{!356, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main"}
!357 = !{!358, !350, !352, !353, !338, !340, !341, !319, !321, !323, !324, !326, !327}
!358 = distinct !{!358, !356, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %val.0"}
!359 = !{!358, !350, !352, !338, !340, !319, !321, !323, !324, !326, !327}
!360 = !{!361}
!361 = distinct !{!361, !362, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main: %slice.0"}
!362 = distinct !{!362, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main"}
!363 = !{!350, !352, !338, !340, !319, !321, !323, !324, !326, !327}
!364 = !{!340, !341, !319, !321, !322, !323, !324, !326, !327}
!365 = !{!366, !319, !321, !323, !324, !326, !327}
!366 = distinct !{!366, !367, !"_RNvMse_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_14LeafOrInternalE6ascendCse0lensxwTFW_4main: %_0"}
!367 = distinct !{!367, !"_RNvMse_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_14LeafOrInternalE6ascendCse0lensxwTFW_4main"}
!368 = !{!369, !371, !319, !321, !323, !324, !326, !327}
!369 = distinct !{!369, !370, !"_RNCNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB7_11VacantEntryRelE12insert_entry0Cse0lensxwTFW_4main: %_1.0"}
!370 = distinct !{!370, !"_RNCNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB7_11VacantEntryRelE12insert_entry0Cse0lensxwTFW_4main"}
!371 = distinct !{!371, !370, !"_RNCNvMs4_NtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map5entryINtB7_11VacantEntryRelE12insert_entry0Cse0lensxwTFW_4main: %ins"}
!372 = !{!373, !375, !377, !378, !369, !371, !319, !321, !323, !324, !326, !327}
!373 = distinct !{!373, !374, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main: %self"}
!374 = distinct !{!374, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main"}
!375 = distinct !{!375, !376, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range14RangeInclusivejEECse0lensxwTFW_4main: %self"}
!376 = distinct !{!376, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range14RangeInclusivejEECse0lensxwTFW_4main"}
!377 = distinct !{!377, !376, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range14RangeInclusivejEECse0lensxwTFW_4main: %range"}
!378 = distinct !{!378, !379, !"_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %internal"}
!379 = distinct !{!379, !"_RINvMs9_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5OwnedRelNtB1a_8InternalE17from_new_internalNtNtBc_5alloc6GlobalECse0lensxwTFW_4main"}
!380 = !{!373, !375, !377, !369, !371, !319, !321, !323, !324, !326, !327}
!381 = !{!382, !384, !369, !371, !319, !321, !323, !324, !326, !327}
!382 = distinct !{!382, !383, !"_RNvMsv_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_8InternalE4pushCse0lensxwTFW_4main: %self"}
!383 = distinct !{!383, !"_RNvMsv_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_8InternalE4pushCse0lensxwTFW_4main"}
!384 = distinct !{!384, !383, !"_RNvMsv_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_8InternalE4pushCse0lensxwTFW_4main: %key.0"}
!385 = !{!382, !369, !371, !319, !321, !323, !324, !326, !327}
!386 = !{!387, !382, !384, !369, !371, !319, !321, !323, !324, !326, !327}
!387 = distinct !{!387, !388, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main: %self"}
!388 = distinct !{!388, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main"}
!389 = !{!390, !392, !393, !319, !321, !323, !324, !326, !327}
!390 = distinct !{!390, !391, !"_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %_0"}
!391 = distinct !{!391, !"_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main"}
!392 = distinct !{!392, !391, !"_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %self"}
!393 = distinct !{!393, !391, !"_RINvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_6HandleINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1n_8InternalENtB1n_4EdgeE6insertNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %key.0"}
!394 = !{!395}
!395 = distinct !{!395, !396, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %slice.0"}
!396 = distinct !{!396, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main"}
!397 = !{!398, !399, !401, !390, !392, !393, !319, !321, !323, !324, !326, !327}
!398 = distinct !{!398, !396, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %val.0"}
!399 = distinct !{!399, !400, !"_RNvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %self"}
!400 = distinct !{!400, !"_RNvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main"}
!401 = distinct !{!401, !400, !"_RNvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %key.0"}
!402 = !{!398, !399, !390, !392, !319, !321, !323, !324, !326, !327}
!403 = !{!404}
!404 = distinct !{!404, !405, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main: %slice.0"}
!405 = distinct !{!405, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main"}
!406 = !{!399, !390, !392, !319, !321, !323, !324, !326, !327}
!407 = !{!408}
!408 = distinct !{!408, !409, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main: %slice.0"}
!409 = distinct !{!409, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main"}
!410 = !{!411, !413, !399, !390, !392, !319, !321, !323, !324, !326, !327}
!411 = distinct !{!411, !412, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main: %self"}
!412 = distinct !{!412, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main"}
!413 = distinct !{!413, !414, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range5RangejEECse0lensxwTFW_4main: %self"}
!414 = distinct !{!414, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range5RangejEECse0lensxwTFW_4main"}
!415 = distinct !{!415, !232}
!416 = !{!390, !392, !393, !319, !321, !322, !323, !324, !326, !327}
!417 = !{!418, !420, !390, !392, !393, !319, !321, !323, !324, !326, !327}
!418 = distinct !{!418, !419, !"_RNvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %self"}
!419 = distinct !{!419, !"_RNvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main"}
!420 = distinct !{!420, !419, !"_RNvMsM_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE10insert_fitCse0lensxwTFW_4main: %key.0"}
!421 = !{!422}
!422 = distinct !{!422, !423, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %slice.0"}
!423 = distinct !{!423, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main"}
!424 = !{!425, !418, !420, !390, !392, !393, !319, !321, !323, !324, !326, !327}
!425 = distinct !{!425, !423, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertReECse0lensxwTFW_4main: %val.0"}
!426 = !{!425, !418, !390, !392, !319, !321, !323, !324, !326, !327}
!427 = !{!428}
!428 = distinct !{!428, !429, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main: %slice.0"}
!429 = distinct !{!429, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertlECse0lensxwTFW_4main"}
!430 = !{!418, !390, !392, !319, !321, !323, !324, !326, !327}
!431 = !{!432}
!432 = distinct !{!432, !433, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main: %slice.0"}
!433 = distinct !{!433, !"_RINvNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4node12slice_insertINtNtNtCsif6UbKzGJsO_4core3ptr8non_null7NonNullINtB2_8LeafNodeRelEEECse0lensxwTFW_4main"}
!434 = !{!435, !437, !418, !390, !392, !319, !321, !323, !324, !326, !327}
!435 = distinct !{!435, !436, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main: %self"}
!436 = distinct !{!436, !"_RNvMsL_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_6HandleINtB5_7NodeRefNtNtB5_6marker3MutRelNtB1m_8InternalENtB1m_4EdgeE19correct_parent_linkCse0lensxwTFW_4main"}
!437 = distinct !{!437, !438, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range5RangejEECse0lensxwTFW_4main: %self"}
!438 = distinct !{!438, !"_RINvMsp_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker3MutRelNtB1a_8InternalE30correct_childrens_parent_linksINtNtNtCsif6UbKzGJsO_4core3ops5range5RangejEECse0lensxwTFW_4main"}
!439 = distinct !{!439, !232}
!440 = !{!392, !393, !319, !321, !322, !323, !324, !326, !327}
!441 = !{!324, !326, !327}
!442 = !{!443, !445, !446, !324, !326, !327}
!443 = distinct !{!443, !444, !"_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main: %_0"}
!444 = distinct !{!444, !"_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main"}
!445 = distinct !{!445, !444, !"_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main: %self"}
!446 = distinct !{!446, !444, !"_RNvMsu_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker3MutRelNtB19_4LeafE16push_with_handleCse0lensxwTFW_4main: %key.0"}
!447 = !{!443, !445, !324, !326, !327}
!448 = !{!449, !451, !453}
!449 = distinct !{!449, !450, !"_RNCNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomState3new0Cse0lensxwTFW_4main: %_0"}
!450 = distinct !{!450, !"_RNCNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB4_11RandomState3new0Cse0lensxwTFW_4main"}
!451 = distinct !{!451, !452, !"_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE8try_withNCNvMNtNtBa_4hash6randomNtB1M_11RandomState3new0B25_ECse0lensxwTFW_4main: %_0"}
!452 = distinct !{!452, !"_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE8try_withNCNvMNtNtBa_4hash6randomNtB1M_11RandomState3new0B25_ECse0lensxwTFW_4main"}
!453 = distinct !{!453, !454, !"_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main: %r"}
!454 = distinct !{!454, !"_RINvMs2_NtNtCslVYDnSXaCdR_3std6thread5localINtB6_8LocalKeyINtNtCsif6UbKzGJsO_4core4cell4CellTyyEEE4withNCNvMNtNtBa_4hash6randomNtB1I_11RandomState3new0B21_ECse0lensxwTFW_4main"}
!455 = !{!456}
!456 = distinct !{!456, !457, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main: %_0"}
!457 = distinct !{!457, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main"}
!458 = !{!459}
!459 = distinct !{!459, !460, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main: %_1"}
!460 = distinct !{!460, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main"}
!461 = !{i32 -1, i32 -2147483648}
!462 = !{!463}
!463 = distinct !{!463, !464, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtNtCs8wZRT1VDkY0_5alloc6string6StringECse0lensxwTFW_4main: %_1"}
!464 = distinct !{!464, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtNtCs8wZRT1VDkY0_5alloc6string6StringECse0lensxwTFW_4main"}
!465 = !{!466}
!466 = distinct !{!466, !467, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!467 = distinct !{!467, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
!468 = !{!469}
!469 = distinct !{!469, !470, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!470 = distinct !{!470, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!471 = !{!472}
!472 = distinct !{!472, !473, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!473 = distinct !{!473, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!474 = !{!475}
!475 = distinct !{!475, !476, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!476 = distinct !{!476, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!477 = !{!478, !475, !472, !469, !466, !463, !459}
!478 = distinct !{!478, !479, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!479 = distinct !{!479, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!480 = !{!481}
!481 = distinct !{!481, !479, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!482 = !{!475, !472, !469, !466, !463, !459}
!483 = !{!484}
!484 = distinct !{!484, !485, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main: %_0"}
!485 = distinct !{!485, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCse0lensxwTFW_4main"}
!486 = !{!487}
!487 = distinct !{!487, !488, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main: %_1"}
!488 = distinct !{!488, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtB4_6option6OptionNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main"}
!489 = !{!490}
!490 = distinct !{!490, !491, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtNtCs8wZRT1VDkY0_5alloc6string6StringECse0lensxwTFW_4main: %_1"}
!491 = distinct !{!491, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtNtCs8wZRT1VDkY0_5alloc6string6StringECse0lensxwTFW_4main"}
!492 = !{!493}
!493 = distinct !{!493, !494, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!494 = distinct !{!494, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
!495 = !{!496}
!496 = distinct !{!496, !497, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!497 = distinct !{!497, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!498 = !{!499}
!499 = distinct !{!499, !500, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!500 = distinct !{!500, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!501 = !{!502}
!502 = distinct !{!502, !503, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!503 = distinct !{!503, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!504 = !{!505, !502, !499, !496, !493, !490, !487}
!505 = distinct !{!505, !506, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!506 = distinct !{!506, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!507 = !{!508}
!508 = distinct !{!508, !506, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!509 = !{!502, !499, !496, !493, !490, !487}
!510 = !{!511}
!511 = distinct !{!511, !512, !"_RNCINvXsc_NtNtNtCsif6UbKzGJsO_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Cse0lensxwTFW_4main: %b"}
!512 = distinct !{!512, !"_RNCINvXsc_NtNtNtCsif6UbKzGJsO_4core4iter6traits5accumlINtB8_3SumRlE3sumINtNtNtBe_5slice4iter4IterlEE0Cse0lensxwTFW_4main"}
!513 = !{!514, !516}
!514 = distinct !{!514, !515, !"_RNvMsc_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtB5_13LazyLeafRangeNtNtNtB7_4node6marker5ImmutRelE10init_frontCse0lensxwTFW_4main: %self"}
!515 = distinct !{!515, !"_RNvMsc_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtB5_13LazyLeafRangeNtNtNtB7_4node6marker5ImmutRelE10init_frontCse0lensxwTFW_4main"}
!516 = distinct !{!516, !517, !"_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main: %self"}
!517 = distinct !{!517, !"_RNvXsk_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB5_4IterRelENtNtNtNtCsif6UbKzGJsO_4core4iter6traits8iterator8Iterator4nextCse0lensxwTFW_4main"}
!518 = distinct !{!518, !232}
!519 = !{!520, !516}
!520 = distinct !{!520, !521, !"_RINvMsm_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB8_4node6HandleINtB11_7NodeRefNtNtB11_6marker5ImmutRelNtB1z_4LeafENtB1z_4EdgeE22perform_next_uncheckedNCNvMsk_B6_BY_14next_unchecked0TRB1S_RlEECse0lensxwTFW_4main: %self"}
!521 = distinct !{!521, !"_RINvMsm_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB8_4node6HandleINtB11_7NodeRefNtNtB11_6marker5ImmutRelNtB1z_4LeafENtB1z_4EdgeE22perform_next_uncheckedNCNvMsk_B6_BY_14next_unchecked0TRB1S_RlEECse0lensxwTFW_4main"}
!522 = !{!523, !525, !527, !528, !530, !520, !516}
!523 = distinct !{!523, !524, !"_RNvMse_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker5ImmutRelNtB19_14LeafOrInternalE6ascendCse0lensxwTFW_4main: %_0"}
!524 = distinct !{!524, !"_RNvMse_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker5ImmutRelNtB19_14LeafOrInternalE6ascendCse0lensxwTFW_4main"}
!525 = distinct !{!525, !526, !"_RNvMsh_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB7_4node6HandleINtB10_7NodeRefNtNtB10_6marker5ImmutRelNtB1y_4LeafENtB1y_4EdgeE7next_kvCse0lensxwTFW_4main: %_0"}
!526 = distinct !{!526, !"_RNvMsh_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB7_4node6HandleINtB10_7NodeRefNtNtB10_6marker5ImmutRelNtB1y_4LeafENtB1y_4EdgeE7next_kvCse0lensxwTFW_4main"}
!527 = distinct !{!527, !526, !"_RNvMsh_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB7_4node6HandleINtB10_7NodeRefNtNtB10_6marker5ImmutRelNtB1y_4LeafENtB1y_4EdgeE7next_kvCse0lensxwTFW_4main: %self"}
!528 = distinct !{!528, !529, !"_RNCINvMsm_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtBa_4node6HandleINtB13_7NodeRefNtNtB13_6marker5ImmutRelNtB1B_4LeafENtB1B_4EdgeE22perform_next_uncheckedNCNvMsk_B8_B10_14next_unchecked0TRB1U_RlEE0Cse0lensxwTFW_4main: %_0"}
!529 = distinct !{!529, !"_RNCINvMsm_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtBa_4node6HandleINtB13_7NodeRefNtNtB13_6marker5ImmutRelNtB1B_4LeafENtB1B_4EdgeE22perform_next_uncheckedNCNvMsk_B8_B10_14next_unchecked0TRB1U_RlEE0Cse0lensxwTFW_4main"}
!530 = distinct !{!530, !529, !"_RNCINvMsm_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtBa_4node6HandleINtB13_7NodeRefNtNtB13_6marker5ImmutRelNtB1B_4LeafENtB1B_4EdgeE22perform_next_uncheckedNCNvMsk_B8_B10_14next_unchecked0TRB1U_RlEE0Cse0lensxwTFW_4main: %leaf_edge"}
!531 = !{!525, !527, !528, !530, !520, !516}
!532 = !{!528, !530, !520, !516}
!533 = !{!534, !536, !528, !530, !520, !516}
!534 = distinct !{!534, !535, !"_RNvMsq_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB7_4node6HandleINtB10_7NodeRefNtNtB10_6marker5ImmutRelNtB1y_14LeafOrInternalENtB1y_2KVE14next_leaf_edgeCse0lensxwTFW_4main: %_0"}
!535 = distinct !{!535, !"_RNvMsq_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB7_4node6HandleINtB10_7NodeRefNtNtB10_6marker5ImmutRelNtB1y_14LeafOrInternalENtB1y_2KVE14next_leaf_edgeCse0lensxwTFW_4main"}
!536 = distinct !{!536, !535, !"_RNvMsq_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree8navigateINtNtB7_4node6HandleINtB10_7NodeRefNtNtB10_6marker5ImmutRelNtB1y_14LeafOrInternalENtB1y_2KVE14next_leaf_edgeCse0lensxwTFW_4main: %self"}
!537 = distinct !{!537, !232}
!538 = !{!516}
!539 = !{!540}
!540 = distinct !{!540, !541, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main: %_1"}
!541 = distinct !{!541, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCslVYDnSXaCdR_3std11collections4hash3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main"}
!542 = !{!543}
!543 = distinct !{!543, !544, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCshZb6EhJY62j_9hashbrown3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateEECse0lensxwTFW_4main: %_1"}
!544 = distinct !{!544, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCshZb6EhJY62j_9hashbrown3map7HashMapmNtNtCs8wZRT1VDkY0_5alloc6string6StringNtNtNtCslVYDnSXaCdR_3std4hash6random11RandomStateEECse0lensxwTFW_4main"}
!545 = !{!546}
!546 = distinct !{!546, !547, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCshZb6EhJY62j_9hashbrown3raw8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEEECse0lensxwTFW_4main: %_1"}
!547 = distinct !{!547, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCshZb6EhJY62j_9hashbrown3raw8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEEECse0lensxwTFW_4main"}
!548 = !{!549}
!549 = distinct !{!549, !550, !"_RNvXsg_NtCshZb6EhJY62j_9hashbrown3rawINtB5_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!550 = distinct !{!550, !"_RNvXsg_NtCshZb6EhJY62j_9hashbrown3rawINtB5_8RawTableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!551 = !{!552}
!552 = distinct !{!552, !553, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner16drop_inner_tableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringENtNtB1i_5alloc6GlobalECse0lensxwTFW_4main: %self"}
!553 = distinct !{!553, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner16drop_inner_tableTmNtNtCs8wZRT1VDkY0_5alloc6string6StringENtNtB1i_5alloc6GlobalECse0lensxwTFW_4main"}
!554 = !{!552, !549, !546, !543, !540}
!555 = !{!556}
!556 = distinct !{!556, !557, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main: %self"}
!557 = distinct !{!557, !"_RINvMsa_NtCshZb6EhJY62j_9hashbrown3rawNtB6_13RawTableInner13drop_elementsTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main"}
!558 = !{!556, !552, !549, !546, !543, !540}
!559 = !{!560, !556, !552, !549, !546, !543, !540}
!560 = distinct !{!560, !561, !"_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main: %self"}
!561 = distinct !{!561, !"_RINvMsi_NtCshZb6EhJY62j_9hashbrown3rawINtB6_12RawIterRangeTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEE9next_implKb0_ECse0lensxwTFW_4main"}
!562 = !{!563}
!563 = distinct !{!563, !564, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main: %_1"}
!564 = distinct !{!564, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueTmNtNtCs8wZRT1VDkY0_5alloc6string6StringEECse0lensxwTFW_4main"}
!565 = !{!566}
!566 = distinct !{!566, !567, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtNtCs8wZRT1VDkY0_5alloc6string6StringECse0lensxwTFW_4main: %_1"}
!567 = distinct !{!567, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueNtNtCs8wZRT1VDkY0_5alloc6string6StringECse0lensxwTFW_4main"}
!568 = !{!569}
!569 = distinct !{!569, !570, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main: %_1"}
!570 = distinct !{!570, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VechEECse0lensxwTFW_4main"}
!571 = !{!572}
!572 = distinct !{!572, !573, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main: %_1"}
!573 = distinct !{!573, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVechEECse0lensxwTFW_4main"}
!574 = !{!575}
!575 = distinct !{!575, !576, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!576 = distinct !{!576, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVechENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!577 = !{!578}
!578 = distinct !{!578, !579, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!579 = distinct !{!579, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!580 = !{!581, !578, !575, !572, !569, !566, !563}
!581 = distinct !{!581, !582, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!582 = distinct !{!582, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!583 = !{!584, !556, !552, !549, !546, !543, !540}
!584 = distinct !{!584, !582, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!585 = !{!578, !575, !572, !569, !566, !563, !556, !552, !549, !546, !543, !540}
!586 = !{!587, !589}
!587 = distinct !{!587, !588, !"_RNvXNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB2_8BTreeMapRelENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!588 = distinct !{!588, !"_RNvXNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3mapINtB2_8BTreeMapRelENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!589 = distinct !{!589, !590, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main: %_1"}
!590 = distinct !{!590, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtNtNtCs8wZRT1VDkY0_5alloc11collections5btree3map8BTreeMapRelEECse0lensxwTFW_4main"}
!591 = distinct !{!591, !232}
!592 = !{!593, !595, !587, !589}
!593 = distinct !{!593, !594, !"_RNvMse_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker5DyingRelNtB19_14LeafOrInternalE6ascendCse0lensxwTFW_4main: %_0"}
!594 = distinct !{!594, !"_RNvMse_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB5_7NodeRefNtNtB5_6marker5DyingRelNtB19_14LeafOrInternalE6ascendCse0lensxwTFW_4main"}
!595 = distinct !{!595, !596, !"_RINvMsh_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5DyingRelNtB1a_14LeafOrInternalE21deallocate_and_ascendNtNtBc_5alloc6GlobalECse0lensxwTFW_4main: %ret"}
!596 = distinct !{!596, !"_RINvMsh_NtNtNtCs8wZRT1VDkY0_5alloc11collections5btree4nodeINtB6_7NodeRefNtNtB6_6marker5DyingRelNtB1a_14LeafOrInternalE21deallocate_and_ascendNtNtBc_5alloc6GlobalECse0lensxwTFW_4main"}
!597 = !{!595, !587, !589}
!598 = distinct !{!598, !232}
!599 = !{!600}
!600 = distinct !{!600, !601, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main: %_1"}
!601 = distinct !{!601, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VeclEECse0lensxwTFW_4main"}
!602 = !{!603}
!603 = distinct !{!603, !604, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVeclEECse0lensxwTFW_4main: %_1"}
!604 = distinct !{!604, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVeclEECse0lensxwTFW_4main"}
!605 = !{!606}
!606 = distinct !{!606, !607, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main: %self"}
!607 = distinct !{!607, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVeclENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCse0lensxwTFW_4main"}
!608 = !{!609}
!609 = distinct !{!609, !610, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main: %self"}
!610 = distinct !{!610, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCse0lensxwTFW_4main"}
!611 = !{!612, !609, !606, !603, !600}
!612 = distinct !{!612, !613, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %self"}
!613 = distinct !{!613, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main"}
!614 = !{!615}
!615 = distinct !{!615, !613, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCse0lensxwTFW_4main: %_0"}
!616 = !{!609, !606, !603, !600}
!617 = !{!618, !620, !451, !453}
!618 = distinct !{!618, !619, !"_RNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB6_11RandomState3new4KEYS0Cse0lensxwTFW_4main: %__rust_std_internal_init"}
!619 = distinct !{!619, !"_RNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB6_11RandomState3new4KEYS0Cse0lensxwTFW_4main"}
!620 = distinct !{!620, !621, !"_RNvYNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB9_11RandomState3new4KEYS0INtNtNtCsif6UbKzGJsO_4core3ops8function6FnOnceTINtNtB1g_6option6OptionQIB1V_INtNtB1g_4cell4CellTyyEEEEEE9call_onceCse0lensxwTFW_4main: argument 0"}
!621 = distinct !{!621, !"_RNvYNCNvNvMNtNtCslVYDnSXaCdR_3std4hash6randomNtB9_11RandomState3new4KEYS0INtNtNtCsif6UbKzGJsO_4core3ops8function6FnOnceTINtNtB1g_6option6OptionQIB1V_INtNtB1g_4cell4CellTyyEEEEEE9call_onceCse0lensxwTFW_4main"}
