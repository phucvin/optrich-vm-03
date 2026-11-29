; ModuleID = 'examples/llvm_swift/02_swift_swift_arc_cow/producer.ll'
source_filename = "examples/llvm_swift/02_swift_swift_arc_cow/producer.ll"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-none-wasm"

%TSvSg = type <{ [8 x i8] }>

@.str.18.producer.item.init = private unnamed_addr constant [19 x i8] c"producer.item.init\00"
@.str.20.producer.item.deinit = private unnamed_addr constant [21 x i8] c"producer.item.deinit\00"
@.str.23.producer.special.deinit = private unnamed_addr constant [24 x i8] c"producer.special.deinit\00"
@.str.19.producer.buf.deinit = private unnamed_addr constant [20 x i8] c"producer.buf.deinit\00"
@.str.17.producer.item.ptr = private unnamed_addr constant [18 x i8] c"producer.item.ptr\00"
@.str.16.producer.buf.ptr = private unnamed_addr constant [17 x i8] c"producer.buf.ptr\00"
@"$e8Producer4ItemCN" = global <{ ptr, ptr, ptr, ptr, ptr, ptr, ptr }> <{ ptr null, ptr @"$e8Producer4ItemCfD", ptr null, ptr @"$e8Producer4ItemC5values5Int32Vvg", ptr @"$e8Producer4ItemC5values5Int32Vvs", ptr @"$e8Producer4ItemC5values5Int32VvM", ptr @"$e8Producer4ItemC2id5valueACs5Int32V_AGtcfC" }>, align 8
@"$e8Producer11SpecialItemCN" = global <{ ptr, ptr, ptr, ptr, ptr, ptr, ptr, ptr }> <{ ptr @"$e8Producer4ItemCN", ptr @"$e8Producer11SpecialItemCfD", ptr null, ptr @"$e8Producer4ItemC5values5Int32Vvg", ptr @"$e8Producer4ItemC5values5Int32Vvs", ptr @"$e8Producer4ItemC5values5Int32VvM", ptr @"$e8Producer11SpecialItemC2id5valueACs5Int32V_AGtcfC", ptr @"$e8Producer11SpecialItemC2id5value5bonusACs5Int32V_A2HtcfC" }>, align 8
@"$e8Producer9SharedBufCN" = global <{ ptr, ptr, ptr, ptr }> <{ ptr null, ptr @"$e8Producer9SharedBufCfD", ptr null, ptr @"$e8Producer9SharedBufC1x1yACs5Int32V_AGtcfC" }>, align 8
@_swift1_autolink_entries = private constant [0 x i8] zeroinitializer, section ".swift1_autolink_entries", no_sanitize_address, align 8
@llvm.used = appending global [1 x ptr] [ptr @_swift1_autolink_entries], section "llvm.metadata"

; Function Attrs: noinline nounwind
define swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 %0, i64 %1, i8 %2, i32 %3) local_unnamed_addr #0 {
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
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable

15:                                               ; preds = %5
  tail call void asm sideeffect "", "n"(i32 1) #9
  tail call void @llvm.trap()
  unreachable

16:                                               ; preds = %7
  tail call void asm sideeffect "", "n"(i32 2) #9
  tail call void @llvm.trap()
  unreachable

17:                                               ; preds = %9
  tail call void asm sideeffect "", "n"(i32 3) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #1

; Function Attrs: nounwind
declare void @trace_i32(ptr, i32, i32) local_unnamed_addr #2

; Function Attrs: noinline nounwind
define swiftcc void @"$e8Producer9pTrHandleyys12StaticStringV_SVtF"(i64 %0, i64 %1, i8 %2, ptr %3) local_unnamed_addr #0 {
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
  tail call void @trace_handle(ptr nonnull %12, i32 %13, ptr %3)
  ret void

14:                                               ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable

15:                                               ; preds = %5
  tail call void asm sideeffect "", "n"(i32 1) #9
  tail call void @llvm.trap()
  unreachable

16:                                               ; preds = %7
  tail call void asm sideeffect "", "n"(i32 2) #9
  tail call void @llvm.trap()
  unreachable

17:                                               ; preds = %9
  tail call void asm sideeffect "", "n"(i32 3) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nounwind
declare void @trace_handle(ptr, i32, ptr) local_unnamed_addr #2

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc i32 @"$e8Producer4ItemC2ids5Int32Vvg"(ptr nocapture readonly swiftself %0) local_unnamed_addr #3 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i32, ptr %1, align 8
  ret i32 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc i32 @"$e8Producer4ItemC5values5Int32Vvg"(ptr nocapture readonly swiftself %0) #3 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 20
  %2 = load i32, ptr %1, align 4
  ret i32 %2
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #4

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @swift_beginAccess(ptr nocapture readnone %0, ptr nocapture readnone %1, i64 %2, ptr nocapture readnone %3) local_unnamed_addr #5 {
entry:
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc void @"$e8Producer4ItemC5values5Int32Vvs"(i32 %0, ptr nocapture swiftself writeonly %1) #6 {
entry:
  %2 = getelementptr inbounds i8, ptr %1, i64 20
  store i32 %0, ptr %2, align 4
  ret void
}

; Function Attrs: noinline nounwind
define swiftcc { ptr, ptr } @"$e8Producer4ItemC5values5Int32VvM"(ptr noalias dereferenceable(32) %0, ptr swiftself %1) #0 {
coro.return:
  %2 = getelementptr inbounds i8, ptr %1, i64 20
  %3 = insertvalue { ptr, ptr } { ptr @"$e8Producer4ItemC5values5Int32VvM.resume.0", ptr poison }, ptr %2, 1
  ret { ptr, ptr } %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc void @"$e8Producer4ItemC5values5Int32VvM.resume.0"(ptr noalias nocapture nonnull align 8 %0, i1 %1) #7 {
entryresume.0:
  ret void
}

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr nocapture noundef) local_unnamed_addr #8

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @swift_endAccess(ptr nocapture readnone %0) local_unnamed_addr #5 {
entry:
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #4

; Function Attrs: nounwind
define swiftcc noalias noundef ptr @"$e8Producer4ItemC2id5valueACs5Int32V_AGtcfC"(i32 %0, i32 %1, ptr nocapture readnone swiftself %2) #2 {
entry:
  %3 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer4ItemCN", i64 24, i64 7) #9
  %4 = getelementptr inbounds i8, ptr %3, i64 16
  store i32 %0, ptr %4, align 8
  %5 = getelementptr inbounds i8, ptr %3, i64 20
  store i32 %1, ptr %5, align 4
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.18.producer.item.init to i64), i64 18, i8 2, i32 %0)
  ret ptr %3
}

; Function Attrs: nounwind
define noundef ptr @swift_allocObject(ptr %0, i64 %1, i64 %2) local_unnamed_addr #9 {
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
  %12 = call i32 @posix_memalign(ptr nonnull %3, i64 %11, i64 %1) #25
  %13 = load i64, ptr %3, align 8
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %3)
  %14 = icmp eq i64 %13, 0
  br i1 %14, label %18, label %15

15:                                               ; preds = %10
  %16 = inttoptr i64 %13 to ptr
  call fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr nonnull %16, ptr %0) #25
  %.refcount = getelementptr inbounds i8, ptr %16, i64 8
  store i64 1, ptr %.refcount, align 8
  ret ptr %16

17:                                               ; preds = %5
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable

18:                                               ; preds = %10
  call void asm sideeffect "", "n"(i32 1) #9
  call void @llvm.trap()
  unreachable
}

; Function Attrs: nounwind
define swiftcc ptr @"$e8Producer4ItemC2id5valueACs5Int32V_AGtcfc"(i32 %0, i32 %1, ptr returned swiftself writeonly %2) local_unnamed_addr #2 {
entry:
  %3 = getelementptr inbounds i8, ptr %2, i64 16
  store i32 %0, ptr %3, align 8
  %4 = getelementptr inbounds i8, ptr %2, i64 20
  store i32 %1, ptr %4, align 4
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.18.producer.item.init to i64), i64 18, i8 2, i32 %0)
  ret ptr %2
}

; Function Attrs: nounwind
define swiftcc ptr @"$e8Producer4ItemCfd"(ptr readonly returned swiftself %0) local_unnamed_addr #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i32, ptr %1, align 8
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.20.producer.item.deinit to i64), i64 20, i8 2, i32 %2)
  ret ptr %0
}

; Function Attrs: nounwind
define swiftcc void @"$e8Producer4ItemCfD"(ptr nocapture swiftself %0) #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i32, ptr %1, align 8
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.20.producer.item.deinit to i64), i64 20, i8 2, i32 %2)
  %.refcount.i = getelementptr inbounds i8, ptr %0, i64 8
  %3 = load i64, ptr %.refcount.i, align 8
  %4 = icmp sgt i64 %3, -1
  br i1 %4, label %5, label %swift_deallocClassInstance.exit

5:                                                ; preds = %entry
  tail call void @free(ptr nonnull %0) #25
  br label %swift_deallocClassInstance.exit

swift_deallocClassInstance.exit:                  ; preds = %entry, %5
  ret void
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swift_deallocClassInstance(ptr nocapture %0, i64 %1, i64 %2) local_unnamed_addr #10 {
entry:
  %.refcount = getelementptr inbounds i8, ptr %0, i64 8
  %3 = load i64, ptr %.refcount, align 8
  %4 = icmp sgt i64 %3, -1
  br i1 %4, label %5, label %6

5:                                                ; preds = %entry
  tail call void @free(ptr nonnull %0) #25
  br label %6

6:                                                ; preds = %entry, %5
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc i32 @"$e8Producer11SpecialItemC5bonuss5Int32Vvg"(ptr nocapture readonly swiftself %0) local_unnamed_addr #3 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 24
  %2 = load i32, ptr %1, align 8
  ret i32 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc void @"$e8Producer11SpecialItemC5bonuss5Int32Vvs"(i32 %0, ptr nocapture swiftself writeonly %1) local_unnamed_addr #6 {
entry:
  %2 = getelementptr inbounds i8, ptr %1, i64 24
  store i32 %0, ptr %2, align 8
  ret void
}

; Function Attrs: noinline nounwind
define swiftcc { ptr, ptr } @"$e8Producer11SpecialItemC5bonuss5Int32VvM"(ptr noalias dereferenceable(32) %0, ptr swiftself %1) local_unnamed_addr #0 {
coro.return:
  %2 = getelementptr inbounds i8, ptr %1, i64 24
  %3 = insertvalue { ptr, ptr } { ptr @"$e8Producer11SpecialItemC5bonuss5Int32VvM.resume.0", ptr poison }, ptr %2, 1
  ret { ptr, ptr } %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc void @"$e8Producer11SpecialItemC5bonuss5Int32VvM.resume.0"(ptr noalias nocapture nonnull align 8 %0, i1 %1) #7 {
entryresume.0:
  ret void
}

; Function Attrs: nounwind
define swiftcc noalias noundef ptr @"$e8Producer11SpecialItemC2id5value5bonusACs5Int32V_A2HtcfC"(i32 %0, i32 %1, i32 %2, ptr nocapture readnone swiftself %3) #2 {
entry:
  %4 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer11SpecialItemCN", i64 28, i64 7) #9
  %5 = getelementptr inbounds i8, ptr %4, i64 24
  store i32 %2, ptr %5, align 8
  %6 = getelementptr inbounds i8, ptr %4, i64 16
  store i32 %0, ptr %6, align 8
  %7 = getelementptr inbounds i8, ptr %4, i64 20
  store i32 %1, ptr %7, align 4
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.18.producer.item.init to i64), i64 18, i8 2, i32 %0)
  ret ptr %4
}

; Function Attrs: nounwind
define swiftcc ptr @"$e8Producer11SpecialItemC2id5value5bonusACs5Int32V_A2Htcfc"(i32 %0, i32 %1, i32 %2, ptr returned swiftself writeonly %3) local_unnamed_addr #2 {
entry:
  %4 = getelementptr inbounds i8, ptr %3, i64 24
  store i32 %2, ptr %4, align 8
  %5 = getelementptr inbounds i8, ptr %3, i64 16
  store i32 %0, ptr %5, align 8
  %6 = getelementptr inbounds i8, ptr %3, i64 20
  store i32 %1, ptr %6, align 4
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.18.producer.item.init to i64), i64 18, i8 2, i32 %0)
  ret ptr %3
}

; Function Attrs: nounwind
define swiftcc ptr @"$e8Producer11SpecialItemCfd"(ptr readonly returned swiftself %0) local_unnamed_addr #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 24
  %2 = load i32, ptr %1, align 8
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.23.producer.special.deinit to i64), i64 23, i8 2, i32 %2)
  %3 = getelementptr inbounds i8, ptr %0, i64 16
  %4 = load i32, ptr %3, align 8
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.20.producer.item.deinit to i64), i64 20, i8 2, i32 %4)
  ret ptr %0
}

; Function Attrs: nounwind
define swiftcc void @"$e8Producer11SpecialItemCfD"(ptr nocapture swiftself %0) #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 24
  %2 = load i32, ptr %1, align 8
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.23.producer.special.deinit to i64), i64 23, i8 2, i32 %2)
  %3 = getelementptr inbounds i8, ptr %0, i64 16
  %4 = load i32, ptr %3, align 8
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.20.producer.item.deinit to i64), i64 20, i8 2, i32 %4)
  %.refcount.i = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load i64, ptr %.refcount.i, align 8
  %6 = icmp sgt i64 %5, -1
  br i1 %6, label %7, label %swift_deallocClassInstance.exit

7:                                                ; preds = %entry
  tail call void @free(ptr nonnull %0) #25
  br label %swift_deallocClassInstance.exit

swift_deallocClassInstance.exit:                  ; preds = %entry, %7
  ret void
}

; Function Attrs: noreturn nounwind
define swiftcc noundef ptr @"$e8Producer11SpecialItemC2id5valueACs5Int32V_AGtcfC"(i32 %0, i32 %1, ptr nocapture readnone swiftself %2) #11 {
entry:
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc void @"$e8Producer9SharedBufC1xs5Int32Vvs"(i32 %0, ptr nocapture swiftself writeonly %1) local_unnamed_addr #6 {
entry:
  %2 = getelementptr inbounds i8, ptr %1, i64 16
  store i32 %0, ptr %2, align 8
  ret void
}

; Function Attrs: noinline nounwind
define swiftcc { ptr, ptr } @"$e8Producer9SharedBufC1xs5Int32VvM"(ptr noalias dereferenceable(32) %0, ptr swiftself %1) local_unnamed_addr #0 {
coro.return:
  %2 = getelementptr inbounds i8, ptr %1, i64 16
  %3 = insertvalue { ptr, ptr } { ptr @"$e8Producer9SharedBufC1xs5Int32VvM.resume.0", ptr poison }, ptr %2, 1
  ret { ptr, ptr } %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc void @"$e8Producer9SharedBufC1xs5Int32VvM.resume.0"(ptr noalias nocapture nonnull align 8 %0, i1 %1) #7 {
entryresume.0:
  ret void
}

; Function Attrs: noinline nounwind
define swiftcc { ptr, ptr } @"$e8Producer9SharedBufC1ys5Int32VvM"(ptr noalias dereferenceable(32) %0, ptr swiftself %1) local_unnamed_addr #0 {
coro.return:
  %2 = getelementptr inbounds i8, ptr %1, i64 20
  %3 = insertvalue { ptr, ptr } { ptr @"$e8Producer9SharedBufC1ys5Int32VvM.resume.0", ptr poison }, ptr %2, 1
  ret { ptr, ptr } %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define internal swiftcc void @"$e8Producer9SharedBufC1ys5Int32VvM.resume.0"(ptr noalias nocapture nonnull align 8 %0, i1 %1) #7 {
entryresume.0:
  ret void
}

; Function Attrs: nounwind
define swiftcc noalias noundef ptr @"$e8Producer9SharedBufC1x1yACs5Int32V_AGtcfC"(i32 %0, i32 %1, ptr nocapture readnone swiftself %2) #2 {
entry:
  %3 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer9SharedBufCN", i64 24, i64 7) #9
  %4 = getelementptr inbounds i8, ptr %3, i64 16
  store i32 %0, ptr %4, align 8
  %5 = getelementptr inbounds i8, ptr %3, i64 20
  store i32 %1, ptr %5, align 4
  ret ptr %3
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc ptr @"$e8Producer9SharedBufC1x1yACs5Int32V_AGtcfc"(i32 %0, i32 %1, ptr returned swiftself writeonly %2) local_unnamed_addr #6 {
entry:
  %3 = getelementptr inbounds i8, ptr %2, i64 16
  store i32 %0, ptr %3, align 8
  %4 = getelementptr inbounds i8, ptr %2, i64 20
  store i32 %1, ptr %4, align 4
  ret ptr %2
}

; Function Attrs: nounwind
define swiftcc ptr @"$e8Producer9SharedBufCfd"(ptr readonly returned swiftself %0) local_unnamed_addr #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i32, ptr %1, align 8
  %3 = getelementptr inbounds i8, ptr %0, i64 20
  %4 = load i32, ptr %3, align 4
  %5 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %2, i32 %4)
  %6 = extractvalue { i32, i1 } %5, 1
  br i1 %6, label %9, label %7, !prof !6

7:                                                ; preds = %entry
  %8 = extractvalue { i32, i1 } %5, 0
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.19.producer.buf.deinit to i64), i64 19, i8 2, i32 %8)
  ret ptr %0

9:                                                ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #12

; Function Attrs: nounwind
define swiftcc void @"$e8Producer9SharedBufCfD"(ptr nocapture swiftself %0) #2 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 16
  %2 = load i32, ptr %1, align 8
  %3 = getelementptr inbounds i8, ptr %0, i64 20
  %4 = load i32, ptr %3, align 4
  %5 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %2, i32 %4)
  %6 = extractvalue { i32, i1 } %5, 1
  br i1 %6, label %12, label %7, !prof !6

7:                                                ; preds = %entry
  %8 = extractvalue { i32, i1 } %5, 0
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.19.producer.buf.deinit to i64), i64 19, i8 2, i32 %8)
  %.refcount.i = getelementptr inbounds i8, ptr %0, i64 8
  %9 = load i64, ptr %.refcount.i, align 8
  %10 = icmp sgt i64 %9, -1
  br i1 %10, label %11, label %swift_deallocClassInstance.exit

11:                                               ; preds = %7
  tail call void @free(ptr nonnull %0) #25
  br label %swift_deallocClassInstance.exit

swift_deallocClassInstance.exit:                  ; preds = %7, %11
  ret void

12:                                               ; preds = %entry
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nounwind
define noundef ptr @producer_make_item(i32 %0, i32 %1, i32 %2) local_unnamed_addr #2 {
entry:
  %3 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer11SpecialItemCN", i64 28, i64 7) #9
  %4 = getelementptr inbounds i8, ptr %3, i64 24
  store i32 %2, ptr %4, align 8
  %5 = getelementptr inbounds i8, ptr %3, i64 16
  store i32 %0, ptr %5, align 8
  %6 = getelementptr inbounds i8, ptr %3, i64 20
  store i32 %1, ptr %6, align 4
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.18.producer.item.init to i64), i64 18, i8 2, i32 %0) #25
  tail call swiftcc void @"$e8Producer9pTrHandleyys12StaticStringV_SVtF"(i64 ptrtoint (ptr @.str.17.producer.item.ptr to i64), i64 17, i8 2, ptr %3) #25
  ret ptr %3
}

; Function Attrs: nounwind
define swiftcc noundef ptr @"$e8Producer16producerMakeItemySvs5Int32V_A2DtF"(i32 %0, i32 %1, i32 %2) local_unnamed_addr #2 {
entry:
  %3 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer11SpecialItemCN", i64 28, i64 7) #9
  %4 = getelementptr inbounds i8, ptr %3, i64 24
  store i32 %2, ptr %4, align 8
  %5 = getelementptr inbounds i8, ptr %3, i64 16
  store i32 %0, ptr %5, align 8
  %6 = getelementptr inbounds i8, ptr %3, i64 20
  store i32 %1, ptr %6, align 4
  tail call swiftcc void @"$e8Producer6pTrI32yys12StaticStringV_s5Int32VtF"(i64 ptrtoint (ptr @.str.18.producer.item.init to i64), i64 18, i8 2, i32 %0)
  tail call swiftcc void @"$e8Producer9pTrHandleyys12StaticStringV_SVtF"(i64 ptrtoint (ptr @.str.17.producer.item.ptr to i64), i64 17, i8 2, ptr %3)
  ret ptr %3
}

; Function Attrs: nounwind
define noundef ptr @producer_make_buf(i32 %0, i32 %1) local_unnamed_addr #2 {
entry:
  %2 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer9SharedBufCN", i64 24, i64 7) #9
  %3 = getelementptr inbounds i8, ptr %2, i64 16
  store i32 %0, ptr %3, align 8
  %4 = getelementptr inbounds i8, ptr %2, i64 20
  store i32 %1, ptr %4, align 4
  tail call swiftcc void @"$e8Producer9pTrHandleyys12StaticStringV_SVtF"(i64 ptrtoint (ptr @.str.16.producer.buf.ptr to i64), i64 16, i8 2, ptr %2) #25
  ret ptr %2
}

; Function Attrs: nounwind
define swiftcc noundef ptr @"$e8Producer15producerMakeBufySvs5Int32V_ADtF"(i32 %0, i32 %1) local_unnamed_addr #2 {
entry:
  %2 = tail call noalias ptr @swift_allocObject(ptr nonnull @"$e8Producer9SharedBufCN", i64 24, i64 7) #9
  %3 = getelementptr inbounds i8, ptr %2, i64 16
  store i32 %0, ptr %3, align 8
  %4 = getelementptr inbounds i8, ptr %2, i64 20
  store i32 %1, ptr %4, align 4
  tail call swiftcc void @"$e8Producer9pTrHandleyys12StaticStringV_SVtF"(i64 ptrtoint (ptr @.str.16.producer.buf.ptr to i64), i64 16, i8 2, ptr %2)
  ret ptr %2
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define void @producer_retain_buf(ptr %0) local_unnamed_addr #13 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond.i = and i1 %1, %2
  br i1 %or.cond.i, label %3, label %swift_retain.exit

3:                                                ; preds = %entry
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load atomic i64, ptr %4 monotonic, align 8
  %6 = and i64 %5, 9223372036854775807
  %7 = icmp eq i64 %6, 9223372036854775807
  br i1 %7, label %swift_retain.exit, label %8

8:                                                ; preds = %3
  %9 = atomicrmw add ptr %4, i64 1 monotonic, align 8
  br label %swift_retain.exit

swift_retain.exit:                                ; preds = %entry, %3, %8
  ret void
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define ptr @swift_retain(ptr returned %0) local_unnamed_addr #14 {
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

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define swiftcc void @"$e8Producer17producerRetainBufyySvF"(ptr %0) local_unnamed_addr #13 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond.i = and i1 %1, %2
  br i1 %or.cond.i, label %3, label %swift_retain.exit

3:                                                ; preds = %entry
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load atomic i64, ptr %4 monotonic, align 8
  %6 = and i64 %5, 9223372036854775807
  %7 = icmp eq i64 %6, 9223372036854775807
  br i1 %7, label %swift_retain.exit, label %8

8:                                                ; preds = %3
  %9 = atomicrmw add ptr %4, i64 1 monotonic, align 8
  br label %swift_retain.exit

swift_retain.exit:                                ; preds = %entry, %3, %8
  ret void
}

; Function Attrs: nounwind
define void @producer_release_buf(ptr %0) local_unnamed_addr #2 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond.i = and i1 %1, %2
  br i1 %or.cond.i, label %3, label %swift_retain.exit

3:                                                ; preds = %entry
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load atomic i64, ptr %4 monotonic, align 8
  %6 = and i64 %5, 9223372036854775807
  %7 = icmp eq i64 %6, 9223372036854775807
  br i1 %7, label %swift_retain.exit, label %8

8:                                                ; preds = %3
  %9 = atomicrmw add ptr %4, i64 1 monotonic, align 8
  br label %swift_retain.exit

swift_retain.exit:                                ; preds = %entry, %3, %8
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) #25
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) #25
  ret void
}

; Function Attrs: nounwind
define void @swift_release(ptr %0) local_unnamed_addr #9 {
entry:
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) #25
  ret void
}

; Function Attrs: nounwind
define swiftcc void @"$e8Producer18producerReleaseBufyySvF"(ptr %0) local_unnamed_addr #2 {
entry:
  %1 = icmp ne ptr %0, null
  %2 = icmp sgt ptr %0, inttoptr (i64 -1 to ptr)
  %or.cond.i = and i1 %1, %2
  br i1 %or.cond.i, label %3, label %swift_retain.exit

3:                                                ; preds = %entry
  %4 = getelementptr inbounds i8, ptr %0, i64 8
  %5 = load atomic i64, ptr %4 monotonic, align 8
  %6 = and i64 %5, 9223372036854775807
  %7 = icmp eq i64 %6, 9223372036854775807
  br i1 %7, label %swift_retain.exit, label %8

8:                                                ; preds = %3
  %9 = atomicrmw add ptr %4, i64 1 monotonic, align 8
  br label %swift_retain.exit

swift_retain.exit:                                ; preds = %entry, %3, %8
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) #25
  tail call swiftcc void @"$es13swift_release6objectyBp_tF"(ptr %0) #25
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #12

; Function Attrs: nofree nounwind
declare i32 @posix_memalign(ptr, i64, i64) local_unnamed_addr #15

; Function Attrs: inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: write)
define internal fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr nocapture noundef writeonly %object, ptr noundef %metadata) unnamed_addr #16 {
entry:
  store ptr %metadata, ptr %object, align 8, !tbaa !7
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define noundef ptr @swift_initStackObject(ptr %0, ptr returned writeonly %1) local_unnamed_addr #6 {
entry:
  tail call fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr %1, ptr %0) #25
  %.refcount = getelementptr inbounds i8, ptr %1, i64 8
  store i64 -9223372036854775807, ptr %.refcount, align 8
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define noundef ptr @swift_initStaticObject(ptr %0, ptr returned writeonly %1) local_unnamed_addr #6 {
entry:
  tail call fastcc void @_swift_embedded_set_heap_object_metadata_pointer(ptr %1, ptr %0) #25
  %.refcount = getelementptr inbounds i8, ptr %1, i64 8
  store i64 -1, ptr %.refcount, align 8
  ret ptr %1
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swift_deallocObject(ptr nocapture %0, i64 %1, i64 %2) local_unnamed_addr #17 {
entry:
  tail call void @free(ptr %0) #25
  ret void
}

; Function Attrs: nounwind
define void @swift_deallocPartialClassInstance(ptr %0, ptr readnone %1, i64 %2, i64 %3) local_unnamed_addr #2 {
entry:
  %4 = tail call fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr %0) #25
  %5 = icmp eq ptr %4, %1
  br i1 %5, label %._crit_edge, label %.lr.ph

.lr.ph:                                           ; preds = %entry, %.lr.ph
  %6 = phi ptr [ %9, %.lr.ph ], [ %4, %entry ]
  tail call fastcc void @_swift_embedded_invoke_heap_object_optional_ivardestroyer(ptr %0, ptr %6) #25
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
define internal fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr nocapture noundef readonly %object) unnamed_addr #18 {
entry:
  %0 = load ptr, ptr %object, align 8, !tbaa !7
  ret ptr %0
}

; Function Attrs: inlinehint nounwind optsize
define internal fastcc void @_swift_embedded_invoke_heap_object_optional_ivardestroyer(ptr noundef %object, ptr nocapture noundef readonly %metadata) unnamed_addr #19 {
entry:
  %arrayidx = getelementptr inbounds i8, ptr %metadata, i64 16
  %0 = load ptr, ptr %arrayidx, align 8, !tbaa !12
  %tobool.not = icmp eq ptr %0, null
  br i1 %tobool.not, label %if.end, label %if.then

if.then:                                          ; preds = %entry
  tail call swiftcc void %0(ptr noundef swiftself %object) #26
  br label %if.end

if.end:                                           ; preds = %if.then, %entry
  ret void
}

; Function Attrs: nounwind sspreq
define ptr @swift_slowAlloc(i64 %0, i64 %1) local_unnamed_addr #20 {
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
  %11 = call i32 @posix_memalign(ptr nonnull %2, i64 %10, i64 %0) #25
  %12 = load i64, ptr %2, align 8
  call void @llvm.lifetime.end.p0(i64 8, ptr nonnull %2)
  %13 = inttoptr i64 %12 to ptr
  ret ptr %13

14:                                               ; preds = %4
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define swiftcc void @swift_willThrow(ptr nocapture readnone swiftself %0, ptr noalias nocapture readnone swifterror dereferenceable(8) %1) local_unnamed_addr #7 {
entry:
  ret void
}

; Function Attrs: noreturn nounwind
define swiftcc void @swift_errorInMain(ptr nocapture readnone %0) local_unnamed_addr #11 {
entry:
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: noreturn nounwind
define swiftcc void @swift_unexpectedError(ptr %0, ptr nocapture readnone %1, i64 %2, i1 %3, i64 %4) local_unnamed_addr #11 {
entry:
  tail call void @swift_release(ptr %0) #9
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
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
  %18 = load ptr, ptr %0, align 8, !tbaa !7
  %arrayidx.i = getelementptr inbounds i8, ptr %18, i64 8
  %19 = load ptr, ptr %arrayidx.i, align 8, !tbaa !12
  tail call swiftcc void %19(ptr noundef nonnull swiftself %0) #26
  br label %20

20:                                               ; preds = %12, %entry, %3, %16
  ret void

21:                                               ; preds = %8
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #12

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define ptr @swift_retain_n(ptr returned %0, i32 %1) local_unnamed_addr #13 {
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
  tail call swiftcc void @"$es15swift_release_n6object1nyBp_s6UInt32VtF"(ptr %0, i32 %1) #25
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
  %20 = load ptr, ptr %0, align 8, !tbaa !7
  %arrayidx.i = getelementptr inbounds i8, ptr %20, i64 8
  %21 = load ptr, ptr %arrayidx.i, align 8, !tbaa !12
  tail call swiftcc void %21(ptr noundef nonnull swiftself %0) #26
  br label %22

22:                                               ; preds = %14, %entry, %4, %18
  ret void

23:                                               ; preds = %9
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(none)
define void @swift_setDeallocating(ptr nocapture readnone %0) local_unnamed_addr #7 {
entry:
  ret void
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define ptr @swift_bridgeObjectRetain_n(ptr %0, i32 %1) local_unnamed_addr #21 {
entry:
  %2 = tail call swiftcc ptr @"$es26swift_bridgeObjectRetain_n6object1nBpBp_s6UInt32VtF"(ptr %0, i32 %1) #25
  ret ptr %2
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define hidden swiftcc ptr @"$es26swift_bridgeObjectRetain_n6object1nBpBp_s6UInt32VtF"(ptr %0, i32 %1) local_unnamed_addr #21 {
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
  tail call swiftcc void @"$es27swift_bridgeObjectRelease_n6object1nyBp_s6UInt32VtF"(ptr %0, i32 %1) #25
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
  %24 = load ptr, ptr %8, align 8, !tbaa !7
  %arrayidx.i = getelementptr inbounds i8, ptr %24, i64 8
  %25 = load ptr, ptr %arrayidx.i, align 8, !tbaa !12
  tail call swiftcc void %25(ptr noundef nonnull swiftself %8) #26
  br label %6

26:                                               ; preds = %13
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define ptr @swift_bridgeObjectRetain(ptr %0) local_unnamed_addr #21 {
entry:
  %1 = tail call swiftcc ptr @"$es24swift_bridgeObjectRetain6objectBpBp_tF"(ptr %0) #25
  ret ptr %1
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none)
define hidden swiftcc ptr @"$es24swift_bridgeObjectRetain6objectBpBp_tF"(ptr %0) local_unnamed_addr #21 {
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
  tail call swiftcc void @"$es25swift_bridgeObjectRelease6objectyBp_tF"(ptr %0) #25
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
  %22 = load ptr, ptr %7, align 8, !tbaa !7
  %arrayidx.i = getelementptr inbounds i8, ptr %22, i64 8
  %23 = load ptr, ptr %arrayidx.i, align 8, !tbaa !12
  tail call swiftcc void %23(ptr noundef nonnull swiftself %7) #26
  br label %5

24:                                               ; preds = %12
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define zeroext i1 @swift_isUniquelyReferenced_native(ptr readonly %0) local_unnamed_addr #13 {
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

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define zeroext i1 @swift_isUniquelyReferenced_nonNull_native(ptr nocapture readonly %0) local_unnamed_addr #13 {
entry:
  %1 = getelementptr inbounds i8, ptr %0, i64 8
  %2 = load atomic i64, ptr %1 acquire, align 8
  %3 = icmp eq i64 %2, 1
  ret i1 %3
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
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable

13:                                               ; preds = %8
  tail call void asm sideeffect "", "n"(i32 1) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: nofree norecurse nosync nounwind memory(read, inaccessiblemem: none)
define noundef ptr @swift_dynamicCastClass(ptr readonly %0, ptr readnone %1) local_unnamed_addr #22 {
entry:
  %2 = tail call fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr %0) #25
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
  %5 = tail call fastcc ptr @_swift_embedded_get_heap_object_metadata_pointer(ptr %0) #25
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
  tail call void asm sideeffect "", "n"(i32 0) #9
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
  tail call void %1(ptr %2) #27
  store atomic i64 -1, ptr %0 release, align 8
  br label %.loopexit

.preheader:                                       ; preds = %5, %.preheader
  %9 = load atomic i64, ptr %0 acquire, align 8
  %10 = icmp slt i64 %9, 0
  br i1 %10, label %.loopexit, label %.preheader
}

; Function Attrs: noreturn nounwind
define void @swift_deletedMethodError() local_unnamed_addr #11 {
entry:
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: noinline nounwind
define void @swift_clearSensitive(ptr nocapture writeonly %0, i64 %1) local_unnamed_addr #0 {
entry:
  tail call swiftcc void @"$es20swift_clearSensitive3buf6nbytesySv_SitF"(ptr %0, i64 %1) #25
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
  tail call void asm sideeffect "", "n"(i32 0) #9
  tail call void @llvm.trap()
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite)
define range(i64 0, -9223372036854775808) i64 @swift_retainCount(ptr readonly %0) local_unnamed_addr #13 {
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
declare i64 @llvm.smax.i64(i64, i64) #23

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #24

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write)
define swiftcc void @"$e8Producer9SharedBufC1ys5Int32Vvs"(i32 %0, ptr nocapture swiftself writeonly %1) local_unnamed_addr #6 {
  tail call swiftcc void @"$e8Producer4ItemC5values5Int32Vvs"(i32 %0, ptr nocapture swiftself writeonly %1) #6
  ret void
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc i32 @"$e8Producer9SharedBufC1xs5Int32Vvg"(ptr nocapture readonly swiftself %0) local_unnamed_addr #3 {
  %2 = tail call swiftcc i32 @"$e8Producer4ItemC2ids5Int32Vvg"(ptr nocapture readonly swiftself %0) #3
  ret i32 %2
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define swiftcc i32 @"$e8Producer9SharedBufC1ys5Int32Vvg"(ptr nocapture readonly swiftself %0) local_unnamed_addr #3 {
  %2 = tail call swiftcc i32 @"$e8Producer4ItemC5values5Int32Vvg"(ptr nocapture readonly swiftself %0) #3
  ret i32 %2
}

; Function Attrs: mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
define void @swift_slowDealloc(ptr nocapture %0, i64 %1, i64 %2) local_unnamed_addr #17 {
  tail call void @swift_deallocObject(ptr nocapture %0, i64 %1, i64 %2) #17
  ret void
}

; Function Attrs: noreturn nounwind
define swiftcc noundef ptr @"$e8Producer11SpecialItemC2id5valueACs5Int32V_AGtcfc"(i32 %0, i32 %1, ptr nocapture readnone swiftself %2) local_unnamed_addr #11 {
  %4 = tail call swiftcc noundef ptr @"$e8Producer11SpecialItemC2id5valueACs5Int32V_AGtcfC"(i32 %0, i32 %1, ptr nocapture readnone swiftself %2) #11
  ret ptr %4
}

attributes #0 = { noinline nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #1 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #3 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) }
attributes #6 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #7 = { mustprogress nofree norecurse nosync nounwind willreturn memory(none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #8 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #9 = { nounwind }
attributes #10 = { mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #11 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #12 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #13 = { mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #14 = { mustprogress nofree norecurse nounwind willreturn memory(argmem: readwrite) }
attributes #15 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #16 = { inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #17 = { mustprogress nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #18 = { inlinehint mustprogress nofree norecurse nosync nounwind optsize willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #19 = { inlinehint nounwind optsize "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #20 = { nounwind sspreq "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #21 = { mustprogress nofree norecurse nounwind willreturn memory(readwrite, inaccessiblemem: none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #22 = { nofree norecurse nosync nounwind memory(read, inaccessiblemem: none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="generic" "target-features"="+multivalue,+mutable-globals,+reference-types,+sign-ext" }
attributes #23 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #24 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #25 = { noinline }
attributes #26 = { nounwind optsize }
attributes #27 = { noinline nounwind }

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
!7 = !{!8, !9, i64 0}
!8 = !{!"EmbeddedHeapObject", !9, i64 0}
!9 = !{!"any pointer", !10, i64 0}
!10 = !{!"omnipotent char", !11, i64 0}
!11 = !{!"Simple C/C++ TBAA"}
!12 = !{!9, !9, i64 0}
