bg("halfblack",0,0,"2","(0,0,255)",100);
show_ui();
bgm("boss1",200);
fg("jiaotuanweishi","",300,1,"(0,0,128)",90);
move_fg(1,300,"(-50,0,255)(50,0,255)(0,0,255)",90,"ease-in-out",1);
say("Order Protector A","M…Monster…","xo_001",1)
fg("jiaotuanweishi","",200,1,"(400,0,255)",90);
move_fg(1,300,"(500,0,255)(-450,0,255)",90,"ease-liner",1);
say("Order Protector B","Retreat! Don't fall behind!!","xo_001",1)
move_fg(1,500,"(-450,0,255)(-350,0,255)(-450,0,255)",90,"ease-in-out",1);
fg("jiaotuanweishi","",1600,1,"(-450,0,255)",90);
say("Order Protector B","What are you doing?! Those monsters are here!!","xo_001",1)
fg("jiaotuanweishi","",1600,1,"(-180,0,255)",90);
say("Order Protector A","My… body…","xo_001",1)
move_fg(1,400,"(-180,0,255)(-20,0,255)(-180,0,255)",90,"ease-in-out",1);
say("Order Protector A","I can't move…","xo_001",1)
move_fg(1,400,"(-180,0,255)(-20,0,255)(-180,0,255)",90,"ease-in-out",1);
say("Order Protector A","Tsk…","xo_001",1)
fg("yingzheng","",300,1,"(350,0,255)",100);
say("？？？","Good day, everyone!","10010_hi",1)
fg("jiaotuanweishi","",300,2,"(-180,0,255)",90);
say("Order Protector A","T…This power…",2)
say("Order Protector A","……K！？",2)
hide_fg(2)
hide_ui();
force_light_fg(1)
move_fg(1,1200,"(350,0,255)(0,0,255)",100,"ease-liner",1);
show_ui();
say("K","The hide & seed game…","10010_hurt",1)
move_fg(1,800,"(0,0,255)(-300,0,255)",100,"ease-liner",1);
say_add("is now over!","xo_001")
fg("jiaotuanweishi","",300,1,"(-450,0,255)",90);
say("Order Protector B","Retreat! Hurry up!!","xo_001",1)
move_fg(1,500,"(-450,0,255)(-400,0,255)(-450,0,255)",90,"ease-in-out",1);
fg("yingzheng","yingzheng_face01",300,1,"(20,0,255)",100);
say("K","Why did you stop?","10010_why",1)
fg("jiaotuanweishi","",0,1,"(-180,0,255)",90);
say("Order Protector A","Huh?… What!? Stay away!","xo_001",1)
--say("战斗过场……")
jump("end")