bg("halfblack",0,0,"2","(0,0,255)",100);
set_skip(false);
bgm("boss2",100);
show_ui();
fg("zhangyi-ai","",300,4,"(100,160,255)",100);
say("ユイ-AI","通常戦闘サポート終了、特殊状況下における指揮者サポートモードに移行します。","",4)
jump("end")
--choice_event(1,"ああ、頼む（あと5分ぐらい）。","Continue","不要だ、もう勝ったも同然（SKIP）。","Cancel")