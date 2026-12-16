set_skip(false);
bg("fullblack",0,0,"2","(0,0,255)",100);
hide_ui()
bgm("battle3",1000);
show_ui();
say("Operation Code: CLEANER\n")
say_add("Time: 02:00 PM, Weather: Sunny\n")
say_add("Battle Location: Oasis territory, district D32.\n")
bg("bg_012",0,0,"2","(0,0,255)",100);
fg("zhangyi","zhangyi_face03",300,1,"(0,0,255)",100);
say("Yui","Hello! You're finally here.","10004_hi",1)
say("Yui","I remember your name on the file is…","10004_laugh",1)
nickname()
say("{player}","Yes. Sorry for being late!",0)
say("{player}","I'm {player}, the graduate from Oasis Central Military Officer Academy. I'm here to join Squad 113!",0)
fg("zhangyi","zhangyi_face05",300,1,"(0,0,255)",100);
say("Yui","So… you still remember how to command a team, right?",1)
say("{player}","It's my first time on the field. Please teach me again!",0)
jump("end")
--choice_event(1,"麻烦指导一遍（进入战斗引导，约9分钟）。","Continue","当然记得，这里就交给我吧（跳过战斗引导）","Cancel")
