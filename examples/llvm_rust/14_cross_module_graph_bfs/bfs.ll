; ModuleID = 'bfs.dca989b79135a123-cgu.0'
source_filename = "bfs.dca989b79135a123-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_12d8db0aa622cba466e4d978f6bfae4e = private unnamed_addr constant [52 x i8] c"examples/llvm_rust/14_cross_module_graph_bfs/bfs.rs\00", align 1, !guid !0
@alloc_cf6dcc53d273cf4ea112c0cbac7e2323 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [16 x i8] c"3\00\00\00\00\00\00\00\10\00\00\00\09\00\00\00" }>, align 8, !guid !1
@alloc_e334575c4bc745bd5771ea3aced4fd2c = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [16 x i8] c"3\00\00\00\00\00\00\00\16\00\00\00\16\00\00\00" }>, align 8, !guid !2
@alloc_ddd0900c7f2e754fdd052d456173dffa = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [16 x i8] c"3\00\00\00\00\00\00\00\17\00\00\00\15\00\00\00" }>, align 8, !guid !3
@alloc_79df5954912ced7b4b704c85c154adb3 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [16 x i8] c"3\00\00\00\00\00\00\00\18\00\00\00\13\00\00\00" }>, align 8, !guid !4
@alloc_e0f5426985ae72cc3becbf3368d2c6f2 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [16 x i8] c"3\00\00\00\00\00\00\00\1B\00\00\00\14\00\00\00" }>, align 8, !guid !5
@alloc_ab018488199d6d0d6856a0cca408be89 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [16 x i8] c"3\00\00\00\00\00\00\00\19\00\00\00\1F\00\00\00" }>, align 8, !guid !6
@rustc.embedded.module = private constant [13472 x i8] c"BC\C0\DE5\14\00\00\0F\00\00\00b\0C0\1C\C1\C7\0A\AC`\0B\AD \07s\E0\06q\E0\06v\D0\06\F2P\0F\F3@\0Fm\10\07n\10\07p \07n\00\07m\E0\0E\E9p\0E\E8@\0F\EC\90\0FB\14 S\00\00\00\00!\0C\00\00\0F\0B\00\00\0B\02!\00\02\00\00\00#\00\00\00\07\81#\91A\C8\04I\06\1029\92\01\84\0C%\05\08\19\1E\04\8Bb\80\14E\02B\8A#\84$\17\84H!d(p\100\96\14d\A4\10\91`\C9B\86\0C\11\09\8E8d\84H\E2\90\11\22HR\80\0C\19!\96\02d\C8\08\11$9@F\8A\10\CB\012R\84H2TPT \A3\B8@Fr\81\0C\192\86\0F\96+2\A4\18\19I\0E2d\C4Xr\90!#F\90%\10\1D:t\C8\88\8E\90!D\86\8C\0424\00\00\89 \00\00\1E\00\00\00\22f\04\10\B2B\82I\11RB\82I\91q\C2PH\0A\09&E\C6\05BR&\08<\9A#@\92&$D\B0\02\18#\00s\04\A0P\88\02\80I\8CP\84\02\8AQ\000\C6\94\A1\183G\10\14\A1\B0B\14c@)\8A1\06\14\A2\00cJ\01\801\A6\04\A5\0C\C0\18#\18V\06jL\19\8C1\03\01E(\B7\14\05\04\C3\E6\08\C0`\0A \09B\22\04\00\00\00Q\18\00\00|\02\00\00\1B\D0!\F8\FF\FF\FF\FF\01p\00\89\A0\87p\90\87s(\07zh\83q\80\87z\00\CE\A1\1C\DC\A1\1C\E4!\1D\C6\01 \E8!\1C\E4\E1\1C\CA\81\1E\DA\C0\1C\CA!\1C\E8\A1\1E\E4\A1\1C\E6\01X\03q\A8\07vX\876h\87rh\87w\90\87|`\835h\87z\A0\87p\10\07v(\8768\07vx\07q\08\07v\98\076X\83yH\87sp\876(\07|\A0\076X\03wx\07w\A0\07y\08\07x\80\87tp\87sh\03s\80\07zx\87tp\07z\006hB\00\EC\02\90\00~\00\90\02\90\0B\00\1D\18\1D\12\04H`\0E@\90\06\D8\86i\10\80\04\F0\03\80\14\80*\08\90\C0\1C\80 \0D\D0`\03A\0C\00)lP\87\E2\FF\FF\FF\FF\07\80\0C\00\07\90\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`Cd\04@\02\F8\01@\0AA\80\04\E6\00\04i\00m@\87\E3\FF\FF\FF\FF\07\80\0C\00\89\A0\87p\90\87s(\07zh\83q\80\87z\00\CE\A1\1C\DC\A1\1C\E4!\1D\C6\01 \E8!\1C\E4\E1\1C\CA\81\1E\DA\C0\1C\CA!\1C\E8\A1\1E\E4\A1\1C\E6\01X\03q\A8\07vX\876h\87rh\87w\90\87|`\835h\87z\A0\87p\10\07v(\8768\07vx\07q\08\07v\98\076X\83yH\87sp\876(\07|\A0\076X\03wx\07w\A0\07y\08\07x\80\87tp\87sh\03s\80\07zx\87tp\07z\006\88\01\12\00\BB\00$\80\1F\00\A4\00\9C\01\90\0B\00\1D\18\1D\12\04H`\0E@\90\06\18\E2\0B\01(\00\D0\86*\11\80\04\F0\03\80\14\803\00\AA @\02s\00\824\806$\CA\00\90\C2\C1\0B\A0\80\00\1B\92\85\00H\E1\E0\05P@\A4\0D\09S\00\A4p\F0\02( \D2\86\A8\F9\FF\FF\FF\FF\010\05\E0\14\00?\00\FE\00\90\80>\08la\04A\10\04A\10\04AbC\E1\04\819\00\1B\DC\E1\F9\FF\FF\FF\FF\01 \03\C0\00\22@\02&\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\C6\01\1E\EA\018\87rp\87r\90\87t\18\07\80\A0\87p\90\87s(\07zh\03s(\87p\A0\87z\90\87r\98\07`\0D\C4\A1\1E\D8a\1D\DA\A0\1D\CA\A1\1D\DEA\1E\F2\81\0D\D6\A0\1D\EA\81\1E\C2A\1C\D8\A1\1C\DA\E0\1C\D8\E1\1D\C4!\1C\D8a\1E\D8`\0D\E6!\1D\CE\C1\1D\DA\A0\1C\F0\81\1E\D8`\0D\DC\E1\1D\DC\81\1E\E4!\1C\E0\01\1E\D2\C1\1D\CE\A1\0D\CC\01\1E\E8\E1\1D\D2\C1\1D\E8\01\D8\90@\01@\0A\07/\80\02\F0\FF\FF\FF\FF\FF\FF\FF\FF\FFl\88\A2\FF\FF\FF\FF\1F\00S\00N\01\F0\03\E0\0F\00\09\E8\83\C0\16P\10\04A\10\04A\10$6\10R\00\90\C2\06x\98\FE\FF\FF\FF\7F\00\C8\000\00\07\88\00\09\98\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`\03A\09\00)l\98\AA\01H\00?\00H\01\A8\82\00\09\CC\E1\1E\824\C06\B0\83\F5\FF\FF\FF\FF\03@\06\80\03D\80D\D0C8\C8\C39\94\03=\B4\C18\C0C=\00\E7P\0E\EEP\0E\F2\90\0E\E3\00\10\F4\10\0E\F2p\0E\E5@\0Fm`\0E\E5\10\0E\F4P\0F\F2P\0E\F3\00\AC\818\D4\03;\ACC\1B\B4C9\B4\C3;\C8C>\B0\C1\1A\B4C=\D0C8\88\03;\94C\1B\9C\03;\BC\838\84\03;\CC\03\1B\AC\C1<\A4\C39\B8C\1B\94\03>\D0\03\1B\AC\81;\BC\83;\D0\83<\84\03<\C0C:\B8\C39\B4\819\C0\03=\BCC:\B8\03=\00\1B\A6\8B\00\12\C0\0F\00R\00\AA @\02s\B8\87 \0D\B0\0D$\81\FD\FF\FF\FF\FF\00H\81,\10D8\B0\03;\BC\C38\B4\819\84C;\A4\03;\E4\03\F0\0B\BF \0F\F50\0F\F4\F0\0B\E1\C0\0E\EC\F0\0E\E3\00\10\F4\10\0E\F2p\0E\E5@\0Fm0\0E\F0P\0F\C09\94\83;\94\83<\A4\C38\00\04=\84\83<\9CC9\D0C\1B\98C9\84\03=\D4\83<\94\C3<\00k \0E\F5\C0\0E\EB\D0\06\EDP\0E\ED\F0\0E\F2\90\0Fl\B0\06\EDP\0F\F4\10\0E\E2\C0\0E\E5\D0\06\E7\C0\0E\EF \0E\E1\C0\0E\F3\C0\06k0\0F\E9p\0E\EE\D0\06\E5\80\0F\F4\C0\06k\E0\0E\EF\E0\0E\F4 \0F\E1\00\0F\F0\90\0E\EEp\0Em`\0E\F0@\0F\EF\90\0E\EE@\0F\C0\86%\0B\80X\00H\018\83\C0\1C\E6`C\A2\0D\00)\1C\BC\00\0A\C2\FF\FF\FF\FF\FF\FF\FF\FF\FF\B3\E1$\B6\FF\FF\FF\FF\1F\00)\90\051\08\E6\E0\FF\FF\FF\FF\1F\22\1C\D8\81\1D\DEa\1C\DA\C0\1C\C2\A1\1D\D2\81\1D\F2\01\F8\85_\90\87z\98\07z\F8\85p`\07vx\87q\00\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`\83\C1\01@\02\90\C2\06\A4\0B\80X\00H\018\83\0D\8B7\00\B0\00\90\C2\C1\0B\A0 \FC\FF\FF\FF\FF\FF\FF\FF\FF?\1B\88\8F\00Ha\839\80\C1\FF\FF\FF\FF\0F\80D\D0C8\C8\C39\94\03=\B4\C18\C0C=\00\E7P\0E\EEP\0E\F2\90\0E\E3\00\10\F4\10\0E\F2p\0E\E5@\0Fm`\0E\E5\10\0E\F4P\0F\F2P\0E\F3\00\AC\818\D4\03;\ACC\1B\B4C9\B4\C3;\C8C>\B0\C1\1A\B4C=\D0C8\88\03;\94C\1B\9C\03;\BC\838\84\03;\CC\03\1B\AC\C1<\A4\C39\B8C\1B\94\03>\D0\03\1B\AC\81;\BC\83;\D0\83<\84\03<\C0C:\B8\C39\B4\819\C0\03=\BCC:\B8\03=\00\1B^#\0C\FE\FF\FF\FF\7F\00\A4@\16\D2 \98\83\FF\FF\FF\FF\1F\88p`\07vx\87qh\03s\08\87vH\07v\C8\07\E0\17~A\1E\EAa\1E\E8\E1\17\C2\81\1D\D8\E1\1D\C6\01 \C2\81\1D\D8\E1\1D\C6\A1\0D\EC!\1C\E4!\1D\C2\C1\1D\E8\A1\0D\F4\A1\1C\E4\E1\1D\CA\81\1C\80_\90\05W\B0\87Q\98\07r\C8\05s\80\87|\80\83qh\07;\10\05:\F8\85;\F8\85_\F8\05y\A8\87y\A0\87q\88\83<\F8\85_\F8\05y\A8\87y\A0\87_\08\07v`\87w\18\87_\D0\87r\90\87w(\07r\00\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`\C3\22\06\02\00\0B\00)\1C\BC\00\0A\C2\FF\FF\FF\FF\FF\FF\FF\FF\FF\B3\A1\1A\83\FF\FF\FF\FF\1F\00S\00N\01H\07\C0\0F\80?\00$\A0\0E\80>\08l\01\04A\10\04A\10\04Ab\C3C\06\FF\FF\FF\FF?\00\A7\00\F8\01\F0\07\80\04\F4A`\0B,\08\82 \08\82 \08\12\1B\9E2\F8\FF\FF\FF\FF\018\05\C0\0F\80?\00$\A0\0F\02[\10A\10\04A\10\04A\90\D8p\98A\00\D0A`\0E\C0\06\E2\0C\08\80\0F6\10h\F0\FF\FF\FF\FF\03 m8\D2\00\00H!\08\88\0D\89\1A\04\00)\1C\BC\00\0A\80\FE\FF\FF\FF\FF\FF\FF\FF\FF\B3!Y\03\01 \85\83\17@\01\916\18l\F0\FF\FF\FF\FF\03\10\01\D2\86\A3\0D\02\E0\0C\82\80\D8@\B8A\00\9C\C1\86\E3\0D\00\80\14\82\00\D9`\C0A\00\90\02p\06\1B\928\10\00R8x\01\14 `\03$\07\01\90\00~\00\90\02p\06A\80\04i\00m\A0\E6 \00\12\C0\0F\00R0:$\08\90\C0\1C\80 \0D\B0\0D\15\1D\08@\02\F8\01@\0A\C0\19\00U\10 \819\DCC\90\06\D0\06\A2\0E\0A\80\146\10v\00\00\A4\B0!\B9\03\01 \85\83\17@\01\016$x0\00\A4p\F0\02( \D2\86$\0F\08\80\14\0E^\00\05@\FF\FF\FF\FF\FF\FF\FF\FF\FF\01\00\00I\18\00\00&\00\00\00\13\88@\18\88\09BaL0\0E$Q\16f\82\D08\13\84\07\9A D\D2\04b\92\A8jBaI\14qM \B0\8C\D2&\18\1B\D7Q\DE7!\00\83\09D\18p\92\18L\08\C6`B@\06\13\8620\833\98\10\A0\C1\04\02\0D\D2@\0D\D6`\82\C0\06\D2\84\A0\0D&\04n0\81@\837P\835\98@\B0\81DU\13\084\80\838 &\14l Q\C45A@\039\98`\A0\C1\1C\D0\01\F1\D5\C1\04\02\0D\EC@\0D\D6`\82\81\06v\00\07w\80\07y\00\13\AC{\08\87yh\07;\A0\836\A8\07wX\07wx\87{p\876\A8\07wX\07wx\87{p\87\0D\A4P\0Em\D0\0EzP\0Em\00\0Fz`\07t\A0\07v@\07m\00\0Fq\00\07z\80\07z\80\07m\00\0Fr\00\07z\80\07z\80\07m\90\0Ev@\07z`\07t\D0\06\E9\10\07r\80\07z\10\07r\80\07m\E0\0Es \07z`\07t\D0\06\B3\10\07r\80\07m\E0\0E\E9\A0\07q\A0\07q\00\07z \07p\A0\F4\80\10!\19d\C8H\91\11@#\84\C9\A9&6\CF]\E4q8\87\CB\89o\B9\D8\AC\16\8E\C9f\AD\F1\B9\EE\82i\A40\81\C2\F0\D0A}\14\F28\93\BCU\D8\DB:p\88\AB\D1\91\87b\22\D9\BA\A9\CB\E93 \17\F4x\D0[\C0o%5\A5\9A;N\A8\B5\152\87\ABGz8\14\E9\A0f\09\A7\C0K\F6\8D{\19\8Fm\99 \F1\17\08S\9B*\C7\EF~\19\8C\C4To\0C\C8\8A\AA\1B\A4r\B9U\\\BF\BA\09I\86\00I\E1\BF\E8|\9BW\83,\E0\DC\CB\89\05gu\AE\E8-\ECwJ\06P\900\9C=\E1J\C8\AFKz\BDj\9D\16\AB\D3\95v\06\A4\D9\A2C7\14z\BB\CF7.\CD\0C\CE\22`\0C\8DQ\C9\9C\B1!\06;\EEu\86]b\EB~\A3\ACNB\C8`([\92\05w\A4h\D4Cr\F4\12\CBO<\8F\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\B0\83\02\CC@\18\D8 \09\00\00\08\00\00\00\023\00\00`\07e\06f@\0Cs\90\10\00\00\04\00\00\00\81\19\00\00\B0\83b\053 \06:H\08\00\00\02\00\00\80\C0\0C\00\00\D8A\C9\83\19\10C\1D$\04\00\00\01\00\00@`\06\00\00\EC\A0p\C2\0C\88\C1\0E\12\02\00\80\00\00\00 0\03\00\00vP~a\06\C4p\07\09\01\00@\00\00\00\10\98\01\00\00;(\F20\03b\C0\83\84\00\00 \00\00\00\08\CC\00\00\80!\96\8Ax\07\00\00\01\00\00@\00\00\00\00\04\80\19\00\C0\10\0BM`!\01\00@\00\00\00\08\00\00\00\80\000\03\00\18b\E1\CB-(\080\0C\00\00\00\01\00\00\00\10\00f\00\00C\AC\D7\B1\12 \00\08\00\00\00\00\00\00\00\00\003\00\80!V\F9\C0\C1\02\04@\01\00\00\10\00\00\00\00\01`\06\000\C4\AA!*\01\02\80\00\00\00\00\00\00\00\00\000\03\00\18b\A5\D1\D2\00\01`\00\00\00\00\00\00\00\00\00\98\01\00\0C\B1\E8\E8\0E\1C \00\0E\00\00\80\00\00\00\00\08\003\00\80!\D6:\E5\C1\03\04\00\02\00\00\10\00\00\00\00\01`\06\000\C4\22+6\80\80\00H\00\00\00\02\00\00\00 \00\CC\00\00\86X\B0\C5\06\11\10\00\0A\00\00@\00\00\00\00\04\80\19\00\C0\10\8B\BFBA\02\02`\01\00\00\08\00\00\00\80\000\03\00\18b\F5\99\1AL@\000\00\00\00\01\00\00\00\10\00f\00\00C\ACs\DB* \00\1A\00\00\00\00\00\00\00\00\003\00\80!\96\C85\16\10\00\0D\00\00\00\00\00\00\00\00\80\19\00\C0\10\EB\E5\C8\00\03\02\C0\01\00\00\00\00\00\00\00\000\03\00\18b\CD\9D\94\01\01\F0\00\00\00\00\00\00\00\00\00\98\01\00Hl\10(n\B1\00\00\90\05\02\00P\00\00\002\1E\98\18\19\11L\90\8C\09&G\C6\04C2\E5\E9\9C\CC\BBz\A8~,T\8E\E2\D5\D1\A3\E1\DE\AD\07u\1A\B9J\CB\1C\BE\9E\BD\1DP\9E\9E\E8\DB\C0\CF\81\F2\82\01Em\DE\E9\0C\F9\BB*m\1AP\F0\EA\A3\FA\D0\D6\AD\A1\E6\01\C5*<\0D|\0F\8D\ECH\1DP\9F\9C\C9\E6\FE\A6\90\C7\D0\01\850\02P\01\A5nZy\FCM\FC\1B\18V\04\F5\FF\FF\FF\FF\FF\FF\FF\FF\1FP\98\D5\B7\8C\D0\FB\CB\C1\91\01\A4\8B\F4\A3@?J\D8\A7\00I\D1\07H\EC\1C\94\F1\E16\9C]\9E\BF\D8l{\FB+\AF\CF\E9\AF\18\ED;\96\BF\E7\F3o\FBM\AE\B3\CB\DF\B3<\0CG\7F\C5\E6\F9Kl\9E\BB\E4s\1A\0A\CD\00\00\00\00\00\00\00@\00\00\00$\00\00\00(4\03\00\00\00\00\00\00`\01\00\00`\01\00\00\A0\D0\0C\00\00\00\00\00\00\C0\05\00\00@\05\00\00\80B3\00\00\00\00\00\00\00\18\00\00\00\13\00\00\00\0A\CD\00\00\00\00\00\00\00l\00\00\00P\00\00\00(4\03\00\00\00\00\00\00\90\01\00\00\F0\01\00\00@$\05\80M\01hS\00\DC\14\807\05\00N\01\88\01\00\B1\18\00\00\13\01\00\003\08\80\1C\C4\E1\1Cf\14\01=\88C8\84\C3\8CB\80\07yx\07s\98q\0C\E6\00\0F\ED\10\0E\F4\80\0E3\0CB\1E\C2\C1\1D\CE\A1\1Cf0\05=\88C8\84\83\1B\CC\03=\C8C=\8C\03=\CCx\8Ctp\07{\08\07yH\87pp\07zp\03vx\87p \87\19\CC\11\0E\EC\90\0E\E10\0Fn0\0F\E3\F0\0E\F0P\0E3\10\C4\1D\DE!\1C\D8!\1D\C2a\1Ef0\89;\BC\83;\D0C9\B4\03<\BC\83<\84\03;\CC\F0\14v`\07{h\077h\87rh\077\80\87p\90\87p`\07v(\07v\F8\05vx\87w\80\87_\08\87q\18\87r\98\87y\98\81,\EE\F0\0E\EE\E0\0E\F5\C0\0E\EC0\03b\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\06\D6\90C9\C8C9\98C9\C8C9\B8\C38\94C8\88\03;\94\C3/\BC\83<\FC\82;\D4\03;\B0\C3\0C\C7i\87pX\87rp\83th\07x`\87t\18\87t\A0\87\19\CES\0F\EE\00\0F\F2P\0E\E4\90\0E\E3@\0F\E1 \0E\ECP\0E3 (\1D\DC\C1\1E\C2A\1E\D2!\1C\DC\81\1E\DC\E0\1C\E4\E1\1D\EA\01\1Ef\18Q8\B0C:\9C\83;\CCP$v`\07{h\077`\87wx\07x\98QL\F4\90\0F\F0P\0E3\1Ej\1E\CAa\1C\E8!\1D\DE\C1\1D~\01\1E\E4\A1\1C\CC!\1D\F0a\06T\85\838\CC\C3;\B0C=\D0C9\FC\C2<\E4C;\88\C3;\B0\C3\8C\C5\0A\87y\98\87w\18\87t\08\07z(\07r\98\81\\\E3\10\0E\EC\C0\0E\E5P\0E\F30#\C1\D2A\1E\E4\E1\17\D8\E1\1D\DE\01\1EfH\19;\B0\83=\B4\83\1B\84\C38\8CC9\CC\C3<\B8\C19\C8\C3;\D4\03<\CCH\B4q\08\07v`\07q\08\87qX\87\19\DB\C6\0E\EC`\0F\ED\E0\06\F0 \0F\E50\0F\E5 \0F\F6P\0En\10\0E\E30\0E\E50\0F\F3\E0\06\E9\E0\0E\E4P\0E\F80#\E2\ECa\1C\C2\81\1D\D8\E1\17\EC!\1D\E6!\1D\C4!\1D\D8!\1D\E8!\1Ff \9D;\BCC=\B8\039\94\839\CCX\BCpp\07wx\07z\08\07zH\87wp\87\19\CB\E7\0E\EF0\0F\E1\E0\0E\E9@\0F\E9\A0\0F\E50\C3\01\03s\A8\07w\18\87_\98\87pp\87t\A0\87t\D0\87r\98\81\84A9\E0\C38\B0C=\90C9\CC@\C4\A0\1D\CA\A1\1D\E0A\1E\DE\C1\1Cf$c0\0E\E1\C0\0E\EC0\0F\E9@\0F\E50C!\83u\18\07sH\87_\A0\87|\80\87r\98\B1\94\01<\8C\C3<\94\C38\D0C:\BC\83;\CC\C3\8C\C5\0CH!\15Ba\1E\E6!\1D\CE\C1\1DR\81\14fLg0\0E\EF \0F\EF\E0\06\EFP\0F\F40\0F\E9@\0E\E5\E0\06\E6 \0F\E1\D0\0E\E50\A3@\83vh\07y\08\87\19R\1A\B8\C3;\84\03;\A4C8\CC\83\1B\84\039\90\83<\CC\03<\84\C38\94\C3\0CF\0D\C6!\1C\D8\81\1D\CA\A1\1C~\81\1E\F2\01\1E\CAa\C6\B1\06\EE\F0\0E\E6 \0F\E5P\0E3\126\18\87p\80\07z\A8\07y(\87y\98\C1\B4A8\B0\03;\BC\C38\FC\02=\BC\C3:\94\83;\CCh\DC \1D\DA\01\1E\D8!\1D\C6!\1D\E8\C1\0D\E4\A1\1C\CCa\86\F2\06\EE\F0\0E\E6\00\0F\E3\C0\0E\E10\0F\F30\83\81\83q\08\07v`\87_\A0\87p\90\87s(\07z\98\F1\C4A:\B8\03;\A4\83;\94\C3/\A0C:\CC\03=\BC\83<\E4\C3\8CK\0E\CA\81\1D\CC\E1\17\E6\A1\1C\C6\81\1E\D2\E1\1D\DC\E1\17\E0A\1E\DE\01\1E\CAA\1E\E8!\1D\CAa\1Ef\14sp\0E\F5\90\0E\E40\E3\A1\83v(\87vp\83q\08\87q@\87r\F8\05tH\07w\A0\87\19Y\1D\88\03;\BC\C38\AC\83\1B\D4\83;\A4\839\BC\83<\B4C:\D0C>\B8\01<\C8\C3;\98C:\B0C9\CCP\EC`\1C\C2\81\1D\D8\E1\1C\E4!\1C\E0\01\1Df\1Cw0\0F\F20\0E\EC\F0\0E\E3\00\00\00\00y \00\00=\00\00\00\92\1EH C\88\0C\19\09dd\C8\C9 \81\8C\042FFF\13\81B\A0\90\F1\C4\C8\089B\86\8C\A2@\98\02\00\00t\E0\00\00rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)branch_weights\00\00#\08\066\82`d#\08\866\82`l#\08\067\82`t#\08\867\82\A0\9D\C1\08\82\86\06#\08F\18\8C \18b0C\10\CC\10\0C3\04\C4\0CA1C`\CC\10\1C3\04\C8\0CA2\030\C3 (\CB\0C\02\D3\C8H`\82Rac\B3ksI#+s\A3\1B%h\86\0C\06`\0E\9C!\83!\98\83g\C8`\10\E6\00\1A2\18\869\88\86\0C\06b\0E\A4!\83\A1\98\83i\C8`0\E6\80\02\A9\18\00\00W\00\00\00\0B\8Ap`\87t8\07wX@\8C\C3;\B0\039,x\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\C1E\0E\E5 \0F\E5`\0E\E5 \0F\E5\E0\0E\E3P\0E\E1 \0E\ECP\0E\BF\F0\0E\F2\F0\0B\EEP\0F\EC\C0\0E\0B\8Ct8\07wx\07y(\87\05\87;\BC\83;\B8C=\B0\03;,8\DC\E1\1D\EA\C1\1D\C8\A1\1C\CCa\014\0F\E5\00\0F\E1 \0F\E1@\0F\E5\F0\0B\F3@\0F\EF \0F\E1p\0E\E5\B0\A0 \87rx\07x\A0\87\05\879\D4\83;\8C\03;\94\03=,h\CEa\1C\DA\80\1E\E4!\1C\DCa\1E\D2\81\1E\D2\E1\1D\DCaA3\0E\E6p\0E\F5\10\0E\F2@\0E\F4\10\0E\F2p\0E\E5@\0F\0B\18x\90\87r\08\07v`\87w\18\87p\A0\87r \87\05\C79\8CC\1B\B0C:\D8C9,\B0\C6\81\1D\C2\C1\1D\CE\C1\0D\C2A\1E\C6\C1\0D\C2\81\1E\E8!\1C\C6\01\1D\CA\81\1C\C6!\1C\D8\81\1D\16\1C\F0@\0F\F2\10\0E\F5@\0F\E8\B0\80X\87q0\87tX\F0\8C\C3;\B8\83=\94\83<\9CC9\B8\C38\94\C38\D0\83<\B0\C3\82\89\1C\CA!\1C\C6\81\1E\D2\C1\1E\C2\81\1E\D2\E1\1D\DC\A1\0D\E6!\1F\DAA\1C\DE\81\1D\00\00\D1\10\00\00\06\00\00\00\07\CC<\A4\83;\9C\03;\94\03=\A0\83<\94C8\90\C3\01\00\00\00a(\00\00\BF\03\00\00#\08\C8 ,\10\00\00\13\00\00\00\14j\80LA\94@\81\94A\01\95\FF\FF\FF\FF\FF\FF\FF\FF_\E1\FF\FF\FF\FF\FF\FF\FF\FF\07\94\FF\FF\FF\FF\FF\FF\FF\FFO\C1\FF\FF\FF\FF\FF\FF\FF\FF\07\14L\01\02\02\02\02\02\02\02\82\10\1B\01 ]\02#\005@`\04\00\00\E1a\00\00\A8\01\00\00\22G\C8\90Q:\D8\FE\06\00\00\00\F9\E0\0F\BB\00\0E\FD@\12\BE0\0E\E5\A0\0E\F3\A0\0F\B6\D0\0B\00\00\00_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs: %_0_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs: %_0_RNvXs_NtNtCs1kk4FBGAjRi_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs_RNvXs_NtNtCs1kk4FBGAjRi_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs: %self_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs: %_1_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs: %_1_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs: %self_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs: %self\00\13\04\E3\9B \18`0A\D0\D2`\82\A0\A9\C1\0Aa\0D\B2\15\03\1B\AC\81\B6Bh\83m\C5\E0\06m\C0\AD\10\DE\A0[1\C0\C1\1Bx+\848\D8V\0Cr\10\07\DC\0Aa\0E\BE\15\03\1D\CC\01\18\AC\10\EA \0CV\0CvP\07b\B0B\B8\831X1\E0\C1\1D\90\C1\0A!\0F\CA`\C5\A0\07y`\06\1B\823\D8\10\B0\C1\06\C1\0D\D8`\83\00\07l\B0!\90\83\0D\01\1Al \F4\00\0F\EC\80\0E6\04t\B0!\B0\83\0D\01\1El\08\F4`\C3 \A4\81\1A\00\00\00c\22\10\0D\15H!>\08TC\02C\86\18\14@\08\82\01\96\07\14\0A\D6\E0\A4\F0\88RxD$\04\FB\88 \90\84\1C\80\AF\10\82!\06\04\14\82` \89\C2\10\03#\0AA0\98B\A1\A0\03\19(\E0#\86@\09&]1\A0\C2p\07\81\1D\80!\06\86\14\82`\B0\B4B\90\C0\01\15\065\B8C0\A0\C20\06y\08T\00t6C\190\C4\A0\00B\10\0C\9AW\08\A4\B3\07\E0;\8C`\88\012\85 \18d\A60\88\81c\B9\A3\94AA\E2\83P\06aP\02\82\C4\07\C1\0C\C0\A0\04\11\19bPP \08\06I-L(\02\83\9BR'\06H\A1\13\91\10\EC[\90@\12\A2\00>&\09\86\18\10P\08\82\81$\0BC\0C\8C*\04\C1`\8A\85\02\0Dd\A0\81oQ\02%\98t\CC\80\0A\C3\16\12\968\86\18\18R\08\82\C1\D2\0BA\02\07T\18t\A0\B8\042\A0\C20\14]@T\00tvC\190\C4\A0\00B\10\0C\9A_\08\0A\18\10$>\08`\00\07%\18H|\10\C2\E0\0D$\1D\80\01\F9\9C&\18bpX!\08\06N8\D4A\18\B8\03\8C\E7BU\07%8\83Q\0C; e\98\03\12\1F\84;\A0\03\12\18B\F2\00\90\F8 \E8\81\1B\90\C0\90\F8 \F0\C1\1D\90\00\107\0D\A80&m\1D\C6`@\050i\EB0\06\03*\80Ik\871\90\03\1D\90C\0C\0A \04\C1\A0q\87`pE\FD\FF\FF\FF\0F\06A\06\C1\9B\A0\80\C0\81!C\0C\0A \04\C1\00;\07>\18bP\00!\08\06\D89\EC\C1\10\83\02\08A0\C0\CEA\0F\86\18\14@\08\82\01v\0Ey \03^\00\9F\14\05I\F8\83\0B \13 C\0C\8E+\04\C1\00\82\87@ \05'\0D1((\10\04\83\84\1E\E8\80\0D\A80L\C2\91\9E\01\15\80\1B8\D23\A0\02\80\03Gz\06T\18\A4\E1\1CO|\17\84\80\04\86\A4!\15`@\0Ay@>\AA\0A\E2\B9\E0\06\03\09\F4\90EF>\EB\0A\86\18\1CV\08\82\81\D3\0FF\1F\A4\04\8C\E7Bf\90@\0F\15\98HI,\C0\80\0C<\F2aY0\C4\E0\B0B\10\0C\1C\91X\BE\96\80\F1\\\F0\04\12\E8\A1\02\13\F2\10D\09\06\02\89\84`\1F\A7\05C\0C\0E+\04\C1\C0A\09\A4\0Cd\02\C6s\01\0C\08\B9\18\E0{\B6 \9E\0Bb\B0 (\16\C0uC\0C\10,\04\C1\E0Y\89\061\03\9A\80\03*\0C:\D8\CA`\0C\06T\00t\B0\95\C1\18\0C\A80\F0`+\831\18P\01\D8\C1V\06c0\A0\02`\B6a\0C\E2\83\10\FC\03\11\F4P\81\09I\0B\81\F8\BC/\88\E7B*\08$\D0C\06\BB\00>0\18\83`\88\C1a\85 \1888Q\E0BX\C024\83\E8\82!r\09\C0\17\06b\10\0C1(2\10\04\83\04,x\81\F0\01 N\0C\06T\00\1C\18\08a\10\DF\85\C0)\81B\D0\E3\0EP\FE  n\0C\06T\18d\E0\09b0\A0\02 \03\0F\11\83\01\15\06\19x\86\18\0C\A8\00\C8\C0c\C4@F\1A\F8\9E.\08\0E\04\00\00\00\07\01\00\00\E6\19\F0 \13\11\F9R\E4\00>\ED\D3\B7mNAc\B0\01\C3\DF\DBfW\FCw\EE\D3\B6\19`\FCuM\E7\BCu\06\14\BF\BE\E7\B5i\06\10\7F\AF\E3\F6\190\FC=o\AD\01\C6_\D7\B4^[h@PYj\00\F1\D75m\92\01\03\D1\0C\97P\04\C1\ED#\C6\180\FC\B5n\89\01\C2@]\08\11\04\B7m\85\01\01ex\C6_\D7\B4N\DB`@\03\1D\BE\149\80O\FB\F4\AD\DB\9E\F0\EF\A6\180\FC5o\98\01\C3\CF\D7\17\B1\04\81\EE#>\E2#>r\1CD\10\D8\B91\15\10EP\84\01\06\10\7F\AF\EB\C6\1A@\FC\BD~[Z\F3\DF\BD/E\0E\E0\D7\B4O\9Bk\80\F1\D7\B4\9D\EBGA\04\81m[e\C0\E1D\BE\E04\839\06\0C\BF]\DB\DA\F0\E3\B6]E\7F\CD\FBR\E4\00>\EE\D3\FEs\F8\88\FD-\7F\AD\FB\88\8F\F8\88\8F\18b\C0\F0\D7\B8q\06\10\7FM\DB72\04A\7F\1BJ\10\D8\BD\BFD\FEs\D8e@\F1\F7\F6]\DBS\F2\DB\B8O\FB\88\8F\D8\9B\F0\E7\A7\80\04AM\FBHM\1B\D8\F1\DB\B8_\FB\C85\14\0F\D0 \C2\01\14\D2\04D\93\9D=\FF\DD\FBR\E4\00>\EE\D3\FEs\D8i\00\F1\D7\F4}\1F\C6\034\88\A0\9Bi\00\F1\D7tow\C2\DF[c\80!M@4\E1\86C\0C\884\9D\C5\10\04\F7i\10A`\DF\07B\04\C1]\1F\C6\10\04\B8\09\06\0C\BF\BE[\D4\F2\DB\BD\DF8\93\8F\F8\88A%\BF\8D\FB\B5\8F\F8\88\BD\06\14\BF\BE\E7\F89(A`\D7\FE\12\F9\CFa\A2\01\C4_\D3\F4=0AP\FB\8B\E3<\C4\85L\17\80\04A\9D\FB\88\8F\DC\04\11\04vm[\C5o\D7>b\87\01\C3\BF\D7g\00\0B\FFzV\A6\F4\9F\13'\D5\8A\82\7F\1B\A8%+\F2\E7\C0\B28\C2]\11\82xN\1B\FE\DF/!,\DE\1E\11\12\11U\04'!p\16k\AE\C6\13\DC\FA\DFA!\F9\C4\85L>\E2#\86\1A\80\FCuM\FBOD\98\D4\E2D\BE\E04\83\8F\F8\88\91\06\0C\BF\CD\9B\DB\F0\E7\B7\E9\0CR$\98\DF\F2\D7\B4\8F\F8\88\8F\F8\C8u\10A`\F7'B\04\C1\9D[N`\D8c\C0\F0\DB\F7I\8C\C3\BF\8AguN\9C4\C8\C5\83\D1\02\A3o\F8\8F\0BND\DC\CF\14\F5C\E4<\BF\B1P\84xN\E7\C4I\B5\A2\E0\DF\06j\C9\8A\FC9\B0,\8EpW\84p\BF\84\90x\1E'!p\16k\AE\C6\13\DC\FA\DFA!\F9\C4\85L\96W\FC\FA\9E\DF\A67\FC\FA}\10D\10\D4\B4\85%\BF\DD\FB\8D3\F9\C8]\18\0F\D0 \C2m|\CE\DF\FB\88\8F\F8\88\8F\F8ODX\D6\F3\D7\BC/E\0E\E0\D7\B4O\FB\88\A9\06\10\7FM\EF\E7A\04\C1M_\85\F1\00\0D\22\D8\E6\85U\BE\149\80\AF\FB\B4\FF\D3\BE\149\C0\8F\0C\97\8F\1C\82\11\04u\EE#\16W\FCw\ED\D7W`\04A]\FB\C8-\10AP\E3\C7@\04A\9D\1Bh@Q\FD\D4m\DBh\C0\F0\DB\BD\11\06\0C\7F]\DF\00\12\045\ED#>bh\CC\7F\F7\BE\149\80\8F\FB\B4E\06\0C\BFM[\17V\F9R\E4\00>\EE\D3\FEO\FBR\E4\00?2\\>r\07\FE\F0\AF\E2Y\C5\D2\7FN\E7\C4I\B5\A2\E0\DF\06j\C9\8A\FC9\B0,\8EpW\84P\E3\D2C\08\7F\119\CCO,\04\B3\9C\D3\96\FF\B5\CD>\84\F0E\0E\E3-\04\D3\17\91\C3\FC\C4B0\E7tN[\FF\E7\C0\B28\82\0E.N\00,\1E'!p\16k\AE\C6\13\DC\FA\DFA!\F9\C4\85L&\968\91/8\CD\E0#\16\18`\FCuM\E7\BDM\06\0C\FF\CE\1Be\C0\F1\EF\B6\DF8\D3e\18\0F\D0 B~\02G\10\DC>\E2#\F6u\FC6\EE\D3>r\04F\10\D4\B4\8F\18]\F1\DF\B9_\1B\96\F3\D7\BC/E\0E\E0\E3>\ED#&W\FC\B7\ED\D3f\190\FC|\0E\00\00\01b\00\00$\00\00\00[\849\D0\83-\83\D0U[\06D\B0\B6\0C\0B\C2\07[\06\06\E1\83-\83\84\EC\C1\96aC\FA`\CB\D0\1D{\B0e\F8\8E=\D82\84\C1\B1\07[\863\10\AC-\83\1A ~\B0eX\03\C4\0F\B6\14\A6\B0T\D1\1Fl)Ta\A9\A2?\D8R\CC\02q\1D\A0\B0\E5\D8\85\03\14\96\AA\AB\B6\0C\BC\80\80\C2\96\A1\1C\BAj\CB\A0\0E]\B5e\80\87\AE\DA2\E0CWm\19\FAA(\85-\83Kt\D5\96a&\BAjK\91\13\C4\D5U\00\00\00\00\00\00\00a(\00\00\8D\00\00\00#\08\86\B0@\00\00\00\03\00\00\00d\0A\A2\04\0A\A4\06H\97\00\00\00\E1a\00\00<\00\00\00\22G\C8\90Q\0A\C4_\00\00\00\00\BA\10\0E\00_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs: %self\00\13\04c\0C&\08\06\19L\10\8C2X!x\D9\8A\E1\F3\B4\0D\C1\B6!\F86\08\0C\B7A`:\00\00\00\00c\22\10\AD\0FH\81\1C\86\0C1(\80\10\04\03L\0D\C0 \05\C6\05\0C10\80\10\04\03\8B\0D\820\18bPP \08\06\09\1E\10C\0C\12\0D\06\C1@\C9\03B\09\92\84\10\86\AC\80A\80\F8 \18\CB\0B\04\81\04\86\C4\07\01YH`\C8\10\83\82\02A0H\F8@\19b`H!\08\06K\1F\0C\01$\04 C\0C\0A\0A\04\C1 \E9\83%>\08\11T\02\81\C8\C41\87\18\14@\08\82A\E3\07A\99\14\C2\82\03\01\00\00\00\11\00\00\00vt\FC\F7\EE\D7>b@\C5_\DB>b?\C2\9F[\D1\F1\DF\BBO\FB\C8\01\14\D2\04D\93\E1\10\12\B1\14\86t\FC\B7\EE\D3>r\02C\10\DC\17`\04A\CD\FB\88\F9\14\7F\CD\FB\88\09\15\FF\9D\FB\08\00\01b\00\00\11\00\00\00[\849\F8\B6\14\01qu\D5\96\A1@\C0`\CBq\10a\80\80AWm9\16B\0C\100\E8\AA-C\83\80\C1\96\C1A\C0`\CB\11!`\B0T]\B5e\90\100\D82P\07\18l\19\AE\03\0C\00\00\00\00\00\00\00\00a(\00\00{\00\00\00#\08\94\B0@\00\00\00\03\00\00\00d\0A\A2@J\80X\0D\10\18\01\00\E1a\00\00\02\00\00\00\13\04\C3\0C6\04\19\00C\0C\0C \04\C1\A0r\03\03\19\9A\10\00C\13\84 \8D\81\12\01r\08\C4\D1\0DG0\BC\84\08dq\06\E0\13\86@9@\1D2\C4\80\80B\10\0C$<\18b`l!\08\06\D3\1D\1C\8F3\88d\88\0C\D6\00|A\11$!\92\80\F8 T\11\09\00\91CS\0E1(\80\10\04\83\86\14\82!\06\08\17\82`\10\81\82@X\8E3\06T\00B\01\0D2\90\C0w A|\10\B8\AB\04\1Aq\C9\80\0A\00\13\0C#>\08^V\02\81\B8d@\87!\07\88\1C\1Ct\00\0C\E80\D4\00Q\83\C3\1D\80\01\1D\06< tp\D0\01\10\1F\041\18J0\902\06\02a\C1\81\00\00\00\008\00\00\00G@\04Am\1B\8E\F0\D3\06u\FC\B5\ED#>b<\0D\B1\10\CC\BF\00\98CM~}\09C\10\E4\B64\FC\B7}\08D\10\D8\B8\E9\0C\02\F0\98\D1\F1\DB\B8\DF8\93\E5\10\12\B1\14\96t\FC\F5\ED#>bD\C5_\F7~mE\C3o\EB7p\04A\ED#>bX\CA_\F7>\EDKH\A3\D8\D1\E1D\BE\E04\83=\0D\FF\DD\9F\80\12\04\B8?\1D\11\01\0C\17@\04A\8D_\01\11\04un;\0D\B1\10\CC\BF\00\98CM>mM\C3\7F\DF\07PH\13\10M6T\FCu\EF\D3\96U\F8\12\D2(VE\FD\B4/E\0E\E0\D3>\ED#>\E2?M]\9B\94\F4\D3\BE\149\80O\FB\B4\8F\F8\88\FF4\16\B5D\80\F5?S\E4#>bW\87/!\8DR\DFw@\04\81}\9F\C1\10\048\00\01b\00\00\06\00\00\00[\849\C8\B6\0C\85`m\19\0C\C1\DAR8\C4\D5U[\8Ai\A9\BA\0A\00\00\00\00\A1 \00\00'\00\00\00\A3\04\CEP\01 $\04\19\81B\A0\10U\80\10!BD\88\10!b\84\A4\1C D\C6\08\89yA\88\0C\11#$\E4\01!2\84\A4\B4 D\C8\08\09\A9A\C8\08\09\B9A\C4\08\C9\08b\84\EA\00h5\005\0C\80\0A\10\18 0(\90@\98@X@p@\80@x@@\00(\04\A0\0C\D4\00\00\22\01`\01\A1\12\8ER\10\03\00\0C\09\84\09\84\08\04\03@\85\A0\C0\02PA(\000\01T\10\0A\00l\00\15\84\02\00#@\05\A1\00\C0\0APA(\000\03T\10\0A\00\00q \00\00\04\00\00\002\0E\10\22\84\07\A0\0C\88\10>\81\09\F0\14\00\8B\0A2\DEe\BF\9Aa\1C\15Wa\CFQ\F9\86~qW\C5~\80S\19\D51\00\00e\0C\00\00\A9\00\00\00\12\03\948\05\00\00\00\04\00\00\00\C5\03\00\00D\00\00\00L\00\00\00\01\00\00\00X\00\00\00\00\00\00\00X\00\00\00\18\00\00\00\98\02\00\00\00\00\00\00\09\04\00\00\16\00\00\00\1F\04\00\00\1A\00\00\00&\00\00\00\00\00\00\00\98\02\00\00\00\00\00\00\00\00\00\00\18\00\00\00\00\00\00\00\0A\01\00\00\1E\00\00\00\0A\01\00\00\1E\00\00\00\FF\FF\FF\FF\004\00\00(\01\00\00P\00\00\00(\01\00\00P\00\00\00\FF\FF\FF\FF\004\00\00x\01\00\00W\00\00\00x\01\00\00W\00\00\00\FF\FF\FF\FF\000\00\00\CF\01\00\00\16\00\00\00\CF\01\00\00\16\00\00\00\FF\FF\FF\FF\08,\00\00\E5\01\00\000\00\00\00\E5\01\00\000\00\00\00\FF\FF\FF\FF\084\00\00\15\02\00\00\14\00\00\00\15\02\00\00\14\00\00\00\FF\FF\FF\FF\08,\00\00)\02\00\00\0B\00\00\00)\02\00\00\0B\00\00\00\FF\FF\FF\FF\08,\00\004\02\00\007\00\00\004\02\00\007\00\00\00\FF\FF\FF\FF\084\00\00k\02\00\009\00\00\00k\02\00\009\00\00\00\FF\FF\FF\FF\084\00\00\A4\02\00\00,\00\00\00\A4\02\00\00,\00\00\00\FF\FF\FF\FF\084\00\00\D0\02\00\00,\00\00\00\D0\02\00\00,\00\00\00\FF\FF\FF\FF\084\00\00\FC\02\00\00A\00\00\00\FC\02\00\00A\00\00\00\FF\FF\FF\FF\084\00\00=\03\00\00*\00\00\00=\03\00\00*\00\00\00\FF\FF\FF\FF\084\00\00g\03\00\00\1B\00\00\00g\03\00\00\1B\00\00\00\FF\FF\FF\FF\08,\00\00\82\03\00\00\0D\00\00\00\82\03\00\00\0D\00\00\00\FF\FF\FF\FF\08,\00\00\8F\03\00\00$\00\00\00\8F\03\00\00$\00\00\00\FF\FF\FF\FF\08,\00\00\B3\03\00\00\12\00\00\00\B3\03\00\00\12\00\00\00\FF\FF\FF\FF\08,\00\009\04\00\00(\00\00\00\00\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00a\04\00\00(\00\00\00&\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\89\04\00\00(\00\00\00L\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\B1\04\00\00(\00\00\00r\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\D9\04\00\00(\00\00\00\98\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\01\05\00\00(\00\00\00\BE\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00)\05\00\00(\00\00\00\E4\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\00\00\00\00]\0C\00\00X\01\00\00\12\03\94\B1\1A\00\00\00alloc_12d8db0aa622cba466e4d978f6bfae4ealloc_cf6dcc53d273cf4ea112c0cbac7e2323alloc_e334575c4bc745bd5771ea3aced4fd2calloc_ddd0900c7f2e754fdd052d456173dffaalloc_79df5954912ced7b4b704c85c154adb3alloc_e0f5426985ae72cc3becbf3368d2c6f2alloc_ab018488199d6d0d6856a0cca408be89_RNvCsiWzXAUA8eCR_3bfs7run_bfs_RNvMs7_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCsiWzXAUA8eCR_3bfs_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsiWzXAUA8eCR_3bfsllvm.lifetime.start.p0_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_errorllvm.lifetime.end.p0llvm.assume_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check_RNvNtNtCsdYfpy0cm6B4_4core5slice5index16slice_index_fail_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc_RNvCsdYfpy0cm6B4_7___rustc14___rust_realloc_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2_RNvCsdYfpy0cm6B4_7___rustc12___rust_allocllvm.umul.with.overflow.i64llvm.umax.i64llvm.experimental.noalias.scope.declllvm.memset.p0.i6423.1.6-rust-1.102.0-nightly 08ec928a5bd1866f4008c8ad216166ca685fd380wasm64-unknown-unknownbfs.dca989b79135a123-cgu.0.Lalloc_12d8db0aa622cba466e4d978f6bfae4e.Lalloc_cf6dcc53d273cf4ea112c0cbac7e2323.Lalloc_e334575c4bc745bd5771ea3aced4fd2c.Lalloc_ddd0900c7f2e754fdd052d456173dffa.Lalloc_79df5954912ced7b4b704c85c154adb3.Lalloc_e0f5426985ae72cc3becbf3368d2c6f2.Lalloc_ab018488199d6d0d6856a0cca408be89\00\00\00\00\00\00\00", section ".llvmbc"
@rustc.embedded.cmdline = private global [0 x i8] zeroinitializer, section ".llvmcmd"

; bfs::run_bfs
; Function Attrs: noinline nounwind
define dso_local void @_RNvCsiWzXAUA8eCR_3bfs7run_bfs(ptr dead_on_unwind noalias nofree noundef writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) %dist, ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(40) %g, i64 noundef %src) unnamed_addr #0 !guid !8 {
start:
  %queue = alloca [24 x i8], align 8
  %0 = getelementptr inbounds nuw i8, ptr %g, i64 32
  %n = load i64, ptr %0, align 8, !noundef !9
  tail call void @llvm.experimental.noalias.scope.decl(metadata !10)
  %_24.0.i.i = shl i64 %n, 2
  %_24.1.i.i = icmp ugt i64 %n, 4611686018427387903
  %_29.not.i.i = icmp ugt i64 %_24.0.i.i, 9223372036854775804
  %or.cond.i.i = or i1 %_24.1.i.i, %_29.not.i.i
  br i1 %or.cond.i.i, label %bb10.i, label %bb15.i.i, !prof !13

bb15.i.i:                                         ; preds = %start
  %1 = icmp eq i64 %_24.0.i.i, 0
  br i1 %1, label %bb11.i, label %bb3.i.i

bb3.i.i:                                          ; preds = %bb15.i.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !14
; call __rustc::__rust_alloc
  %2 = tail call noundef align 4 ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_24.0.i.i, i64 noundef range(i64 4, 9) 4) #15, !noalias !14
  %3 = icmp eq ptr %2, null
  br i1 %3, label %bb10.i, label %bb10.i.i

bb10.i.i:                                         ; preds = %bb3.i.i
  %4 = ptrtoint ptr %2 to i64
  br label %bb11.i

bb10.i:                                           ; preds = %bb3.i.i, %start
  %_18.sroa.4.0.ph.i = phi i64 [ 4, %bb3.i.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef %_18.sroa.4.0.ph.i, i64 %_24.0.i.i) #16, !noalias !10
  unreachable

bb11.i:                                           ; preds = %bb10.i.i, %bb15.i.i
  %_18.sroa.4.0.i = phi i64 [ %n, %bb10.i.i ], [ 0, %bb15.i.i ]
  %_18.sroa.10.0.i = phi i64 [ %4, %bb10.i.i ], [ 4, %bb15.i.i ]
  %5 = inttoptr i64 %_18.sroa.10.0.i to ptr
  %_21.i = icmp samesign ule i64 %n, %_18.sroa.4.0.i
  tail call void @llvm.assume(i1 %_21.i)
  %6 = icmp eq i64 %n, 0
  br i1 %6, label %_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs.exit, label %_RNvMs_NtCs1kk4FBGAjRi_5alloc3vecINtB4_3VeclE7reserveCsiWzXAUA8eCR_3bfs.exit.i.i

_RNvMs_NtCs1kk4FBGAjRi_5alloc3vecINtB4_3VeclE7reserveCsiWzXAUA8eCR_3bfs.exit.i.i: ; preds = %bb11.i
  tail call void @llvm.memset.p0.i64(ptr nonnull align 4 %5, i8 -1, i64 %_24.0.i.i, i1 false), !noalias !17
  br label %_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs.exit

_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs.exit: ; preds = %bb11.i, %_RNvMs_NtCs1kk4FBGAjRi_5alloc3vecINtB4_3VeclE7reserveCsiWzXAUA8eCR_3bfs.exit.i.i
  store i64 %_18.sroa.4.0.i, ptr %dist, align 8, !alias.scope !10
  %v.sroa.4.0._0.sroa_idx.i = getelementptr inbounds nuw i8, ptr %dist, i64 8
  store ptr %5, ptr %v.sroa.4.0._0.sroa_idx.i, align 8, !alias.scope !10
  %v.sroa.6.0._0.sroa_idx.i = getelementptr inbounds nuw i8, ptr %dist, i64 16
  store i64 %n, ptr %v.sroa.6.0._0.sroa_idx.i, align 8, !alias.scope !10
  call void @llvm.lifetime.start.p0(ptr nonnull %queue)
  %_24.0.i = shl i64 %n, 3
  %_24.1.i = icmp samesign ugt i64 %n, 2305843009213693951
  %_29.not.i = icmp ugt i64 %_24.0.i, 9223372036854775800
  %or.cond.i = or i1 %_24.1.i, %_29.not.i
  br i1 %or.cond.i, label %bb14, label %bb15.i, !prof !13

bb15.i:                                           ; preds = %_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs.exit
  %7 = icmp eq i64 %_24.0.i, 0
  br i1 %7, label %bb15, label %bb3.i

bb3.i:                                            ; preds = %bb15.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !20
; call __rustc::__rust_alloc
  %8 = tail call noundef align 8 ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_24.0.i, i64 noundef range(i64 4, 9) 8) #15, !noalias !20
  %9 = icmp eq ptr %8, null
  br i1 %9, label %bb14, label %bb10.i10

bb10.i10:                                         ; preds = %bb3.i
  %10 = ptrtoint ptr %8 to i64
  br label %bb15

bb14:                                             ; preds = %_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs.exit, %bb3.i
  %_39.sroa.4.0.ph = phi i64 [ 8, %bb3.i ], [ 0, %_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs.exit ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef %_39.sroa.4.0.ph, i64 %_24.0.i) #16
  unreachable

bb15:                                             ; preds = %bb10.i10, %bb15.i
  %_39.sroa.4.0 = phi i64 [ %n, %bb10.i10 ], [ 0, %bb15.i ]
  %_39.sroa.10.0 = phi i64 [ %10, %bb10.i10 ], [ 8, %bb15.i ]
  %11 = inttoptr i64 %_39.sroa.10.0 to ptr
  %_42 = icmp samesign ule i64 %n, %_39.sroa.4.0
  tail call void @llvm.assume(i1 %_42)
  store i64 %_39.sroa.4.0, ptr %queue, align 8
  %12 = getelementptr inbounds nuw i8, ptr %queue, i64 8
  store ptr %11, ptr %12, align 8
  %13 = getelementptr inbounds nuw i8, ptr %queue, i64 16
  %_53 = icmp ult i64 %src, %n
  br i1 %_53, label %bb21.lr.ph, label %panic

panic:                                            ; preds = %bb15
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef %src, i64 noundef %n, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_cf6dcc53d273cf4ea112c0cbac7e2323) #16
  unreachable

bb21.lr.ph:                                       ; preds = %bb15
  %_5 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %src
  store i32 0, ptr %_5, align 4
  store i64 %src, ptr %11, align 8
  store i64 1, ptr %13, align 8
  %14 = getelementptr inbounds nuw i8, ptr %g, i64 8
  %_31.1 = load i64, ptr %14, align 8
  %_32.0 = load ptr, ptr %g, align 8, !nonnull !9, !align !23
  %15 = getelementptr inbounds nuw i8, ptr %g, i64 24
  %_35.1 = load i64, ptr %15, align 8
  %16 = getelementptr inbounds nuw i8, ptr %g, i64 16
  %_35.0 = load ptr, ptr %16, align 8, !nonnull !9, !align !23
  br label %bb21

bb1.loopexit:                                     ; preds = %bb9, %bb23
  %_9 = phi i64 [ %_966, %bb23 ], [ %_963, %bb9 ]
  %_11060 = phi ptr [ %_11059, %bb23 ], [ %_11061, %bb9 ]
  %_6753 = phi ptr [ %_67, %bb23 ], [ %_6754, %bb9 ]
  %_63 = icmp ult i64 %_9, 1152921504606846976
  tail call void @llvm.assume(i1 %_63)
  %_7 = icmp samesign ult i64 %18, %_9
  br i1 %_7, label %bb21, label %bb10

bb10:                                             ; preds = %bb1.loopexit
  %_9.i.i.i.i.pre = load i64, ptr %queue, align 8, !range !24, !alias.scope !25
  tail call void @llvm.experimental.noalias.scope.decl(metadata !34)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !35)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !36)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !37)
  %17 = icmp eq i64 %_9.i.i.i.i.pre, 0
  br i1 %17, label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs.exit, label %bb6.i.i.i.i

bb6.i.i.i.i:                                      ; preds = %bb10
  %_10.i.i.i.i = shl nuw i64 %_9.i.i.i.i.pre, 3
  %_16.i.i.i.i = load ptr, ptr %12, align 8, !alias.scope !25, !nonnull !9, !noundef !9
; call __rustc::__rust_dealloc
  tail call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr noundef nonnull %_16.i.i.i.i, i64 noundef range(i64 8, 0) %_10.i.i.i.i, i64 noundef 8) #15, !noalias !25
  br label %_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs.exit

_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs.exit: ; preds = %bb10, %bb6.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %queue)
  ret void

bb21:                                             ; preds = %bb21.lr.ph, %bb1.loopexit
  %_966 = phi i64 [ 1, %bb21.lr.ph ], [ %_9, %bb1.loopexit ]
  %_11059 = phi ptr [ %11, %bb21.lr.ph ], [ %_11060, %bb1.loopexit ]
  %_67 = phi ptr [ %11, %bb21.lr.ph ], [ %_6753, %bb1.loopexit ]
  %qh.sroa.0.036 = phi i64 [ 0, %bb21.lr.ph ], [ %18, %bb1.loopexit ]
  %_11 = getelementptr inbounds nuw [8 x i8], ptr %_67, i64 %qh.sroa.0.036
  %u = load i64, ptr %_11, align 8, !noundef !9
  %18 = add nuw nsw i64 %qh.sroa.0.036, 1
  %_71 = icmp ult i64 %u, %n
  br i1 %_71, label %bb22, label %panic2

bb22:                                             ; preds = %bb21
  %_14 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %u
  %du = load i32, ptr %_14, align 4, !noundef !9
  %_18 = icmp ult i64 %u, %_31.1
  br i1 %_18, label %bb3, label %panic3

panic2:                                           ; preds = %bb21
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef %u, i64 noundef %n, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_e334575c4bc745bd5771ea3aced4fd2c) #16
  unreachable

bb3:                                              ; preds = %bb22
  %19 = getelementptr inbounds nuw [4 x i8], ptr %_32.0, i64 %u
  %_16 = load i32, ptr %19, align 4, !noundef !9
  %start4 = zext i32 %_16 to i64
  %_21 = add nuw nsw i64 %u, 1
  %_23 = icmp ult i64 %_21, %_31.1
  br i1 %_23, label %bb4, label %panic5

panic3:                                           ; preds = %bb22
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef %u, i64 noundef %_31.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_ddd0900c7f2e754fdd052d456173dffa) #16
  unreachable

bb4:                                              ; preds = %bb3
  %20 = getelementptr inbounds nuw [4 x i8], ptr %_32.0, i64 %_21
  %_20 = load i32, ptr %20, align 4, !noundef !9
  %end = zext i32 %_20 to i64
  %_78 = icmp ugt i32 %_16, %_20
  %_72.not = icmp ult i64 %_35.1, %end
  %or.cond = or i1 %_78, %_72.not
  br i1 %or.cond, label %bb25, label %bb23, !prof !38

panic5:                                           ; preds = %bb3
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef %_21, i64 noundef %_31.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_79df5954912ced7b4b704c85c154adb3) #16
  unreachable

bb23:                                             ; preds = %bb4
  %_85 = getelementptr inbounds nuw [4 x i8], ptr %_35.0, i64 %end
  %_9231 = icmp eq i32 %_16, %_20
  br i1 %_9231, label %bb1.loopexit, label %bb29.lr.ph

bb29.lr.ph:                                       ; preds = %bb23
  %_81 = getelementptr inbounds nuw [4 x i8], ptr %_35.0, i64 %start4
  %21 = add i32 %du, 1
  br label %bb29

bb25:                                             ; preds = %bb4
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsdYfpy0cm6B4_4core5slice5index16slice_index_fail(i64 noundef %start4, i64 noundef %end, i64 noundef %_35.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_ab018488199d6d0d6856a0cca408be89) #16
  unreachable

bb29:                                             ; preds = %bb29.lr.ph, %bb9
  %_964 = phi i64 [ %_966, %bb29.lr.ph ], [ %_963, %bb9 ]
  %_11058 = phi ptr [ %_11059, %bb29.lr.ph ], [ %_11061, %bb9 ]
  %_102 = phi i64 [ %_966, %bb29.lr.ph ], [ %_10256, %bb9 ]
  %_6751 = phi ptr [ %_67, %bb29.lr.ph ], [ %_6754, %bb9 ]
  %iter.sroa.0.032 = phi ptr [ %_81, %bb29.lr.ph ], [ %_98, %bb9 ]
  %_98 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.032, i64 4
  %v_u32 = load i32, ptr %iter.sroa.0.032, align 4, !noundef !9
  %v = zext i32 %v_u32 to i64
  %_100 = icmp ugt i64 %n, %v
  br i1 %_100, label %bb30, label %panic6

bb30:                                             ; preds = %bb29
  %_29 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %v
  %_28 = load i32, ptr %_29, align 4, !noundef !9
  %22 = icmp eq i32 %_28, -1
  br i1 %22, label %bb31, label %bb9

panic6:                                           ; preds = %bb29
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef %v, i64 noundef %n, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_e0f5426985ae72cc3becbf3368d2c6f2) #16
  unreachable

bb31:                                             ; preds = %bb30
  store i32 %21, ptr %_29, align 4
  %_109 = load i64, ptr %queue, align 8, !range !24, !noundef !9
  %_103 = icmp eq i64 %_102, %_109
  br i1 %_103, label %bb32, label %bb35

bb32:                                             ; preds = %bb31
; call <alloc::raw_vec::RawVec<usize>>::grow_one
  call void @_RNvMs7_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCsiWzXAUA8eCR_3bfs(ptr noalias nofree noundef nonnull align 8 dereferenceable(16) %queue) #15
  %_110.pre = load ptr, ptr %12, align 8
  br label %bb35

bb35:                                             ; preds = %bb31, %bb32
  %_110 = phi ptr [ %_11058, %bb31 ], [ %_110.pre, %bb32 ]
  %_107 = getelementptr inbounds nuw [8 x i8], ptr %_110, i64 %_102
  store i64 %v, ptr %_107, align 8
  %23 = add i64 %_102, 1
  store i64 %23, ptr %13, align 8
  br label %bb9

bb9:                                              ; preds = %bb30, %bb35
  %_963 = phi i64 [ %_964, %bb30 ], [ %23, %bb35 ]
  %_11061 = phi ptr [ %_11058, %bb30 ], [ %_110, %bb35 ]
  %_10256 = phi i64 [ %_102, %bb30 ], [ %23, %bb35 ]
  %_6754 = phi ptr [ %_6751, %bb30 ], [ %_110, %bb35 ]
  %_92 = icmp eq ptr %_98, %_85
  br i1 %_92, label %bb1.loopexit, label %bb29
}

; <alloc::raw_vec::RawVec<usize>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCsiWzXAUA8eCR_3bfs(ptr noalias nofree noundef align 8 captures(none) dereferenceable(16) %self) unnamed_addr #1 !guid !39 {
start:
  %_18.i = alloca [24 x i8], align 8
  %_5 = load i64, ptr %self, align 8, !range !24, !noundef !9
  tail call void @llvm.experimental.noalias.scope.decl(metadata !40)
  %_12.i = shl nuw i64 %_5, 1
  %0 = tail call i64 @llvm.umax.i64(i64 %_12.i, i64 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %_18.i), !noalias !40
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsiWzXAUA8eCR_3bfs(ptr noalias nofree noundef sret([24 x i8]) align 8 captures(none) dereferenceable(24) %_18.i, ptr noalias nofree noundef nonnull readonly align 8 captures(address, read_provenance) dereferenceable(16) %self, i64 noundef %0, i64 noundef 8, i64 noundef 8) #15
  %_35.i = load i64, ptr %_18.i, align 8, !range !43, !noalias !40, !noundef !9
  %1 = trunc nuw i64 %_35.i to i1
  %2 = getelementptr inbounds nuw i8, ptr %_18.i, i64 8
  br i1 %1, label %bb18.i, label %bb3

bb18.i:                                           ; preds = %start
  %_37.0.i = load i64, ptr %2, align 8, !range !44, !noalias !40, !noundef !9
  %3 = getelementptr inbounds nuw i8, ptr %_18.i, i64 16
  %_37.1.i = load i64, ptr %3, align 8, !noalias !40
  call void @llvm.lifetime.end.p0(ptr nonnull %_18.i), !noalias !40
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef %_37.0.i, i64 %_37.1.i) #16
  unreachable

bb3:                                              ; preds = %start
  %_36.0.i = load ptr, ptr %2, align 8, !noalias !40, !nonnull !9, !noundef !9
  call void @llvm.lifetime.end.p0(ptr nonnull %_18.i), !noalias !40
  %4 = getelementptr inbounds nuw i8, ptr %self, i64 8
  store ptr %_36.0.i, ptr %4, align 8, !alias.scope !40
  %5 = icmp sgt i64 %0, -1
  tail call void @llvm.assume(i1 %5)
  store i64 %0, ptr %self, align 8, !alias.scope !40
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsiWzXAUA8eCR_3bfs(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([24 x i8]) align 8 captures(none) dereferenceable(24) initializes((0, 8)) %_0, ptr noalias nofree noundef nonnull readonly align 8 captures(none) dereferenceable(16) %self, i64 noundef range(i64 4, 0) %cap, i64 noundef range(i64 4, 9) %elem_layout.0, i64 noundef range(i64 4, 9) %elem_layout.1) unnamed_addr #2 !guid !45 {
start:
  %0 = tail call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %elem_layout.1, i64 %cap)
  %_19.0 = extractvalue { i64, i1 } %0, 0
  %_19.1 = extractvalue { i64, i1 } %0, 1
  %_26 = sub nuw i64 -9223372036854775808, %elem_layout.0
  %_24.not = icmp ugt i64 %_19.0, %_26
  %or.cond = select i1 %_19.1, i1 true, i1 %_24.not, !prof !13
  br i1 %or.cond, label %bb5, label %bb12, !prof !13

bb14:                                             ; preds = %bb12
  %1 = icmp eq i64 %_19.0, 0
  br i1 %1, label %bb4.thread, label %bb1.i.i

bb4.thread:                                       ; preds = %bb14
  %_13.i.i = inttoptr i64 %elem_layout.0 to ptr
  br label %bb24

bb1.i.i:                                          ; preds = %bb14
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15
; call __rustc::__rust_alloc
  %2 = tail call noundef ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef range(i64 0, 9223372036854775805) %_19.0, i64 noundef range(i64 4, 9) %elem_layout.0) #15
  br label %bb4

bb12:                                             ; preds = %start
  %_32 = load i64, ptr %self, align 8, !range !24, !noundef !9
  %3 = icmp eq i64 %_32, 0
  br i1 %3, label %bb14, label %bb15

bb15:                                             ; preds = %bb12
  %_33 = mul nuw i64 %_32, %elem_layout.1
  %4 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %_39 = load ptr, ptr %4, align 8, !nonnull !9, !noundef !9
  %_12.i.i = icmp ule i64 %_33, %_19.0
  tail call void @llvm.assume(i1 %_12.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef ptr @_RNvCsdYfpy0cm6B4_7___rustc14___rust_realloc(ptr noundef nonnull %_39, i64 noundef range(i64 4, 0) %_33, i64 noundef range(i64 4, 9) %elem_layout.0, i64 noundef range(i64 0, 9223372036854775805) %_19.0) #15
  br label %bb4

bb4:                                              ; preds = %bb1.i.i, %bb15
  %_0.sroa.0.0.i.i.pn = phi ptr [ %raw_ptr.i.i, %bb15 ], [ %2, %bb1.i.i ]
  %5 = icmp eq ptr %_0.sroa.0.0.i.i.pn, null
  br i1 %5, label %bb23, label %bb24

bb23:                                             ; preds = %bb4
  %6 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store i64 %elem_layout.0, ptr %6, align 8
  br label %bb5

bb24:                                             ; preds = %bb4.thread, %bb4
  %_0.sroa.0.0.i.i.pn11 = phi ptr [ %_13.i.i, %bb4.thread ], [ %_0.sroa.0.0.i.i.pn, %bb4 ]
  %7 = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store ptr %_0.sroa.0.0.i.i.pn11, ptr %7, align 8
  br label %bb5

bb5:                                              ; preds = %start, %bb24, %bb23
  %.sink13 = phi i64 [ 16, %bb24 ], [ 16, %bb23 ], [ 8, %start ]
  %_19.0.sink = phi i64 [ %_19.0, %bb24 ], [ %_19.0, %bb23 ], [ 0, %start ]
  %.sink = phi i64 [ 0, %bb24 ], [ 1, %bb23 ], [ 1, %start ]
  %8 = getelementptr inbounds nuw i8, ptr %_0, i64 %.sink13
  store i64 %_19.0.sink, ptr %8, align 8
  store i64 %.sink, ptr %_0, align 8
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #5

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCsdYfpy0cm6B4_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #6

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCsdYfpy0cm6B4_4core5slice5index16slice_index_fail(i64 noundef, i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #7

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i64 noundef, i64 noundef range(i64 1, -9223372036854775807)) unnamed_addr #8

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCsdYfpy0cm6B4_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807), i64 noundef) unnamed_addr #9

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #10

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsdYfpy0cm6B4_7___rustc12___rust_alloc(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #11

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64) #12

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #13

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #14

attributes #0 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { cold noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { cold nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #6 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { cold noinline noreturn nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #8 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #9 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #10 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #11 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsdYfpy0cm6B4_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #12 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #14 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #15 = { nounwind }
attributes #16 = { noreturn nounwind }

!llvm.ident = !{!7}

!0 = !{i64 2398118549157131151}
!1 = !{i64 265076332501317767}
!2 = !{i64 -7915594792271438931}
!3 = !{i64 4715835324729460623}
!4 = !{i64 6003956895799556522}
!5 = !{i64 8296012432974052024}
!6 = !{i64 7642205337797947542}
!7 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!8 = !{i64 -7514010357517068047}
!9 = !{}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs: %_0"}
!12 = distinct !{!12, !"_RINvXs_NtNtCs1kk4FBGAjRi_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs"}
!13 = !{!"branch_weights", i32 2002, i32 2000}
!14 = !{!15, !11}
!15 = distinct !{!15, !16, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs: %_0"}
!16 = distinct !{!16, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs"}
!17 = !{!18, !11}
!18 = distinct !{!18, !19, !"_RNvXs_NtNtCs1kk4FBGAjRi_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs: %self"}
!19 = distinct !{!19, !"_RNvXs_NtNtCs1kk4FBGAjRi_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs"}
!20 = !{!21}
!21 = distinct !{!21, !22, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs: %_0"}
!22 = distinct !{!22, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs"}
!23 = !{i64 4}
!24 = !{i64 0, i64 -9223372036854775808}
!25 = !{!26, !28, !30, !32}
!26 = distinct !{!26, !27, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs: %self"}
!27 = distinct !{!27, !"_RNvMs6_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs"}
!28 = distinct !{!28, !29, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs: %self"}
!29 = distinct !{!29, !"_RNvXs4_NtCs1kk4FBGAjRi_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsdYfpy0cm6B4_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs"}
!30 = distinct !{!30, !31, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs: %_1"}
!31 = distinct !{!31, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs"}
!32 = distinct !{!32, !33, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs: %_1"}
!33 = distinct !{!33, !"_RINvNtCsdYfpy0cm6B4_4core3ptr9drop_glueINtNtCs1kk4FBGAjRi_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs"}
!34 = !{!32}
!35 = !{!30}
!36 = !{!28}
!37 = !{!26}
!38 = !{!"branch_weights", i32 4001, i32 4000000}
!39 = !{i64 3495214505337727413}
!40 = !{!41}
!41 = distinct !{!41, !42, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs: %self"}
!42 = distinct !{!42, !"_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs"}
!43 = !{i64 0, i64 2}
!44 = !{i64 0, i64 -9223372036854775807}
!45 = !{i64 5242638491854501196}
