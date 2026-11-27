; ModuleID = 'dsu.f782b5d820e53e54-cgu.0'
source_filename = "dsu.f782b5d820e53e54-cgu.0"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i8:8:32-i16:16:32-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "aarch64-unknown-linux-gnu"

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable
define noundef i32 @dsu_components(ptr nofree noundef readonly captures(none) %dsu) unnamed_addr #0 !guid !4 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %dsu, i64 20
  %_0 = load i32, ptr %0, align 4, !noundef !5
  ret i32 %_0
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define noundef i32 @dsu_find(ptr nofree noundef readonly captures(none) %dsu, i32 noundef %0) unnamed_addr #1 !guid !6 {
start:
  %parent = load ptr, ptr %dsu, align 8, !noundef !5
  br label %bb1

bb1:                                              ; preds = %bb1, %start
  %root.sroa.0.0 = phi i32 [ %0, %start ], [ %_5, %bb1 ]
  %_7 = zext i32 %root.sroa.0.0 to i64
  %_6 = getelementptr inbounds nuw [4 x i8], ptr %parent, i64 %_7
  %_5 = load i32, ptr %_6, align 4, !noundef !5
  %_4.not = icmp eq i32 %_5, %root.sroa.0.0
  br i1 %_4.not, label %bb4.preheader, label %bb1

bb4.preheader:                                    ; preds = %bb1
  %_159 = zext i32 %0 to i64
  %_1410 = getelementptr inbounds nuw [4 x i8], ptr %parent, i64 %_159
  %_1311 = load i32, ptr %_1410, align 4, !noundef !5
  %_12.not12 = icmp eq i32 %_1311, %root.sroa.0.0
  br i1 %_12.not12, label %bb6, label %bb5

bb6:                                              ; preds = %bb5, %bb4.preheader
  ret i32 %root.sroa.0.0

bb5:                                              ; preds = %bb4.preheader, %bb5
  %_1314 = phi i32 [ %_13, %bb5 ], [ %_1311, %bb4.preheader ]
  %_1413 = phi ptr [ %_14, %bb5 ], [ %_1410, %bb4.preheader ]
  store i32 %root.sroa.0.0, ptr %_1413, align 4
  %_15 = zext i32 %_1314 to i64
  %_14 = getelementptr inbounds nuw [4 x i8], ptr %parent, i64 %_15
  %_13 = load i32, ptr %_14, align 4, !noundef !5
  %_12.not = icmp eq i32 %_13, %root.sroa.0.0
  br i1 %_12.not, label %bb6, label %bb5
}

; Function Attrs: nounwind uwtable
define void @dsu_free(ptr noundef %dsu) unnamed_addr #2 !guid !7 {
start:
  %_4 = load ptr, ptr %dsu, align 8, !noundef !5
  tail call void @optrich_free(ptr noundef %_4) #3
  %0 = getelementptr inbounds nuw i8, ptr %dsu, i64 8
  %_7 = load ptr, ptr %0, align 8, !noundef !5
  tail call void @optrich_free(ptr noundef %_7) #3
  tail call void @optrich_free(ptr noundef nonnull %dsu) #3
  ret void
}

; Function Attrs: nounwind uwtable
define noundef ptr @dsu_new(i32 noundef %n) unnamed_addr #2 !guid !8 {
start:
  %_2 = tail call noundef ptr @optrich_alloc(i64 noundef 24) #3
  %_4 = zext i32 %n to i64
  %bytes = shl nuw nsw i64 %_4, 2
  %_6 = tail call noundef ptr @optrich_alloc(i64 noundef %bytes) #3
  %_8 = tail call noundef ptr @optrich_alloc(i64 noundef %bytes) #3
  %_105.not = icmp eq i32 %n, 0
  br i1 %_105.not, label %bb6, label %bb5

bb6:                                              ; preds = %bb5, %start
  store ptr %_6, ptr %_2, align 8
  %0 = getelementptr inbounds nuw i8, ptr %_2, i64 8
  store ptr %_8, ptr %0, align 8
  %1 = getelementptr inbounds nuw i8, ptr %_2, i64 16
  store i32 %n, ptr %1, align 8
  %2 = getelementptr inbounds nuw i8, ptr %_2, i64 20
  store i32 %n, ptr %2, align 4
  ret ptr %_2

bb5:                                              ; preds = %start, %bb5
  %indvars.iv = phi i64 [ %indvars.iv.next, %bb5 ], [ 0, %start ]
  %_13 = getelementptr inbounds nuw [4 x i8], ptr %_6, i64 %indvars.iv
  %3 = trunc nuw i64 %indvars.iv to i32
  store i32 %3, ptr %_13, align 4
  %_16 = getelementptr inbounds nuw [4 x i8], ptr %_8, i64 %indvars.iv
  store i32 0, ptr %_16, align 4
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, %_4
  br i1 %exitcond.not, label %bb6, label %bb5
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define noundef range(i32 0, 2) i32 @dsu_union(ptr nofree noundef captures(none) %dsu, i32 noundef %a, i32 noundef %b) unnamed_addr #1 !guid !9 {
start:
  %parent.i = load ptr, ptr %dsu, align 8, !noundef !5
  br label %bb1.i

bb1.i:                                            ; preds = %bb1.i, %start
  %root.sroa.0.0.i = phi i32 [ %a, %start ], [ %_5.i, %bb1.i ]
  %_7.i = zext i32 %root.sroa.0.0.i to i64
  %_6.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i, i64 %_7.i
  %_5.i = load i32, ptr %_6.i, align 4, !noundef !5
  %_4.not.i = icmp eq i32 %_5.i, %root.sroa.0.0.i
  br i1 %_4.not.i, label %bb4.preheader.i, label %bb1.i

bb4.preheader.i:                                  ; preds = %bb1.i
  %_159.i = zext i32 %a to i64
  %_1410.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i, i64 %_159.i
  %_1311.i = load i32, ptr %_1410.i, align 4, !noundef !5
  %_12.not12.i = icmp eq i32 %_1311.i, %root.sroa.0.0.i
  br i1 %_12.not12.i, label %dsu_find.exit, label %bb5.i

bb5.i:                                            ; preds = %bb4.preheader.i, %bb5.i
  %_1314.i = phi i32 [ %_13.i, %bb5.i ], [ %_1311.i, %bb4.preheader.i ]
  %_1413.i = phi ptr [ %_14.i, %bb5.i ], [ %_1410.i, %bb4.preheader.i ]
  store i32 %root.sroa.0.0.i, ptr %_1413.i, align 4
  %_15.i = zext i32 %_1314.i to i64
  %_14.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i, i64 %_15.i
  %_13.i = load i32, ptr %_14.i, align 4, !noundef !5
  %_12.not.i = icmp eq i32 %_13.i, %root.sroa.0.0.i
  br i1 %_12.not.i, label %dsu_find.exit.loopexit, label %bb5.i

dsu_find.exit.loopexit:                           ; preds = %bb5.i
  %parent.i1.pre = load ptr, ptr %dsu, align 8
  br label %dsu_find.exit

dsu_find.exit:                                    ; preds = %dsu_find.exit.loopexit, %bb4.preheader.i
  %parent.i1 = phi ptr [ %parent.i1.pre, %dsu_find.exit.loopexit ], [ %parent.i, %bb4.preheader.i ]
  br label %bb1.i2

bb1.i2:                                           ; preds = %bb1.i2, %dsu_find.exit
  %root.sroa.0.0.i3 = phi i32 [ %b, %dsu_find.exit ], [ %_5.i6, %bb1.i2 ]
  %_7.i4 = zext i32 %root.sroa.0.0.i3 to i64
  %_6.i5 = getelementptr inbounds nuw [4 x i8], ptr %parent.i1, i64 %_7.i4
  %_5.i6 = load i32, ptr %_6.i5, align 4, !noundef !5
  %_4.not.i7 = icmp eq i32 %_5.i6, %root.sroa.0.0.i3
  br i1 %_4.not.i7, label %bb4.preheader.i8, label %bb1.i2

bb4.preheader.i8:                                 ; preds = %bb1.i2
  %_159.i9 = zext i32 %b to i64
  %_1410.i10 = getelementptr inbounds nuw [4 x i8], ptr %parent.i1, i64 %_159.i9
  %_1311.i11 = load i32, ptr %_1410.i10, align 4, !noundef !5
  %_12.not12.i12 = icmp eq i32 %_1311.i11, %root.sroa.0.0.i3
  br i1 %_12.not12.i12, label %dsu_find.exit20, label %bb5.i13

bb5.i13:                                          ; preds = %bb4.preheader.i8, %bb5.i13
  %_1314.i14 = phi i32 [ %_13.i18, %bb5.i13 ], [ %_1311.i11, %bb4.preheader.i8 ]
  %_1413.i15 = phi ptr [ %_14.i17, %bb5.i13 ], [ %_1410.i10, %bb4.preheader.i8 ]
  store i32 %root.sroa.0.0.i3, ptr %_1413.i15, align 4
  %_15.i16 = zext i32 %_1314.i14 to i64
  %_14.i17 = getelementptr inbounds nuw [4 x i8], ptr %parent.i1, i64 %_15.i16
  %_13.i18 = load i32, ptr %_14.i17, align 4, !noundef !5
  %_12.not.i19 = icmp eq i32 %_13.i18, %root.sroa.0.0.i3
  br i1 %_12.not.i19, label %dsu_find.exit20, label %bb5.i13

dsu_find.exit20:                                  ; preds = %bb5.i13, %bb4.preheader.i8
  %_6 = icmp eq i32 %root.sroa.0.0.i, %root.sroa.0.0.i3
  br i1 %_6, label %bb11, label %bb4

bb4:                                              ; preds = %dsu_find.exit20
  %parent = load ptr, ptr %dsu, align 8, !noundef !5
  %0 = getelementptr inbounds nuw i8, ptr %dsu, i64 8
  %rank = load ptr, ptr %0, align 8, !noundef !5
  %_10 = getelementptr inbounds nuw [4 x i8], ptr %rank, i64 %_7.i
  %rka = load i32, ptr %_10, align 4, !noundef !5
  %_13 = getelementptr inbounds nuw [4 x i8], ptr %rank, i64 %_7.i4
  %rkb = load i32, ptr %_13, align 4, !noundef !5
  %_15 = icmp ult i32 %rka, %rkb
  br i1 %_15, label %bb5, label %bb6

bb6:                                              ; preds = %bb4
  %_17 = icmp ugt i32 %rka, %rkb
  %_18 = getelementptr inbounds nuw [4 x i8], ptr %parent, i64 %_7.i4
  store i32 %root.sroa.0.0.i, ptr %_18, align 4
  br i1 %_17, label %bb10, label %bb8

bb5:                                              ; preds = %bb4
  %_16 = getelementptr inbounds nuw [4 x i8], ptr %parent, i64 %_7.i
  store i32 %root.sroa.0.0.i3, ptr %_16, align 4
  br label %bb10

bb8:                                              ; preds = %bb6
  %1 = add i32 %rka, 1
  store i32 %1, ptr %_10, align 4
  br label %bb10

bb10:                                             ; preds = %bb6, %bb8, %bb5
  %2 = getelementptr inbounds nuw i8, ptr %dsu, i64 20
  %3 = load i32, ptr %2, align 4, !noundef !5
  %4 = add i32 %3, -1
  store i32 %4, ptr %2, align 4
  br label %bb11

bb11:                                             ; preds = %dsu_find.exit20, %bb10
  %_0.sroa.0.0 = phi i32 [ 1, %bb10 ], [ 0, %dsu_find.exit20 ]
  ret i32 %_0.sroa.0.0
}

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define noundef i32 @dsu_union_batch(ptr nofree noundef captures(none) %dsu, ptr nofree noundef readonly captures(none) %edges_ptr, i32 noundef %len) unnamed_addr #1 !guid !10 {
start:
  %_55.not = icmp eq i32 %len, 0
  br i1 %_55.not, label %bb7, label %bb2.lr.ph

bb2.lr.ph:                                        ; preds = %start
  %0 = getelementptr inbounds nuw i8, ptr %dsu, i64 8
  %1 = getelementptr inbounds nuw i8, ptr %dsu, i64 20
  %wide.trip.count = zext i32 %len to i64
  br label %bb2

bb7:                                              ; preds = %bb1, %start
  %merged.sroa.0.0.lcssa = phi i32 [ 0, %start ], [ %7, %bb1 ]
  ret i32 %merged.sroa.0.0.lcssa

bb2:                                              ; preds = %bb2.lr.ph, %bb1
  %indvars.iv = phi i64 [ 0, %bb2.lr.ph ], [ %indvars.iv.next, %bb1 ]
  %merged.sroa.0.07 = phi i32 [ 0, %bb2.lr.ph ], [ %7, %bb1 ]
  %e = getelementptr inbounds nuw [8 x i8], ptr %edges_ptr, i64 %indvars.iv
  %_11 = load i32, ptr %e, align 4, !noundef !5
  %2 = getelementptr inbounds nuw i8, ptr %e, i64 4
  %_12 = load i32, ptr %2, align 4, !noundef !5
  %parent.i.i = load ptr, ptr %dsu, align 8, !noundef !5
  br label %bb1.i.i

bb1.i.i:                                          ; preds = %bb1.i.i, %bb2
  %root.sroa.0.0.i.i = phi i32 [ %_11, %bb2 ], [ %_5.i.i, %bb1.i.i ]
  %_7.i.i = zext i32 %root.sroa.0.0.i.i to i64
  %_6.i.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i.i, i64 %_7.i.i
  %_5.i.i = load i32, ptr %_6.i.i, align 4, !noundef !5
  %_4.not.i.i = icmp eq i32 %_5.i.i, %root.sroa.0.0.i.i
  br i1 %_4.not.i.i, label %bb4.preheader.i.i, label %bb1.i.i

bb4.preheader.i.i:                                ; preds = %bb1.i.i
  %_159.i.i = zext i32 %_11 to i64
  %_1410.i.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i.i, i64 %_159.i.i
  %_1311.i.i = load i32, ptr %_1410.i.i, align 4, !noundef !5
  %_12.not12.i.i = icmp eq i32 %_1311.i.i, %root.sroa.0.0.i.i
  br i1 %_12.not12.i.i, label %dsu_find.exit.i, label %bb5.i.i

bb5.i.i:                                          ; preds = %bb4.preheader.i.i, %bb5.i.i
  %_1314.i.i = phi i32 [ %_13.i.i, %bb5.i.i ], [ %_1311.i.i, %bb4.preheader.i.i ]
  %_1413.i.i = phi ptr [ %_14.i.i, %bb5.i.i ], [ %_1410.i.i, %bb4.preheader.i.i ]
  store i32 %root.sroa.0.0.i.i, ptr %_1413.i.i, align 4
  %_15.i.i = zext i32 %_1314.i.i to i64
  %_14.i.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i.i, i64 %_15.i.i
  %_13.i.i = load i32, ptr %_14.i.i, align 4, !noundef !5
  %_12.not.i.i = icmp eq i32 %_13.i.i, %root.sroa.0.0.i.i
  br i1 %_12.not.i.i, label %dsu_find.exit.loopexit.i, label %bb5.i.i

dsu_find.exit.loopexit.i:                         ; preds = %bb5.i.i
  %parent.i1.pre.i = load ptr, ptr %dsu, align 8
  br label %dsu_find.exit.i

dsu_find.exit.i:                                  ; preds = %dsu_find.exit.loopexit.i, %bb4.preheader.i.i
  %parent.i1.i = phi ptr [ %parent.i1.pre.i, %dsu_find.exit.loopexit.i ], [ %parent.i.i, %bb4.preheader.i.i ]
  br label %bb1.i2.i

bb1.i2.i:                                         ; preds = %bb1.i2.i, %dsu_find.exit.i
  %root.sroa.0.0.i3.i = phi i32 [ %_12, %dsu_find.exit.i ], [ %_5.i6.i, %bb1.i2.i ]
  %_7.i4.i = zext i32 %root.sroa.0.0.i3.i to i64
  %_6.i5.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i1.i, i64 %_7.i4.i
  %_5.i6.i = load i32, ptr %_6.i5.i, align 4, !noundef !5
  %_4.not.i7.i = icmp eq i32 %_5.i6.i, %root.sroa.0.0.i3.i
  br i1 %_4.not.i7.i, label %bb4.preheader.i8.i, label %bb1.i2.i

bb4.preheader.i8.i:                               ; preds = %bb1.i2.i
  %_159.i9.i = zext i32 %_12 to i64
  %_1410.i10.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i1.i, i64 %_159.i9.i
  %_1311.i11.i = load i32, ptr %_1410.i10.i, align 4, !noundef !5
  %_12.not12.i12.i = icmp eq i32 %_1311.i11.i, %root.sroa.0.0.i3.i
  br i1 %_12.not12.i12.i, label %dsu_find.exit20.i, label %bb5.i13.i

bb5.i13.i:                                        ; preds = %bb4.preheader.i8.i, %bb5.i13.i
  %_1314.i14.i = phi i32 [ %_13.i18.i, %bb5.i13.i ], [ %_1311.i11.i, %bb4.preheader.i8.i ]
  %_1413.i15.i = phi ptr [ %_14.i17.i, %bb5.i13.i ], [ %_1410.i10.i, %bb4.preheader.i8.i ]
  store i32 %root.sroa.0.0.i3.i, ptr %_1413.i15.i, align 4
  %_15.i16.i = zext i32 %_1314.i14.i to i64
  %_14.i17.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i1.i, i64 %_15.i16.i
  %_13.i18.i = load i32, ptr %_14.i17.i, align 4, !noundef !5
  %_12.not.i19.i = icmp eq i32 %_13.i18.i, %root.sroa.0.0.i3.i
  br i1 %_12.not.i19.i, label %dsu_find.exit20.i, label %bb5.i13.i

dsu_find.exit20.i:                                ; preds = %bb5.i13.i, %bb4.preheader.i8.i
  %_6.i = icmp eq i32 %root.sroa.0.0.i.i, %root.sroa.0.0.i3.i
  br i1 %_6.i, label %bb1, label %bb4.i

bb4.i:                                            ; preds = %dsu_find.exit20.i
  %parent.i = load ptr, ptr %dsu, align 8, !noundef !5
  %rank.i = load ptr, ptr %0, align 8, !noundef !5
  %_10.i = getelementptr inbounds nuw [4 x i8], ptr %rank.i, i64 %_7.i.i
  %rka.i = load i32, ptr %_10.i, align 4, !noundef !5
  %_13.i = getelementptr inbounds nuw [4 x i8], ptr %rank.i, i64 %_7.i4.i
  %rkb.i = load i32, ptr %_13.i, align 4, !noundef !5
  %_15.i = icmp ult i32 %rka.i, %rkb.i
  br i1 %_15.i, label %bb5.i, label %bb6.i

bb6.i:                                            ; preds = %bb4.i
  %_17.i = icmp ugt i32 %rka.i, %rkb.i
  %_18.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i, i64 %_7.i4.i
  store i32 %root.sroa.0.0.i.i, ptr %_18.i, align 4
  br i1 %_17.i, label %dsu_union.exit, label %bb8.i

bb5.i:                                            ; preds = %bb4.i
  %_16.i = getelementptr inbounds nuw [4 x i8], ptr %parent.i, i64 %_7.i.i
  store i32 %root.sroa.0.0.i3.i, ptr %_16.i, align 4
  br label %dsu_union.exit

bb8.i:                                            ; preds = %bb6.i
  %3 = add i32 %rka.i, 1
  store i32 %3, ptr %_10.i, align 4
  br label %dsu_union.exit

dsu_union.exit:                                   ; preds = %bb6.i, %bb5.i, %bb8.i
  %4 = load i32, ptr %1, align 4, !noundef !5
  %5 = add i32 %4, -1
  store i32 %5, ptr %1, align 4
  %6 = add i32 %merged.sroa.0.07, 1
  br label %bb1

bb1:                                              ; preds = %dsu_find.exit20.i, %dsu_union.exit
  %7 = phi i32 [ %6, %dsu_union.exit ], [ %merged.sroa.0.07, %dsu_find.exit20.i ]
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv.next, %wide.trip.count
  br i1 %exitcond.not, label %bb7, label %bb2
}

; Function Attrs: nounwind uwtable
declare void @optrich_free(ptr noundef) unnamed_addr #2

; Function Attrs: nounwind uwtable
declare noundef ptr @optrich_alloc(i64 noundef) unnamed_addr #2

attributes #0 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #1 = { nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #2 = { nounwind uwtable "frame-pointer"="non-leaf" "probe-stack"="inline-asm" "target-cpu"="generic" "target-features"="+v8a,+outline-atomics" }
attributes #3 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"uwtable", i32 2}
!2 = !{i32 7, !"frame-pointer", i32 1}
!3 = !{!"rustc version 1.100.0 (0ef1bc386 2026-11-09)"}
!4 = !{i64 -2052558883189525518}
!5 = !{}
!6 = !{i64 -5174107474849493781}
!7 = !{i64 5919876617809075839}
!8 = !{i64 -279573709997159808}
!9 = !{i64 -8448334215726693039}
!10 = !{i64 -90471895941399291}
