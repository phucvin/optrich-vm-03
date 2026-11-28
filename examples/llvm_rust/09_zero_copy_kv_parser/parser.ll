; ModuleID = 'parser.622fa5a8633ad703-cgu.0'
source_filename = "parser.622fa5a8633ad703-cgu.0"
target datalayout = "e-m:e-p:64:64-p10:8:8-p20:8:8-i64:64-i128:128-n32:64-S128-ni:1:10:20"
target triple = "wasm64-unknown-unknown"

@alloc_b2dfaa0fc3fe744498771d62e3ada6ae = private unnamed_addr constant [52 x i8] c"examples/llvm_rust/09_zero_copy_kv_parser/parser.rs\00", align 1, !guid !0
@alloc_ae4922918d1dfedca7f8e430ebba1b25 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_b2dfaa0fc3fe744498771d62e3ada6ae, [16 x i8] c"3\00\00\00\00\00\00\00\18\00\00\00\19\00\00\00" }>, align 8, !guid !1
@alloc_b090008c89b938e44e9c8f3075b115f6 = private unnamed_addr constant <{ ptr, [16 x i8] }> <{ ptr @alloc_b2dfaa0fc3fe744498771d62e3ada6ae, [16 x i8] c"3\00\00\00\00\00\00\00\12\00\00\00\19\00\00\00" }>, align 8, !guid !2
@rustc.embedded.module = private constant [4820 x i8] c"BC\C0\DE5\14\00\00\0F\00\00\00b\0C0\1C\C1\C7\0A\AC`\0B\AD \07s\E0\06q\E0\06v\D0\06\F2P\0F\F3@\0Fm\10\07n\10\07p \07n\00\07m\E0\0E\E9p\0E\E8@\0F\EC\90\0FB\14 S\00\00\00\00!\0C\00\00\EA\03\00\00\0B\02!\00\02\00\00\00#\00\00\00\07\81#\91A\C8\04I\06\1029\92\01\84\0C%\05\08\19\1E\04\8Bb\80\10E\02B\8A#\84$\17\84\08!d(p\100\96\14d\84\10\91`\C9B\86\0C\11\09\8E8d\84H\E2\90\11\22HR\80\0C\19!\96\02d\C8\08\11$9@F\88\10\CB\012B\84H2TPT \A3\B8@Fr\81\0C\192\86\0F\96+2\84\18\19I\0E2d\C4Xr\90!#F\90%\10\1D:t\C8\88\8E\90!D\86\8C\0424\00\00\89 \00\00\11\00\00\00\22f\04\10\B2B\82\09\11RB\82\09\91q\C2PH\0A\09&D\C6\05BB&\08\1E\9A#@\92&\12\22\AC\003G\00\0A\A5((\A8\11\80R\\UA\19\AAj `\8E \98\02\98#\00\83\04\09\00Q\18\00\00u\00\00\00\1B\D0!\F8\FF\FF\FF\FF\01p\00\89\A0\87p\90\87s(\07zh\83q\80\87z\00\CE\A1\1C\DC\A1\1C\E4!\1D\C6\01 \E8!\1C\E4\E1\1C\CA\81\1E\DA\C0\1C\CA!\1C\E8\A1\1E\E4\A1\1C\E6\01X\03q\A8\07vX\876h\87rh\87w\90\87|`\835h\87z\A0\87p\10\07v(\8768\07vx\07q\08\07v\98\076X\83yH\87sp\876(\07|\A0\076X\03wx\07w\A0\07y\08\07x\80\87tp\87sh\03s\80\07zx\87tp\07z\006\10\02\00\90\C2\86g\08\80\04\F0\03\80\14\803\00\AA\C0\1C\EEaCB\08\00)\1C\BC\00\0A@\B0A*\06 \01\FC\00 \05\E0\0C\00:\08\02$0\07`Cb\10\00)\1C\BC\00\0A\00\08\82 \08\82 \08\82\D0\06v8\FE\FF\FF\FF\7F\00\C8\00p\80\08\90\08z\08\07y8\87r\A0\876\18\07x\A8\07\E0\1C\CA\C1\1D\CAA\1E\D2a\1C\00\82\1E\C2A\1E\CE\A1\1C\E8\A1\0D\CC\A1\1C\C2\81\1E\EAA\1E\CAa\1E\805\10\87z`\87uh\83v(\87vx\07y\C8\076X\83v\A8\07z\08\07q`\87rh\83s`\87w\10\87p`\87y`\835\98\87t8\07wh\83r\C0\07z`\835p\87wp\07z\90\87p\80\07xH\07w8\8760\07x\A0\87wH\07w\A0\07`\03\81\04\00)l \12\01 \85\0D\842\00\A4\B0aZ\08 \01\FC\00 \05\A0\0A\02$0\87{\08\D2\00\DB01\FF\FF\FF\FF?\00\A7\00\A4\03\E0\07\C0\1F\00\12P\07@\1F\04\B6\00\82 \08\82 \08\82 \B1\C1h\FE\FF\FF\FF\7F\00\22@\02\00\00I\18\00\00\06\00\00\00\13\8C@\18\88\C2\98P\1CH\A2,\13\02fB\D1 \89\B2\00\00\00\00\13\AC{\08\87yh\07;\A0\836\A8\07wX\07wx\87{p\876\A8\07wX\07wx\87{p\87\0D\A4P\0Em\D0\0EzP\0Em\00\0Fz`\07t\A0\07v@\07m\00\0Fq\00\07z\80\07z\80\07m\00\0Fr\00\07z\80\07z\80\07m\90\0Ev@\07z`\07t\D0\06\E9\10\07r\80\07z\10\07r\80\07m\E0\0Es \07z`\07t\D0\06\B3\10\07r\80\07m\E0\0E\E9\A0\07q\A0\07q\00\07z \07p\A0\F4\80\10!\19d\C8H\91\11@#\84\C9i\07\0F\CB\E7e\B9\CB&\93\99\C3\B50\CE6\9B\85\C97\D8\AC5>\D7]0\8D\14&P\D8\0C\BA\11\F0G\98\7F*!\91`\7F'\FB7$\8E\FA\F7\1E\8C\99\F9\0E\11=$\F2p@b\9Aq\F8\07\1C\E1\CC\02WS\DDo\94\D5I\08\19\0C\01\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00vP\80\19\08\C3\93\04\00\00\04\00\00\00\81\19\00\00\B0\832\033 \06)!\00\00\08\00\00\00\023\00\00`\07\C5\0Af@\0CSB\00\00\10\00\00\00\04f\00\00\C0\10K\1E\C4\C0\00\00 \00\00\00\08\00\00\00\80\000\03\00\18b\D1D\1E @\00\08\00\00\00\01\00\00\00\10\00f\00\00C\AC\D6h\12 \00\06\00\00\00\00\00\00\00\00\003\00\00\89\0D\02\C5\E5\07\00\00\B2@\00(\00\00\002\1E\98\14\19\11L\90\8C\09&G\C6\04C\AA\C2\FCOM\94\BD%\C4?\AAC\C8w\C7\FB\F6S`\EC\80Jg$\BEw\06\14\86\9F+`\E2t\C6\E3\C3\C4|8\EA\12(\D0\8F\12\F6)@R\F4\01\92\9D\832>\DC\86\B3\CB\F3\17\9Bmo\7F\E5\F59\FD\05\CB}\F5e\F9\FB;~\C3\F3\DF\B5\FD\0B\0F\CB\E7e\F9\0B\1E\96\CF\CBr\97|N\A3\D0\0C\00\00\00\00\00\00\00\06\00\00@\06\00\00\80B3\00\00\00\00\00\00\00\12\00\00\00\19\00\00\00D)\80\97\02\80\00\00\00\00\B1\18\00\00\10\01\00\003\08\80\1C\C4\E1\1Cf\14\01=\88C8\84\C3\8CB\80\07yx\07s\98q\0C\E6\00\0F\ED\10\0E\F4\80\0E3\0CB\1E\C2\C1\1D\CE\A1\1Cf0\05=\88C8\84\83\1B\CC\03=\C8C=\8C\03=\CCx\8Ctp\07{\08\07yH\87pp\07zp\03vx\87p \87\19\CC\11\0E\EC\90\0E\E10\0Fn0\0F\E3\F0\0E\F0P\0E3\10\C4\1D\DE!\1C\D8!\1D\C2a\1Ef0\89;\BC\83;\D0C9\B4\03<\BC\83<\84\03;\CC\F0\14v`\07{h\077h\87rh\077\80\87p\90\87p`\07v(\07v\F8\05vx\87w\80\87_\08\87q\18\87r\98\87y\98\81,\EE\F0\0E\EE\E0\0E\F5\C0\0E\EC0\03b\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\06\D6\90C9\C8C9\98C9\C8C9\B8\C38\94C8\88\03;\94\C3/\BC\83<\FC\82;\D4\03;\B0\C3\0C\C7i\87pX\87rp\83th\07x`\87t\18\87t\A0\87\19\CES\0F\EE\00\0F\F2P\0E\E4\90\0E\E3@\0F\E1 \0E\ECP\0E3 (\1D\DC\C1\1E\C2A\1E\D2!\1C\DC\81\1E\DC\E0\1C\E4\E1\1D\EA\01\1Ef\18Q8\B0C:\9C\83;\CCP$v`\07{h\077`\87wx\07x\98QL\F4\90\0F\F0P\0E3\1Ej\1E\CAa\1C\E8!\1D\DE\C1\1D~\01\1E\E4\A1\1C\CC!\1D\F0a\06T\85\838\CC\C3;\B0C=\D0C9\FC\C2<\E4C;\88\C3;\B0\C3\8C\C5\0A\87y\98\87w\18\87t\08\07z(\07r\98\81\\\E3\10\0E\EC\C0\0E\E5P\0E\F30#\C1\D2A\1E\E4\E1\17\D8\E1\1D\DE\01\1EfH\19;\B0\83=\B4\83\1B\84\C38\8CC9\CC\C3<\B8\C19\C8\C3;\D4\03<\CCH\B4q\08\07v`\07q\08\87qX\87\19\DB\C6\0E\EC`\0F\ED\E0\06\F0 \0F\E50\0F\E5 \0F\F6P\0En\10\0E\E30\0E\E50\0F\F3\E0\06\E9\E0\0E\E4P\0E\F80#\E2\ECa\1C\C2\81\1D\D8\E1\17\EC!\1D\E6!\1D\C4!\1D\D8!\1D\E8!\1Ff \9D;\BCC=\B8\039\94\839\CCX\BCpp\07wx\07z\08\07zH\87wp\87\19\CB\E7\0E\EF0\0F\E1\E0\0E\E9@\0F\E9\A0\0F\E50\C3\01\03s\A8\07w\18\87_\98\87pp\87t\A0\87t\D0\87r\98\81\84A9\E0\C38\B0C=\90C9\CC@\C4\A0\1D\CA\A1\1D\E0A\1E\DE\C1\1Cf$c0\0E\E1\C0\0E\EC0\0F\E9@\0F\E50C!\83u\18\07sH\87_\A0\87|\80\87r\98\B1\94\01<\8C\C3<\94\C38\D0C:\BC\83;\CC\C3\8C\C5\0CH!\15Ba\1E\E6!\1D\CE\C1\1DR\81\14fLg0\0E\EF \0F\EF\E0\06\EFP\0F\F40\0F\E9@\0E\E5\E0\06\E6 \0F\E1\D0\0E\E50\A3@\83vh\07y\08\87\19R\1A\B8\C3;\84\03;\A4C8\CC\83\1B\84\039\90\83<\CC\03<\84\C38\94\C3\0CF\0D\C6!\1C\D8\81\1D\CA\A1\1C~\81\1E\F2\01\1E\CAa\C6\B1\06\EE\F0\0E\E6 \0F\E5P\0E3\126\18\87p\80\07z\A8\07y(\87y\98\C1\B4A8\B0\03;\BC\C38\FC\02=\BC\C3:\94\83;\CCh\DC \1D\DA\01\1E\D8!\1D\C6!\1D\E8\C1\0D\E4\A1\1C\CCa\86\F2\06\EE\F0\0E\E6\00\0F\E3\C0\0E\E10\0F\F30\83\81\83q\08\07v`\87_\A0\87p\90\87s(\07z\98\F1\C4A:\B8\03;\A4\83;\94\C3/\A0C:\CC\03=\BC\83<\E4\C3\8CK\0E\CA\81\1D\CC\E1\17\E6\A1\1C\C6\81\1E\D2\E1\1D\DC\E1\17\E0A\1E\DE\01\1E\CAA\1E\E8!\1D\CAa\1Ef\14sp\0E\F5\90\0E\E40\E3\A1\83v(\87vp\83q\08\87q@\87r\F8\05tH\07w\A0\87\19Y\1D\88\03;\BC\C38\AC\83\1B\D4\83;\A4\839\BC\83<\B4C:\D0C>\B8\01<\C8\C3;\98C:\B0C9\CCP\EC`\1C\C2\81\1D\D8\E1\1C\E4!\1C\E0\01\1D\00\00\00\00y \00\00'\00\00\00\92\1EH C\88\0C\19\09dd\C8\C9 \81\8C\042FFF\13\81B\A0\90\F1\C4\C8\089B\86\8Cb@\E0\01\00\00t\00\00\00rustc version 1.102.0-nightly (c82ce1563 2026-11-27)#\08\851\82P\1C#\08\052C\10\CC\10\083\04\C3\0C\01!#\81\09J\85\8D\CD\AE\CD%\8D\AC\CC\8Dn\94\80\182\18\809(\86\0C\86`\0E\8C!\83A\98\83\03\00\00\00\A9\18\00\00W\00\00\00\0B\8Ap`\87t8\07wX@\8C\C3;\B0\039,x\C8\A1\1C\E4\A1\1C\CC\A1\1C\E4\A1\1C\DCa\1C\CA!\1C\C4\81\1D\CAa\C1E\0E\E5 \0F\E5`\0E\E5 \0F\E5\E0\0E\E3P\0E\E1 \0E\ECP\0E\BF\F0\0E\F2\F0\0B\EEP\0F\EC\C0\0E\0B\8Ct8\07wx\07y(\87\05\87;\BC\83;\B8C=\B0\03;,8\DC\E1\1D\EA\C1\1D\C8\A1\1C\CCa\014\0F\E5\00\0F\E1 \0F\E1@\0F\E5\F0\0B\F3@\0F\EF \0F\E1p\0E\E5\B0\A0 \87rx\07x\A0\87\05\879\D4\83;\8C\03;\94\03=,h\CEa\1C\DA\80\1E\E4!\1C\DCa\1E\D2\81\1E\D2\E1\1D\DCaA3\0E\E6p\0E\F5\10\0E\F2@\0E\F4\10\0E\F2p\0E\E5@\0F\0B\18x\90\87r\08\07v`\87w\18\87p\A0\87r \87\05\C79\8CC\1B\B0C:\D8C9,\B0\C6\81\1D\C2\C1\1D\CE\C1\0D\C2A\1E\C6\C1\0D\C2\81\1E\E8!\1C\C6\01\1D\CA\81\1C\C6!\1C\D8\81\1D\16\1C\F0@\0F\F2\10\0E\F5@\0F\E8\B0\80X\87q0\87tX\F0\8C\C3;\B8\83=\94\83<\9CC9\B8\C38\94\C38\D0\83<\B0\C3\82\89\1C\CA!\1C\C6\81\1E\D2\C1\1E\C2\81\1E\D2\E1\1D\DC\A1\0D\E6!\1F\DAA\1C\DE\81\1D\00\00\D1\10\00\00\06\00\00\00\07\CC<\A4\83;\9C\03;\94\03=\A0\83<\94C8\90\C3\01\00\00\00a(\00\00\D1\00\00\00#\08\9C\B0@\00\00\00\05\00\00\00\14\A5WvT#\00%P\10\05R0\B4#\00\00\00\00\00\E1a\00\00\11\00\00\00\22G\C8\90Q\0A\84\06\0E\02\00\00branch_weightsexpected\00\00\13\84\22\99 4\CA\04\A1Y&\08\0D3Ah\9A\0D\C1\B2\81H\14\A6\D9\00l\18\12\E7\01\00r1B\A9\1C!\12\02}\81\10\0C\A8(V\A1\91\80\01\15\C5\1F4\14\90\02\05\06\86\18\18\00\08\82A\02\06Q\E0\88\01\15\85\06\8CB\D3\82\01\15EA\10\85,\02\F1\1DF0\A0\A2`\82\A4\88\0F\E1\0AH\10A\06\15\F8\86\22@\C4\042H\C07\10AB\98\18\90\\B\BE\03\09\86\18 D\08\82\01\D2\06\8E\D2\BD\01\8C\0F\C1s\94Q\91\98\00\02$\18\04\E2S\92`@GA \8B\22\0A\CB\80\8EB\0F\10<P\F4`\91\84 J2\18H$\04\FB\98&\18PQ$\8B\83\C4\87\80\06\01\09\22\C8\A0\0C\C0\97,A\22\C8\00\06\E4\1A\04\E2S\92`\88\01B\84 \18 |\D0,l\F0\070-M\04\C4\87\E0\06Nb\1A\08\88w\C1\0D\C2\A0\04\13\89\0F!H\83\12X$>\04!\0DJP\90\F8\10\864(\C1AR\19\B4\01\0CH\83\0E\C8)\CC\01\190\BA!`\03\E1\05B\10\1C\08i\00\00\00G0\04\81n7\C3\8F\E7f\93\FCv\ED/\82$\01FS\FCvm\F7\86$\FC\B8Q\1CH\F3P\93_[E\E1P\93O[\D0\F0\E3\FC\1D\10A`\F7'@\04\81\BD\1B\D0\F0\E3\FA5\10Ap\DB\C7@\04\C1}\9B\8E\F38\92/E\0E\E0\D3\FE}\D3\C63\FC\F6m/\C3\7F\F3&\02\09\0E\D5L\BE\149\80O\FB\F4\DD[N\E2D\BE\E04\83][\09A1\C0eI\C2\BF[\CC\F0\E3\F4)\10AP\EB\862\FC\F7n0\C7\7F\DF~\E3L\E6\C2\10\172\09N3\F8\8D3\99\91\F5\DF\B4/E\0E\E0\EB>\ED\FBR\E4\00?2\\7@\04AM\9B\09%8T3\F9R\E4\00>\ED\D3\FE\22H\12p\01M\10\E0\FE\13\11\07\01\0CDd5\D2\E3H\BE\149\80O\FB\B7\BF\08\92\04\D8\CA\F0\D7\B7)\1DN\E4\0BN3\\\C1\10\04\FB%\10A`\D3\F63\FCvm\13\07\D2<\D4\E4\D3\F6A\FC\F8\9D[\91\F5\DF\B4/E\0E\E0\E7>\ED\FBR\E4\00?2\\\16\928\91/8\CDp\EF\06B\FC\FB\AD[\8A\F38\92/E\0E\E0\D3~m\EF\07PH\13\10MfQ8\D4\E4\D7\86s\FCx\ED7\CEdB\8D\F4\10\82/\11\0B!L6m#\CE\E3H\BE\149\80O\FB\F4\CD\1F\02\11\046\7F\06D\10\DC\B5\CD,\D2C\08\BED,\840\D9\89\F48\92/E\0E\E0\D3~\ED/\82$\01\B7@\04A\BD\1B\91\F5\DF\B4/E\0E\E0\E3>\ED\FBR\E4\00?2\\\00\00\00\01b\00\00\07\00\00\00[\849x\B6\0C\8D\00m\19\A0.\DA2`\02\B4e(\03A\DA2\A0A\17\01\00\00\00\00\00\A1 \00\00\17\00\00\00\A3\04\CEP\01 $\04\19\81B\A0\10U\80\10!BD\88\10!b\84\A4\1C D\C6\08\89yA\88\0C\11#$\E4\01!2\84\A4\B4 D\C8\08\09\A9A\C8\08\09\B9A\C4\08\C9\08b\84j\00\08\085\04\80\10\08 @0\00T\08\0A,\00\15\84\02\00\13@\05\A1\00\00\00q \00\00\03\00\00\002\0E\10\22\84\03\86\06\00\00\00\00\8B\8A\98\FD\D9W\0DZ\9E<ks\10]\BD\B4\C7\E0\E6\DF?\1Fn\96\1E_7\00e\0C\00\00=\00\00\00\12\03\94\E8\01\00\00\00\04\00\00\00\DA\00\00\00D\00\00\00L\00\00\00\01\00\00\00X\00\00\00\00\00\00\00X\00\00\00\06\00\00\00\E8\00\00\00\00\00\00\00\1E\01\00\00\16\00\00\004\01\00\00\1D\00\00\00&\00\00\00\00\00\00\00\E8\00\00\00\00\00\00\00\00\00\00\00\06\00\00\00\00\00\00\00r\00\00\00\22\00\00\00r\00\00\00\22\00\00\00\FF\FF\FF\FF\004\00\00\94\00\00\009\00\00\00\94\00\00\009\00\00\00\FF\FF\FF\FF\084\00\00\CD\00\00\00\0D\00\00\00\CD\00\00\00\0D\00\00\00\FF\FF\FF\FF\08,\00\00Q\01\00\00(\00\00\00\00\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00y\01\00\00(\00\00\00&\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\A1\01\00\00(\00\00\00L\00\00\00&\00\00\00\FF\FF\FF\FF\00\18\00\00\00\00\00\00]\0C\00\00v\00\00\00\12\03\94\A9\03\00\00\00alloc_b2dfaa0fc3fe744498771d62e3ada6aealloc_ae4922918d1dfedca7f8e430ebba1b25alloc_b090008c89b938e44e9c8f3075b115f6_RNvCs8qDPsQELHCp_6parser8parse_kv_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_failllvm.umax.i6423.1.6-rust-1.102.0-nightly 08ec928a5bd1866f4008c8ad216166ca685fd380wasm64-unknown-unknownparser.622fa5a8633ad703-cgu.0.Lalloc_b2dfaa0fc3fe744498771d62e3ada6ae.Lalloc_ae4922918d1dfedca7f8e430ebba1b25.Lalloc_b090008c89b938e44e9c8f3075b115f6\00\00\00\00\00\00\00", section ".llvmbc"
@rustc.embedded.cmdline = private global [0 x i8] zeroinitializer, section ".llvmcmd"

; parser::parse_kv
; Function Attrs: noinline nounwind
define dso_local noundef i64 @_RNvCs8qDPsQELHCp_6parser8parse_kv(ptr noalias nofree noundef nonnull readonly captures(address, read_provenance) %input.0, i64 noundef range(i64 0, -9223372036854775808) %input.1, ptr noalias nofree noundef nonnull writeonly align 8 captures(none) %out.0, i64 noundef range(i64 0, 288230376151711744) %out.1) unnamed_addr #0 !guid !4 {
start:
  %_435 = icmp ne i64 %input.1, 0
  %_736 = icmp ne i64 %out.1, 0
  %or.cond37 = and i1 %_435, %_736
  br i1 %or.cond37, label %bb4.preheader, label %bb27

bb4.preheader:                                    ; preds = %start, %bb32
  %count.sroa.0.039 = phi i64 [ %9, %bb32 ], [ 0, %start ]
  %pos.sroa.0.038 = phi i64 [ %spec.select20, %bb32 ], [ 0, %start ]
  %0 = add nuw nsw i64 %pos.sroa.0.038, 1
  %umax = tail call i64 @llvm.umax.i64(i64 %input.1, i64 %0)
  br label %bb6

bb27:                                             ; preds = %bb32, %start
  %count.sroa.0.0.lcssa = phi i64 [ 0, %start ], [ %9, %bb32 ]
  ret i64 %count.sroa.0.0.lcssa

bb10:                                             ; preds = %bb6, %bb7
  %pos.sroa.0.1.lcssa = phi i64 [ %pos.sroa.0.127, %bb6 ], [ %umax, %bb7 ]
  %_37 = icmp ugt i64 %pos.sroa.0.038, %pos.sroa.0.1.lcssa
  br i1 %_37, label %bb29, label %bb31, !prof !5

bb6:                                              ; preds = %bb4.preheader, %bb7
  %pos.sroa.0.127 = phi i64 [ %pos.sroa.0.038, %bb4.preheader ], [ %3, %bb7 ]
  %1 = getelementptr inbounds nuw i8, ptr %input.0, i64 %pos.sroa.0.127
  %_13 = load i8, ptr %1, align 1, !noundef !6
  %2 = icmp eq i8 %_13, 61
  br i1 %2, label %bb10, label %bb7

bb7:                                              ; preds = %bb6
  %3 = add i64 %pos.sroa.0.127, 1
  %exitcond.not = icmp eq i64 %3, %umax
  br i1 %exitcond.not, label %bb10, label %bb6

bb31:                                             ; preds = %bb10
  %_38 = sub nuw nsw i64 %pos.sroa.0.1.lcssa, %pos.sroa.0.038
  %_33.not = icmp ult i64 %input.1, %pos.sroa.0.1.lcssa
  br i1 %_33.not, label %bb29, label %bb28, !prof !5

bb29:                                             ; preds = %bb10, %bb31
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %pos.sroa.0.038, i64 noundef %pos.sroa.0.1.lcssa, i64 noundef %input.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_b090008c89b938e44e9c8f3075b115f6) #3
  unreachable

bb28:                                             ; preds = %bb31
  %_40 = getelementptr inbounds nuw i8, ptr %input.0, i64 %pos.sroa.0.038
  %4 = zext i1 %2 to i64
  %spec.select = add nuw i64 %pos.sroa.0.1.lcssa, %4
  %_2129 = icmp ugt i64 %input.1, %spec.select
  br i1 %_2129, label %bb16, label %bb20

bb20:                                             ; preds = %bb17, %bb16, %bb28
  %pos.sroa.0.3.lcssa = phi i64 [ %spec.select, %bb28 ], [ %pos.sroa.0.330, %bb16 ], [ %input.1, %bb17 ]
  %_21.lcssa = phi i64 [ 0, %bb28 ], [ 1, %bb16 ], [ 0, %bb17 ]
  %_45 = icmp ugt i64 %spec.select, %pos.sroa.0.3.lcssa
  %_41.not = icmp ult i64 %input.1, %pos.sroa.0.3.lcssa
  %or.cond21 = or i1 %_45, %_41.not
  br i1 %or.cond21, label %bb33, label %bb32, !prof !7

bb16:                                             ; preds = %bb28, %bb17
  %pos.sroa.0.330 = phi i64 [ %7, %bb17 ], [ %spec.select, %bb28 ]
  %5 = getelementptr inbounds nuw i8, ptr %input.0, i64 %pos.sroa.0.330
  %_23 = load i8, ptr %5, align 1, !noundef !6
  %6 = icmp eq i8 %_23, 59
  br i1 %6, label %bb20, label %bb17

bb17:                                             ; preds = %bb16
  %7 = add nuw nsw i64 %pos.sroa.0.330, 1
  %_21 = icmp ugt i64 %input.1, %7
  br i1 %_21, label %bb16, label %bb20

bb33:                                             ; preds = %bb20
; call core::slice::index::slice_index_fail
  tail call void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef %spec.select, i64 noundef %pos.sroa.0.3.lcssa, i64 noundef %input.1, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24) @alloc_ae4922918d1dfedca7f8e430ebba1b25) #3
  unreachable

bb32:                                             ; preds = %bb20
  %_46 = sub nuw i64 %pos.sroa.0.3.lcssa, %spec.select
  %_48 = getelementptr inbounds nuw i8, ptr %input.0, i64 %spec.select
  %spec.select20 = add nuw i64 %_21.lcssa, %pos.sroa.0.3.lcssa
  %8 = getelementptr inbounds nuw [32 x i8], ptr %out.0, i64 %count.sroa.0.039
  store ptr %_40, ptr %8, align 8
  %_30.sroa.4.0..sroa_idx = getelementptr inbounds nuw i8, ptr %8, i64 8
  store i64 %_38, ptr %_30.sroa.4.0..sroa_idx, align 8
  %_30.sroa.5.0..sroa_idx = getelementptr inbounds nuw i8, ptr %8, i64 16
  store ptr %_48, ptr %_30.sroa.5.0..sroa_idx, align 8
  %_30.sroa.6.0..sroa_idx = getelementptr inbounds nuw i8, ptr %8, i64 24
  store i64 %_46, ptr %_30.sroa.6.0..sroa_idx, align 8
  %9 = add nuw nsw i64 %count.sroa.0.039, 1
  %_4 = icmp ult i64 %spec.select20, %input.1
  %_7 = icmp samesign ult i64 %9, %out.1
  %or.cond = select i1 %_4, i1 %_7, i1 false
  br i1 %or.cond, label %bb4.preheader, label %bb27
}

; core::slice::index::slice_index_fail
; Function Attrs: cold noinline noreturn nounwind
declare dso_local void @_RNvNtNtCs3BrL5760FL7_4core5slice5index16slice_index_fail(i64 noundef, i64 noundef, i64 noundef, ptr noalias nofree noundef readonly align 8 captures(address, read_provenance) dereferenceable(24)) unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #2

attributes #0 = { noinline nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #1 = { cold noinline noreturn nounwind "target-cpu"="generic" "target-features"="+bulk-memory,+mutable-globals,+sign-ext,+nontrapping-fptoint" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { noreturn nounwind }

!llvm.ident = !{!3}

!0 = !{i64 2591831333258215372}
!1 = !{i64 -7800322205105906691}
!2 = !{i64 -4174982000701637428}
!3 = !{!"rustc version 1.102.0-nightly (c82ce1563 2026-11-27)"}
!4 = !{i64 4069303659317244192}
!5 = !{!"branch_weights", !"expected", i32 1, i32 2000}
!6 = !{}
!7 = !{!"branch_weights", i32 4001, i32 4000000}
