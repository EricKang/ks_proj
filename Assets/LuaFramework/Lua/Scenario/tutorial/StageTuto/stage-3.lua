bg("halfblack",0,0,"2","(0,0,255)",100);
bgm("boss2",100);
show_ui();
fg("zhaoyong","zhaoyong_face03",300,2,"(0,0,255)",100);
say("Chougetsu","{player}, more enemies spotted.",2)
say("{player}","This is bad. The enemy power is way higher than expected. It's gonna be a tricky one.",0)
move_fg(2,300,"(0,0,255)(350,0,255)",100,"ease-liner",1);
fg("yuefei","yuefei_face02",300,3,"(-350,0,255)",100);
say("Mokushihi","Watch out, enemies on both sides are flanking us.",3)
move_fg(2,300,"(350,0,255)(500,0,255)",100,"ease-liner",1);
move_fg(3,300,"(-350,0,255)(-400,0,255)",100,"ease-liner",1);
fg("zhangyi-ai","",0,4,"(100,160,255)",100);
say("Yui-AI","Attention, you may use irregular combat methods in special situations.","73",4)
say("Yui-AI","If your teammate is in danger, try using the Acro-type Enhanced Elixir to activate Chougetsu's 'SIM Sensorium' status.","74",4)
say("{player}","Sensorium? Didn't it appear in the war a few years ago…?",0)
say("Yui-AI","Yes. Sensates once caused a large-scale uprising with their astonishing power.","76-1",4)
say_add("After the chaos, Sensates are now considered the 'extremely dangerous' criminals who started a war.","76-2")
say("Yui-AI","However, Sensates also showed promising tactical values during the war, which was noticed by the United Council.","77",4)
say("Yui-AI","And so, the United Council used their technology and simulated the Sensorium power they could control.","78",4)
say("{player}","I see… So how do I know if a teammate to activate the Sensorium SIM status?",0)
say("Yui-AI","It's simple. When Sensorium SIM is available, you'll see a hint on your combat panel.","80",4)
say("{player}","Hmm…",0)
hide_fg(4)
fg("zhaoyong","zhaoyong_face04",300,2,"(350,0,255)",100);
say("{player}","Miss Chougetsu, Miss Mokushihi, is your Sensorium SIM status ready?",0)
move_fg(2,500,"(350,0,255)(300,0,255)(350,0,255)",100,"ease-in-out",1);
say("Chougetsu","Ready! You may activate at any time.","10001_laugh",2)
fg("yuefei","",300,3,"(-350,0,255)",100);
say("Mokushihi","No problem.","10006_click1_2",3)
say("{player}","Pull away from the enemies and find a window to activate your Sensorium status!!","",0)
say("Mokushihi and Chougetsu","Roger!!","peiyin4",0)

jump("end")