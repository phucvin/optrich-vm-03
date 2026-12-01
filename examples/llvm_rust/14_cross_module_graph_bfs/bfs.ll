; ModuleID = 'bfs.dca989b79135a123-cgu.0'
source_filename = "bfs.dca989b79135a123-cgu.0"
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

@alloc_12d8db0aa622cba466e4d978f6bfae4e = private unnamed_addr constant [52 x i8] c"examples/llvm_rust/14_cross_module_graph_bfs/bfs.rs\00", align 1, !guid !0
@alloc_dcf5de7fc9699563078848026703a690 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [12 x i8] c"3\00\00\00\10\00\00\00\09\00\00\00" }>, align 4, !guid !1
@alloc_abe2773e2ae538752557af4c213c855c = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [12 x i8] c"3\00\00\00\16\00\00\00\16\00\00\00" }>, align 4, !guid !2
@alloc_d5811af19b9e4dbc45532142761b08a8 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [12 x i8] c"3\00\00\00\17\00\00\00\15\00\00\00" }>, align 4, !guid !3
@alloc_020196a8be97e528c424eb46685c2283 = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [12 x i8] c"3\00\00\00\18\00\00\00\13\00\00\00" }>, align 4, !guid !4
@alloc_651ad17f8c1d2eaca76f6dcd68f841fb = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [12 x i8] c"3\00\00\00\1B\00\00\00\14\00\00\00" }>, align 4, !guid !5
@alloc_cbecd46271ef918c3b7f1b99baba530e = private unnamed_addr constant <{ ptr, [12 x i8] }> <{ ptr @alloc_12d8db0aa622cba466e4d978f6bfae4e, [12 x i8] c"3\00\00\00\19\00\00\00\1F\00\00\00" }>, align 4, !guid !6
@rustc.embedded.module = private constant [12168 x i8] c"BC\C0\DE5\14\00\00\0F\00\00\00b\0C0\1C\C1\C7\0A\AC`\0B\AD \07s\E0\06q\E0\06v\D0\06\F2P\0F\F3@\0Fm\10\07n\10\07p \07n\00\07m\E0\0E\E9p\0E\E8@\0F\EC\90\0FB\14 S\00\00\00\00!\0C\00\00\D6\09\00\00\0B\02!\00\02\00\00\00#\00\00\00\07\81#\91A\C8\04I\06\1029\92\01\84\0C%\05\08\19\1E\04\8Bb\80\14E\02B\8A#\84$\17\84H!d(p\100\96\14d\A4\10\91`\C9B\86\0C\11\09\8E8d\84H\E2\90\11\22HR\80\0C\19!\96\02d\C8\08\11$9@F\8A\10\CB\012R\84H2TPT \A3\B8@Fr\81\0C\192\86\0F\96+2\A4\18\19I\0E2d\C4Xr\90!#F\90%\10\1D:t\C8\88\8E\90!D\86\8C\0424\00\00\89 \00\00\1A\00\00\00\22f\04\10\B2B\82I\11RB\82I\91q\C2PH\0A\09&E\C6\05BR&\082\9A#@\92&$C\B0\02\18#\00s\04`P\88\02\80)B\01e(\C6\CC\11\04E(\AA\10\C5\18P\8Ab\8C\01\85(\C0\98R\00`\8C)A)\030\A6\0C\C6\98\81\80\22\94Y\8A\02\82Qs\04\A00\05\90\04\01\00\00Q\18\00\00>\01\00\00\1B\B4\E0\FF\FF\FF\FF\07\C0\01$\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\C6\01\1E\EA\018\87rp\87r\90\87t\18\07`\83&\04\C0.\00\09\E0\07\00)\00\B9\00\D0\81\D1\0DA@\04\E6\00\04i\C0l\98\06\01H\00?\00H\01\A8\82\80\08\CC\01\08\D2\80\DA@\10\03@\0A\1B\B8\E2\FF\FF\FF\FF\07\80\0C\00\07\90\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\80\0D\91\11\00\09\E0\07\00)\04\01\11\98\03\10\A4\01\B2A;\FE\FF\FF\FF\7F\00\C8\00\90\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\80\0Db\80\04\C0.\00\09\E0\07\00)\00g\00\E4\02@\07F7\04\01\11\98\03\10\A4\01\83\F8B\00\0A\00\B4\A1J\04 \01\FC\00 \05\E0\0C\80*\08\88\C0\1C\80 \0D\90\0D\892\00\A4p\F0\02\18 \C0\86h\F9\FF\FF\FF\FF\010\05\E0\14\00?\00\FE\00\90\80>\08la\04A\10\04A\10\04AbC\C1\04\819\00\1B\C0\A0\F9\FF\FF\FF\FF\01 \03\C0\00\22@\02&\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\C6\01\1E\EA\018\87rp\87r\90\87t\18\07`C\E2\04\00)\1C\BC\00\06\C0\FF\FF\FF\FF\0F\1B\A2\E7\FF\FF\FF\FF\07\C0\14\80S\00\FC\00\F8\03@\02\FA \B0\05\14\04A\10\04A\10\04\89\0D\04\14\00\A4\B0A\0C\A2\FF\FF\FF\FF\1F\002\00\0C\C0\01\22@\02&\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\C6\01\1E\EA\018\87rp\87r\90\87t\18\07`\03!\09\00)l\98\A6\01H\00?\00H\01\A8\82\80\08\CC\E1\1E\824\806x\D4\FF\FF\FF\FF\0F\00\19\00\0E\10\01\12A\0F\E1 \0F\E7P\0E\F4\D0\06\E3\00\0F\F5\00\9CC9\B8C9\C8C:\8C\03\B0a\AA\08 \01\FC\00 \05\A0\0A\02\220\87{\08\D2\00\DA`\07\D6\FF\FF\FF\FF\0F\80\14\C8\02A\84\03;\B0\C3;\8CC\1B\98C8\B4C:\B0C>\00\BF\F0\0B\F2P\0F\F3@\0F\BF\10\0E\EC\C0\0E\EF0\0E\00A\0F\E1 \0F\E7P\0E\F4\D0\06\E3\00\0F\F5\00\9CC9\B8C9\C8C:\8C\03\B0a\B9\02 \16\00R\00\CE 0\879\D8\90`\03@\0A\07/\80\81\F0\FF\FF\FF\FF\C3\86<\C8\FE\FF\FF\FF\7F\00\A4@\16\C4 \98\83\FF\FF\FF\FF\7F\88p`\07vx\87qh\03s\08\87vH\07v\C8\07\E0\17~A\1E\EAa\1E\E8\E1\17\C2\81\1D\D8\E1\1D\C6\01 \E8!\1C\E4\E1\1C\CA\81\1E\DA`\1C\E0\A1\1E\80s(\07w(\07yH\87q\006\18\1A\00$\00)l@\B6\00\88\05\80\14\803\D8\B0p\03\00\0B\00)\1C\BC\00\06\C2\FF\FF\FF\FF\0F\1B\88\8E\00Ha\03\E6\FD\FF\FF\FF\FF\00H\04=\84\83<\9CC9\D0C\1B\8C\03<\D4\03p\0E\E5\E0\0E\E5 \0F\E90\0E\C0\86\90\F8\FE\FF\FF\FF\7F\00\A4@\16\D2 \98\83\FF\FF\FF\FF\1F\88p`\07vx\87qh\03s\08\87vH\07v\C8\07\E0\17~A\1E\EAa\1E\E8\E1\17\C2\81\1D\D8\E1\1D\C6\01 \C2\81\1D\D8\E1\1D\C6\A1\0D\EC!\1C\E4!\1D\C2\C1\1D\E8\A1\0D\F4\A1\1C\E4\E1\1D\CA\81\1C\80_\90\05W\B0\87Q\98\87t0\07;\A8\05qX\05}8\05U\98\87W\F8\85;\F8\85_\F8\05y\A8\87y\A0\87q\88\83<\F8\85_\F8\05y\A8\87y\A0\87_\08\07v`\87w\18\87_\D0\87r\90\87w(\07r\00\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\80\0D\0B\18\08\00,\00\A4p\F0\02\18\08\FF\FF\FF\FF?l\A8\C2\E0\FF\FF\FF\FF\07\C0\14\80S\00\D2\01\F0\03\E0\0F\00\09\A8\03\A0\0F\02[\00A\10\04A\10\04A\90\D8\F0\88\C1\FF\FF\FF\FF\0F\C0)\00~\00\FC\01 \01}\10\D8\02\0B\82 \08\82 \08\82\C4\86g\0C\FE\FF\FF\FF\7F\00N\01\F0\03\E0\0F\00\09\E8\83\C0\16D\10\04A\10\04A\10$6\1Cd\10\00t\10\98\03\B0\81(\03\02\E0\83\0D\84\19\FC\FF\FF\FF\FF\00H\1B\8E3\00\00R\08\02bC\82\06\01@\0A\07/\80\01\A0\FF\FF\FF\FF\C3\06#\0D\FE\FF\FF\FF\7F\00\22@\DA@\A8A\00\9C\C1\86c\0D\02\E0\0C\82\80\D8`\B0A\00\90\02p\06\1B\A06\08\80\04\F0\03\80\14\803\08\02\22H\03d\03\E5\06\01\90\00~\00\90\82\D1\0DA@\04\E6\00\04i\C0l\A8\DE@\00\12\C0\0F\00R\00\CE\00\A8\82\80\08\CC\E1\1E\824@6$p@\00\A4p\F0\02\18\00\FA\FF\FF\FF?\00I\18\00\00 \00\00\00\13\88@\18\88\09BaL \0E$Q&\08\0B3Ah\9C\09\C2\03M \22H\9A&\14\14$\11\D5\04\C2\BA$l\82\91i\9B\C4u\13\02o\02\F1i\10\18L\08\C2`B \06\13\861 \832\98\10\98\C1\04\C2\0C\CE\00\0D\A4\09B\1A@\13\025\98\10\AC\C1\04\22\0D i\9A@\98\01\1BH\D8\84\22\0D \89\A8&\08f\D0\06\13\083p\837 &\18fp\06l \11p\00\13\AC{\08\87yh\879\90\836\A8\07wX\07wx\87{p\876\A8\07wX\07wx\87{p\87\0D\A4P\0Em\D0\0EzP\0Em\00\0Fz0\07r\A0\07s \07m\00\0Fq\00\07z\80\07z\80\07m\00\0Fr\00\07z\80\07z\80\07m\90\0Ev@\07z`\07t\D0\06\E9\10\07r\80\07z\10\07r\80\07m\E0\0Es \07z`\07t\D0\06\B3\10\07r\80\07m\E0\0E\E9\A0\07q\A0\07q\00\07z \07p\A0\F4\80\10!\19d\C8H\11\11@#\84\C9\A9&6\CF]\E4q8\87\CB\89o\B9\D8\AC\16\8E\C9f\AD\F1\B9\EE\82i\A40\81\C2\EE\D0A}\14\F28\93\BC%Y\1B/|\DA\9Et^v\98<1\B7V?E\AB\B2\22\D5\1B\E0=\80\15\1B\AB\D8\80@8\8A\8F\85\059\07\81&TB \01k\D3\13\BFC\F6\8D{\19\8Fm\99\80m\8C\B6\BA\9EW\0E\A9_a\05M\96\86P\CD\8A\AA\1B\A4r\B9U\DC|\A2\F8\BD_\DE\D3\E0\BF\E8|\9BW\83,\E0\DC\CB\89\05gu\AEh\E7\D7u\1Ah\BET\D3M\11\D6\0El\98\9C'y\C1x\C0L1\09\A8\B7\19\01\F1~\BAH\CD\99\8B \DCI\95\C5\C1\1F\C6\F2\B2\D2\F4\1F2xlW\AB\A1\BE\B6\22[\92\05w\A4h\D4\93\AEo\DD\D7g\0F\C9\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\B0\83\02\CC@\18\D6 \09\00\00\08\00\00\00\023\00\00`\07e\06f@\0Cr\90\0C\00\00\04\00\00\00\81\19\00\00\B0\83b\053 \869H\06\00\00\02\00\00\80\C0\0C\00\00\D8A\C9\83\19\10\03\1D$\03\00\00\01\00\00@`\06\00\00\EC\A0p\C2\0C\88\A1\0E\92\01\00\80\00\00\00 0\03\00\00vP~a\06\C4`\07\C9\00\00@\00\00\00\10\98\01\00\00;(\F20\03b\B8\83d\00\00 \00\00\00\08\CC\00\00\80!\96\8Ax\07\00\00\01\00\00@\00\00\00\00\04\80\19\00\C0\10\0BM`\01\01\00@\00\00\00\08\00\00\00\80\000\03\00\18b\E1\CB-\1C\080\0C\00\00\00\01\00\00\00\10\00f\00\00C\AC\D7\B1\10 \00\08\00\00\00\00\00\00\00\00\003\00\80!V\F9\C0A\02\04@\01\00\00\10\00\00\00\00\01`\06\000\C4\AA!\0A\01\02\80\00\00\00\00\00\00\00\00\000\03\00\18b\A5\D1\B2\00\01`\00\00\00\00\00\00\00\00\00\98\01\00\0C\B1\E8\E8\0E\18 \00\0E\00\00\80\00\00\00\00\08\003\00\80!\D6:\E5A\03\04\00\02\00\00\10\00\00\00\00\01`\06\000\C4\22+6p\80\00H\00\00\00\02\00\00\00 \00\CC\00\00\86X\B0\C5\06\0F\10\00\0A\00\00@\00\00\00\00\04\80\19\00\C0\10\8B\BFB\01\02\02`\01\00\00\08\00\00\00\80\000\03\00\18b\F5\99\1AD@\000\00\00\00\01\00\00\00\10\00f\00\00C\ACsk$ \00\1A\00\00\00\00\00\00\00\00\003\00\80!\16\BD\91\01\05\04\80\03\00\00\00\00\00\00\00\00`\06\000\C4\C29\A9\02\02\E0\01\00\00\00\00\00\00\00\000\03\00\90\D8 P\9C;\01\00 \0B\04\00J\00\00\002\1E\98\18\19\11L\90\8C\09&G\C6\04C2\05\FAQ\A4\1F#\00\15\08\08\08\08Q\C2>\05H\8A>P\04\F5\FF\FF\FF\FF@\B6<\9D\93yW\0F\D5\8F\85j6\19vqt\B3\D4Q\AF\CC[W\7FU\B3\87\93OJ\DF\10\BE\17\B0\B5r\954\A0\CE\BF\BF\8F\D7SO\9D\D5\03j\D3\F77\FB>x\FA\F4;\A0*\17\ED\81\B1\ED\FB\DB?\03\EA\933\D9\DC\DF\14\F2\18:\A0\10j\15\93:\BE=\99\F325\A0r\B5y_K\03\EBS\BFH\EC\1C\94\F1\E16\9C]\9E\BF\D8l{\FB+\AF\CF\E9\AF\18\ED;\96\BF\E7\F3o\FBM\AE\B3\CB\DF\B3<\0CG\7F\C5\E6\F9Kl\9E\BB\E4s\1A\CA\CC\00\00\00@\00\00\00$\00\00\00(3\03\00\00`\01\00\00`\01\00\00\A0\CC\0C\00\00\C0\05\00\00@\05\00\00\8023\00\00\00\18\00\00\00\13\00\00\00\CA\CC\00\00\00l\00\00\00P\00\00\00(3\03\00\00\90\01\00\00\F0\01\00\00@$\05`M\01`S\00\DA\14\007\05\E0M\01\80\01\00\00\00\B1\18\00\00\13\01\00\003\08\80\1C\C4\E1\1Cf\14\01=\88C8\84\C3\8CB\80\07yx\07s\98q\0C\E6\00\0F\ED\10\0E\F4\80\0E3\0CB\1E\C2\C1\1D\CE\A1\1Cf0\05=\88C8\84\83\1B\CC\03=\C8C=\8C\03=\CCx\8Ctp\07{\08\07yH\87pp\07zp\03vx\87p \87\19\CC\11\0E\EC\90\0E\E10\0Fn0\0F\E3\F0\0E\F0P\0E3\10\C4\1D\DE!\1C\D8!\1D\C2a\1Ef0\89;\BC\83;\D0C9\B4\03<\BC\83<\84\03;\CC\F0\14v`\07{h\077h\87rh\077\80\87p\90\87p`\07v(\07v\F8\05vx\87w\80\87_\08\87q\18\87r\98\87y\98\81,\EE\F0\0E\EE\E0\0E\F5\C0\0E\EC0\03b\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\06\D6\90C9\C8C9\98C9\C8C9\B8\C38\94C8\88\03;\94\C3/\BC\83<\FC\82;\D4\03;\B0\C3\0C\C7i\87pX\87rp\83th\07x`\87t\18\87t\A0\87\19\CES\0F\EE\00\0F\F2P\0E\E4\90\0E\E3@\0F\E1 \0E\ECP\0E3 (\1D\DC\C1\1E\C2A\1E\D2!\1C\DC\81\1E\DC\E0\1C\E4\E1\1D\EA\01\1Ef\18Q8\B0C:\9C\83;\CCP$v`\07{h\077`\87wx\07x\98QL\F4\90\0F\F0P\0E3\1Ej\1E\CAa\1C\E8!\1D\DE\C1\1D~\01\1E\E4\A1\1C\CC!\1D\F0a\06T\85\838\CC\C3;\B0C=\D0C9\FC\C2<\E4C;\88\C3;\B0\C3\8C\C5\0A\87y\98\87w\18\87t\08\07z(\07r\98\81\\\E3\10\0E\EC\C0\0E\E5P\0E\F30#\C1\D2A\1E\E4\E1\17\D8\E1\1D\DE\01\1EfH\19;\B0\83=\B4\83\1B\84\C38\8CC9\CC\C3<\B8\C19\C8\C3;\D4\03<\CCH\B4q\08\07v`\07q\08\87qX\87\19\DB\C6\0E\EC`\0F\ED\E0\06\F0 \0F\E50\0F\E5 \0F\F6P\0En\10\0E\E30\0E\E50\0F\F3\E0\06\E9\E0\0E\E4P\0E\F80#\E2\ECa\1C\C2\81\1D\D8\E1\17\EC!\1D\E6!\1D\C4!\1D\D8!\1D\E8!\1Ff \9D;\BCC=\B8\039\94\839\CCX\BCpp\07wx\07z\08\07zH\87wp\87\19\CB\E7\0E\EF0\0F\E1\E0\0E\E9@\0F\E9\A0\0F\E50\C3\01\03s\A8\07w\18\87_\98\87pp\87t\A0\87t\D0\87r\98\81\84A9\E0\C38\B0C=\90C9\CC@\C4\A0\1D\CA\A1\1D\E0A\1E\DE\C1\1Cf$c0\0E\E1\C0\0E\EC0\0F\E9@\0F\E50C!\83u\18\07sH\87_\A0\87|\80\87r\98\B1\94\01<\8C\C3<\94\C38\D0C:\BC\83;\CC\C3\8C\C5\0CH!\15Ba\1E\E6!\1D\CE\C1\1DR\81\14fLg0\0E\EF \0F\EF\E0\06\EFP\0F\F40\0F\E9@\0E\E5\E0\06\E6 \0F\E1\D0\0E\E50\A3@\83vh\07y\08\87\19R\1A\B8\C3;\84\03;\A4C8\CC\83\1B\84\039\90\83<\CC\03<\84\C38\94\C3\0CF\0D\C6!\1C\D8\81\1D\CA\A1\1C~\81\1E\F2\01\1E\CAa\C6\B1\06\EE\F0\0E\E6 \0F\E5P\0E3\126\18\87p\80\07z\A8\07y(\87y\98\C1\B4A8\B0\03;\BC\C38\FC\02=\BC\C3:\94\83;\CCh\DC \1D\DA\01\1E\D8!\1D\C6!\1D\E8\C1\0D\E4\A1\1C\CCa\86\F2\06\EE\F0\0E\E6\00\0F\E3\C0\0E\E10\0F\F30\83\81\83q\08\07v`\87_\A0\87p\90\87s(\07z\98\F1\C4A:\B8\03;\A4\83;\94\C3/\A0C:\CC\03=\BC\83<\E4\C3\8CK\0E\CA\81\1D\CC\E1\17\E6\A1\1C\C6\81\1E\D2\E1\1D\DC\E1\17\E0A\1E\DE\01\1E\CAA\1E\E8!\1D\CAa\1Ef\14sp\0E\F5\90\0E\E40\E3\A1\83v(\87vp\83q\08\87q@\87r\F8\05tH\07w\A0\87\19Y\1D\88\03;\BC\C38\AC\83\1B\D4\83;\A4\839\BC\83<\B4C:\D0C>\B8\01<\C8\C3;\98C:\B0C9\CCP\EC`\1C\C2\81\1D\D8\E1\1C\E4!\1C\E0\01\1Df\1Cw0\0F\F20\0E\EC\F0\0E\E3\00\00\00\00y \00\00\85\00\00\00\92\1EH C\88\0C\19\09dd\C8\C9 \81\8C\042FFF\13\81B\A0\90\F1\C4\C8\089B\86\8Cb\81\90\0B\00\00t\E0\E8B8\FC\02\00rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)branch_weights_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs: %self_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs: %_0#\08\D67\82`\81\C1\08\82\15\06#\08\96\18\8C Xc0\82`\91\C1\08\82U\06#\08\C65\82``#\08F6\82`h3\04\C1\0C\811Cp\CC\10 3\04\C9\0C\812C\B0\CC\1003\003\0CB\E3\CC <\90\8C\04&(\1566\BB6\974\B227\BAQ\02h\C8`\00\E6 \1A2\18\829\90\86\0C\06a\0E\A6!\83a\98\03j\C8` \E6\A0\1A2\18\8A9\B0\86\0C\06c\0E.\00\00\00\A9\18\00\00W\00\00\00\0B\8Ap`\87t8\07wX@\8C\C3;\B0\039,x\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\C1E\0E\E5 \0F\E5`\0E\E5 \0F\E5\E0\0E\E3P\0E\E1 \0E\ECP\0E\BF\F0\0E\F2\F0\0B\EEP\0F\EC\C0\0E\0B\8Ct8\07wx\07y(\87\05\87;\BC\83;\B8C=\B0\03;,8\DC\E1\1D\EA\C1\1D\C8\A1\1C\CCa\014\0F\E5\00\0F\E1 \0F\E1@\0F\E5\F0\0B\F3@\0F\EF \0F\E1p\0E\E5\B0\A0 \87rx\07x\A0\87\05\879\D4\83;\8C\03;\94\03=,h\CEa\1C\DA\80\1E\E4!\1C\DCa\1E\D2\81\1E\D2\E1\1D\DCaA3\0E\E6p\0E\F5\10\0E\F2@\0E\F4\10\0E\F2p\0E\E5@\0F\0B\18x\90\87r\08\07v`\87w\18\87p\A0\87r \87\05\C79\8CC\1B\B0C:\D8C9,\B0\C6\81\1D\C2\C1\1D\CE\C1\0D\C2A\1E\C6\C1\0D\C2\81\1E\E8!\1C\C6\01\1D\CA\81\1C\C6!\1C\D8\81\1D\16\1C\F0@\0F\F2\10\0E\F5@\0F\E8\B0\80X\87q0\87tX\F0\8C\C3;\B8\83=\94\83<\9CC9\B8\C38\94\C38\D0\83<\B0\C3\82\89\1C\CA!\1C\C6\81\1E\D2\C1\1E\C2\81\1E\D2\E1\1D\DC\A1\0D\E6!\1F\DAA\1C\DE\81\1D\00\00\D1\10\00\00\06\00\00\00\07\CC<\A4\83;\9C\03;\94\03=\A0\83<\94C8\90\C3\01\00\00\00a(\00\00\A9\03\00\00#\08\C6 ,\10\00\00\09\00\00\00\14j\80L!\94@A\14H\01\02\02\02\22\94\FE\FF\FF\FFCa\14    A\0D\90\1A\01 0\02\00\E1a\00\00\AF\01\00\00\22G\C8\90Q:\D8\FE\06\00\00\00\F9\E0\0F\BB\00\0E\FD@\12\BE0\0E\E5\A0\0E\F3\A0\0F\B6\D0\0B\00\00\00_RINvXs_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs_RINvXs_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs: %_0_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs: %_0_RNvXs_NtNtCs8wZRT1VDkY0_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs_RNvXs_NtNtCs8wZRT1VDkY0_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs: %self_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs: %_1_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs: %_1_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs: %self_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs: %self\00\13\04\CB\0C&\08\D6\19L\10\8Cm\82`p+\047\E0V\0Co\E0\06\DD\0A\01\0E\BC\15C\1C\C0\C1\B7B\90\030X1\CC\81\1C\84\C1\0A\81\0E\BC\15C\1D\D0\C1\B7B\B0\031X1\DC\81\1D\8C\C1\0A\01\0F\C8`\C5\90\07xP\06+\04=0\83\15\C3\1E\E8\C1\19\AC\10\F8\00\0DV\0C}\C0\07i\B0B\F0\83a\C5\F0\07~@\AC\18@\C1\0F\8A\0D\81\1Al\08\DE`\83\10\07o\B0A\98\837\D8\10\D4\C1\86`\0D6\14\7F\D0\07{\90\07w\B0!\00\85\0D\C1\1Dl\08\F2`C\B0\07\1B\82>\D8@\F4\C1\1E\E4\C1\1Dl\18\046h\03\00c\22\06\83\0FF!>\08OB\023\86\18\14@\08\82\01E\07\08\0A\D8\E0\A4\B0\90RXH$\04\FA\02\22\90\04\1D\80\AF\10\82!\06\04\14\82`\00\F1\C1\10\03#\0AA0\88\F6\A0\98d\A0\80\8F\18\02%\98t\C5\80\0A\83\0D\04x\00\86\18\18R\08\82Ar\0AA\02\07T\18\D4 \0F\C1\80\0A\C3\18\E0 P\01\D0\D9\0Ce\C0\10\83\02\08A0XR!\90N\1F\80\CF8\82\02\06\C5\88\0F\02\18p% F|\10\C2`+\01(\8C!\06\C5\04\82`\80\BC\C2\E4\96!\06\08\15\82`P\8DB\F1AU\11\83c\C4\07A\0C\BC\12\18#>\08c\D0\95`\1AC\0C\8A\09\04\C1\00\89\85\EA-\883\C4\80\80B\10\0C\A0T\18b`D!\08\06\11*H` \83\0B|J\12(\C1\A4[\86\18\18R\08\82A2\0BcP\C1\01\1D\86J\18*q\B0A2\A0\C3@\05\03\15\0E\22Q\01\D0\99\0De\C0\10\83\02\08A0Xj!(\1C1\E2\83\C0\9DA\09\86\11\1F\84\CE\0C\E4\1Ap\E4k\98`\88\C1Q\85 \180\B7\C0\06\1D9\C0x,DlP\82V\18\C5h\83Q\065\18\F1Ap\835 \81\19\04\0E\C0\88\0FB\1C\A0\01\09\CC\88\0F\C2\1C\B8\01\09\C0p\D2\80\0Ac\CA\CAA\0C\06T\00SV\0Eb0\A0\02\98\B2s\10\039\B8\019\C4\A0\00B\10\0C\16r\08\06W\D4\FF\FF\FF\FF`\10d\10<\E9\09\08\1B\981\C4\A0\00B\10\0C(_X\83!\06\05\10\82`@\F9\82\1A\0C1(\80\10\04\03\CA\17\D2`\88A\01\84 \18P\BE\80\062\D0\05\F0EP\90\84[\B8\002\811\C4\E0\B0B\10\0C\1Cs\08\84=p\D1\10\83b\02A0@\D4\01\0E\D8\80\0A\83\1E\1A\C9\19P\01\B8A#9\03*\008h$g@\85\01\1A\CD\E1\C4cA\08H`F\1A@\01\06\A4P\07\E4\9B\A8 \1E\0Bj0\90\C0\0CYd\E4\AB\AC`\88\C1Q\85 \180\F3`\E4\C1?\C0x,d\06\09\CCH\C8)\C0\80\0C:\F2]X0\C4\E0\A8B\10\0C\98{P<\91\80\F1X\E8\04\12\98!\8B@\94\82'\22!\D8\B7e\C1\10\83\A3\0AA0`\F8\E1\18\03\93\80\F1X\F0\88\99\14`\C0s\B4 \1E\0B`\A0 '\16\C0qC\0C\90+\04\C1\A0\F9\07\06!\03\94\80\03*\0C8\D0\C6@\0C\06T\00p\A0\8D\81\18\0C\A80\E8@\1B\031\18P\01\C8\816\06b0\A0\02`\B4A\0C\E2\83\10\E0\02\11\CC\90A+\90\AF\F3\82x,\88\82@\023dP\0B\E0\FB\C4 \18bpT!\08\06\CCJ\14\B1@\13\B0\0C\CC \B3`\86T\02\F0\81A\18\04C\0C\0A\0C\04\C1\00\99\89Z y\00\86\0B\83\01\15\80\F6\09`\10\8F\85\A0)\812\90#\0EP\F8 \18N\0C\06T\18b\D0\09a0\A0\02\10\83\0E\09\83\01\15\86\18tF\18\0C\A8\00\C4\A0c\C2@B\19\F8\1C.\08\0E\04\F3\00\00\00&7I\C4R\D4>\E2#>\E2#>\E2?\11a_\D0\7F\F7\BE\149\80_\D3>\ED?\87!\05\8D\8D\06\0C\7Fo\1B[\F1\DF\B9O\DB[\F1\EB{n\DB\9D\F1\D75\9D\F36\190\FC=o\9C\01\C4_\D7\F4!\14Ap\FB\88\09\06\0C\7F\AD\DB\9F0P\07B\04\C1m\DB\95V\F9R\E4\00>\EE\D3\FEO\FBR\E4\00?2\\>R\D3\B6\17P\06\1A`\FCuM\EB\B4-\06\14\7Fo\DF\F4\15\8C\C3\BF\9E\95)\F1\FF9q\12o\CDk[\BF\9D\22\D3\7F\0E,\8B#\EC\11`\FD\15!\9C\D3\96\FFu\BD\02\D6K\08b\D3\10Q\AD[\C8t\FC\02\F0\00\022a?\D2p\12\02g\B1\E6j<\C1\AD\FF\1D\14\92O\\\C8\E4#\96\B4\FC\B7\ED\D3>\E2#>bq\C2\BF\1B`\C0\F0\D7\BC1\06\0C?_\DF\06\11\04vn\8F\01\C6_\D7t\BE\9BQ\01Q\04E\98\D4\F3\E3\BE\149\80\8F\FB\B4\8F\F8\88)-\FFm\FB\B5\8F\F8\88\8F\98c\00\F1\F7\FA}\13D\10\D8\B6%\06\1CN\E4\0BN3\\\80\12\04u\EE#>\E2#6\180\FCvma\C3\8F\DB\E67\FC5n\90\01\C4_\D3\F6\89\0CA\D0\9FA\13\04u\EE#\FEtD\040\9C\86\12\04v\EF/\91\FF\1CV&\FC\F91\14\0F\D0 \C2\01\14\D2\04D\93y=\FF\DD\FBR\E4\00>\EE\D3\FEs\98f\00\F1\D7\F4m\99\01\C4_\D3\BD\B5\09\7Fo7\C4\80H\93\D1Q\C0\B28\C2/!\19\E1#>\E2#>\E2#W1\04\C1}\19D\10\D8\F7}\10Ap\D7w1\04\01nx\C3\AF\EF\171\0E\FF*\9E\D59q\12R\E8n@f\E0(\A1?.8\11q?S\D4\0F\91\F3\FC\C6B\11\E29\9D\13'\F1\D6\BC\B6\F5\DB)2\FD\E7\C0\B28\C2]\11\C2\FD\12B\E2y\9C\84\C0Y\AC\B9\1AOp\EB\7F\07\85\E4\13\172Ye\00\F1\D74}\0EL\10\D4\FE\E28\0Fq!\D35(A`\D7\FE\12\F9\CFq\12D\10\D8\B5\F5\0D\FF^\9F@\12\04\B7\8F\F8\88\8F\D8f\00\F2\D75\ED?\11a\97\01\C3o\F3F6\FC\F9m9\83\14\09\C7A\04\81\DD_\08\11\04wn8\81q\18\C6\034\88\80[\95\F1\EF>\E2#V\D7\FCu\EE#>\E2#>\E2#fG\FC\BD\9E\1Ba\C0\F0\DB\B7ai\95/E\0E\E0\EB>\ED\FF\B4/E\0E\F0#\C3\E5#um\A2\01\C5\AF\EF\F9mp\C3\AF\DF\F7@\04AM\1BS\E3D\BE\E04\83\8F\F8\88\8F\9C\85\F1\00\0D\22\DC\D6\19@\FC5\BD_\07\11\047}\14\C6\034\88`\9B\16V\F9R\E4\00\BE\EE\D3\FEO\FBR\E4\00?2\\>r\07F\10\D4\B9\8F\D8Y\F1\DF\B5_\9Bd\C0\83LD\E4K\91\03\F8\B4O\DF\F5)\10AP\E3\B7@\04A\9D\DBg\00\F1\F7\BAm\94\01E\F5S\B7m\96\01\C3o\F7\A67\FCum\A1\01\C6_\D3v\9E\DBR\F2\DF\BB\8F\F8\88\8F\D8\14\F4\E3\BE\149\80_\D3>\ED#>b\86\01\C3o\D3\96\85U\BE\149\80\8F\FB\B4\FF\D3\BE\149\C0\8F\0C\97\8F\98\9B\F1\D75\9D\F7v\180\FC;o\88\01\C7\BF\DB~\E3L\E7a<@\83\08\F9\11\1CAp\FB\88\8F\\\82\11\045\ED#7\A0\04AM\FB\88\8F\F8\88\E55\D0\E1K\91\03\F8\B4O\DF\B9E\06\14\BF\BE\E7\B4EI?\EEK\91\03\F8\B8O\FB\CF\E1#>bj\C5\7F\E7~}\10K\10\D8>\E2#>\E2#\86V\FC\B7\ED\D3\A6\180\FC|\0E\00\00\00\01b\00\00(\00\00\00[\849\00\85-\83\D0a[\06D\C8\B6\0C\0B\22\0A[\06\06\11\85-\83\84\84\C2\96a;Ba\CB\D0\1D\A1\B0e\F8\8EP\D82\88\012\0A[\8618Ba\CBP\06G(l\19\CE\E0\08\85-\83\1A \A4\B0eX\03\84\14\B6\14\A5\B0`Q)l)Ra\C1\A2R\D8r\C8\02\A1\1D\A6\80\9C\C2\96D\17\0ES@Na\C1:l\CB\B0\0B\08+l\19\C8\A1\C3\B6\0C\E9\D0a[\86w\E8\B0-\83=t\D8\96A\1F\84V\D82\ACD\87m\19^\A2\C3\B6\145Ah\1D\06\00\00\00\00\00\00a(\00\00\8B\00\00\00#\08\86\B0@\00\00\00\02\00\00\00d\0A\A1\04\0A\A2\06\00\E1a\00\00<\00\00\00\22G\C8\90Q\0A\C4_\00\00\00\00\BA\10\0E\00_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs: %self\00\13\04\0B\0D&\08F7A0\BC\15B\18p+\061\08\83nC\E0m\08\C4`\83\F0|\1B\84\07\0C\00\00c\22\06#\0FF\81\18f\0C1(\80\10\04\03*\0D\B6\14\14\170\C4\C0\00B\10\0C\A45\08\8E!\06\C5\04\82`\80\D8\011\C4\E0\C8`\10\0C\8E; \92\80\10f\AC@A\80\F8 \18\CA\0B\04\81\04f\C4\07\01QH`\C6\10\83b\02A0@\F4@\19b`H!\08\06\C9\1E\0C\01$\04\18C\0C\8A\09\04\C1\00\D9\83%>\08\D0S\02a\C8\A41\87\18\14@\08\82\C1\C2\07A\91\94\C1\82\03\01\00\00\11\00\00\00\06T\FC\F7\EE#6T\10>\ED#\07PH\13\10M\C6sH\C4R\DC>b7\84D,\C5\09\0CAp[QA\F8\B5\8FXO!\11KQ\9BQQ\F9\B4\8F\\\80\11\045\EF#\E6ST\B5\EE#\00\00\01b\00\00\11\00\00\00[\849\10\83-E@h\1D\B6e(\901\D8r\1C\04\19 c\D0a[\8E\85(\03d\0C:l\CB\D0 c\B0ep\901\D8rD\C8\18,X\87m\19$d\0C\B6\0C\D41\06[\86\EB\18\03\00\00\00\00\00\00\00a(\00\00f\00\00\00#\08\92\B0@\00\00\00\06\00\00\00d\0A\A1\04\0A\10\10\10\10\A1\F4\FF\FF\FF\1F\0A\82\C0\08\00\00\00\00\00\E1a\00\00\06\00\00\00\13\04+\0DV\08\DD\B0b\F0:b\C5\F0u\C5\86\80\DB\10x\1B\82\0F\E8\18\83\93HAJ\A1 \91\10\E8\0B\84\800f\C8\80\0D\C0G\0CA|\10\1E\A6\04n0\1C\92\065\B8\80\F8 @\0E\09\C0\90\83R\0E1(\80\10\04\83\C5\0F\82!\06\88\16\82`\F0\E8\81@D\8B+\86\18\10P\08\82\01\A4\07C\0C\8C(\04\C1 \CA\03Fr\C5\80\0A\80\18\04B\06\0F\18\1F\04\AC\8A\0FB&=\E3\18\8Ap\8D\12D\C3!E F\09\A2\E1\90\01\1D\06<\1Cl`\B0\81P\B6`\B0\E0@\00\00&\00\00\00\17@\04Am\DB\D0\E1D\BE\E04\8359\11`\FD\CF\14\F9\88\8F\F8Os\05C\10\ECw@\04A\DD[T\E1KH\A3XR\F1\D7\B9\8F\1C\C2\10\04\BC)!\82\D3\0C>\E2#\B6\B4D\80\F5?S\E4#>b7\C2O\1B\0E!\11Kq\03C\10\DC&4\FC\F7nA\C5\7F\DB~}\02D\10\D4\B8\11\1D\12\B1\14\B5\8FX\CE \00\8F\01\15\FFm\FB\B4\1D1\C0\B28\C2/!\19\E1#g@\04A\CD\1F\C1\11\04\B5\8F\F8\C8\01\14\D2\04D\13\00\00\00\00\01b\00\00\08\00\00\00[\849\F8\B6\0C\84\90mI\0AB;\C0\00\09\83\0E\DB\924\07\18 a\B0`\1D\06\00\00\00\00\00\00\00\A1 \00\00'\00\00\00\A3\04\CEP\01 $\04\19\81B\A0\10U\80\10!BD\88\10!b\84\A4\1C D\C6\08\89yA\88\0C\11#$\E4\01!2\84\A4\B4 D\C8\08\09\A9A\C8\08\09\B9A\C4\08\C9\08b\84\EA\00\E84\005\0C\80\0A\10\18 0(\90@\98@X@p@\80@x@@\00(\04\A0\0C\D4\00\00\22\01`\01\A1\12\8EF\10\03\00\8C\08\04\09\84\09\04\03@\85\A0\C0\02PA(\000\01T\10\0A\00l\00\15\84\02\00#@\05\A1\00\C0\0APA(\000\03T\10\0A\00\00q \00\00\04\00\00\002\0E\10\22\84\07\93\0A\88\E0\1B\81\09\CB\12\00\8B\8A\B2\B7\F1\1B\14zP\ED\D7Z\E8\F5>\97\D5\C0\DFaZ\AC\83]/U\D5\1E\00\00\00\00e\0C\00\00\A3\00\00\00\12\03\94 \05\00\00\00\04\00\00\00\AA\03\00\00D\00\00\00L\00\00\00\01\00\00\00X\00\00\00\00\00\00\00X\00\00\00\17\00\00\00\80\02\00\00\00\00\00\00\EE\03\00\00\16\00\00\00\04\04\00\00\1A\00\00\00&\00\00\00\00\00\00\00\80\02\00\00\00\00\00\00\00\00\00\00\17\00\00\00\00\00\00\00\0A\01\00\00\1E\00\00\00\0A\01\00\00\1E\00\00\00\FF\FF\FF\FF\004\00\00(\01\00\00P\00\00\00(\01\00\00P\00\00\00\FF\FF\FF\FF\004\00\00x\01\00\00W\00\00\00x\01\00\00W\00\00\00\FF\FF\FF\FF\000\00\00\CF\01\00\00\16\00\00\00\CF\01\00\00\16\00\00\00\FF\FF\FF\FF\08,\00\00\E5\01\00\000\00\00\00\E5\01\00\000\00\00\00\FF\FF\FF\FF\084\00\00\15\02\00\00\14\00\00\00\15\02\00\00\14\00\00\00\FF\FF\FF\FF\08,\00\00)\02\00\00\0B\00\00\00)\02\00\00\0B\00\00\00\FF\FF\FF\FF\08,\00\004\02\00\007\00\00\004\02\00\007\00\00\00\FF\FF\FF\FF\084\00\00k\02\00\009\00\00\00k\02\00\009\00\00\00\FF\FF\FF\FF\084\00\00\A4\02\00\00,\00\00\00\A4\02\00\00,\00\00\00\FF\FF\FF\FF\084\00\00\D0\02\00\00,\00\00\00\D0\02\00\00,\00\00\00\FF\FF\FF\FF\084\00\00\FC\02\00\00A\00\00\00\FC\02\00\00A\00\00\00\FF\FF\FF\FF\084\00\00=\03\00\00*\00\00\00=\03\00\00*\00\00\00\FF\FF\FF\FF\084\00\00g\03\00\00\0D\00\00\00g\03\00\00\0D\00\00\00\FF\FF\FF\FF\08,\00\00t\03\00\00$\00\00\00t\03\00\00$\00\00\00\FF\FF\FF\FF\08,\00\00\98\03\00\00\12\00\00\00\98\03\00\00\12\00\00\00\FF\FF\FF\FF\08,\00\00\1E\04\00\00(\00\00\00\00\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00F\04\00\00(\00\00\00&\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00n\04\00\00(\00\00\00L\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\96\04\00\00(\00\00\00r\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\BE\04\00\00(\00\00\00\98\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\E6\04\00\00(\00\00\00\BE\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\0E\05\00\00(\00\00\00\E4\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\00\00\00\00]\0C\00\00Q\01\00\00\12\03\94v\1A\00\00\00alloc_12d8db0aa622cba466e4d978f6bfae4ealloc_dcf5de7fc9699563078848026703a690alloc_abe2773e2ae538752557af4c213c855calloc_d5811af19b9e4dbc45532142761b08a8alloc_020196a8be97e528c424eb46685c2283alloc_651ad17f8c1d2eaca76f6dcd68f841fballoc_cbecd46271ef918c3b7f1b99baba530e_RNvCsiWzXAUA8eCR_3bfs7run_bfs_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCsiWzXAUA8eCR_3bfs_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsiWzXAUA8eCR_3bfsllvm.lifetime.start.p0_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_errorllvm.lifetime.end.p0llvm.assume_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2_RNvCsif6UbKzGJsO_7___rustc12___rust_allocllvm.umax.i32llvm.experimental.noalias.scope.declllvm.memset.p0.i3223.1.6-rust-1.102.0-nightly 08ec928a5bd1866f4008c8ad216166ca685fd380wasm32-unknown-unknownbfs.dca989b79135a123-cgu.0.Lalloc_12d8db0aa622cba466e4d978f6bfae4e.Lalloc_dcf5de7fc9699563078848026703a690.Lalloc_abe2773e2ae538752557af4c213c855c.Lalloc_d5811af19b9e4dbc45532142761b08a8.Lalloc_020196a8be97e528c424eb46685c2283.Lalloc_651ad17f8c1d2eaca76f6dcd68f841fb.Lalloc_cbecd46271ef918c3b7f1b99baba530e\00\00\00\00\00\00", section ".llvmbc"
@rustc.embedded.cmdline = private global [0 x i8] zeroinitializer, section ".llvmcmd"

; bfs::run_bfs
; Function Attrs: noinline nounwind
define dso_local void @_RNvCsiWzXAUA8eCR_3bfs7run_bfs(ptr dead_on_unwind noalias nofree noundef writable writeonly sret([12 x i8]) align 4 captures(none) dereferenceable(12) %dist, ptr noalias nofree noundef readonly align 4 captures(none) dereferenceable(20) %g, i32 noundef %src) unnamed_addr #0 !guid !8 {
start:
  %queue = alloca [12 x i8], align 4
  %0 = getelementptr inbounds nuw i8, ptr %g, i32 16
  %n = load i32, ptr %0, align 4, !noundef !9
  tail call void @llvm.experimental.noalias.scope.decl(metadata !10)
  %_32.0.i.i.i = shl i32 %n, 2
  %_32.1.i.i.i = icmp ult i32 %n, 1073741824
  %_37.i.i.i = icmp ult i32 %_32.0.i.i.i, 2147483645
  %or.cond.i.i.i = and i1 %_32.1.i.i.i, %_37.i.i.i
  br i1 %or.cond.i.i.i, label %bb15.i.i.i, label %bb3.i.i, !prof !13

bb15.i.i.i:                                       ; preds = %start
  %1 = icmp eq i32 %_32.0.i.i.i, 0
  br i1 %1, label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCsiWzXAUA8eCR_3bfs.exit.i, label %bb3.i.i.i

bb3.i.i.i:                                        ; preds = %bb15.i.i.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !14
; call __rustc::__rust_alloc
  %2 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) %_32.0.i.i.i, i32 noundef 4) #15, !noalias !14
  %3 = icmp eq ptr %2, null
  br i1 %3, label %bb3.i.i, label %bb10.i.i.i

bb10.i.i.i:                                       ; preds = %bb3.i.i.i
  %4 = ptrtoint ptr %2 to i32
  br label %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCsiWzXAUA8eCR_3bfs.exit.i

bb3.i.i:                                          ; preds = %bb3.i.i.i, %start
  %_4.sroa.4.0.ph.i.i = phi i32 [ 4, %bb3.i.i.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %_4.sroa.4.0.ph.i.i, i32 %_32.0.i.i.i) #16, !noalias !10
  unreachable

_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCsiWzXAUA8eCR_3bfs.exit.i: ; preds = %bb10.i.i.i, %bb15.i.i.i
  %_4.sroa.4.0.i.i = phi i32 [ %n, %bb10.i.i.i ], [ 0, %bb15.i.i.i ]
  %_4.sroa.10.0.i.i = phi i32 [ %4, %bb10.i.i.i ], [ 4, %bb15.i.i.i ]
  %5 = inttoptr i32 %_4.sroa.10.0.i.i to ptr
  %_7.i.i = icmp samesign ule i32 %n, %_4.sroa.4.0.i.i
  tail call void @llvm.assume(i1 %_7.i.i)
  %6 = icmp eq i32 %n, 0
  br i1 %6, label %bb15.i.thread, label %bb15.i

bb15.i.thread:                                    ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCsiWzXAUA8eCR_3bfs.exit.i
  store i32 %_4.sroa.4.0.i.i, ptr %dist, align 4, !alias.scope !10
  %v.sroa.4.0._0.sroa_idx.i10 = getelementptr inbounds nuw i8, ptr %dist, i32 4
  store ptr %5, ptr %v.sroa.4.0._0.sroa_idx.i10, align 4, !alias.scope !10
  %v.sroa.6.0._0.sroa_idx.i11 = getelementptr inbounds nuw i8, ptr %dist, i32 8
  store i32 0, ptr %v.sroa.6.0._0.sroa_idx.i11, align 4, !alias.scope !10
  call void @llvm.lifetime.start.p0(ptr nonnull %queue)
  br label %bb15

bb15.i:                                           ; preds = %_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner16with_capacity_inCsiWzXAUA8eCR_3bfs.exit.i
  tail call void @llvm.memset.p0.i32(ptr nonnull align 4 %5, i8 -1, i32 %_32.0.i.i.i, i1 false), !noalias !17
  store i32 %_4.sroa.4.0.i.i, ptr %dist, align 4, !alias.scope !10
  %v.sroa.4.0._0.sroa_idx.i = getelementptr inbounds nuw i8, ptr %dist, i32 4
  store ptr %5, ptr %v.sroa.4.0._0.sroa_idx.i, align 4, !alias.scope !10
  %v.sroa.6.0._0.sroa_idx.i = getelementptr inbounds nuw i8, ptr %dist, i32 8
  store i32 %n, ptr %v.sroa.6.0._0.sroa_idx.i, align 4, !alias.scope !10
  call void @llvm.lifetime.start.p0(ptr nonnull %queue)
  br i1 %1, label %bb15, label %bb3.i

bb3.i:                                            ; preds = %bb15.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15, !noalias !20
; call __rustc::__rust_alloc
  %7 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) %_32.0.i.i.i, i32 noundef 4) #15, !noalias !20
  %8 = icmp eq ptr %7, null
  br i1 %8, label %bb14, label %bb10.i

bb10.i:                                           ; preds = %bb3.i
  %9 = ptrtoint ptr %7 to i32
  br label %bb15

bb14:                                             ; preds = %bb3.i
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef 4, i32 %_32.0.i.i.i) #16
  unreachable

bb15:                                             ; preds = %bb15.i, %bb10.i, %bb15.i.thread
  %_39.sroa.4.0.ph = phi i32 [ 0, %bb15.i.thread ], [ 0, %bb15.i ], [ %n, %bb10.i ]
  %_39.sroa.10.0.ph = phi i32 [ 4, %bb15.i.thread ], [ 4, %bb15.i ], [ %9, %bb10.i ]
  %10 = inttoptr i32 %_39.sroa.10.0.ph to ptr
  %_42 = icmp samesign ule i32 %n, %_39.sroa.4.0.ph
  tail call void @llvm.assume(i1 %_42)
  store i32 %_39.sroa.4.0.ph, ptr %queue, align 4
  %11 = getelementptr inbounds nuw i8, ptr %queue, i32 4
  store ptr %10, ptr %11, align 4
  %12 = getelementptr inbounds nuw i8, ptr %queue, i32 8
  %_53 = icmp ult i32 %src, %n
  br i1 %_53, label %bb21.lr.ph, label %panic

panic:                                            ; preds = %bb15
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %src, i32 noundef %n, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_dcf5de7fc9699563078848026703a690) #16
  unreachable

bb21.lr.ph:                                       ; preds = %bb15
  %_5 = getelementptr inbounds nuw [4 x i8], ptr %5, i32 %src
  store i32 0, ptr %_5, align 4
  store i32 %src, ptr %10, align 4
  store i32 1, ptr %12, align 4
  %13 = getelementptr inbounds nuw i8, ptr %g, i32 4
  %_31.1 = load i32, ptr %13, align 4
  %_32.0 = load ptr, ptr %g, align 4, !nonnull !9, !align !23
  %14 = getelementptr inbounds nuw i8, ptr %g, i32 12
  %_35.1 = load i32, ptr %14, align 4
  %15 = getelementptr inbounds nuw i8, ptr %g, i32 8
  %_35.0 = load ptr, ptr %15, align 4, !nonnull !9, !align !23
  br label %bb21

bb1.loopexit:                                     ; preds = %bb9, %bb23
  %_9 = phi i32 [ %_965, %bb23 ], [ %_962, %bb9 ]
  %_11059 = phi ptr [ %_11058, %bb23 ], [ %_11060, %bb9 ]
  %_6752 = phi ptr [ %_67, %bb23 ], [ %_6753, %bb9 ]
  %_63 = icmp ult i32 %_9, 536870912
  tail call void @llvm.assume(i1 %_63)
  %_7 = icmp samesign ult i32 %17, %_9
  br i1 %_7, label %bb21, label %bb10

bb10:                                             ; preds = %bb1.loopexit
  %self1.i.i.i.i.i.pre = load i32, ptr %queue, align 4, !range !24, !alias.scope !25, !noalias !36
  tail call void @llvm.experimental.noalias.scope.decl(metadata !38)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !39)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !40)
  tail call void @llvm.experimental.noalias.scope.decl(metadata !41)
  %16 = icmp eq i32 %self1.i.i.i.i.i.pre, 0
  br i1 %16, label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs.exit, label %bb2.i.i.i.i

bb2.i.i.i.i:                                      ; preds = %bb10
  %alloc_size.i.i.i.i.i = shl nuw i32 %self1.i.i.i.i.i.pre, 2
  %_15.i.i.i.i.i = load ptr, ptr %11, align 4, !alias.scope !25, !noalias !36, !nonnull !9, !noundef !9
; call __rustc::__rust_dealloc
  tail call void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr noundef nonnull %_15.i.i.i.i.i, i32 noundef %alloc_size.i.i.i.i.i, i32 noundef range(i32 1, -2147483647) 4) #15, !noalias !42
  br label %_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs.exit

_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs.exit: ; preds = %bb10, %bb2.i.i.i.i
  call void @llvm.lifetime.end.p0(ptr nonnull %queue)
  ret void

bb21:                                             ; preds = %bb21.lr.ph, %bb1.loopexit
  %_965 = phi i32 [ 1, %bb21.lr.ph ], [ %_9, %bb1.loopexit ]
  %_11058 = phi ptr [ %10, %bb21.lr.ph ], [ %_11059, %bb1.loopexit ]
  %_67 = phi ptr [ %10, %bb21.lr.ph ], [ %_6752, %bb1.loopexit ]
  %qh.sroa.0.035 = phi i32 [ 0, %bb21.lr.ph ], [ %17, %bb1.loopexit ]
  %_11 = getelementptr inbounds nuw [4 x i8], ptr %_67, i32 %qh.sroa.0.035
  %u = load i32, ptr %_11, align 4, !noundef !9
  %17 = add nuw nsw i32 %qh.sroa.0.035, 1
  %_71 = icmp ult i32 %u, %n
  br i1 %_71, label %bb22, label %panic2

bb22:                                             ; preds = %bb21
  %_14 = getelementptr inbounds nuw [4 x i8], ptr %5, i32 %u
  %du = load i32, ptr %_14, align 4, !noundef !9
  %_18 = icmp ult i32 %u, %_31.1
  br i1 %_18, label %bb3, label %panic3

panic2:                                           ; preds = %bb21
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %u, i32 noundef %n, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_abe2773e2ae538752557af4c213c855c) #16
  unreachable

bb3:                                              ; preds = %bb22
  %18 = getelementptr inbounds nuw [4 x i8], ptr %_32.0, i32 %u
  %_16 = load i32, ptr %18, align 4, !noundef !9
  %_21 = add nuw nsw i32 %u, 1
  %_23 = icmp ult i32 %_21, %_31.1
  br i1 %_23, label %bb4, label %panic4

panic3:                                           ; preds = %bb22
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %u, i32 noundef %_31.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_d5811af19b9e4dbc45532142761b08a8) #16
  unreachable

bb4:                                              ; preds = %bb3
  %19 = getelementptr inbounds nuw [4 x i8], ptr %_32.0, i32 %_21
  %_20 = load i32, ptr %19, align 4, !noundef !9
  %_78 = icmp ugt i32 %_16, %_20
  %_72.not = icmp ugt i32 %_20, %_35.1
  %or.cond = or i1 %_78, %_72.not
  br i1 %or.cond, label %bb25, label %bb23, !prof !43

panic4:                                           ; preds = %bb3
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %_21, i32 noundef %_31.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_020196a8be97e528c424eb46685c2283) #16
  unreachable

bb23:                                             ; preds = %bb4
  %_85 = getelementptr inbounds nuw [4 x i8], ptr %_35.0, i32 %_20
  %_9230 = icmp samesign eq i32 %_16, %_20
  br i1 %_9230, label %bb1.loopexit, label %bb29.lr.ph

bb29.lr.ph:                                       ; preds = %bb23
  %_81 = getelementptr inbounds nuw [4 x i8], ptr %_35.0, i32 %_16
  %20 = add i32 %du, 1
  br label %bb29

bb25:                                             ; preds = %bb4
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef %_16, i32 noundef %_20, i32 noundef %_35.1, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_cbecd46271ef918c3b7f1b99baba530e) #16
  unreachable

bb29:                                             ; preds = %bb29.lr.ph, %bb9
  %_963 = phi i32 [ %_965, %bb29.lr.ph ], [ %_962, %bb9 ]
  %_11057 = phi ptr [ %_11058, %bb29.lr.ph ], [ %_11060, %bb9 ]
  %_102 = phi i32 [ %_965, %bb29.lr.ph ], [ %_10255, %bb9 ]
  %_6750 = phi ptr [ %_67, %bb29.lr.ph ], [ %_6753, %bb9 ]
  %iter.sroa.0.031 = phi ptr [ %_81, %bb29.lr.ph ], [ %_98, %bb9 ]
  %_98 = getelementptr inbounds nuw i8, ptr %iter.sroa.0.031, i32 4
  %v_u32 = load i32, ptr %iter.sroa.0.031, align 4, !noundef !9
  %_100 = icmp ult i32 %v_u32, %n
  br i1 %_100, label %bb30, label %panic5

bb30:                                             ; preds = %bb29
  %_29 = getelementptr inbounds nuw [4 x i8], ptr %5, i32 %v_u32
  %_28 = load i32, ptr %_29, align 4, !noundef !9
  %21 = icmp eq i32 %_28, -1
  br i1 %21, label %bb31, label %bb9

panic5:                                           ; preds = %bb29
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef %v_u32, i32 noundef %n, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16) @alloc_651ad17f8c1d2eaca76f6dcd68f841fb) #16
  unreachable

bb31:                                             ; preds = %bb30
  store i32 %20, ptr %_29, align 4
  %_109 = load i32, ptr %queue, align 4, !range !24, !noundef !9
  %_103 = icmp eq i32 %_102, %_109
  br i1 %_103, label %bb32, label %bb35

bb32:                                             ; preds = %bb31
; call <alloc::raw_vec::RawVec<usize>>::grow_one
  call void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCsiWzXAUA8eCR_3bfs(ptr noalias nofree noundef nonnull align 4 dereferenceable(8) %queue) #15
  %_110.pre = load ptr, ptr %11, align 4
  br label %bb35

bb35:                                             ; preds = %bb31, %bb32
  %_110 = phi ptr [ %_11057, %bb31 ], [ %_110.pre, %bb32 ]
  %_107 = getelementptr inbounds nuw [4 x i8], ptr %_110, i32 %_102
  store i32 %v_u32, ptr %_107, align 4
  %22 = add i32 %_102, 1
  store i32 %22, ptr %12, align 4
  br label %bb9

bb9:                                              ; preds = %bb30, %bb35
  %_962 = phi i32 [ %_963, %bb30 ], [ %22, %bb35 ]
  %_11060 = phi ptr [ %_11057, %bb30 ], [ %_110, %bb35 ]
  %_10255 = phi i32 [ %_102, %bb30 ], [ %22, %bb35 ]
  %_6753 = phi ptr [ %_6750, %bb30 ], [ %_110, %bb35 ]
  %_92 = icmp eq ptr %_98, %_85
  br i1 %_92, label %bb1.loopexit, label %bb29
}

; <alloc::raw_vec::RawVec<usize>>::grow_one
; Function Attrs: cold noinline nounwind
define dso_local void @_RNvMs7_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCsiWzXAUA8eCR_3bfs(ptr noalias nofree noundef align 4 captures(none) dereferenceable(8) %self) unnamed_addr #1 !guid !44 {
start:
  %self3.i = alloca [12 x i8], align 4
  %self1 = load i32, ptr %self, align 4, !range !24, !noundef !9
  tail call void @llvm.experimental.noalias.scope.decl(metadata !45)
  %v16.i = shl nuw i32 %self1, 1
  %0 = tail call i32 @llvm.umax.i32(i32 %v16.i, i32 4)
  call void @llvm.lifetime.start.p0(ptr nonnull %self3.i), !noalias !45
; call <alloc::raw_vec::RawVecInner>::finish_grow
  call fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsiWzXAUA8eCR_3bfs(ptr noalias nofree noundef sret([12 x i8]) align 4 captures(none) dereferenceable(12) %self3.i, ptr noalias nofree noundef nonnull readonly align 4 captures(address, read_provenance) dereferenceable(8) %self, i32 noundef %0) #15
  %_37.i = load i32, ptr %self3.i, align 4, !range !48, !noalias !45, !noundef !9
  %1 = trunc nuw i32 %_37.i to i1
  %2 = getelementptr inbounds nuw i8, ptr %self3.i, i32 4
  br i1 %1, label %bb18.i, label %bb3

bb18.i:                                           ; preds = %start
  %e.0.i = load i32, ptr %2, align 4, !range !49, !noalias !45, !noundef !9
  %3 = getelementptr inbounds nuw i8, ptr %self3.i, i32 8
  %e.1.i = load i32, ptr %3, align 4, !noalias !45
  call void @llvm.lifetime.end.p0(ptr nonnull %self3.i), !noalias !45
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef %e.0.i, i32 %e.1.i) #16
  unreachable

bb3:                                              ; preds = %start
  %v.0.i = load ptr, ptr %2, align 4, !noalias !45, !nonnull !9, !noundef !9
  call void @llvm.lifetime.end.p0(ptr nonnull %self3.i), !noalias !45
  %4 = getelementptr inbounds nuw i8, ptr %self, i32 4
  store ptr %v.0.i, ptr %4, align 4, !alias.scope !45
  %5 = icmp sgt i32 %0, -1
  tail call void @llvm.assume(i1 %5)
  store i32 %0, ptr %self, align 4, !alias.scope !45
  ret void
}

; <alloc::raw_vec::RawVecInner>::finish_grow
; Function Attrs: cold nounwind
define internal fastcc void @_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner11finish_growCsiWzXAUA8eCR_3bfs(ptr dead_on_unwind noalias nofree noundef nonnull writable writeonly sret([12 x i8]) align 4 captures(none) dereferenceable(12) initializes((0, 8)) %_0, ptr noalias nofree noundef nonnull readonly align 4 captures(none) dereferenceable(8) %self, i32 noundef range(i32 4, 0) %cap) unnamed_addr #2 !guid !50 {
start:
  %_32.0 = shl i32 %cap, 2
  %_32.1 = icmp ult i32 %cap, 1073741824
  %_37 = icmp ult i32 %_32.0, 2147483645
  %or.cond = and i1 %_32.1, %_37
  br i1 %or.cond, label %bb12, label %bb14, !prof !13

bb12:                                             ; preds = %start
  %self1.i = load i32, ptr %self, align 4, !range !24, !alias.scope !51, !noalias !54, !noundef !9
  %0 = icmp eq i32 %self1.i, 0
  br i1 %0, label %bb1.i.i, label %bb3

bb14:                                             ; preds = %start
  %1 = getelementptr inbounds nuw i8, ptr %_0, i32 4
  store i32 0, ptr %1, align 4
  br label %bb8

bb3:                                              ; preds = %bb12
  %alloc_size.i = shl nuw i32 %self1.i, 2
  %2 = getelementptr inbounds nuw i8, ptr %self, i32 4
  %_15.i = load ptr, ptr %2, align 4, !alias.scope !51, !noalias !54, !nonnull !9, !noundef !9
  %cond.i.i = icmp ule i32 %alloc_size.i, %_32.0
  tail call void @llvm.assume(i1 %cond.i.i)
; call __rustc::__rust_realloc
  %raw_ptr.i.i = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr noundef nonnull %_15.i, i32 noundef %alloc_size.i, i32 noundef 4, i32 noundef range(i32 0, 2147483645) %_32.0) #15
  br label %bb7

bb1.i.i:                                          ; preds = %bb12
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #15
; call __rustc::__rust_alloc
  %3 = tail call noundef align 4 ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef range(i32 0, 2147483645) %_32.0, i32 noundef 4) #15
  br label %bb7

bb7:                                              ; preds = %bb1.i.i, %bb3
  %raw_ptr.i.i.pn = phi ptr [ %raw_ptr.i.i, %bb3 ], [ %3, %bb1.i.i ]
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

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCs8wZRT1VDkY0_5alloc7raw_vec12handle_error(i32 noundef range(i32 0, -2147483647), i32) unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #5

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCsif6UbKzGJsO_4core9panicking18panic_bounds_check(i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #6

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCsif6UbKzGJsO_4core5slice5index16slice_index_fail(i32 noundef, i32 noundef, i32 noundef, ptr noalias nofree noundef readonly align 4 captures(address, read_provenance) dereferenceable(16)) unnamed_addr #7

; __rustc::__rust_dealloc
; Function Attrs: nounwind allockind("free")
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc14___rust_dealloc(ptr allocptr noundef nonnull captures(address), i32 noundef, i32 noundef range(i32 1, -2147483647)) unnamed_addr #8

; __rustc::__rust_realloc
; Function Attrs: nounwind allockind("realloc,aligned") allocsize(3)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc14___rust_realloc(ptr allocptr noundef nonnull, i32 noundef, i32 allocalign noundef range(i32 1, -2147483647), i32 noundef) unnamed_addr #9

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCsif6UbKzGJsO_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #10

; __rustc::__rust_alloc
; Function Attrs: nounwind allockind("alloc,uninitialized,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCsif6UbKzGJsO_7___rustc12___rust_alloc(i32 noundef, i32 allocalign noundef range(i32 1, -2147483647)) unnamed_addr #11

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare void @llvm.experimental.noalias.scope.decl(metadata) #13

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i32(ptr writeonly captures(none), i8, i32, i1 immarg) #14

attributes #0 = { noinline nounwind "target-cpu"="generic" }
attributes #1 = { cold noinline nounwind "target-cpu"="generic" }
attributes #2 = { cold nounwind "target-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #6 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" }
attributes #7 = { cold noinline noreturn nounwind "target-cpu"="generic" }
attributes #8 = { nounwind allockind("free") "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #9 = { nounwind allockind("realloc,aligned") allocsize(3) "alloc-family"="__rust_alloc" "target-cpu"="generic" }
attributes #10 = { nounwind "target-cpu"="generic" }
attributes #11 = { nounwind allockind("alloc,uninitialized,aligned") allocsize(0) "alloc-family"="__rust_alloc" "alloc-variant-zeroed"="_RNvCsif6UbKzGJsO_7___rustc19___rust_alloc_zeroed" "target-cpu"="generic" }
attributes #12 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #14 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #15 = { nounwind }
attributes #16 = { noreturn nounwind }

!llvm.ident = !{!7}

!0 = !{i64 2398118549157131151}
!1 = !{i64 -4399535718414029401}
!2 = !{i64 1425819626309512051}
!3 = !{i64 5920873087756009917}
!4 = !{i64 -8452780031339132915}
!5 = !{i64 -8045582911008141197}
!6 = !{i64 -5759536415487476426}
!7 = !{!"rustc version 1.102.0-nightly (6181cc4f0 2026-11-28)"}
!8 = !{i64 -7514010357517068047}
!9 = !{}
!10 = !{!11}
!11 = distinct !{!11, !12, !"_RINvXs_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs: %_0"}
!12 = distinct !{!12, !"_RINvXs_NtNtCs8wZRT1VDkY0_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECsiWzXAUA8eCR_3bfs"}
!13 = !{!"branch_weights", i32 2000, i32 2002}
!14 = !{!15, !11}
!15 = distinct !{!15, !16, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs: %_0"}
!16 = distinct !{!16, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs"}
!17 = !{!18, !11}
!18 = distinct !{!18, !19, !"_RNvXs_NtNtCs8wZRT1VDkY0_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs: %self"}
!19 = distinct !{!19, !"_RNvXs_NtNtCs8wZRT1VDkY0_5alloc3vec16spec_extend_withINtB6_3VeclEINtB4_14SpecExtendWithlE16spec_extend_withCsiWzXAUA8eCR_3bfs"}
!20 = !{!21}
!21 = distinct !{!21, !22, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs: %_0"}
!22 = distinct !{!22, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsiWzXAUA8eCR_3bfs"}
!23 = !{i64 4}
!24 = !{i32 0, i32 -2147483648}
!25 = !{!26, !28, !30, !32, !34}
!26 = distinct !{!26, !27, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs: %self"}
!27 = distinct !{!27, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs"}
!28 = distinct !{!28, !29, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs: %self"}
!29 = distinct !{!29, !"_RNvMs6_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner10deallocateCsiWzXAUA8eCR_3bfs"}
!30 = distinct !{!30, !31, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs: %self"}
!31 = distinct !{!31, !"_RNvXs4_NtCs8wZRT1VDkY0_5alloc7raw_vecINtB5_6RawVecjENtNtNtCsif6UbKzGJsO_4core3ops4drop4Drop4dropCsiWzXAUA8eCR_3bfs"}
!32 = distinct !{!32, !33, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs: %_1"}
!33 = distinct !{!33, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc7raw_vec6RawVecjEECsiWzXAUA8eCR_3bfs"}
!34 = distinct !{!34, !35, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs: %_1"}
!35 = distinct !{!35, !"_RINvNtCsif6UbKzGJsO_4core3ptr9drop_glueINtNtCs8wZRT1VDkY0_5alloc3vec3VecjEECsiWzXAUA8eCR_3bfs"}
!36 = !{!37}
!37 = distinct !{!37, !27, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs: %_0"}
!38 = !{!34}
!39 = !{!32}
!40 = !{!30}
!41 = !{!28}
!42 = !{!28, !30, !32, !34}
!43 = !{!"branch_weights", i32 4001, i32 4000000}
!44 = !{i64 -6095403462199772693}
!45 = !{!46}
!46 = distinct !{!46, !47, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs: %self"}
!47 = distinct !{!47, !"_RNvMs8_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14grow_amortizedCsiWzXAUA8eCR_3bfs"}
!48 = !{i32 0, i32 2}
!49 = !{i32 0, i32 -2147483647}
!50 = !{i64 -3434533498763318940}
!51 = !{!52}
!52 = distinct !{!52, !53, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs: %self"}
!53 = distinct !{!53, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs"}
!54 = !{!55}
!55 = distinct !{!55, !53, !"_RNvMs5_NtCs8wZRT1VDkY0_5alloc7raw_vecNtB5_11RawVecInner14current_memoryCsiWzXAUA8eCR_3bfs: %_0"}
