bg("halfblack",0,0,"2","(0,0,255)",100);
set_skip(false);
bgm("boss2",100);
show_ui();
fg("zhangyi-ai","",300,4,"(100,160,255)",100);
say("Yui-AI","Auxiliary command mode still active…","",4)

jump("end")
--say("依依-AI","请问指挥官是否需要继续开启辅助指挥模式？","44",4)
--choice_event(1,"还是有些地方不太了解（进入战斗引导，约6分钟）。","Continue","不必了，我已经掌握了指挥技巧（跳过战斗引导）。","Cancel")