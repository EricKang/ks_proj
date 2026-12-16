set_skip(false);
bg("halfblack",0,0,"2","(0,0,255)",100);
show_ui();
bgm("main",1000);
bg("bg_012",0,0,"2","(0,0,255)",100);
fg("zhangyi-ai","",300,1,"(0,160,255)",100);
say("Yui-AI","Hint: Miss Koubu is trying to contact you.","",1)
fg("zhangyi-ai","",300,1,"(-350,160,255)",100);
fg("zhaoyong","zhaoyong_face03",300,2,"(350,0,255)",100);
say("Chougetsu","Is it a new training?","",2)
fg("yuefei","",300,1,"(-350,0,255)",100);
say("Mokushihi","The center is planning on some large-scale constructions. Perhaps she's here for that.","",1)
say("Chougetsu","Oh!! Sounds interesting!!","",2)
say("Mokushihi","Miss Yui, patch me through now.","",1)
hide_fg(2)
fg("zhangyi-ai","",300,1,"(0,160,255)",100);
say("Yui-AI","Understood. \n","",1)
say_add("Connection to Command Center established. \n","")
say_add("Activating satellite call…","")
fg("zhuyuanzhang","",300,1,"(0,0,255)",100);
say("Koubu","How do you feel about the recent trainings?","",1)
fg("zhuyuanzhang","",300,1,"(-350,0,255)",100);
fg("yuefei","",300,2,"(350,0,255)",100);
say("Mokushihi","Thanks to you, we've gotten used to the trainings.","",2)
say("Koubu","You have heard of our construction plan, right?","",1)
fg("zhaoyong","zhaoyong_face04",300,2,"(250,0,255)",100);
say("Chougetsu","Yes! Will this place be built into something interesting?!","",2)
say("Koubu","If things go well, yes.","",1)
say("Koubu","I've sent the latest data to Yui. She'll explain the rest to you.","",1)

jump("end")


