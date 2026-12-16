set_skip(false);
bg("fullblack",0,0,"2","(0,0,255)",100);
hide_ui()
bgm("battle3",1000);
show_ui();
say("行动代号：CLEANER\n")
say_add("时间：午后2时   天气：晴\n")
say_add("作战地点：绿洲管辖域   D32区。\n")
bg("bg_012",0,0,"2","(0,0,255)",100);
fg("zhangyi","zhangyi_face03",300,1,"(0,0,255)",100);
say("依依","你好呀~总算等到你了。","10004_hi",1)
say("依依","记得资料上的名字是……","10004_laugh",1)
nickname()
say("{player}","是的。非常抱歉，我来晚了！",0)
say("{player}","绿洲中央军官学院，士官科毕业生{player}，奉命前来增援113小队！",0)
fg("zhangyi","zhangyi_face05",300,1,"(0,0,255)",100);
say("依依","那么……军官学院内学到的指挥技巧还记得么？",1)
say("{player}","实战还是第一次，麻烦再指导一遍吧！",0)
jump("end")
--choice_event(1,"麻烦指导一遍（进入战斗引导，约9分钟）。","Continue","当然记得，这里就交给我吧（跳过战斗引导）","Cancel")
