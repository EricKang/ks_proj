bg("halfblack",0,0,"2","(0,0,255)",100);
set_skip(false);
bgm("boss2",100);
show_ui();
fg("zhangyi-ai","",300,4,"(100,160,255)",100);
say("ユイ-AI","確認、指揮者サポートモードを起動します。","",4)

jump("end")
--choice_event(1,"ああ、まだ戦闘のコツが掴めていない（あと10分ぐらい）。","Continue","不要だ、もう戦闘はマスターした（SKIP）。","Cancel")