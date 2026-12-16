bg("halfblack",0,0,"2","(0,0,255)",100);
bgm("boss2",100);
show_ui();
fg("zhangyi-ai","",300,4,"(100,160,255)",100);
say("Yui-AI","Commander, another wave of enemies is here.","46",4)
say("Yui-AI","Hint: Chougetsu and Mokushihi has different movement and attack ranges. Choose your targets accordingly to avoid as much Counter damage as possible.","47",4)
say("{player}","Okay, I understand.",0)
hide_fg(4)
fg("zhaoyong","",300,2,"(350,0,255)",100);
fg("yuefei","",300,3,"(-350,0,255)",100);
say("{player}","You two, adjust position and spread out to counter enemy actions.",0)
say("Mokushihi and Chougetsu","Understood!","peiyin4",0)
jump("end")