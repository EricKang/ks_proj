bg("halfblack",0,0,"2","(0,0,255)",100);
bgm("boss1",200);
show_ui();
fg("jiaotuanweishi","",0,1,"(-50,0,255)",90);
move_fg(1,500,"(-50,0,255)(50,0,255)(-50,0,255)",90,"ease-in-out",1);
say("————！？",0)
fg("jiaotuanweishi","",0,1,"(-404,0,255)",90);
fg("jiaotuanweishi","",0,2,"(412,0,255)",90);
open_particle(1)
say("With a chilling dash, the heavy armor worn by this protector was torn to pieces.",0)
move_fg(1,150,"(-464,0,255)(-344,0,255)(-404,0,255)",90,"ease-in-out",1);
say("Order Protector B","Uh… *coughing*…","",1)
move_fg(2,150,"(352,0,255)(472,0,255)(412,0,255)",90,"ease-in-out",1);
say("Order Protector A","Urrrhh…","",2)
hide_fg(1)
fg("jiaotuanweishi","",0,2,"(-404,0,255)",90);
say("Order Protector A","Are you even human?!","",2)
fg("yingzheng","yingzheng_face04",100,1,"(412,0,255)",100);
say("K","Who knows!","10010_laugh",1)
hide_fg(1)
fg("jiaotuanweishi","",0,2,"(-404,0,255)",90);
say("Order Protector A","Damn monster!!","",2)
fg("jiaotuanweishi","",0,1,"(412,0,255)",90);
say("Order Protector B","A monster like you have to right to trespass this holy ground !","",1)
hide_fg(2)
fg("yingzheng","",100,1,"(0,0,255)",100);
say("K","Lower your weapon and tell me about the 'Founder' I'll consider sparing your life!","",1)
fg("jiaotuanweishi","",0,1,"(-404,0,255)",90);
say("Order Protector A","S…Shut up. You desecrating monster!","",1)
fg("jiaotuanweishi","",0,2,"(412,0,255)",90);
say("Order Protector B","The god will punish you!!","",2)
hide_fg(2)
fg("yingzheng","",100,1,"(0,0,255)",100);
say("K","Pity… The god you worship has never existed.","10010_fail_2",1)
say("K","There's a burning hell for you though, hehehe…","10010_laugh",1)
--say("战斗过场……")
jump("end")