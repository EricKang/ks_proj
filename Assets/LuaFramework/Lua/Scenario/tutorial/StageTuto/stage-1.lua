bg("halfblack",0,0,"2","(0,0,255)",100);
show_ui();
bgm("battle3",100);
fg("zhangyi","zhangyi_face05",300,5,"(0,0,255)",100);
say("Yui","...",5)
move_fg(5,300,"(0,0,255)(-250,0,255)",100,"ease-liner",1);
fg("zhaoyong","zhaoyong_face03",300,3,"(250,0,255)",100);
say("Chougetsu","It took you long enough! We're struggling against the Remnants here!","10001_click4_2",3)
move_fg(5,200,"(-250,0,255)(-450,0,255)",100,"ease-liner",1);
move_fg(3,200,"(250,0,255)(100,0,255)",100,"ease-liner",1);
fg("yuefei","yuefei_face02",300,2,"(400,0,255)",100);
say("Mokushihi","Why are you so late?","10006_why",2)
say("{player}","Sorry, I don't know the way. It took me some time to find the right path.",0)
say("Yui","Humph! Not bad. A rookie like you can find this place on your own.","10004_love1",5)
hide_fg(2)
hide_fg(3)
move_fg(5,200,"(-450,0,255)(0,0,255)",100,"ease-liner",1);
say("Yui","Well… let's begin. First, I'll introduce the team.","10004_lvup_2",5)
say("Yui","My name's Yui. I'm the healer and the temporary commander. The Ace wielding a spear is Mokushihi, the Seeker holding a bow is Chougetsu. They are both combatant of this squad.",5)
say("Yui","I will now take the other crews to track down Remnants intending to invade Oasis. I'll leave this fight to the three of you.",5)
say("Yui","{player}, you'll be the commander for now.",5)
say("{player}","W…Wait a minute… You're just gonna leave us?",0)
fg("zhangyi","zhangyi_face03",300,5,"(0,0,255)",100);
move_fg(5,800,"(0,0,255)(-80,0,255)(0,0,255)",100,"ease-in-out",1);
say("Yui","Don't worry. 'I' will stay with you.","10004_20092",5)
say("{player}","What?",0)
say("Yui","This auxiliary AI will teach you the best way to fight.",5)
hide_fg(5)
fg("zhangyi-ai","",300,1,"(100,160,255)",100);
say("Yui-AI","Activating…","20",1)
fg("zhangyi","zhangyi_face03",300,1,"(0,0,255)",100);
say("Yui","By the way, this AI is a popular product created based on my appearance!","10004_laugh",1)
say("{player}","……",0)
say("Yui","Now, go ahead, my rookie commander!!","10004_love2_1",1)
say("{player}","I'll try.",0)
hide_fg(1)
fg("zhaoyong","",300,2,"(300,0,255)",100);
fg("yuefei","",300,3,"(-300,0,255)",100);
say("{player}","So… Miss Chougetsu, Miss Mokushihi, nice to meet you.",0)
fg("zhaoyong","zhaoyong_face01",300,2,"(300,0,255)",100);
say("Chougetsu","Hehe! Nice to meet you!","10001_laugh",2)
say("Mokushihi","Nice to meet you.","10006_click1_2",3)
say("I took the auxiliary AI and activated its battle mode.",0)
bgm("boss2",0);
hide_fg(2)
hide_fg(3)
fg("zhangyi-ai","",300,4,"(100,160,255)",100);
say("Yui-AI","Combat analysis mode… ready.\n","29-1",4)
say_add("Combat distance calculation… complete.\n","29-2")
say_add("Ready to activate the auxiliary command mode.","29-3")
move_fg(4,300,"(100,160,255)(-300,160,255)",100,"ease-liner",1);
fg("zhaoyong","zhaoyong_face01",300,2,"(350,0,255)",100);
say("Chougetsu","{player}, we're counting on you to command us.",2)
say("{player}","Yes, no problem.",0)
hide_fg(2)
move_fg(4,300,"(-300,160,255)(100,160,255)",100,"ease-liner",1);
say("Yui-AI","Attention, auxiliary command mode activated.","32",4)
jump("end")