bg("halfblack",0,0,"2","(0,0,255)",100);
set_skip(false);
bgm("boss2",100);
show_ui();
fg("zhangyi-ai","",300,4,"(100,160,255)",100);
say("Yui-AI","Auxiliary command mode still active…","",4)

jump("end")
--say("依依-AI","一般战斗辅助结束，请问指挥官是否需要进入特殊情况下的辅助指挥模式？","63",4)
--choice_event(1,"请继续（进入战斗引导，约3分钟）。","Continue","不必了，我已经胜券在握（跳过战斗引导）。","Cancel")