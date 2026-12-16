hide_ui();
bgm("base-heartgate",1000);
bg("fullblack",0,0,"2","(0,0,255)",100);
show_ui();
say("几周后。")
bg("bg_005",0,0,"2","(0,0,255)",100);
fg("zhaoyong","zhaoyong_face06",300,1,"(0,0,255)",100);
say("赵玥","天天这么训练，好无聊啊，总是假想目标假想目标的烦死了！")
move_fg(1,400,"(0,0,255)(-250,0,255)",100,"ease-liner",1);
fg("yuefei","yuefei_face02",300,2,"(250,0,255)",100);
say("沐子菲","是啊，我也想知道自己真正的实力到底是怎么样的——[player]，你训练的怎么样？")
choice(1,"我也在很努力的训练啊！","tutorial/11/11-1","我吗?按部就班而已。","tutorial/11/11-2")



wait(1000)
hide_ui();
hide_fg(1)
stop_bgm(500);
wait(1000)

jump("tutorial/begin")