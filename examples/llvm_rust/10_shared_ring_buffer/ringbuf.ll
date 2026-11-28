; ModuleID = 'ringbuf.b608672ac3801a82-cgu.0'
source_filename = "ringbuf.b608672ac3801a82-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_836e252c3df49ea33923e77fbeb5fdf2 = private unnamed_addr constant [52 x i8] c"examples/llvm_rust/10_shared_ring_buffer/ringbuf.rs\00", align 1, !guid !0
@alloc_baab667254107dbaa2bfb3c05686fd37 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_836e252c3df49ea33923e77fbeb5fdf2, [16 x i8] c"3\00\00\00\00\00\00\00$\00\00\00\1A\00\00\00" }>, align 8, !guid !1
@alloc_bbab80cbe47dd595e705a0d4882b37df = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_836e252c3df49ea33923e77fbeb5fdf2, [16 x i8] c"3\00\00\00\00\00\00\00\19\00\00\00\12\00\00\00" }>, align 8, !guid !2
@rustc.embedded.module = private constant [7164 x i8] c"BC\C0\DE5\14\00\00\0F\00\00\00b\0C0\1C\C1\C7\0A\AC`\0B\AD \07s\E0\06q\E0\06v\D0\06\F2P\0F\F3@\0Fm\10\07n\10\07p \07n\00\07m\E0\0E\E9p\0E\E8@\0F\EC\90\0FB\14 S\00\00\00\00!\0C\00\00\B8\05\00\00\0B\02!\00\02\00\00\00#\00\00\00\07\81#\91A\C8\04I\06\1029\92\01\84\0C%\05\08\19\1E\04\8Bb\80\14E\02B\8A#\84$\17\84H!d(p\100\96\14d\A4\10\91`\C9B\86\0C\11\09\8E8d\84H\E2\90\11\22HR\80\0C\19!\96\02d\C8\08\11$9@F\8A\10\CB\012R\84H2TPT \A3\B8@Fr\81\0C\192\86\0F\96+2\A4\18\19I\0E2d\C4Xr\90!#F\90%\10\1D:t\C8\88\8E\90!D\86\8C\0424\00\00\89 \00\00\16\00\00\00\22f\04\10\B2B\82I\11RB\82I\91q\C2PH\0A\09&E\C6\05BR&\08,\9A#@\92&$D\B0\02\18s\04\A0P\84\02F\00\CAp@I\980G\10\18A\85\22,P\06\05B\19N)E8\AA\10\A7\14P\82S\06PJ)\0E\08E\0D\04L\01\00Q\18\00\00B\01\00\00\1B\EA!\F8\FF\FF\FF\FF\010\05\C0\0F\00\07\80\03\E0\0F\00\09\E8\83\C0\16B\10\04A\10\04A\10$\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`\03!\00\00)l\98\86\00H\00?\00H\01\A8\82\00\09\CC\01\08\D2\00\0E6\A0\03\F1\FF\FF\FF\FF\03\E0\00\12A\0F\E1 \0F\E7P\0E\F4\D0\06\E3\00\0F\F5\00\9CC9\B8C9\C8C:\8C\03@\D0C8\C8\C39\94\03=\B4\819\94C8\D0C=\C8C9\CC\03\B0\06\E2P\0F\EC\B0\0Em\D0\0E\E5\D0\0E\EF \0F\F9\C0\06k\D0\0E\F5@\0F\E1 \0E\ECP\0Emp\0E\EC\F0\0E\E2\10\0E\EC0\0Fl\B0\06\F3\90\0E\E7\E0\0EmP\0E\F8@\0Fl\B0\06\EE\F0\0E\EE@\0F\F2\10\0E\F0\00\0F\E9\E0\0E\E7\D0\06\E6\00\0F\F4\F0\0E\E9\E0\0E\F4\00l\D0\8A\00\D8\05 \01\FC\00 \05 \17\00:0\BA$\08\90\C0\1C\80 \0D\E0`\03a\08\00)l\88\8E\00H\00?\00H!\08\90\C0\1C\80 \0D\E0`\83\81\00\00)\00b\B0\C1\1D\92\FF\FF\FF\FF\1F\002\00\0C \02$`\22\E8!\1C\E4\E1\1C\CA\81\1E\DA`\1C\E0\A1\1E\80s(\07w(\07yH\87q\00\08z\08\07y8\87r\A0\8760\87r\08\07z\A8\07y(\87y\00\D6@\1C\EA\81\1D\D6\A1\0D\DA\A1\1C\DA\E1\1D\E4!\1F\D8`\0D\DA\A1\1E\E8!\1C\C4\81\1D\CA\A1\0D\CE\81\1D\DEA\1C\C2\81\1D\E6\81\0D\D6`\1E\D2\E1\1C\DC\A1\0D\CA\01\1F\E8\81\0D\D6\C0\1D\DE\C1\1D\E8A\1E\C2\01\1E\E0!\1D\DC\E1\1C\DA\C0\1C\E0\81\1E\DE!\1D\DC\81\1E\80\0D\89\12\00\A4p\F0\02(\00\FF\FF\FF\FF\FF\FF\FF\FF\FF\CF\86h\F9\FF\FF\FF\FF\010\05\E0\14\00?\00\FE\00\90\80>\08l\01\05A\10\04A\10\04Ab\03\C1\04\00)l\80\87\E6\FF\FF\FF\FF\07\80\0C\00\03p\80\08\90\80\89\A0\87p\90\87s(\07zh\83q\80\87z\00\CE\A1\1C\DC\A1\1C\E4!\1D\C6\01 \E8!\1C\E4\E1\1C\CA\81\1E\DA\C0\1C\CA!\1C\E8\A1\1E\E4\A1\1C\E6\01X\03q\A8\07vX\876h\87rh\87w\90\87|`\835h\87z\A0\87p\10\07v(\8768\07vx\07q\08\07v\98\076X\83yH\87sp\876(\07|\A0\076X\03wx\07w\A0\07y\08\07x\80\87tp\87sh\03s\80\07zx\87tp\07z\006L\CE\00$\80\1F\00\A4\00TA\80\04\E6p\0FA\1A`\1B\CC\E1\F9\FF\FF\FF\FF\01\90\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`\C3I@\FF\FF\FF\FF?\00R \0Bq\10\CC\C1\FF\FF\FF\FF\0FD8\B0\03;\BC\C38\B4\819\84C;\A4\03;\E4\03\F0\0B\BF \0F\F50\0F\F4\F0\0B\E1\C0\0E\EC\F0\0E\E3\00\10\F4\10\0E\F2p\0E\E5@\0Fm0\0E\F0P\0F\C09\94\83;\94\83<\A4\C38\00\04=\84\83<\9CC9\D0C\1B\98C9\84\03=\D4\83<\94\C3<\00k \0E\F5\C0\0E\EB\D0\06\EDP\0E\ED\F0\0E\F2\90\0Fl\B0\06\EDP\0F\F4\10\0E\E2\C0\0E\E5\D0\06\E7\C0\0E\EF \0E\E1\C0\0E\F3\C0\06k0\0F\E9p\0E\EE\D0\06\E5\80\0F\F4\C0\06k\E0\0E\EF\E0\0E\F4 \0F\E1\00\0F\F0\90\0E\EEp\0Em`\0E\F0@\0F\EF\90\0E\EE@\0F\C0\06#\02\80\04 \85\0D\8B$\00\B0\00\90\C2\C1\0B\A0 \FC\FF\FF\FF\FF\FF\FF\FF\FF?\1B\9E\E9\FF\FF\FF\FF\07\E0\14\00?\00\FE\00\90\80>\08lA\04A\10\04A\10\04Ab\C3A\05\00\1D\04\E6\00l *\02\E0\83\0D\84\F5\FF\FF\FF\FF\03 mH\AE\00 \85\83\17@A\086\18\D8\FF\FF\FF\FF\0F@\04H\1B\98,\00H\018\83 @\824\C0\00\00\00I\18\00\00\0F\00\00\00\13\86@\18&\0CDaL\10\88c\02A \871AH\94\09\C2\C2L \1A\C6p&\04\CF\04\02\8A\18i\C20Q\D5\84\C0\9A@X\C2eL\100fB\90M 0\C6p\00\00\13\AC{\08\87yh\07;\A0\836\A8\07wX\07wx\87{p\876\A8\07wX\07wx\87{p\87\0D\A4P\0Em\D0\0EzP\0Em\00\0Fz`\07t\A0\07v@\07m\00\0Fq\00\07z\80\07z\80\07m\00\0Fr\00\07z\80\07z\80\07m\90\0Ev@\07z`\07t\D0\06\E9\10\07r\80\07z\10\07r\80\07m\E0\0Es \07z`\07t\D0\06\B3\10\07r\80\07m\E0\0E\E9\A0\07q\A0\07q\00\07z \07p\A0\F4\80\10!\19d\C8H\91\11@#\84\C9\A9'O\BB\CF\E2\BA\D9%\B6\C1p\B6\9B,<\9E\E1`\B10N\D6\1A\9F\EB.\98F\0A\13(,\07N\E8\06>l\A2\1E\D7\B1id0\7F\04\8F\C0Nl\14\09\06{\CA\91\CF\82$\22\00\9F\C1S\A6\E0UU]\1F\DB\13\0B.\C8\11\98\95\16\1Ey\CC\18\E2\C7\97\0C~\\\DB\8D\D8K\F4\10.\CE\BD\9CXpV\E7\8A\89\F1\02\AFF\FA\18qdA\D4\CCWA\FDG\BB\D0\B0\C2\1C\C9\BC\FC$G/\B1\FC\C4\F3h\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00;(\C0\0C\84\A1J\02\00\00\02\00\00\80\C0\0C\00\00\D8A\99\81\19\10\03\96\10\00\00\04\00\00\00\81\19\00\00\B0\83b\053 \86,!\00\00\08\00\00\00\023\00\00`\88%\0Fl`\00\00\10\00\00\00\04\00\00\00@\00\98\01\00\0C\B1|\82\0D\10\00\00\04\00\00\80\00\00\00\00\08\003\00\80!\96j\C4\01\03\00\C0\00\00\00\10\00\00\00\00\01`\06\000\C4\DA\0F9h\00\00 \00\00\00\02\00\00\00 \00\CC\00\00\86Xm\02\07\0E\10\00\05\00\00@\00\00\00\00\04\80\19\00\C0\10\ABW\96\07\08\00\03\00\00\00\00\00\00\00\00\C0\0C\00`\88\85.w\00\01\01p\00\00\00\04\00\00\00@\00\98\01\00\0C\B1~&\14\22 \00\10\00\00\80\00\00\00\00\08\003\00\80!\16\F8\C4\81\04\04@\02\00\00\10\00\00\00\00\01`\06\000\C4\8A!i\02\02@\01\00\00\00\00\00\00\00\000\03\00\90\D8 P\DC\B7\00\00 \0B\04,\00\00\002\1E\98\14\19\11L\90\8C\09&G\C6\04C*\85\9DX\1F\AF=Io\C8W\FE\91\F8\88\B8\EC\B4\E4`\C5\C8>\CD)=iK)Q\80\FC\8C\BC\EA\B3\C1\A4D\A5\DB\8F\DD+\9C\0A_\AD\1AP\B0\D6\B4\E1\E3\82\97\C8#5\0F\BA\F9\09\1D\9Ey\BECb\E7\A0\8C\0F\B7\E1\EC\F2\FC\C5f\DB\DB_y}N\7F\C5`\DF9:,/\93\BF\F2\B4\FB\FC\15\D7\CD\E6\B2\FC%O\BB\CF\E2\BA\D9%\9F\D3Ph\06\00\00\00\00\00\00\80\04\00\00@\03\00\00@\A1\19\00\00\00\00\00\00\80\0C\00\00\00\09\00\00\00\22)\80\9A\02\B0\00\00\00\B1\18\00\00\13\01\00\003\08\80\1C\C4\E1\1Cf\14\01=\88C8\84\C3\8CB\80\07yx\07s\98q\0C\E6\00\0F\ED\10\0E\F4\80\0E3\0CB\1E\C2\C1\1D\CE\A1\1Cf0\05=\88C8\84\83\1B\CC\03=\C8C=\8C\03=\CCx\8Ctp\07{\08\07yH\87pp\07zp\03vx\87p \87\19\CC\11\0E\EC\90\0E\E10\0Fn0\0F\E3\F0\0E\F0P\0E3\10\C4\1D\DE!\1C\D8!\1D\C2a\1Ef0\89;\BC\83;\D0C9\B4\03<\BC\83<\84\03;\CC\F0\14v`\07{h\077h\87rh\077\80\87p\90\87p`\07v(\07v\F8\05vx\87w\80\87_\08\87q\18\87r\98\87y\98\81,\EE\F0\0E\EE\E0\0E\F5\C0\0E\EC0\03b\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\06\D6\90C9\C8C9\98C9\C8C9\B8\C38\94C8\88\03;\94\C3/\BC\83<\FC\82;\D4\03;\B0\C3\0C\C7i\87pX\87rp\83th\07x`\87t\18\87t\A0\87\19\CES\0F\EE\00\0F\F2P\0E\E4\90\0E\E3@\0F\E1 \0E\ECP\0E3 (\1D\DC\C1\1E\C2A\1E\D2!\1C\DC\81\1E\DC\E0\1C\E4\E1\1D\EA\01\1Ef\18Q8\B0C:\9C\83;\CCP$v`\07{h\077`\87wx\07x\98QL\F4\90\0F\F0P\0E3\1Ej\1E\CAa\1C\E8!\1D\DE\C1\1D~\01\1E\E4\A1\1C\CC!\1D\F0a\06T\85\838\CC\C3;\B0C=\D0C9\FC\C2<\E4C;\88\C3;\B0\C3\8C\C5\0A\87y\98\87w\18\87t\08\07z(\07r\98\81\\\E3\10\0E\EC\C0\0E\E5P\0E\F30#\C1\D2A\1E\E4\E1\17\D8\E1\1D\DE\01\1EfH\19;\B0\83=\B4\83\1B\84\C38\8CC9\CC\C3<\B8\C19\C8\C3;\D4\03<\CCH\B4q\08\07v`\07q\08\87qX\87\19\DB\C6\0E\EC`\0F\ED\E0\06\F0 \0F\E50\0F\E5 \0F\F6P\0En\10\0E\E30\0E\E50\0F\F3\E0\06\E9\E0\0E\E4P\0E\F80#\E2\ECa\1C\C2\81\1D\D8\E1\17\EC!\1D\E6!\1D\C4!\1D\D8!\1D\E8!\1Ff \9D;\BCC=\B8\039\94\839\CCX\BCpp\07wx\07z\08\07zH\87wp\87\19\CB\E7\0E\EF0\0F\E1\E0\0E\E9@\0F\E9\A0\0F\E50\C3\01\03s\A8\07w\18\87_\98\87pp\87t\A0\87t\D0\87r\98\81\84A9\E0\C38\B0C=\90C9\CC@\C4\A0\1D\CA\A1\1D\E0A\1E\DE\C1\1Cf$c0\0E\E1\C0\0E\EC0\0F\E9@\0F\E50C!\83u\18\07sH\87_\A0\87|\80\87r\98\B1\94\01<\8C\C3<\94\C38\D0C:\BC\83;\CC\C3\8C\C5\0CH!\15Ba\1E\E6!\1D\CE\C1\1DR\81\14fLg0\0E\EF \0F\EF\E0\06\EFP\0F\F40\0F\E9@\0E\E5\E0\06\E6 \0F\E1\D0\0E\E50\A3@\83vh\07y\08\87\19R\1A\B8\C3;\84\03;\A4C8\CC\83\1B\84\039\90\83<\CC\03<\84\C38\94\C3\0CF\0D\C6!\1C\D8\81\1D\CA\A1\1C~\81\1E\F2\01\1E\CAa\C6\B1\06\EE\F0\0E\E6 \0F\E5P\0E3\126\18\87p\80\07z\A8\07y(\87y\98\C1\B4A8\B0\03;\BC\C38\FC\02=\BC\C3:\94\83;\CCh\DC \1D\DA\01\1E\D8!\1D\C6!\1D\E8\C1\0D\E4\A1\1C\CCa\86\F2\06\EE\F0\0E\E6\00\0F\E3\C0\0E\E10\0F\F30\83\81\83q\08\07v`\87_\A0\87p\90\87s(\07z\98\F1\C4A:\B8\03;\A4\83;\94\C3/\A0C:\CC\03=\BC\83<\E4\C3\8CK\0E\CA\81\1D\CC\E1\17\E6\A1\1C\C6\81\1E\D2\E1\1D\DC\E1\17\E0A\1E\DE\01\1E\CAA\1E\E8!\1D\CAa\1Ef\14sp\0E\F5\90\0E\E40\E3\A1\83v(\87vp\83q\08\87q@\87r\F8\05tH\07w\A0\87\19Y\1D\88\03;\BC\C38\AC\83\1B\D4\83;\A4\839\BC\83<\B4C:\D0C>\B8\01<\C8\C3;\98C:\B0C9\CCP\EC`\1C\C2\81\1D\D8\E1\1C\E4!\1C\E0\01\1Df\1Cw0\0F\F20\0E\EC\F0\0E\E3\00\00\00\00y \00\00'\00\00\00\92\1EH C\88\0C\19\09dd\C8\C9 \81\8C\042FFF\13\81B\A0\90\F1\C4\C8\089B\86\8Cb@\E0\01\00\00t\00\00\00rustc version 1.102.0-nightly (c82ce1563 2026-11-27)#\08E3\82P8#\08\C53C\10\CC\10\083\04\C3\0C\011\03 #\81\09J\85\8D\CD\AE\CD%\8D\AC\CC\8Dn\94\80\182\18\809(\86\0C\86`\0E\8C!\83A\98\83\03\00\A9\18\00\00W\00\00\00\0B\8Ap`\87t8\07wX@\8C\C3;\B0\039,x\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\C1E\0E\E5 \0F\E5`\0E\E5 \0F\E5\E0\0E\E3P\0E\E1 \0E\ECP\0E\BF\F0\0E\F2\F0\0B\EEP\0F\EC\C0\0E\0B\8Ct8\07wx\07y(\87\05\87;\BC\83;\B8C=\B0\03;,8\DC\E1\1D\EA\C1\1D\C8\A1\1C\CCa\014\0F\E5\00\0F\E1 \0F\E1@\0F\E5\F0\0B\F3@\0F\EF \0F\E1p\0E\E5\B0\A0 \87rx\07x\A0\87\05\879\D4\83;\8C\03;\94\03=,h\CEa\1C\DA\80\1E\E4!\1C\DCa\1E\D2\81\1E\D2\E1\1D\DCaA3\0E\E6p\0E\F5\10\0E\F2@\0E\F4\10\0E\F2p\0E\E5@\0F\0B\18x\90\87r\08\07v`\87w\18\87p\A0\87r \87\05\C79\8CC\1B\B0C:\D8C9,\B0\C6\81\1D\C2\C1\1D\CE\C1\0D\C2A\1E\C6\C1\0D\C2\81\1E\E8!\1C\C6\01\1D\CA\81\1C\C6!\1C\D8\81\1D\16\1C\F0@\0F\F2\10\0E\F5@\0F\E8\B0\80X\87q0\87tX\F0\8C\C3;\B8\83=\94\83<\9CC9\B8\C38\94\C38\D0\83<\B0\C3\82\89\1C\CA!\1C\C6\81\1E\D2\C1\1E\C2\81\1E\D2\E1\1D\DC\A1\0D\E6!\1F\DAA\1C\DE\81\1D\00\00\D1\10\00\00\06\00\00\00\07\CC<\A4\83;\9C\03;\94\03=\A0\83<\94C8\90\C3\01\00\00\00a(\00\00\16\00\00\00#\08\82\B0@\00\00\00\01\00\00\00T\0A\0A\00\E1a\00\00\02\00\00\00\13\84\02\DA\10(\00\00\F1A\10\02\12\14\D2\82\E0@\00\00\04\00\00\00\96AH\C4R\18\87\F0\D3\07PH\13\10M\00\01b\00\00\03\00\00\00[\849P\B6\0CA\87\00\00\00\00\00\00\00\00a(\00\00\E1\00\00\00#\08\8C\B0@\00\00\00\06\00\00\00\14F\00\A8\94\C0\08@\C1\D4@A\14\08\A9\11\00\02#\00\00\00\00\00\E1a\00\00}\00\00\00\22G\C8\90Q\12\C8\EA\00\00\00\00\FE \12\BF@\0E\00\00_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf: %v_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsfCXiBfIqRCE_7ringbuf_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsfCXiBfIqRCE_7ringbuf: %_0\00\13\84\22Z!<\CA\8A\01z\96\15B\C4\AC\18\A4\A8\D9\108\1B\04\09\DA\10@\00R)\CC\17\10\81\\\10\F0\15B0\C4\80XB\10\0C\22n\88\81\C1\84 \18H\1B\A3\C8\80\00\1F1\04J(\E9\8A\01\15\85&`\C0\10\03\A3\09A0p\C6 \80\E0\80\8A\82\18\B8@\05@\CB$\91\F8 LL\09\04\12\1F\04\8A)\01E\E2\83PAC\0C\10\07\04\C1`\1A\83\80\8A\1A\16\1C\08\007\00\00\00\17\80\04A\9D\FB\88\8F\18\CB\F5\DB\BE\149\80\8F\FB\B4\FF\D3\BE\149\C0\8F\0C\97\B5\\\BF\EDK\91\03\F8\B9O\FB?\EDK\91\03\FC\C8pY\86\F0\D3\96\02\FD\BC/E\0E\E0\E3>\ED?\87\8F\18\C9\F1\DB\BD\8F\F8\88i\0C\02\F0\1CA\11\04\BA\8F\\\C1H\FC\ABxV\B1T\FF\E7tN\9C\A4\DCQ\1DX\E2\8A\16\D6\9F\03\CB\E2\08wE\085.=\84\F0\17\91\C3\FC\C4B0\C79m\FA_\DB\ECC\08_\E40\DEB0}\119\CCO,\04sN\E7\B4\01\7F\0E,\8B#\E8\E0\E2\04\C0\E2qR\C1\C5\C8V\88\D0\CAy\FF\1E!\8D\11P\85O\\\C8d*\CE\CF\FBR\E4\00~M\FB\B4\8F\DC\00\12\045\ED#>r\02G\10\E0>\E2#\07PH\13\10M\00\01b\00\00\05\00\00\00[\849\90\B6\0C\042m\19\0Ad\DA2,\08\05\00\00\00\00\00\00\00a(\00\00G\00\00\00#\08\8A\B0@\00\00\00\05\00\00\00\14f\00\A8\8C\00\D4@A\15L\81\94@A\D0\1A\0D\00\00\E1a\00\00\02\00\00\00\13\84B\DA\10(\00\00\F1AP\0C\12\14\22\03%|\81\10\C4\07\A1AHPH|\10\9E\84\04\85\C8! \DF@\04\03*\82h\10\03`l\83r\00c\1B\02!h\81,$s\88A\01\84 \18<g\10$\E4\81\80\F8 \\\0F\09\00\89\0FB\B0\90 \04Y,\E0\E8\06\CD\08\0A\14\10$iP\A8\808a\88\C1\F1\84 \18@n\009v\00\83\03\01\00\00\00\14\00\00\006\13\04\A62\FC5n2\C2\8F\DF\C0\10\04\B9\BD\08\BFn'\C2\9F\1FA\F1\00\0D\22\1C@!M@4]\C0\10\04\B6e\10\12\B1\14'0\04\01n$\C2o\DB\CA\F2\D3\BE\149\80\7F\FB\B4\A5\0C\7Fm\9B\CB\F0\D7\B9\C5\0C\7F}\03\00\00\01b\00\00\07\00\00\00[\849P\B6\0CA\87l\19\8A\0E\D92\1C\1D\B2\A5\90\16\A4C\B6\0CT\87\00\00\00\00\00\00a(\00\00?\00\00\00#\08\8A\B0@\00\00\00\04\00\00\00TJ\A0\A0\0A\A4\06\0A\A8 F\00\00\00\00\00\E1a\00\00\02\00\00\00\13\84b\DA\10(\00\00\F1AH\0C\12\14\12\1F\84\E5 A!2@\CC!\06\05\10\82`\F0|\81$\84\F0\05D\10\1F\84'!A!2(\C87\08\C1\10\83\E3\09A0\80\C4@0\D2\00\C6\07AZH\00H|\10\02\A2\04TH\C5\04\032P\C0\D1\0D\8F\10\94$ \C8\B1\A0@\01qD[\82\03\01\00\00\00\12\00\00\00\E6\22\FC\BC\8D\08?n-\C2\AF[\89\F0\E7'P<@\83\08\07PH\13\10M\170\04\81m\19\84D,\85\9D\08\FFm)\C2\BF\9B\CA\F0\D7\FC\0D\0CAp\1F\C1\10\04\B8\B1\0C\7F\BD\9B\C9\F0\D7\B6i\04\01\00\00\01b\00\00\06\00\00\00[\849P\B6\0CA\87l\19\86\0E\D92$\1D\B2\A5x\16\A4C\00\00\00\00\00\00\A1 \00\00\1F\00\00\00\A3\04\CEP\01 $\04\19\81B\A0\10U\80\10!BD\88\10!b\84\A4\1C D\C6\08\89yA\88\0C\11#$\E4\01!2\84\A4\B4 D\C8\08\09\A9A\C8\08\09\B9A\C4\08\C9\08b\84j\00h\C05\00\00(\02\A0\0B\D4\00\00C\01a\01\E1\00\A1\0A\80:P#\00\86\80\04\842\00\D2@\8D\00\18\04\12\10\0C\00\15\82\02\0B@\05\A1\00\C0\04PA(\00\00\00\00\00q \00\00\05\00\00\002\0E\10\22\84\03\98\08H\00\8B\80\05\93\0Ah\C0\AD\00\00\8B\0A\9AUUr\0E^\DB\94\D1VpYrv_\E1\FEy\F5\17z\16\9CW;\00e\0C\00\00g\00\00\00\12\03\940\03\00\00\00\04\00\00\00#\02\00\00D\00\00\00L\00\00\00\01\00\00\00X\00\00\00\00\00\00\00X\00\00\00\0D\00\00\00\90\01\00\00\00\00\00\00g\02\00\00\16\00\00\00}\02\00\00\1E\00\00\00&\00\00\00\00\00\00\00\90\01\00\00\00\00\00\00\00\00\00\00\0D\00\00\00\00\00\00\00r\00\00\00,\00\00\00r\00\00\00,\00\00\00\FF\FF\FF\FF\004\00\00\9E\00\00\00,\00\00\00\9E\00\00\00,\00\00\00\FF\FF\FF\FF\004\00\00\CA\00\00\001\00\00\00\CA\00\00\001\00\00\00\FF\FF\FF\FF\004\00\00\FB\00\00\002\00\00\00\FB\00\00\002\00\00\00\FF\FF\FF\FF\004\00\00-\01\00\000\00\00\00-\01\00\000\00\00\00\FF\FF\FF\FF\084\00\00]\01\00\00\0B\00\00\00]\01\00\00\0B\00\00\00\FF\FF\FF\FF\08,\00\00h\01\00\007\00\00\00h\01\00\007\00\00\00\FF\FF\FF\FF\084\00\00\9F\01\00\00A\00\00\00\9F\01\00\00A\00\00\00\FF\FF\FF\FF\084\00\00\E0\01\00\001\00\00\00\E0\01\00\001\00\00\00\FF\FF\FF\FF\084\00\00\11\02\00\00\12\00\00\00\11\02\00\00\12\00\00\00\FF\FF\FF\FF\08,\00\00\9B\02\00\00(\00\00\00\00\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\C3\02\00\00(\00\00\00&\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\EB\02\00\00(\00\00\00L\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\00\00\00\00]\0C\00\00\C8\00\00\00\12\03\943\06\00\00\00alloc_836e252c3df49ea33923e77fbeb5fdf2alloc_baab667254107dbaa2bfb3c05686fd37alloc_bbab80cbe47dd595e705a0d4882b37df_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf3len_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf3new_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf8pop_byte_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf9push_byte_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_errorllvm.assume_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroedllvm.memset.p0.i6423.1.6-rust-1.102.0-nightly 08ec928a5bd1866f4008c8ad216166ca685fd380wasm64-unknown-unknownringbuf.b608672ac3801a82-cgu.0.Lalloc_836e252c3df49ea33923e77fbeb5fdf2.Lalloc_baab667254107dbaa2bfb3c05686fd37.Lalloc_bbab80cbe47dd595e705a0d4882b37df\00\00\00\00\00", section ".llvmbc"
@rustc.embedded.cmdline = private global [0 x i8] zeroinitializer, section ".llvmcmd"

; <ringbuf::RingBuf>::len
; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read)
define dso_local noundef i64 @_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf3len(ptr noalias nofree noundef readonly align 8 captures(none) dereferenceable(48) %self) unnamed_addr #0 !guid !4 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %self, i64 40
  %_0 = load i64, ptr %0, align 8, !noundef !5
  ret i64 %_0
}

; <ringbuf::RingBuf>::new
; Function Attrs: noinline nounwind
define dso_local void @_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf3new(ptr dead_on_unwind noalias nofree noundef writable writeonly sret([48 x i8]) align 8 captures(none) dereferenceable(48) %_0, i64 noundef %cap) unnamed_addr #1 !guid !6 {
start:
  %_29.i.i = icmp sgt i64 %cap, -1
  br i1 %_29.i.i, label %bb15.i.i, label %bb6.i

bb15.i.i:                                         ; preds = %start
  %0 = icmp eq i64 %cap, 0
  br i1 %0, label %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf.exit, label %bb4.i.i

bb4.i.i:                                          ; preds = %bb15.i.i
; call __rustc::__rust_no_alloc_shim_is_unstable_v2
  tail call void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() #8, !noalias !7
; call __rustc::__rust_alloc_zeroed
  %1 = tail call noundef ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 noundef range(i64 1, -9223372036854775808) %cap, i64 noundef 1) #8, !noalias !7
  %2 = icmp eq ptr %1, null
  br i1 %2, label %bb6.i, label %bb10.i.i

bb10.i.i:                                         ; preds = %bb4.i.i
  %3 = ptrtoint ptr %1 to i64
  br label %_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf.exit

bb6.i:                                            ; preds = %bb4.i.i, %start
  %_8.sroa.4.0.ph.i = phi i64 [ 1, %bb4.i.i ], [ 0, %start ]
; call alloc::raw_vec::handle_error
  tail call void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef %_8.sroa.4.0.ph.i, i64 %cap) #9, !noalias !12
  unreachable

_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf.exit: ; preds = %bb15.i.i, %bb10.i.i
  %_8.sroa.10.0.i = phi i64 [ %3, %bb10.i.i ], [ 1, %bb15.i.i ]
  %4 = inttoptr i64 %_8.sroa.10.0.i to ptr
  store i64 %cap, ptr %_0, align 8
  %_2.sroa.4.0._0.sroa_idx = getelementptr inbounds nuw i8, ptr %_0, i64 8
  store ptr %4, ptr %_2.sroa.4.0._0.sroa_idx, align 8
  %_2.sroa.5.0._0.sroa_idx = getelementptr inbounds nuw i8, ptr %_0, i64 16
  store i64 %cap, ptr %_2.sroa.5.0._0.sroa_idx, align 8
  %5 = getelementptr inbounds nuw i8, ptr %_0, i64 24
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(24) %5, i8 0, i64 24, i1 false)
  ret void
}

; <ringbuf::RingBuf>::pop_byte
; Function Attrs: noinline nounwind
define dso_local { i1, i8 } @_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf8pop_byte(ptr noalias nofree noundef align 8 captures(none) dereferenceable(48) %self) unnamed_addr #1 !guid !13 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %self, i64 40
  %_2 = load i64, ptr %0, align 8, !noundef !5
  %1 = icmp ne i64 %_2, 0
  br i1 %1, label %bb2, label %bb4

bb2:                                              ; preds = %start
  %2 = getelementptr inbounds nuw i8, ptr %self, i64 24
  %_5 = load i64, ptr %2, align 8, !noundef !5
  %3 = getelementptr inbounds nuw i8, ptr %self, i64 16
  %_12 = load i64, ptr %3, align 8, !noundef !5
  %_14 = icmp ult i64 %_5, %_12
  br i1 %_14, label %bb5, label %panic

bb4:                                              ; preds = %start, %bb5
  %_0.sroa.3.0 = phi i8 [ %b, %bb5 ], [ undef, %start ]
  %4 = insertvalue { i1, i8 } poison, i1 %1, 0
  %5 = insertvalue { i1, i8 } %4, i8 %_0.sroa.3.0, 1
  ret { i1, i8 } %5

bb5:                                              ; preds = %bb2
  %_15 = icmp sgt i64 %_12, -1
  tail call void @llvm.assume(i1 %_15)
  %_6 = add nuw i64 %_5, 1
  %6 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %_13 = load ptr, ptr %6, align 8, !nonnull !5, !noundef !5
  %_4 = getelementptr inbounds nuw i8, ptr %_13, i64 %_5
  %b = load i8, ptr %_4, align 1, !noundef !5
  %7 = icmp eq i64 %_6, %_12
  %8 = select i1 %7, i64 0, i64 %_6
  store i64 %8, ptr %2, align 8
  %9 = add i64 %_2, -1
  store i64 %9, ptr %0, align 8
  br label %bb4

panic:                                            ; preds = %bb2
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef %_5, i64 noundef %_12, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_baab667254107dbaa2bfb3c05686fd37) #9
  unreachable
}

; <ringbuf::RingBuf>::push_byte
; Function Attrs: noinline nounwind
define dso_local noundef zeroext i1 @_RNvMCsfCXiBfIqRCE_7ringbufNtB2_7RingBuf9push_byte(ptr noalias nofree noundef align 8 captures(none) dereferenceable(48) %self, i8 noundef %b) unnamed_addr #1 !guid !14 {
start:
  %0 = getelementptr inbounds nuw i8, ptr %self, i64 40
  %_4 = load i64, ptr %0, align 8, !noundef !5
  %1 = getelementptr inbounds nuw i8, ptr %self, i64 16
  %_5 = load i64, ptr %1, align 8, !noundef !5
  %_12 = icmp sgt i64 %_5, -1
  tail call void @llvm.assume(i1 %_12)
  %_3 = icmp ne i64 %_4, %_5
  br i1 %_3, label %bb2, label %bb4

bb2:                                              ; preds = %start
  %2 = getelementptr inbounds nuw i8, ptr %self, i64 32
  %_7 = load i64, ptr %2, align 8, !noundef !5
  %_18 = icmp ult i64 %_7, %_5
  br i1 %_18, label %bb3, label %panic

panic:                                            ; preds = %bb2
; call core::panicking::panic_bounds_check
  tail call void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef %_7, i64 noundef %_5, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_bbab80cbe47dd595e705a0d4882b37df) #9
  unreachable

bb3:                                              ; preds = %bb2
  %3 = getelementptr inbounds nuw i8, ptr %self, i64 8
  %_17 = load ptr, ptr %3, align 8, !nonnull !5, !noundef !5
  %_6 = getelementptr inbounds nuw i8, ptr %_17, i64 %_7
  store i8 %b, ptr %_6, align 1
  %_8 = add nuw nsw i64 %_7, 1
  %4 = icmp eq i64 %_8, %_5
  %5 = select i1 %4, i64 0, i64 %_8
  store i64 %5, ptr %2, align 8
  %6 = add i64 %_4, 1
  store i64 %6, ptr %0, align 8
  br label %bb4

bb4:                                              ; preds = %start, %bb3
  ret i1 %_3
}

; alloc::raw_vec::handle_error
; Function Attrs: cold minsize noreturn nounwind optsize
declare dso_local void @_RNvNtCsk3r1bwIROfw_5alloc7raw_vec12handle_error(i64 noundef range(i64 0, -9223372036854775807), i64) unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #3

; core::panicking::panic_bounds_check
; Function Attrs: cold minsize noinline noreturn nounwind optsize
declare dso_local void @_RNvNtCs3BrL5760FL7_4core9panicking18panic_bounds_check(i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #4

; __rustc::__rust_no_alloc_shim_is_unstable_v2
; Function Attrs: nounwind
declare dso_local void @_RNvCs3BrL5760FL7_7___rustc35___rust_no_alloc_shim_is_unstable_v2() unnamed_addr #5

; __rustc::__rust_alloc_zeroed
; Function Attrs: nounwind allockind("alloc,zeroed,aligned") allocsize(0)
declare dso_local noalias noundef ptr @_RNvCs3BrL5760FL7_7___rustc19___rust_alloc_zeroed(i64 noundef, i64 allocalign noundef range(i64 1, -9223372036854775807)) unnamed_addr #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #7

attributes #0 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: read) "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { cold minsize noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #4 = { cold minsize noinline noreturn nounwind optsize "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #5 = { nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #6 = { nounwind allockind("alloc,zeroed,aligned") allocsize(0) "alloc-family"="__rust_alloc" "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #8 = { nounwind }
attributes #9 = { noreturn nounwind }

!llvm.ident = !{!3}

!0 = !{i64 4469515105525998188}
!1 = !{i64 3487028223652332671}
!2 = !{i64 654266930584779526}
!3 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!4 = !{i64 2460235123426172672}
!5 = !{}
!6 = !{i64 6149067870146600797}
!7 = !{!8, !10}
!8 = distinct !{!8, !9, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsfCXiBfIqRCE_7ringbuf: %_0"}
!9 = distinct !{!9, !"_RNvMs8_NtCsk3r1bwIROfw_5alloc7raw_vecNtB5_11RawVecInner15try_allocate_inCsfCXiBfIqRCE_7ringbuf"}
!10 = distinct !{!10, !11, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf: %v"}
!11 = distinct !{!11, !"_RINvXs1_NtNtCsk3r1bwIROfw_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECsfCXiBfIqRCE_7ringbuf"}
!12 = !{!10}
!13 = !{i64 1281324719271220632}
!14 = !{i64 -2154747599518918713}
