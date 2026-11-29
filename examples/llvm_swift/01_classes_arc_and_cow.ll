; ModuleID = 'examples/llvm_swift/01_classes_arc_and_cow.ll'
source_filename = "examples/llvm_swift/01_classes_arc_and_cow.ll"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-none-wasm"

%TSi = type <{ i64 }>
%Ts23_ContiguousArrayStorageCys5Int32VG_tailelems0 = type <{ %swift.refcounted, %Ts10_ArrayBodyV, %Ts5Int32V, %Ts5Int32V, %Ts5Int32V }>
%swift.refcounted = type { ptr, i64 }
%Ts10_ArrayBodyV = type <{ %TSo22_SwiftArrayBodyStorageV }>
%TSo22_SwiftArrayBodyStorageV = type <{ %TSi, %TSu }>
%TSu = type <{ i64 }>
%Ts5Int32V = type <{ i32 }>
%TSvSg = type <{ [8 x i8] }>

$"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5022$e4main11runWorkloads5D11VyFA2DXEfU_ADTf1nc_n" = comdat any

$"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5022$e4main11runWorkloads5D12VyFA2DXEfU0_Tf1nc_n" = comdat any

$"$es20__StaticArrayStorageCN" = comdat any

@"$es23_swiftEmptyArrayStorageSi_S3itvp" = global <{ %TSi, %TSi, %TSi, %TSi }> <{ %TSi zeroinitializer, %TSi <{ i64 -1 }>, %TSi zeroinitializer, %TSi <{ i64 1 }> }>, align 8
@"$es20__StaticArrayStorageCN" = linkonce_odr hidden global ptr null, comdat, align 8
@"$e4main11runWorkloads5Int32VyFTv_r" = internal constant %Ts23_ContiguousArrayStorageCys5Int32VG_tailelems0 <{ %swift.refcounted { ptr @"$es20__StaticArrayStorageCN", i64 -1 }, %Ts10_ArrayBodyV <{ %TSo22_SwiftArrayBodyStorageV <{ %TSi <{ i64 3 }>, %TSu <{ i64 6 }> }> }>, %Ts5Int32V <{ i32 10 }>, %Ts5Int32V <{ i32 20 }>, %Ts5Int32V <{ i32 30 }> }>, align 8
@.str.10.res.deinit = private unnamed_addr constant [11 x i8] c"res.deinit\00"
@.str.8.res.init = private unnamed_addr constant [9 x i8] c"res.init\00"
@.str.6.cow.a0 = private unnamed_addr constant [7 x i8] c"cow.a0\00"
@.str.9.cow.a_len = private unnamed_addr constant [10 x i8] c"cow.a_len\00"
@.str.6.cow.b0 = private unnamed_addr constant [7 x i8] c"cow.b0\00"
@.str.9.cow.b_len = private unnamed_addr constant [10 x i8] c"cow.b_len\00"
@.str.12.gen.mapped_a = private unnamed_addr constant [13 x i8] c"gen.mapped_a\00"
@.str.12.gen.mapped_b = private unnamed_addr constant [13 x i8] c"gen.mapped_b\00"
@.str.17.throws.unexpected = private unnamed_addr constant [18 x i8] c"throws.unexpected\00"
@.str.10.throws.neg = private unnamed_addr constant [11 x i8] c"throws.neg\00"
@.str.11.throws.div0 = private unnamed_addr constant [12 x i8] c"throws.div0\00"
@.str.9.throws.ok = private unnamed_addr constant [10 x i8] c"throws.ok\00"
@.str.10.mem.before = private unnamed_addr constant [11 x i8] c"mem.before\00"
@.str.9.mem.after = private unnamed_addr constant [10 x i8] c"mem.after\00"
@"$e4main8ResourceCN" = local_unnamed_addr global <{ ptr, ptr, ptr, ptr }> <{ ptr null, ptr @"$e4main8ResourceCfD", ptr null, ptr @swift_deletedMethodError }>, align 8
@"$es23_ContiguousArrayStorageCys5Int32VGN" = global <{ ptr, ptr, ptr, ptr, ptr, ptr }> <{ ptr @"$es28__ContiguousArrayStorageBaseCN", ptr @"$es23_ContiguousArrayStorageCfDs5Int32V_Tg5", ptr null, ptr @"$es28__ContiguousArrayStorageBaseCABycfC", ptr @"$es23_ContiguousArrayStorageC16_doNotCallMeBaseAByxGyt_tcfCs5Int32V_Tg5", ptr @"$es23_ContiguousArrayStorageC16canStoreElements13ofDynamicTypeSbypXp_tFs5Int32V_Tg5" }>, align 8
@"$es28__ContiguousArrayStorageBaseCN" = global <{ ptr, ptr, ptr, ptr, ptr, ptr }> <{ ptr @"$es41__SwiftNativeNSArrayWithContiguousStorageCN", ptr @"$es28__ContiguousArrayStorageBaseCfD", ptr null, ptr @"$es28__ContiguousArrayStorageBaseCABycfC", ptr @"$es28__ContiguousArrayStorageBaseC012_doNotCallMeD0AByt_tcfC", ptr @"$es28__ContiguousArrayStorageBaseC16canStoreElements13ofDynamicTypeSbypXp_tF" }>, align 8
@"$es41__SwiftNativeNSArrayWithContiguousStorageCN" = global <{ ptr, ptr, ptr, ptr }> <{ ptr null, ptr @"$es41__SwiftNativeNSArrayWithContiguousStorageCfD", ptr null, ptr @"$es41__SwiftNativeNSArrayWithContiguousStorageCABycfC" }>, align 8
@_swift1_autolink_entries = private constant [0 x i8] zeroinitializer, section ".swift1_autolink_entries", no_sanitize_address, align 8
@llvm.used = appending global [1 x ptr] [ptr @_swift1_autolink_entries], section "llvm.metadata"

@__main_void = hidden alias i32 (), ptr @main

; Function Attrs: noinline nounwind
define swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 %0, i64 %1, i8 %2, i32 %3) local_unnamed_addr #0 {
entry:
  %4 = and i8 %2, 1
  %.not = icmp eq i8 %4, 0
  br i1 %.not, label %5, label %14, !prof !5

5:                                                ; preds = %entry
  %6 = icmp eq i64 %0, 0
  br i1 %6, label %15, label %7, !prof !6

7:                                                ; preds = %5
  %8 = icmp slt i64 %1, 0
  br i1 %8, label %16, label %9, !prof !6

9:                                                ; preds = %7
  %10 = icmp ugt i64 %1, 4294967295
  br i1 %10, label %17, label %11, !prof !6

11:                                               ; preds = %9
  %12 = inttoptr i64 %0 to ptr
  %13 = trunc nuw i64 %1 to i32
  tail call void @trace_i32(ptr nonnull %12, i32 %13, i32 %3)
  ret void

14:                                               ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable

15:                                               ; preds = %5
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable

16:                                               ; preds = %7
  tail call void asm sideeffect "", "n"(i32 2) #12
  tail call void @llvm.trap()
  unreachable

17:                                               ; preds = %9
  tail call void asm sideeffect "", "n"(i32 3) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #1

; Function Attrs: nounwind
declare void @trace_i32(ptr, i32, i32) local_unnamed_addr #2

; Function Attrs: noinline nounwind
define swiftcc void @"$e4main5trMemyys12StaticStringVF"(i64 %0, i64 %1, i8 %2) local_unnamed_addr #0 {
entry:
  %3 = and i8 %2, 1
  %.not = icmp eq i8 %3, 0
  br i1 %.not, label %4, label %13, !prof !5

4:                                                ; preds = %entry
  %5 = icmp eq i64 %0, 0
  br i1 %5, label %14, label %6, !prof !6

6:                                                ; preds = %4
  %7 = icmp slt i64 %1, 0
  br i1 %7, label %15, label %8, !prof !6

8:                                                ; preds = %6
  %9 = icmp ugt i64 %1, 4294967295
  br i1 %9, label %16, label %10, !prof !6

10:                                               ; preds = %8
  %11 = inttoptr i64 %0 to ptr
  %12 = trunc nuw i64 %1 to i32
  tail call void @trace_mem_stats(ptr nonnull %11, i32 %12)
  ret void

13:                                               ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable

14:                                               ; preds = %4
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable

15:                                               ; preds = %6
  tail call void asm sideeffect "", "n"(i32 2) #12
  tail call void @llvm.trap()
  unreachable

16:                                               ; preds = %8
  tail call void asm sideeffect "", "n"(i32 3) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nounwind
declare void @trace_mem_stats(ptr, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc range(i64 0, 1099511627776) i64 @"$e4main10checkedDivys5Int32VAD_ADtAA9CalcErrorOYKF"(i32 %0, i32 %1, ptr nocapture readnone swiftself %2, ptr noalias nocapture swifterror writeonly dereferenceable(8) %3) local_unnamed_addr #3 {
entry:
  %temp-coercion.coerced.sroa.4.sroa.0 = alloca i8, align 4
  %4 = icmp eq i32 %1, 0
  br i1 %4, label %10, label %5

5:                                                ; preds = %entry
  %6 = icmp slt i32 %0, 0
  br i1 %6, label %10, label %7

common.ret:                                       ; preds = %10, %7
  %common.ret.op = phi i64 [ %9, %7 ], [ %temp-coercion.coerced.sroa.0.0.insert.insert, %10 ]
  ret i64 %common.ret.op

7:                                                ; preds = %5
  %8 = sdiv i32 %0, %1
  %9 = zext i32 %8 to i64
  br label %common.ret

10:                                               ; preds = %5, %entry
  %11 = phi i32 [ 0, %entry ], [ %0, %5 ]
  store ptr inttoptr (i64 1 to ptr), ptr %3, align 8
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %temp-coercion.coerced.sroa.4.sroa.0)
  store i1 %4, ptr %temp-coercion.coerced.sroa.4.sroa.0, align 4
  %temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.0. = load i8, ptr %temp-coercion.coerced.sroa.4.sroa.0, align 4
  %temp-coercion.coerced.sroa.4.0.insert.ext = zext i8 %temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.sroa.0.0.temp-coercion.coerced.sroa.4.0. to i64
  %temp-coercion.coerced.sroa.4.0.insert.shift = shl nuw nsw i64 %temp-coercion.coerced.sroa.4.0.insert.ext, 32
  %temp-coercion.coerced.sroa.0.0.insert.ext = zext i32 %11 to i64
  %temp-coercion.coerced.sroa.0.0.insert.insert = or disjoint i64 %temp-coercion.coerced.sroa.4.0.insert.shift, %temp-coercion.coerced.sroa.0.0.insert.ext
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %temp-coercion.coerced.sroa.4.sroa.0)
  br label %common.ret
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #4

; Function Attrs: nounwind
define swiftcc void @"$e4main8ResourceCfD"(ptr nocapture swiftself %0) #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i32, ptr %1, align 8
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.10.res.deinit to i64), i64 10, i8 2, i32 %2)
  %.refcount.i = getelementptr inbounds i8, ptr %0, i64 8
  %3 = load i64, ptr %.refcount.i, align 8
  %4 = icmp sgt i64 %3, -1
  br i1 %4, label %5, label %swift_deallocClassInstance.exit

5:                                                ; preds = %entry
  tail call void @free(ptr nonnull %0) #27
  br label %swift_deallocClassInstance.exit

swift_deallocClassInstance.exit:                  ; preds = %entry, %5
  ret void
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swift_deallocClassInstance(ptr nocapture %0, i64 %1, i64 %2) local_unnamed_addr #5 {
entry:
  %.refcount = getelementptr inbounds i8, ptr %0, i64 8
  %3 = load i64, ptr %.refcount, align 8
  %4 = icmp sgt i64 %3, -1
  br i1 %4, label %5, label %6

5:                                                ; preds = %entry
  tail call void @free(ptr nonnull %0) #27
  br label %6

6:                                                ; preds = %entry, %5
  ret void
}

; Function Attrs: noinline nounwind
define linkonce_odr hidden swiftcc i32 @"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5022$e4main11runWorkloads5D11VyFA2DXEfU_ADTf1nc_n"(ptr %0, i32 %1) local_unnamed_addr #0 comdat {
entry:
  %2 = getelementptr inbounds i8, ptr %0, i64 16
  %3 = load i64, ptr %2, align 8, !range !7
  %4 = icmp eq i64 %3, 0
  br i1 %4, label %.loopexit, label %5

5:                                                ; preds = %entry
  %6 = getelementptr inbounds i8, ptr %0, i64 32
  br label %8

.loopexit:                                        ; preds = %20, %entry
  %7 = phi i32 [ 0, %entry ], [ %21, %20 ]
  ret i32 %7

8:                                                ; preds = %20, %5
  %9 = phi i32 [ 0, %5 ], [ %21, %20 ]
  %10 = phi i64 [ 0, %5 ], [ %13, %20 ]
  %11 = getelementptr inbounds %Ts5Int32V, ptr %6, i64 %10
  %12 = load i32, ptr %11, align 4
  %13 = add nuw nsw i64 %10, 1
  %14 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %12, i32 %1)
  %15 = extractvalue { i32, i1 } %14, 1
  br i1 %15, label %23, label %16, !prof !6

16:                                               ; preds = %8
  %17 = extractvalue { i32, i1 } %14, 0
  %18 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %9, i32 %17)
  %19 = extractvalue { i32, i1 } %18, 1
  br i1 %19, label %24, label %20, !prof !6

20:                                               ; preds = %16
  %21 = extractvalue { i32, i1 } %18, 0
  %22 = icmp eq i64 %13, %3
  br i1 %22, label %.loopexit, label %8

23:                                               ; preds = %8
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable

24:                                               ; preds = %16
  tail call void asm sideeffect "", "n"(i32 2) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: noinline nounwind
define linkonce_odr hidden swiftcc i32 @"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5022$e4main11runWorkloads5D12VyFA2DXEfU0_Tf1nc_n"(ptr %0) local_unnamed_addr #0 comdat {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i64, ptr %1, align 8, !range !7
  %3 = icmp eq i64 %2, 0
  br i1 %3, label %.loopexit, label %4

4:                                                ; preds = %entry
  %5 = getelementptr inbounds i8, ptr %0, i64 32
  br label %7

.loopexit:                                        ; preds = %19, %entry
  %6 = phi i32 [ 0, %entry ], [ %20, %19 ]
  ret i32 %6

7:                                                ; preds = %19, %4
  %8 = phi i32 [ 0, %4 ], [ %20, %19 ]
  %9 = phi i64 [ 0, %4 ], [ %12, %19 ]
  %10 = getelementptr inbounds %Ts5Int32V, ptr %5, i64 %9
  %11 = load i32, ptr %10, align 4
  %12 = add nuw nsw i64 %9, 1
  %13 = add i32 %11, 1073741824
  %14 = icmp slt i32 %13, 0
  br i1 %14, label %22, label %15, !prof !6

15:                                               ; preds = %7
  %16 = shl nsw i32 %11, 1
  %17 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %8, i32 %16)
  %18 = extractvalue { i32, i1 } %17, 1
  br i1 %18, label %23, label %19, !prof !6

19:                                               ; preds = %15
  %20 = extractvalue { i32, i1 } %17, 0
  %21 = icmp eq i64 %12, %2
  br i1 %21, label %.loopexit, label %7

22:                                               ; preds = %7
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable

23:                                               ; preds = %15
  tail call void asm sideeffect "", "n"(i32 2) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: noinline nounwind
define swiftcc i32 @"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5"(ptr nocapture readonly %0, ptr nocapture readonly %1, ptr %2) local_unnamed_addr #0 {
entry:
  %3 = alloca %Ts5Int32V, align 4
  %4 = getelementptr inbounds i8, ptr %0, i64 16
  %5 = load i64, ptr %4, align 8, !range !7
  %6 = icmp eq i64 %5, 0
  br i1 %6, label %.loopexit, label %7

7:                                                ; preds = %entry
  %8 = getelementptr inbounds i8, ptr %0, i64 32
  br label %9

9:                                                ; preds = %17, %7
  %10 = phi i32 [ 0, %7 ], [ %18, %17 ]
  %11 = phi i64 [ 0, %7 ], [ %19, %17 ]
  %12 = getelementptr inbounds %Ts5Int32V, ptr %8, i64 %11
  %13 = load i32, ptr %12, align 4
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %3)
  store i32 %13, ptr %3, align 4
  %14 = call swiftcc i32 %1(ptr noalias nocapture nonnull dereferenceable(4) %3, ptr swiftself %2) #12
  %15 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %10, i32 %14)
  %16 = extractvalue { i32, i1 } %15, 1
  br i1 %16, label %22, label %17, !prof !6

17:                                               ; preds = %9
  %18 = extractvalue { i32, i1 } %15, 0
  %19 = add nuw nsw i64 %11, 1
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %3)
  %20 = icmp eq i64 %19, %5
  br i1 %20, label %.loopexit, label %9

.loopexit:                                        ; preds = %17, %entry
  %21 = phi i32 [ 0, %entry ], [ %18, %17 ]
  ret i32 %21

22:                                               ; preds = %9
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #6

; Function Attrs: noinline nounwind
define swiftcc i32 @"$e4main11runWorkloads5Int32VyF"() local_unnamed_addr #0 {
  %swifterror = alloca swifterror ptr, align 8
  store ptr null, ptr %swifterror, align 8
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.8.res.init to i64), i64 8, i8 2, i32 1)
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.8.res.init to i64), i64 8, i8 2, i32 2)
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.10.res.deinit to i64), i64 10, i8 2, i32 1)
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.10.res.deinit to i64), i64 10, i8 2, i32 2)
  %1 = tail call swiftcc ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtFs5Int32V_Tg5"(i1 false, i64 4, i1 true, ptr nonnull @"$e4main11runWorkloads5Int32VyFTv_r")
  %2 = getelementptr inbounds i8, ptr %1, i64 16
  %3 = load i64, ptr %2, align 8, !range !7
  %._storage._capacityAndFlags = getelementptr inbounds i8, ptr %1, i64 24
  %4 = load i64, ptr %._storage._capacityAndFlags, align 8
  %5 = lshr i64 %4, 1
  %6 = add nuw nsw i64 %3, 1
  %.not = icmp ugt i64 %5, %3
  br i1 %.not, label %10, label %7, !prof !5

7:                                                ; preds = %0
  %8 = icmp ugt i64 %4, 1
  %9 = tail call swiftcc ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtFs5Int32V_Tg5"(i1 %8, i64 %6, i1 true, ptr nonnull %1)
  br label %10

10:                                               ; preds = %0, %7
  %11 = phi ptr [ %9, %7 ], [ %1, %0 ]
  %12 = getelementptr inbounds i8, ptr %11, i64 16
  store i64 %6, ptr %12, align 8
  %13 = getelementptr inbounds i8, ptr %11, i64 32
  %14 = getelementptr inbounds %Ts5Int32V, ptr %13, i64 %3
  store i32 40, ptr %14, align 4
  store i32 99, ptr %13, align 8
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.6.cow.a0 to i64), i64 6, i8 2, i32 10)
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.9.cow.a_len to i64), i64 9, i8 2, i32 3)
  %15 = load i64, ptr %12, align 8, !range !7
  %.not9 = icmp eq i64 %15, 0
  br i1 %.not9, label %51, label %16, !prof !6

16:                                               ; preds = %10
  %17 = load i32, ptr %13, align 8
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.6.cow.b0 to i64), i64 6, i8 2, i32 %17)
  %18 = load i64, ptr %12, align 8, !range !7
  %19 = icmp ugt i64 %18, 2147483647
  br i1 %19, label %52, label %20, !prof !6

20:                                               ; preds = %16
  %21 = trunc nuw nsw i64 %18 to i32
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.9.cow.b_len to i64), i64 9, i8 2, i32 %21)
  %22 = tail call swiftcc i32 @"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5022$e4main11runWorkloads5D11VyFA2DXEfU_ADTf1nc_n"(ptr nonnull @"$e4main11runWorkloads5Int32VyFTv_r", i32 5)
  %23 = tail call swiftcc i32 @"$e4main9sumMappedys5Int32VSayxG_ADxXEtlFAD_Tg5022$e4main11runWorkloads5D12VyFA2DXEfU0_Tf1nc_n"(ptr nonnull %11)
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.12.gen.mapped_a to i64), i64 12, i8 2, i32 %22)
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.12.gen.mapped_b to i64), i64 12, i8 2, i32 %23)
  %24 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %22, i32 %23)
  %25 = extractvalue { i32, i1 } %24, 1
  br i1 %25, label %53, label %26, !prof !6

26:                                               ; preds = %20
  %27 = extractvalue { i32, i1 } %24, 0
  %28 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %27, i32 350)
  %29 = extractvalue { i32, i1 } %28, 0
  %30 = extractvalue { i32, i1 } %28, 1
  br i1 %30, label %54, label %31, !prof !6

31:                                               ; preds = %26
  %32 = call swiftcc i64 @"$e4main10checkedDivys5Int32VAD_ADtAA9CalcErrorOYKF"(i32 84, i32 2, ptr swiftself poison, ptr noalias nocapture nonnull swifterror dereferenceable(8) %swifterror)
  %33 = load ptr, ptr %swifterror, align 8
  %.not10 = icmp eq ptr %33, null
  br i1 %.not10, label %34, label %typed.error.load

34:                                               ; preds = %31
  %35 = trunc i64 %32 to i32
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.9.throws.ok to i64), i64 9, i8 2, i32 %35)
  %36 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %29, i32 %35)
  %37 = extractvalue { i32, i1 } %36, 0
  %38 = extractvalue { i32, i1 } %36, 1
  br i1 %38, label %56, label %39, !prof !6

39:                                               ; preds = %34, %typed.error.load
  %40 = phi i32 [ %29, %typed.error.load ], [ %37, %34 ]
  %41 = call swiftcc i64 @"$e4main10checkedDivys5Int32VAD_ADtAA9CalcErrorOYKF"(i32 10, i32 0, ptr swiftself poison, ptr noalias nocapture nonnull swifterror dereferenceable(8) %swifterror)
  %temp-coercion.coerced5.sroa.0.0.extract.trunc = trunc i64 %41 to i32
  %42 = load ptr, ptr %swifterror, align 8
  %.not11 = icmp eq ptr %42, null
  br i1 %.not11, label %.sink.split, label %typed.error.load6

.sink.split:                                      ; preds = %39, %50
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr nonnull %11) #27
  br label %43

43:                                               ; preds = %.sink.split, %46
  %44 = phi i32 [ %48, %46 ], [ %40, %.sink.split ]
  ret i32 %44

typed.error.load:                                 ; preds = %31
  store ptr null, ptr %swifterror, align 8
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.17.throws.unexpected to i64), i64 17, i8 2, i32 -1)
  br label %39

typed.error.load6:                                ; preds = %39
  %45 = and i64 %41, 4294967296
  %.not12 = icmp eq i64 %45, 0
  br i1 %.not12, label %50, label %46

46:                                               ; preds = %typed.error.load6
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.11.throws.div0 to i64), i64 11, i8 2, i32 1)
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr nonnull %11) #27
  %47 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %40, i32 1)
  %48 = extractvalue { i32, i1 } %47, 0
  %49 = extractvalue { i32, i1 } %47, 1
  br i1 %49, label %55, label %43, !prof !6

50:                                               ; preds = %typed.error.load6
  tail call swiftcc void @"$e4main5trI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.10.throws.neg to i64), i64 10, i8 2, i32 %temp-coercion.coerced5.sroa.0.0.extract.trunc)
  br label %.sink.split

51:                                               ; preds = %10
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable

52:                                               ; preds = %16
  tail call void asm sideeffect "", "n"(i32 3) #12
  tail call void @llvm.trap()
  unreachable

53:                                               ; preds = %20
  tail call void asm sideeffect "", "n"(i32 4) #12
  tail call void @llvm.trap()
  unreachable

54:                                               ; preds = %26
  tail call void asm sideeffect "", "n"(i32 5) #12
  tail call void @llvm.trap()
  unreachable

55:                                               ; preds = %46
  tail call void asm sideeffect "", "n"(i32 6) #12
  tail call void @llvm.trap()
  unreachable

56:                                               ; preds = %34
  tail call void asm sideeffect "", "n"(i32 7) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define zeroext i1 @swift_isUniquelyReferenced_nonNull_native(ptr nocapture readonly %0) local_unnamed_addr #7 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 8
  %2 = load atomic i64, ptr %1 acquire, align 8
  %3 = icmp eq i64 %2, 1
  ret i1 %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define swiftcc ptr @"$es27_finalizeUninitializedArrayySayxGABnlFs5Int32V_Tg5"(ptr readnone returned %0) local_unnamed_addr #8 {
entry:
  ret ptr %0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc range(i64 0, 9223372036854775807) i64 @"$eSa5countSivgs5Int32V_Tg5"(ptr nocapture readonly %0) local_unnamed_addr #9 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i64, ptr %1, align 8, !range !7
  ret i64 %2
}

; Function Attrs: nounwind
define i32 @main() #2 {
entry:
  tail call swiftcc void @"$e4main5trMemyys12StaticStringVF"(i64 ptrtoint (ptr @.str.10.mem.before to i64), i64 10, i8 2) #27
  %0 = tail call swiftcc i32 @"$e4main11runWorkloads5Int32VyF"() #27
  tail call swiftcc void @"$e4main5trMemyys12StaticStringVF"(i64 ptrtoint (ptr @.str.9.mem.after to i64), i64 9, i8 2) #27
  ret i32 %0
}

; Function Attrs: nounwind
define swiftcc i32 @"$e4main9swiftMains5Int32VyF"() local_unnamed_addr #2 {
entry:
  tail call swiftcc void @"$e4main5trMemyys12StaticStringVF"(i64 ptrtoint (ptr @.str.10.mem.before to i64), i64 10, i8 2)
  %0 = tail call swiftcc i32 @"$e4main11runWorkloads5Int32VyF"()
  tail call swiftcc void @"$e4main5trMemyys12StaticStringVF"(i64 ptrtoint (ptr @.str.9.mem.after to i64), i64 9, i8 2)
  ret i32 %0
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc { ptr, ptr } @"$eSa13_adoptStorage_5countSayxG_SpyxGts016_ContiguousArrayB0CyxGn_SitFZs5Int32V_Tt1g5"(ptr %0, i64 %1) local_unnamed_addr #10 {
entry:
  %2 = shl i64 %1, 1
  %3 = getelementptr inbounds i8, ptr %0, i64 16
  store i64 %1, ptr %3, align 8
  %._storage._capacityAndFlags = getelementptr inbounds i8, ptr %0, i64 24
  store i64 %2, ptr %._storage._capacityAndFlags, align 8
  %4 = getelementptr inbounds i8, ptr %0, i64 32
  %5 = insertvalue { ptr, ptr } undef, ptr %0, 0
  %6 = insertvalue { ptr, ptr } %5, ptr %4, 1
  ret { ptr, ptr } %6
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define swiftcc void @"$eSa12_endMutationyyFs5Int32V_Tg5"(ptr nocapture readnone swiftself dereferenceable(8) %0) local_unnamed_addr #8 {
entry:
  ret void
}

; Function Attrs: nounwind
define swiftcc void @"$eSa034_makeUniqueAndReserveCapacityIfNotB0yyFs5Int32V_Tg5"(ptr nocapture swiftself dereferenceable(8) %0) local_unnamed_addr #2 {
entry:
  %1 = load ptr, ptr %0, align 8
  %2 = getelementptr inbounds i8, ptr %1, i64 8
  %3 = load atomic i64, ptr %2 acquire, align 8
  %4 = icmp eq i64 %3, 1
  store ptr %1, ptr %0, align 8
  br i1 %4, label %10, label %5

5:                                                ; preds = %entry
  %6 = getelementptr inbounds i8, ptr %1, i64 16
  %7 = load i64, ptr %6, align 8, !range !7
  %8 = add nuw nsw i64 %7, 1
  %9 = tail call swiftcc ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtFs5Int32V_Tg5"(i1 false, i64 %8, i1 true, ptr nonnull %1)
  store ptr %9, ptr %0, align 8
  br label %10

10:                                               ; preds = %entry, %5
  ret void
}

; Function Attrs: nounwind
define swiftcc void @"$eSa36_reserveCapacityAssumingUniqueBuffer8oldCountySi_tFs5Int32V_Tg5"(i64 %0, ptr nocapture swiftself dereferenceable(8) %1) local_unnamed_addr #2 {
entry:
  %2 = load ptr, ptr %1, align 8
  %._storage._capacityAndFlags = getelementptr inbounds i8, ptr %2, i64 24
  %3 = load i64, ptr %._storage._capacityAndFlags, align 8
  %4 = lshr i64 %3, 1
  %5 = add i64 %0, 1
  %6 = icmp slt i64 %4, %5
  br i1 %6, label %7, label %10, !prof !6

7:                                                ; preds = %entry
  %8 = icmp ugt i64 %3, 1
  %9 = tail call swiftcc ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtFs5Int32V_Tg5"(i1 %8, i64 %5, i1 true, ptr nonnull %2)
  store ptr %9, ptr %1, align 8
  br label %10

10:                                               ; preds = %entry, %7
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none)
define swiftcc void @"$eSa37_appendElementAssumeUniqueAndCapacity_03newB0ySi_xntFs5Int32V_Tg5"(i64 %0, i32 %1, ptr nocapture readonly swiftself dereferenceable(8) %2) local_unnamed_addr #11 {
entry:
  %3 = load ptr, ptr %2, align 8
  %4 = add i64 %0, 1
  %5 = getelementptr inbounds i8, ptr %3, i64 16
  store i64 %4, ptr %5, align 8
  %6 = getelementptr inbounds i8, ptr %3, i64 32
  %7 = getelementptr inbounds %Ts5Int32V, ptr %6, i64 %0
  store i32 %1, ptr %7, align 4
  ret void
}

; Function Attrs: nounwind
define swiftcc void @"$eSa21_makeMutableAndUniqueyyFs5Int32V_Tg5"(ptr nocapture swiftself dereferenceable(8) %0) local_unnamed_addr #2 {
entry:
  %1 = load ptr, ptr %0, align 8
  %2 = getelementptr inbounds i8, ptr %1, i64 8
  %3 = load atomic i64, ptr %2 acquire, align 8
  %4 = icmp eq i64 %3, 1
  store ptr %1, ptr %0, align 8
  br i1 %4, label %7, label %5

5:                                                ; preds = %entry
  %6 = tail call swiftcc ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNewAByxGyFs5Int32V_Tg5"(ptr nonnull %1)
  store ptr %6, ptr %0, align 8
  br label %7

7:                                                ; preds = %entry, %5
  ret void
}

; Function Attrs: nounwind
define swiftcc void @"$eSa24_checkSubscript_mutatingyySiFs5Int32V_Tg5"(i64 %0, ptr nocapture readonly %1) local_unnamed_addr #2 {
entry:
  %2 = icmp slt i64 %0, 0
  br i1 %2, label %7, label %3, !prof !6

3:                                                ; preds = %entry
  %4 = getelementptr inbounds i8, ptr %1, i64 16
  %5 = load i64, ptr %4, align 8, !range !7
  %.not = icmp ugt i64 %5, %0
  br i1 %.not, label %6, label %8, !prof !5

6:                                                ; preds = %3
  ret void

7:                                                ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable

8:                                                ; preds = %3
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define swiftcc noundef i1 @"$eSa29_hoistableIsNativeTypeCheckedSbyFs5Int32V_Tg5"(ptr nocapture readnone %0) local_unnamed_addr #8 {
entry:
  ret i1 true
}

; Function Attrs: nounwind
define swiftcc void @"$eSa15_checkSubscript_20wasNativeTypeCheckeds16_DependenceTokenVSi_SbtFs5Int32V_Tg5"(i64 %0, i1 %1, ptr nocapture readonly %2) local_unnamed_addr #2 {
entry:
  %3 = icmp slt i64 %0, 0
  br i1 %3, label %8, label %4, !prof !6

4:                                                ; preds = %entry
  %5 = getelementptr inbounds i8, ptr %2, i64 16
  %6 = load i64, ptr %5, align 8, !range !7
  %.not = icmp ugt i64 %6, %0
  br i1 %.not, label %7, label %9, !prof !5

7:                                                ; preds = %4
  ret void

8:                                                ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable

9:                                                ; preds = %4
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc i32 @"$eSa11_getElement_20wasNativeTypeChecked22matchingSubscriptCheckxSi_Sbs16_DependenceTokenVtFs5Int32V_Tg5"(i64 %0, i1 %1, ptr nocapture readonly %2) local_unnamed_addr #9 {
entry:
  %3 = getelementptr inbounds i8, ptr %2, i64 32
  %4 = getelementptr inbounds %Ts5Int32V, ptr %3, i64 %0
  %5 = load i32, ptr %4, align 4
  ret i32 %5
}

; Function Attrs: noinline nounwind
define swiftcc noundef ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNewAByxGyFs5Int32V_Tg5"(ptr %0) local_unnamed_addr #0 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i64, ptr %1, align 8, !range !7
  %3 = tail call swiftcc ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtFs5Int32V_Tg5"(i1 false, i64 %2, i1 false, ptr %0)
  ret ptr %3
}

; Function Attrs: noinline nounwind
define swiftcc noundef ptr @"$es22_ContiguousArrayBufferV20_consumeAndCreateNew14bufferIsUnique15minimumCapacity13growForAppendAByxGSb_SiSbtFs5Int32V_Tg5"(i1 %0, i64 %1, i1 %2, ptr %3) local_unnamed_addr #0 {
entry:
  %4 = getelementptr inbounds i8, ptr %3, i64 16
  br i1 %2, label %5, label %14

5:                                                ; preds = %entry
  %._storage._capacityAndFlags = getelementptr inbounds i8, ptr %3, i64 24
  %6 = load i64, ptr %._storage._capacityAndFlags, align 8
  %7 = lshr i64 %6, 1
  %8 = icmp slt i64 %7, %1
  br i1 %8, label %9, label %14

9:                                                ; preds = %5
  %10 = add nuw i64 %7, 4611686018427387904
  %11 = icmp slt i64 %10, 0
  br i1 %11, label %145, label %12, !prof !6

12:                                               ; preds = %9
  %13 = and i64 %6, -2
  %. = tail call i64 @llvm.smax.i64(i64 %13, i64 %1)
  br label %14

14:                                               ; preds = %5, %12, %entry
  %15 = phi i64 [ %1, %entry ], [ %., %12 ], [ %7, %5 ]
  %16 = load i64, ptr %4, align 8, !range !7
  %.9 = tail call i64 @llvm.smax.i64(i64 %15, i64 %16)
  %17 = icmp eq i64 %.9, 0
  br i1 %17, label %24, label %18

18:                                               ; preds = %14
  %19 = shl i64 %.9, 2
  %20 = add i64 %19, 32
  %21 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$es23_ContiguousArrayStorageCys5Int32VGN", i64 %20, i64 7) #12
  %22 = shl nuw i64 %.9, 1
  %23 = getelementptr inbounds i8, ptr %21, i64 16
  store i64 %16, ptr %23, align 8
  %._storage1._capacityAndFlags = getelementptr inbounds i8, ptr %21, i64 24
  store i64 %22, ptr %._storage1._capacityAndFlags, align 8
  br label %24

24:                                               ; preds = %14, %18
  %25 = phi ptr [ %21, %18 ], [ @"$es23_swiftEmptyArrayStorageSi_S3itvp", %14 ]
  %26 = getelementptr inbounds i8, ptr %25, i64 32
  %27 = getelementptr inbounds i8, ptr %3, i64 32
  br i1 %0, label %28, label %104

28:                                               ; preds = %24
  %29 = icmp uge ptr %25, %3
  %30 = getelementptr inbounds %Ts5Int32V, ptr %27, i64 %16
  %31 = icmp ult ptr %26, %30
  %or.cond = select i1 %29, i1 %31, i1 false
  br i1 %or.cond, label %81, label %32

32:                                               ; preds = %28
  %33 = ptrtoint ptr %27 to i64
  %34 = ptrtoint ptr %26 to i64
  %.not19 = icmp eq i64 %16, 0
  br i1 %.not19, label %loop_exit4, label %loop_body3.preheader

loop_body3.preheader:                             ; preds = %32
  %xtraiter27 = and i64 %16, 3
  %35 = icmp ult i64 %16, 4
  br i1 %35, label %loop_exit4.loopexit26.unr-lcssa, label %loop_body3.preheader.new

loop_body3.preheader.new:                         ; preds = %loop_body3.preheader
  %unroll_iter31 = and i64 %16, 9223372036854775804
  br label %loop_body3

loop_body3:                                       ; preds = %loop_body3, %loop_body3.preheader.new
  %36 = phi i64 [ 0, %loop_body3.preheader.new ], [ %64, %loop_body3 ]
  %niter32 = phi i64 [ 0, %loop_body3.preheader.new ], [ %niter32.next.3, %loop_body3 ]
  %37 = shl i64 %36, 2
  %38 = add i64 %37, %33
  %39 = inttoptr i64 %38 to ptr
  %40 = add i64 %37, %34
  %41 = inttoptr i64 %40 to ptr
  %42 = load i32, ptr %39, align 4
  store i32 %42, ptr %41, align 4
  %43 = shl i64 %36, 2
  %44 = or disjoint i64 %43, 4
  %45 = add i64 %44, %33
  %46 = inttoptr i64 %45 to ptr
  %47 = add i64 %44, %34
  %48 = inttoptr i64 %47 to ptr
  %49 = load i32, ptr %46, align 4
  store i32 %49, ptr %48, align 4
  %50 = shl i64 %36, 2
  %51 = or disjoint i64 %50, 8
  %52 = add i64 %51, %33
  %53 = inttoptr i64 %52 to ptr
  %54 = add i64 %51, %34
  %55 = inttoptr i64 %54 to ptr
  %56 = load i32, ptr %53, align 4
  store i32 %56, ptr %55, align 4
  %57 = shl i64 %36, 2
  %58 = or disjoint i64 %57, 12
  %59 = add i64 %58, %33
  %60 = inttoptr i64 %59 to ptr
  %61 = add i64 %58, %34
  %62 = inttoptr i64 %61 to ptr
  %63 = load i32, ptr %60, align 4
  store i32 %63, ptr %62, align 4
  %64 = add nuw nsw i64 %36, 4
  %niter32.next.3 = add i64 %niter32, 4
  %niter32.ncmp.3 = icmp eq i64 %niter32.next.3, %unroll_iter31
  br i1 %niter32.ncmp.3, label %loop_exit4.loopexit26.unr-lcssa, label %loop_body3

loop_exit4.loopexit.unr-lcssa.loopexit:           ; preds = %loop_body7
  %65 = sub nuw i64 -3, %86
  br label %loop_exit4.loopexit.unr-lcssa

loop_exit4.loopexit.unr-lcssa:                    ; preds = %loop_exit4.loopexit.unr-lcssa.loopexit, %loop_body7.preheader
  %.unr35 = phi i64 [ -1, %loop_body7.preheader ], [ %65, %loop_exit4.loopexit.unr-lcssa.loopexit ]
  %lcmp.mod36.not = icmp eq i64 %xtraiter33, 0
  br i1 %lcmp.mod36.not, label %loop_exit4, label %loop_body7.epil

loop_body7.epil:                                  ; preds = %loop_exit4.loopexit.unr-lcssa
  %66 = add nsw i64 %16, %.unr35
  %67 = shl i64 %66, 2
  %68 = add i64 %67, %83
  %69 = inttoptr i64 %68 to ptr
  %70 = add i64 %67, %84
  %71 = inttoptr i64 %70 to ptr
  %72 = load i32, ptr %69, align 4
  store i32 %72, ptr %71, align 4
  br label %loop_exit4

loop_exit4.loopexit26.unr-lcssa:                  ; preds = %loop_body3, %loop_body3.preheader
  %.unr29 = phi i64 [ 0, %loop_body3.preheader ], [ %64, %loop_body3 ]
  %lcmp.mod30.not = icmp eq i64 %xtraiter27, 0
  br i1 %lcmp.mod30.not, label %loop_exit4, label %loop_body3.epil

loop_body3.epil:                                  ; preds = %loop_exit4.loopexit26.unr-lcssa, %loop_body3.epil
  %73 = phi i64 [ %80, %loop_body3.epil ], [ %.unr29, %loop_exit4.loopexit26.unr-lcssa ]
  %epil.iter28 = phi i64 [ %epil.iter28.next, %loop_body3.epil ], [ 0, %loop_exit4.loopexit26.unr-lcssa ]
  %74 = shl i64 %73, 2
  %75 = add i64 %74, %33
  %76 = inttoptr i64 %75 to ptr
  %77 = add i64 %74, %34
  %78 = inttoptr i64 %77 to ptr
  %79 = load i32, ptr %76, align 4
  store i32 %79, ptr %78, align 4
  %80 = add nuw nsw i64 %73, 1
  %epil.iter28.next = add i64 %epil.iter28, 1
  %epil.iter28.cmp.not = icmp eq i64 %epil.iter28.next, %xtraiter27
  br i1 %epil.iter28.cmp.not, label %loop_exit4, label %loop_body3.epil, !llvm.loop !8

loop_exit4:                                       ; preds = %loop_exit4.loopexit26.unr-lcssa, %loop_body3.epil, %loop_body7.epil, %loop_exit4.loopexit.unr-lcssa, %32, %81
  store i64 0, ptr %4, align 8
  br label %loop_exit

81:                                               ; preds = %28
  %82 = icmp eq ptr %25, %3
  br i1 %82, label %loop_exit4, label %loop_body7.preheader

loop_body7.preheader:                             ; preds = %81
  %83 = ptrtoint ptr %27 to i64
  %84 = ptrtoint ptr %26 to i64
  %xtraiter33 = and i64 %16, 1
  %85 = icmp eq i64 %16, 1
  br i1 %85, label %loop_exit4.loopexit.unr-lcssa, label %loop_body7.preheader.new

loop_body7.preheader.new:                         ; preds = %loop_body7.preheader
  %unroll_iter37 = and i64 %16, 9223372036854775806
  br label %loop_body7

loop_body7:                                       ; preds = %loop_body7, %loop_body7.preheader.new
  %86 = phi i64 [ 0, %loop_body7.preheader.new ], [ %103, %loop_body7 ]
  %niter38 = phi i64 [ 0, %loop_body7.preheader.new ], [ %niter38.next.1, %loop_body7 ]
  %87 = xor i64 %86, -1
  %88 = add nsw i64 %16, %87
  %89 = shl i64 %88, 2
  %90 = add i64 %89, %83
  %91 = inttoptr i64 %90 to ptr
  %92 = add i64 %89, %84
  %93 = inttoptr i64 %92 to ptr
  %94 = load i32, ptr %91, align 4
  store i32 %94, ptr %93, align 4
  %95 = xor i64 %86, 4611686018427387902
  %96 = add nuw i64 %16, %95
  %97 = shl i64 %96, 2
  %98 = add i64 %97, %83
  %99 = inttoptr i64 %98 to ptr
  %100 = add i64 %97, %84
  %101 = inttoptr i64 %100 to ptr
  %102 = load i32, ptr %99, align 4
  store i32 %102, ptr %101, align 4
  %103 = add nuw nsw i64 %86, 2
  %niter38.next.1 = add i64 %niter38, 2
  %niter38.ncmp.1 = icmp eq i64 %niter38.next.1, %unroll_iter37
  br i1 %niter38.ncmp.1, label %loop_exit4.loopexit.unr-lcssa.loopexit, label %loop_body7

104:                                              ; preds = %24
  %105 = ptrtoint ptr %27 to i64
  %106 = ptrtoint ptr %26 to i64
  %.not = icmp eq i64 %16, 0
  br i1 %.not, label %loop_exit, label %loop_body.preheader

loop_body.preheader:                              ; preds = %104
  %xtraiter = and i64 %16, 3
  %107 = icmp ult i64 %16, 4
  br i1 %107, label %loop_exit.loopexit.unr-lcssa, label %loop_body.preheader.new

loop_body.preheader.new:                          ; preds = %loop_body.preheader
  %unroll_iter = and i64 %16, 9223372036854775804
  br label %loop_body

loop_body:                                        ; preds = %loop_body, %loop_body.preheader.new
  %108 = phi i64 [ 0, %loop_body.preheader.new ], [ %136, %loop_body ]
  %niter = phi i64 [ 0, %loop_body.preheader.new ], [ %niter.next.3, %loop_body ]
  %109 = shl i64 %108, 2
  %110 = add i64 %109, %105
  %111 = inttoptr i64 %110 to ptr
  %112 = add i64 %109, %106
  %113 = inttoptr i64 %112 to ptr
  %114 = load i32, ptr %111, align 4
  store i32 %114, ptr %113, align 4
  %115 = shl i64 %108, 2
  %116 = or disjoint i64 %115, 4
  %117 = add i64 %116, %105
  %118 = inttoptr i64 %117 to ptr
  %119 = add i64 %116, %106
  %120 = inttoptr i64 %119 to ptr
  %121 = load i32, ptr %118, align 4
  store i32 %121, ptr %120, align 4
  %122 = shl i64 %108, 2
  %123 = or disjoint i64 %122, 8
  %124 = add i64 %123, %105
  %125 = inttoptr i64 %124 to ptr
  %126 = add i64 %123, %106
  %127 = inttoptr i64 %126 to ptr
  %128 = load i32, ptr %125, align 4
  store i32 %128, ptr %127, align 4
  %129 = shl i64 %108, 2
  %130 = or disjoint i64 %129, 12
  %131 = add i64 %130, %105
  %132 = inttoptr i64 %131 to ptr
  %133 = add i64 %130, %106
  %134 = inttoptr i64 %133 to ptr
  %135 = load i32, ptr %132, align 4
  store i32 %135, ptr %134, align 4
  %136 = add nuw nsw i64 %108, 4
  %niter.next.3 = add i64 %niter, 4
  %niter.ncmp.3 = icmp eq i64 %niter.next.3, %unroll_iter
  br i1 %niter.ncmp.3, label %loop_exit.loopexit.unr-lcssa, label %loop_body

loop_exit.loopexit.unr-lcssa:                     ; preds = %loop_body, %loop_body.preheader
  %.unr = phi i64 [ 0, %loop_body.preheader ], [ %136, %loop_body ]
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %loop_exit, label %loop_body.epil

loop_body.epil:                                   ; preds = %loop_exit.loopexit.unr-lcssa, %loop_body.epil
  %137 = phi i64 [ %144, %loop_body.epil ], [ %.unr, %loop_exit.loopexit.unr-lcssa ]
  %epil.iter = phi i64 [ %epil.iter.next, %loop_body.epil ], [ 0, %loop_exit.loopexit.unr-lcssa ]
  %138 = shl i64 %137, 2
  %139 = add i64 %138, %105
  %140 = inttoptr i64 %139 to ptr
  %141 = add i64 %138, %106
  %142 = inttoptr i64 %141 to ptr
  %143 = load i32, ptr %140, align 4
  store i32 %143, ptr %142, align 4
  %144 = add nuw nsw i64 %137, 1
  %epil.iter.next = add i64 %epil.iter, 1
  %epil.iter.cmp.not = icmp eq i64 %epil.iter.next, %xtraiter
  br i1 %epil.iter.cmp.not, label %loop_exit, label %loop_body.epil, !llvm.loop !10

loop_exit:                                        ; preds = %loop_exit.loopexit.unr-lcssa, %loop_body.epil, %104, %loop_exit4
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %3) #27
  ret ptr %25

145:                                              ; preds = %9
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nounwind
define void @swift_release(ptr %0) local_unnamed_addr #12 {
entry:
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) #27
  ret void
}

; Function Attrs: nounwind
define noundef ptr @swift_allocObject(ptr %0, i64 %1, i64 %2) local_unnamed_addr #12 {
entry:
  %3 = alloca %TSvSg, align 8
  %4 = icmp eq i64 %2, -1
  br i1 %4, label %10, label %5

5:                                                ; preds = %entry
  %6 = tail call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %2, i64 1)
  %7 = extractvalue { i64, i1 } %6, 1
  br i1 %7, label %17, label %8, !prof !6

8:                                                ; preds = %5
  %9 = extractvalue { i64, i1 } %6, 0
  %. = tail call i64 @llvm.smax.i64(i64 %9, i64 8)
  br label %10

10:                                               ; preds = %8, %entry
  %11 = phi i64 [ 16, %entry ], [ %., %8 ]
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %3)
  store i64 0, ptr %3, align 8
  %12 = call i32 @posix_memalign(ptr nonnull %3, i64 %11, i64 %1) #27
  %13 = load i64, ptr %3, align 8
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)
  %14 = icmp eq i64 %13, 0
  br i1 %14, label %18, label %15

15:                                               ; preds = %10
  %16 = inttoptr i64 %13 to ptr
  call fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr nonnull %16, ptr %0) #27
  %.refcount = getelementptr inbounds i8, ptr %16, i64 8
  store i64 1, ptr %.refcount, align 8
  ret ptr %16

17:                                               ; preds = %5
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable

18:                                               ; preds = %10
  call void asm sideeffect "", "n"(i32 1) #12
  call void @llvm.trap()
  unreachable
}

; Function Attrs: noreturn nounwind
define hidden swiftcc noundef ptr @"$es28__ContiguousArrayStorageBaseCABycfC"(ptr nocapture readnone swiftself %0) #13 {
entry:
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse noreturn nosync nounwind willreturn memory(none)
define swiftcc noalias noundef nonnull ptr @"$es23_ContiguousArrayStorageC16_doNotCallMeBaseAByxGyt_tcfCs5Int32V_Tg5"(ptr nocapture readnone swiftself %0) #14 {
entry:
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define swiftcc noundef i1 @"$es23_ContiguousArrayStorageC16canStoreElements13ofDynamicTypeSbypXp_tFs5Int32V_Tg5"(ptr nocapture readnone %0, ptr nocapture readnone swiftself %1) #8 {
entry:
  ret i1 false
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define swiftcc void @"$es23_ContiguousArrayStorageCfDs5Int32V_Tg5"(ptr nocapture swiftself %0) #15 {
entry:
  %.refcount.i = getelementptr inbounds i8, ptr %0, i64 8
  %1 = load i64, ptr %.refcount.i, align 8
  %2 = icmp sgt i64 %1, -1
  br i1 %2, label %3, label %swift_deallocClassInstance.exit

3:                                                ; preds = %entry
  tail call void @free(ptr nonnull %0) #27
  br label %swift_deallocClassInstance.exit

swift_deallocClassInstance.exit:                  ; preds = %entry, %3
  ret void
}

; Function Attrs: nofree nounwind
declare i32 @posix_memalign(ptr, i64, i64) local_unnamed_addr #16

; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: write)
define internal fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr nocapture noundef writeonly %object, ptr noundef %metadata) unnamed_addr #17 {
entry:
  store ptr %metadata, ptr %object, align 8, !tbaa !11
  ret void
}

; Function Attrs: mustprogress nofree norecurse noreturn nosync nounwind willreturn memory(none)
define hidden swiftcc noalias noundef nonnull ptr @"$es28__ContiguousArrayStorageBaseC012_doNotCallMeD0AByt_tcfC"(ptr nocapture readnone swiftself %0) #14 {
entry:
  unreachable
}

; Function Attrs: mustprogress nofree norecurse noreturn nosync nounwind willreturn memory(none)
define hidden swiftcc noundef i1 @"$es28__ContiguousArrayStorageBaseC16canStoreElements13ofDynamicTypeSbypXp_tF"(ptr nocapture readnone %0, ptr nocapture readnone swiftself %1) #14 {
entry:
  unreachable
}

; Function Attrs: nounwind
define hidden swiftcc noalias noundef ptr @"$es41__SwiftNativeNSArrayWithContiguousStorageCABycfC"(ptr nocapture readnone swiftself %0) #2 {
entry:
  %1 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$es41__SwiftNativeNSArrayWithContiguousStorageCN", i64 16, i64 7) #12
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define noundef ptr @swift_initStackObject(ptr %0, ptr returned writeonly %1) local_unnamed_addr #10 {
entry:
  tail call fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr %1, ptr %0) #27
  %.refcount = getelementptr inbounds i8, ptr %1, i64 8
  store i64 -9223372036854775807, ptr %.refcount, align 8
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define noundef ptr @swift_initStaticObject(ptr %0, ptr returned writeonly %1) local_unnamed_addr #10 {
entry:
  tail call fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr %1, ptr %0) #27
  %.refcount = getelementptr inbounds i8, ptr %1, i64 8
  store i64 -1, ptr %.refcount, align 8
  ret ptr %1
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swift_deallocObject(ptr nocapture %0, i64 %1, i64 %2) local_unnamed_addr #15 {
entry:
  tail call void @free(ptr %0) #27
  ret void
}

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #18

; Function Attrs: nounwind
define void @swift_deallocPartialClassInstance(ptr %0, ptr readnone %1, i64 %2, i64 %3) local_unnamed_addr #2 {
entry:
  %4 = tail call fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr %0) #27
  %5 = icmp eq ptr %4, %1
  br i1 %5, label %._crit_edge, label %.lr.ph

.lr.ph:                                           ; preds = %entry, %.lr.ph
  %6 = phi ptr [ %9, %.lr.ph ], [ %4, %entry ]
  tail call fastcc void @_swift_embedded_invoke_heap_object_optional_ivardestroyer(ptr %0, ptr %6) #27
  %7 = load i64, ptr %6, align 8
  %8 = icmp eq i64 %7, 0
  %9 = inttoptr i64 %7 to ptr
  %10 = icmp eq ptr %9, %1
  %or.cond = or i1 %8, %10
  br i1 %or.cond, label %._crit_edge, label %.lr.ph

._crit_edge:                                      ; preds = %.lr.ph, %entry
  ret void
}

; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: read)
define internal fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr nocapture noundef readonly %object) unnamed_addr #19 {
entry:
  %0 = load ptr, ptr %object, align 8, !tbaa !11
  ret ptr %0
}

; Function Attrs: inlinehint nounwind optsize
define internal fastcc void @_swift_embedded_invoke_heap_object_optional_ivardestroyer(ptr noundef %object, ptr nocapture noundef readonly %metadata) unnamed_addr #20 {
entry:
  %arrayidx = getelementptr inbounds i8, ptr %metadata, i64 16
  %0 = load ptr, ptr %arrayidx, align 8, !tbaa !16
  %tobool.not = icmp eq ptr %0, null
  br i1 %tobool.not, label %if.end, label %if.then

if.then:                                          ; preds = %entry
  tail call swiftcc void %0(ptr noundef swiftself %object) #28
  br label %if.end

if.end:                                           ; preds = %if.then, %entry
  ret void
}

; Function Attrs: nounwind sspreq
define ptr @swift_slowAlloc(i64 %0, i64 %1) local_unnamed_addr #21 {
entry:
  %2 = alloca %TSvSg, align 8
  %3 = icmp eq i64 %1, -1
  br i1 %3, label %9, label %4

4:                                                ; preds = %entry
  %5 = tail call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %1, i64 1)
  %6 = extractvalue { i64, i1 } %5, 1
  br i1 %6, label %14, label %7, !prof !6

7:                                                ; preds = %4
  %8 = extractvalue { i64, i1 } %5, 0
  %. = tail call i64 @llvm.smax.i64(i64 %8, i64 8)
  br label %9

9:                                                ; preds = %7, %entry
  %10 = phi i64 [ 16, %entry ], [ %., %7 ]
  call void @llvm.lifetime.start.p0(i64 8, ptr nonnull %2)
  store i64 0, ptr %2, align 8
  %11 = call i32 @posix_memalign(ptr nonnull %2, i64 %10, i64 %0) #27
  %12 = load i64, ptr %2, align 8
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  %13 = inttoptr i64 %12 to ptr
  ret ptr %13

14:                                               ; preds = %4
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define swiftcc void @swift_willThrow(ptr nocapture readnone swiftself %0, ptr noalias nocapture readnone swifterror dereferenceable(8) %1) local_unnamed_addr #8 {
entry:
  ret void
}

; Function Attrs: noreturn nounwind
define swiftcc void @swift_errorInMain(ptr nocapture readnone %0) local_unnamed_addr #13 {
entry:
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: noreturn nounwind
define swiftcc void @swift_unexpectedError(ptr %0, ptr nocapture readnone %1, i64 %2, i1 %3, i64 %4) local_unnamed_addr #13 {
entry:
  tail call void @swift_release(ptr %0) #12
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define ptr @swift_retain(ptr returned %0) local_unnamed_addr #22 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %1, %2
  br i1 %or.cond, label %4, label %3

3:                                                ; preds = %4, %entry, %9
  ret ptr %0

4:                                                ; preds = %entry
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load atomic i64, ptr %5 monotonic, align 8
  %7 = and i64 %6, 9223372036854775807
  %8 = icmp eq i64 %7, 9223372036854775807
  br i1 %8, label %3, label %9

9:                                                ; preds = %4
  %10 = atomicrmw add ptr %5, i64 1 monotonic, align 8
  br label %3
}

; Function Attrs: nounwind
define hidden swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) local_unnamed_addr #2 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %1, %2
  br i1 %or.cond, label %3, label %20

3:                                                ; preds = %entry
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load atomic i64, ptr %4 monotonic, align 8
  %6 = and i64 %5, 9223372036854775807
  %7 = icmp eq i64 %6, 9223372036854775807
  br i1 %7, label %20, label %8

8:                                                ; preds = %3
  %9 = atomicrmw sub ptr %4, i64 1 acq_rel, align 8
  %10 = tail call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %9, i64 -1)
  %11 = extractvalue { i64, i1 } %10, 1
  br i1 %11, label %21, label %12, !prof !6

12:                                               ; preds = %8
  %13 = extractvalue { i64, i1 } %10, 0
  %14 = and i64 %13, 9223372036854775807
  %15 = icmp eq i64 %14, 0
  br i1 %15, label %16, label %20

16:                                               ; preds = %12
  %17 = or i64 %5, 9223372036854775807
  store atomic i64 %17, ptr %4 monotonic, align 8
  %18 = load ptr, ptr %0, align 8, !tbaa !11
  %arrayidx.i = getelementptr inbounds i8, ptr %18, i64 8
  %19 = load ptr, ptr %arrayidx.i, align 8, !tbaa !16
  tail call swiftcc void %19(ptr noundef nonnull swiftself %0) #28
  br label %20

20:                                               ; preds = %12, %entry, %3, %16
  ret void

21:                                               ; preds = %8
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #6

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define ptr @swift_retain_n(ptr returned %0, i32 %1) local_unnamed_addr #22 {
entry:
  %2 = icmp ne ptr %0, null
  %3 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %2, %3
  br i1 %or.cond, label %5, label %4

4:                                                ; preds = %5, %entry, %10
  ret ptr %0

5:                                                ; preds = %entry
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load atomic i64, ptr %6 monotonic, align 8
  %8 = and i64 %7, 9223372036854775807
  %9 = icmp eq i64 %8, 9223372036854775807
  br i1 %9, label %4, label %10

10:                                               ; preds = %5
  %11 = zext i32 %1 to i64
  %12 = atomicrmw add ptr %6, i64 %11 monotonic, align 8
  br label %4
}

; Function Attrs: nounwind
define void @swift_release_n(ptr %0, i32 %1) local_unnamed_addr #2 {
entry:
  tail call swiftcc void @"$es15swift_release_n6object1nyBp_s6UInt32VtF"(ptr %0, i32 %1) #27
  ret void
}

; Function Attrs: nounwind
define hidden swiftcc void @"$es15swift_release_n6object1nyBp_s6UInt32VtF"(ptr %0, i32 %1) local_unnamed_addr #2 {
entry:
  %2 = icmp ne ptr %0, null
  %3 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %2, %3
  br i1 %or.cond, label %4, label %22

4:                                                ; preds = %entry
  %5 = getelementptr inbounds i8, ptr %0, i64 8
  %6 = load atomic i64, ptr %5 monotonic, align 8
  %7 = and i64 %6, 9223372036854775807
  %8 = icmp eq i64 %7, 9223372036854775807
  br i1 %8, label %22, label %9

9:                                                ; preds = %4
  %10 = zext i32 %1 to i64
  %11 = atomicrmw sub ptr %5, i64 %10 acq_rel, align 8
  %12 = tail call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %11, i64 %10)
  %13 = extractvalue { i64, i1 } %12, 1
  br i1 %13, label %23, label %14, !prof !6

14:                                               ; preds = %9
  %15 = extractvalue { i64, i1 } %12, 0
  %16 = and i64 %15, 9223372036854775807
  %17 = icmp eq i64 %16, 0
  br i1 %17, label %18, label %22

18:                                               ; preds = %14
  %19 = or i64 %6, 9223372036854775807
  store atomic i64 %19, ptr %5 monotonic, align 8
  %20 = load ptr, ptr %0, align 8, !tbaa !11
  %arrayidx.i = getelementptr inbounds i8, ptr %20, i64 8
  %21 = load ptr, ptr %arrayidx.i, align 8, !tbaa !16
  tail call swiftcc void %21(ptr noundef nonnull swiftself %0) #28
  br label %22

22:                                               ; preds = %14, %entry, %4, %18
  ret void

23:                                               ; preds = %9
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @swift_setDeallocating(ptr nocapture readnone %0) local_unnamed_addr #8 {
entry:
  ret void
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define ptr @swift_bridgeObjectRetain_n(ptr %0, i32 %1) local_unnamed_addr #23 {
entry:
  %2 = tail call swiftcc ptr @"$es26swift_bridgeObjectRetain_n6object1nBpBp_s6UInt32VtF"(ptr %0, i32 %1) #27
  ret ptr %2
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define hidden swiftcc ptr @"$es26swift_bridgeObjectRetain_n6object1nBpBp_s6UInt32VtF"(ptr %0, i32 %1) local_unnamed_addr #23 {
entry:
  %2 = ptrtoint ptr %0 to i64
  %3 = and i64 %2, -8070450532247928840
  %4 = inttoptr i64 %3 to ptr
  %5 = icmp ne i64 %3, 0
  %6 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %6, %5
  br i1 %or.cond, label %7, label %15

7:                                                ; preds = %entry
  %8 = getelementptr inbounds i8, ptr %4, i64 8
  %9 = load atomic i64, ptr %8 monotonic, align 8
  %10 = and i64 %9, 9223372036854775807
  %11 = icmp eq i64 %10, 9223372036854775807
  br i1 %11, label %15, label %12

12:                                               ; preds = %7
  %13 = zext i32 %1 to i64
  %14 = atomicrmw add ptr %8, i64 %13 monotonic, align 8
  br label %15

15:                                               ; preds = %entry, %7, %12
  ret ptr %4
}

; Function Attrs: nounwind
define void @swift_bridgeObjectRelease_n(ptr %0, i32 %1) local_unnamed_addr #2 {
entry:
  tail call swiftcc void @"$es27swift_bridgeObjectRelease_n6object1nyBp_s6UInt32VtF"(ptr %0, i32 %1) #27
  ret void
}

; Function Attrs: nounwind
define hidden swiftcc void @"$es27swift_bridgeObjectRelease_n6object1nyBp_s6UInt32VtF"(ptr %0, i32 %1) local_unnamed_addr #2 {
entry:
  %2 = ptrtoint ptr %0 to i64
  %3 = and i64 %2, -8070450532247928840
  %4 = icmp ne i64 %3, 0
  %5 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %5, %4
  br i1 %or.cond, label %7, label %6

6:                                                ; preds = %18, %7, %entry, %22
  ret void

7:                                                ; preds = %entry
  %8 = inttoptr i64 %3 to ptr
  %9 = getelementptr inbounds i8, ptr %8, i64 8
  %10 = load atomic i64, ptr %9 monotonic, align 8
  %11 = and i64 %10, 9223372036854775807
  %12 = icmp eq i64 %11, 9223372036854775807
  br i1 %12, label %6, label %13

13:                                               ; preds = %7
  %14 = zext i32 %1 to i64
  %15 = atomicrmw sub ptr %9, i64 %14 acq_rel, align 8
  %16 = tail call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %15, i64 %14)
  %17 = extractvalue { i64, i1 } %16, 1
  br i1 %17, label %26, label %18, !prof !6

18:                                               ; preds = %13
  %19 = extractvalue { i64, i1 } %16, 0
  %20 = and i64 %19, 9223372036854775807
  %21 = icmp eq i64 %20, 0
  br i1 %21, label %22, label %6

22:                                               ; preds = %18
  %23 = or i64 %10, 9223372036854775807
  store atomic i64 %23, ptr %9 monotonic, align 8
  %24 = load ptr, ptr %8, align 8, !tbaa !11
  %arrayidx.i = getelementptr inbounds i8, ptr %24, i64 8
  %25 = load ptr, ptr %arrayidx.i, align 8, !tbaa !16
  tail call swiftcc void %25(ptr noundef nonnull swiftself %8) #28
  br label %6

26:                                               ; preds = %13
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define ptr @swift_bridgeObjectRetain(ptr %0) local_unnamed_addr #23 {
entry:
  %1 = tail call swiftcc ptr @"$es24swift_bridgeObjectRetain6objectBpBp_tF"(ptr %0) #27
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define hidden swiftcc ptr @"$es24swift_bridgeObjectRetain6objectBpBp_tF"(ptr %0) local_unnamed_addr #23 {
entry:
  %1 = ptrtoint ptr %0 to i64
  %2 = and i64 %1, -8070450532247928840
  %3 = inttoptr i64 %2 to ptr
  %4 = icmp ne i64 %2, 0
  %5 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %5, %4
  br i1 %or.cond, label %6, label %13

6:                                                ; preds = %entry
  %7 = getelementptr inbounds i8, ptr %3, i64 8
  %8 = load atomic i64, ptr %7 monotonic, align 8
  %9 = and i64 %8, 9223372036854775807
  %10 = icmp eq i64 %9, 9223372036854775807
  br i1 %10, label %13, label %11

11:                                               ; preds = %6
  %12 = atomicrmw add ptr %7, i64 1 monotonic, align 8
  br label %13

13:                                               ; preds = %entry, %6, %11
  ret ptr %3
}

; Function Attrs: nounwind
define void @swift_bridgeObjectRelease(ptr %0) local_unnamed_addr #2 {
entry:
  tail call swiftcc void @"$es25swift_bridgeObjectRelease6objectyBp_tF"(ptr %0) #27
  ret void
}

; Function Attrs: nounwind
define hidden swiftcc void @"$es25swift_bridgeObjectRelease6objectyBp_tF"(ptr %0) local_unnamed_addr #2 {
entry:
  %1 = ptrtoint ptr %0 to i64
  %2 = and i64 %1, -8070450532247928840
  %3 = icmp ne i64 %2, 0
  %4 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %4, %3
  br i1 %or.cond, label %6, label %5

5:                                                ; preds = %16, %6, %entry, %20
  ret void

6:                                                ; preds = %entry
  %7 = inttoptr i64 %2 to ptr
  %8 = getelementptr inbounds i8, ptr %7, i64 8
  %9 = load atomic i64, ptr %8 monotonic, align 8
  %10 = and i64 %9, 9223372036854775807
  %11 = icmp eq i64 %10, 9223372036854775807
  br i1 %11, label %5, label %12

12:                                               ; preds = %6
  %13 = atomicrmw sub ptr %8, i64 1 acq_rel, align 8
  %14 = tail call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %13, i64 -1)
  %15 = extractvalue { i64, i1 } %14, 1
  br i1 %15, label %24, label %16, !prof !6

16:                                               ; preds = %12
  %17 = extractvalue { i64, i1 } %14, 0
  %18 = and i64 %17, 9223372036854775807
  %19 = icmp eq i64 %18, 0
  br i1 %19, label %20, label %5

20:                                               ; preds = %16
  %21 = or i64 %9, 9223372036854775807
  store atomic i64 %21, ptr %8 monotonic, align 8
  %22 = load ptr, ptr %7, align 8, !tbaa !11
  %arrayidx.i = getelementptr inbounds i8, ptr %22, i64 8
  %23 = load ptr, ptr %arrayidx.i, align 8, !tbaa !16
  tail call swiftcc void %23(ptr noundef nonnull swiftself %7) #28
  br label %5

24:                                               ; preds = %12
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define zeroext i1 @swift_isUniquelyReferenced_native(ptr readonly %0) local_unnamed_addr #22 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %1, %2
  br i1 %or.cond, label %5, label %3

3:                                                ; preds = %entry, %5
  %4 = phi i1 [ %8, %5 ], [ false, %entry ]
  ret i1 %4

5:                                                ; preds = %entry
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load atomic i64, ptr %6 acquire, align 8
  %8 = icmp eq i64 %7, 1
  br label %3
}

; Function Attrs: nounwind
define noundef zeroext i1 @swift_isEscapingClosureAtFileLocation(ptr readonly %0, ptr nocapture readnone %1, i32 %2, i32 %3, i32 %4, i32 %5) local_unnamed_addr #2 {
entry:
  %6 = icmp eq ptr %0, null
  br i1 %6, label %11, label %7

7:                                                ; preds = %entry
  %.not = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  br i1 %.not, label %8, label %12, !prof !5

8:                                                ; preds = %7
  %9 = getelementptr inbounds i8, ptr %0, i64 8
  %10 = load atomic i64, ptr %9 acquire, align 8
  %.not1 = icmp eq i64 %10, 1
  br i1 %.not1, label %11, label %13, !prof !5

11:                                               ; preds = %8, %entry
  ret i1 false

12:                                               ; preds = %7
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable

13:                                               ; preds = %8
  tail call void asm sideeffect "", "n"(i32 1) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nofree norecurse nosync nounwind memory(read, inaccessiblemem: none)
define noundef ptr @swift_dynamicCastClass(ptr readonly %0, ptr readnone %1) local_unnamed_addr #24 {
entry:
  %2 = tail call fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr %0) #27
  %.not2 = icmp eq ptr %2, %1
  br i1 %.not2, label %._crit_edge, label %.lr.ph

.lr.ph:                                           ; preds = %entry, %6
  %3 = phi ptr [ %7, %6 ], [ %2, %entry ]
  %4 = load i64, ptr %3, align 8
  %5 = icmp eq i64 %4, 0
  br i1 %5, label %._crit_edge, label %6

6:                                                ; preds = %.lr.ph
  %7 = inttoptr i64 %4 to ptr
  %.not = icmp eq ptr %7, %1
  br i1 %.not, label %._crit_edge, label %.lr.ph

._crit_edge:                                      ; preds = %.lr.ph, %6, %entry
  %8 = phi ptr [ %0, %entry ], [ %0, %6 ], [ null, %.lr.ph ]
  ret ptr %8
}

; Function Attrs: nounwind
define noundef ptr @swift_dynamicCastClassUnconditional(ptr readonly returned %0, ptr readnone %1, ptr nocapture readnone %2, i32 %3, i32 %4) local_unnamed_addr #2 {
entry:
  %5 = tail call fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr %0) #27
  %.not2 = icmp eq ptr %5, %1
  br i1 %.not2, label %._crit_edge, label %.lr.ph

.lr.ph:                                           ; preds = %entry, %9
  %6 = phi ptr [ %10, %9 ], [ %5, %entry ]
  %7 = load i64, ptr %6, align 8
  %8 = icmp eq i64 %7, 0
  br i1 %8, label %11, label %9

9:                                                ; preds = %.lr.ph
  %10 = inttoptr i64 %7 to ptr
  %.not = icmp eq ptr %10, %1
  br i1 %.not, label %._crit_edge, label %.lr.ph

._crit_edge:                                      ; preds = %9, %entry
  ret ptr %0

11:                                               ; preds = %.lr.ph
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nounwind
define void @swift_once(ptr nocapture %0, ptr nocapture readonly %1, ptr %2) local_unnamed_addr #2 {
entry:
  %3 = load atomic i64, ptr %0 acquire, align 8
  %4 = icmp slt i64 %3, 0
  br i1 %4, label %.loopexit, label %5

5:                                                ; preds = %entry
  %6 = cmpxchg ptr %0, i64 0, i64 1 monotonic monotonic, align 8
  %7 = extractvalue { i64, i1 } %6, 1
  br i1 %7, label %8, label %.preheader

.loopexit:                                        ; preds = %.preheader, %entry, %8
  ret void

8:                                                ; preds = %5
  tail call void %1(ptr %2) #29
  store atomic i64 -1, ptr %0 release, align 8
  br label %.loopexit

.preheader:                                       ; preds = %5, %.preheader
  %9 = load atomic i64, ptr %0 acquire, align 8
  %10 = icmp slt i64 %9, 0
  br i1 %10, label %.loopexit, label %.preheader
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @swift_beginAccess(ptr nocapture readnone %0, ptr nocapture readnone %1, i64 %2, ptr nocapture readnone %3) local_unnamed_addr #8 {
entry:
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @swift_endAccess(ptr nocapture readnone %0) local_unnamed_addr #8 {
entry:
  ret void
}

; Function Attrs: noreturn nounwind
define void @swift_deletedMethodError() #13 {
entry:
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: noinline nounwind
define void @swift_clearSensitive(ptr nocapture writeonly %0, i64 %1) local_unnamed_addr #0 {
entry:
  tail call swiftcc void @"$es20swift_clearSensitive3buf6nbytesySv_SitF"(ptr %0, i64 %1) #27
  ret void
}

; Function Attrs: noinline nounwind
define hidden swiftcc void @"$es20swift_clearSensitive3buf6nbytesySv_SitF"(ptr nocapture writeonly %0, i64 %1) local_unnamed_addr #0 {
entry:
  %2 = icmp slt i64 %1, 0
  br i1 %2, label %5, label %3, !prof !6

3:                                                ; preds = %entry
  %4 = icmp eq i64 %1, 0
  br i1 %4, label %.loopexit, label %.preheader.preheader

.preheader.preheader:                             ; preds = %3
  tail call void @llvm.memset.p0.i64(ptr align 1 %0, i8 0, i64 %1, i1 false)
  br label %.loopexit

.loopexit:                                        ; preds = %.preheader.preheader, %3
  ret void

5:                                                ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #12
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define range(i64 0, -9223372036854775808) i64 @swift_retainCount(ptr readonly %0) local_unnamed_addr #22 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond = and i1 %1, %2
  br i1 %or.cond, label %5, label %3

3:                                                ; preds = %entry, %5
  %4 = phi i64 [ %8, %5 ], [ 0, %entry ]
  ret i64 %4

5:                                                ; preds = %entry
  %6 = getelementptr inbounds i8, ptr %0, i64 8
  %7 = load atomic i64, ptr %6 acquire, align 8
  %8 = and i64 %7, 9223372036854775807
  br label %3
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.smax.i64(i64, i64) #25

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #26

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define hidden swiftcc void @"$es28__ContiguousArrayStorageBaseCfD"(ptr nocapture swiftself %0) #15 {
  tail call swiftcc void @"$es23_ContiguousArrayStorageCfDs5Int32V_Tg5"(ptr nocapture swiftself %0) #15
  ret void
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define hidden swiftcc void @"$es41__SwiftNativeNSArrayWithContiguousStorageCfD"(ptr nocapture swiftself %0) #15 {
  tail call swiftcc void @"$es23_ContiguousArrayStorageCfDs5Int32V_Tg5"(ptr nocapture swiftself %0) #15
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc range(i64 0, 9223372036854775807) i64 @"$eSa9_getCountSiyFs5Int32V_Tg5"(ptr nocapture readonly %0) local_unnamed_addr #9 {
  %2 = tail call swiftcc range(i64 0, 9223372036854775807) i64 @"$eSa5countSivgs5Int32V_Tg5"(ptr nocapture readonly %0) #9
  ret i64 %2
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swift_slowDealloc(ptr nocapture %0, i64 %1, i64 %2) local_unnamed_addr #15 {
  tail call void @swift_deallocObject(ptr nocapture %0, i64 %1, i64 %2) #15
  ret void
}

attributes #0 = { noinline nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #3 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #6 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #9 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #10 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #11 = { mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #12 = { nounwind }
attributes #13 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #14 = { mustprogress nofree norecurse noreturn nosync nounwind willreturn memory(none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #15 = { mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #16 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #17 = { inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #18 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #19 = { inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #20 = { inlinehint nounwind optsize "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #21 = { nounwind sspreq "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #22 = { mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #23 = { mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #24 = { nofree norecurse nosync nounwind memory(read, inaccessiblemem: none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #25 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #26 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #27 = { noinline }
attributes #28 = { nounwind optsize }
attributes #29 = { noinline nounwind }

!swift.module.flags = !{!0}
!llvm.linker.options = !{}
!llvm.module.flags = !{!1, !2, !3, !4}

!0 = !{!"standard-library", i1 false}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 4, !"Objective-C Garbage Collection", i32 100796160}
!4 = !{i32 1, !"Swift Version", i32 7}
!5 = !{!"branch_weights", !"expected", i32 2000, i32 1}
!6 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!7 = !{i64 0, i64 9223372036854775807}
!8 = distinct !{!8, !9}
!9 = !{!"llvm.loop.unroll.disable"}
!10 = distinct !{!10, !9}
!11 = !{!12, !13, i64 0}
!12 = !{!"EmbeddedHeapObject", !13, i64 0}
!13 = !{!"any pointer", !14, i64 0}
!14 = !{!"omnipotent char", !15, i64 0}
!15 = !{!"Simple C/C++ TBAA"}
!16 = !{!13, !13, i64 0}
