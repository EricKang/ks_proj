RetimeItemType = {
	Bg=0,--切换背景
	Hide_Bg=1,--隐藏背景
	Fg=2,--改变立绘
	Hide_Fg=3,--隐藏立绘
	Bgm=4,--播放bgm
	Bgm_Duration=5,--播放bgm
	Bgm_Duration_Wait=6,--播放bgm
	Stop_Bgm=7,--停止bgm
    Stop_Bgm_Now=8,--停止bgm
	Stop_Bgm_Wait=9,--停止bgm
	Se=10,--播放音效一次
	Play_Se_Loop=11,--循环播放音效
	Stop_Se_Loop=12,--停止循环音效
    Set_Volume_Sfx=13,--设置音效音量
    Set_Volume_Bgm=14,--设置背景音乐音量
	Say_Self=15,--显示对话,自己
	Say_Other=16,--显示对话,别人
	Say_Voice=17,--显示对话，有配音
	Wait=18,--等待一段时间
	Show_Ui=19,--显示UI
	Hide_Ui=20,--隐藏UI
	Cg=21,--显示cg
	Hide_Cg=22,--隐藏cg
	Shake_Fg=23,--立绘晃动
	Move_Fg=24,--移动立绘
	Shake_Camera=25,--摄像机晃动
	Black=26,--黑屏
	White=27,--白屏
	Blur=28,--屏幕模糊
	Allclear=29,--全清
	Story=30,--全屏字幕滚动
	Grey=31,--变灰色
	Dark_Color=32,--反色
	Chapt=33,--改变章节名
	Jump=34,--跳转脚本
	Click=35,--等待点击
	ClearTalk=36,--清空对话框
	OpenParticle=37,--打开萤火虫特效
	CloseParticle=38,--关闭萤火虫特效
    Choice=39,--选支
	Check=40,--检查分支
	Op=41,--Op
    Ed=42,--Ed
    Change_Day=43,--改变日期
    Move_Bg=44,--移动背景
    Move_Cg=45,--移动CG
    Add_Say=46,--追加对话
    CutIn=47,--切入图片
    CutOut=48,--切出图片
    CutMov=49,-- 切入图片移动
    Add_Say_Voice=50,--追加对话
	Env=51,--立绘时间段
	Lay=52,--lay
	Move_Lay=53,--移动lay
	Roate_Lay=54,--旋转lay
	Hide_Lay=55,--隐藏lay
	Unlock_Cg=56,--强行解锁cg
	LeftTime=57,--倒计时
	Fg_L2d=58,--改变立绘
	Hide_Fg_L2d=59,--隐藏立绘
	Hide_Fg_L2d=60,--移动立绘
	Shake_Fg_L2d=61,--立绘晃动
	Old_Movie=62,--老电影
	Play_Movie=63,--播放视频
	Set_Fg_Posy=64,--设置角色的y值
	Set_Fg_FacePos=65,--设置角色的脸的位置
	Force_Light_Fg=66,--强制点亮例会
	Nickname=67,--起昵称
	ChoiceEvent=68,
	SetSkip=69
}

RetimeLogic = {
	RetimeItems={};
};
local this = RetimeLogic;
local RetimeItem =require "RetimeEngine.RetimeItem";
local RetimeFgConfig=require("Config.RetimeFgConfig");

function RetimeLogic.changeScript(script,isJump)

	if isJump then

	end
	table.Clear(this.RetimeItems);
	luaMgr:DoFile("Scenario/"..script);

end



function RetimeLogic.choice_event(id,str1,script1,str2,script2,str3,script3,str4,script4)
	local data={};
	data["id"]=id;
	data["str1"]=str1;
	data["script1"]=script1;
	data["str2"]=str2;
	data["script2"]=script2;
	data["str3"]=str3;
	data["script3"]=script3;
	data["str4"]=str4;
	data["script4"]=script4;
	local ri=RetimeItem:New(RetimeItemType.ChoiceEvent,data);
	table.insert( this.RetimeItems, ri);
end


function RetimeLogic.jump(str)
	local data={};
	data["str"]=str;
	local ri=RetimeItem:New(RetimeItemType.Jump,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.set_skip(kg)
	local data={};
	data["kg"]=kg;
	local ri=RetimeItem:New(RetimeItemType.SetSkip,data);
	table.insert( this.RetimeItems, ri);
end


function RetimeLogic.nickname()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.Nickname,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.play_movie(name,time)
	local data={};
	data["name"]=name;
	data["time"]=time;
	local ri=RetimeItem:New(RetimeItemType.Play_Movie,data);
	table.insert( this.RetimeItems, ri);
end


function RetimeLogic.fg(str,face,time,id,action,size)
	local data={};
	data["str"]=str;
	data["face"]=face;
	data["time"]=time;
	data["id"]=id;
	data["action"]=action;
	data["size"]=size;
	local ri=RetimeItem:New(RetimeItemType.Fg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.hide_fg(id)
	local data={};
	data["id"]=id;
	local ri=RetimeItem:New(RetimeItemType.Hide_Fg,data);
	table.insert( this.RetimeItems, ri);
end


function RetimeLogic.shake_fg(id,time,dir)
	local data={};
	data["id"]=id;
	data["time"]=time;
	data["dir"]=dir;
	local ri=RetimeItem:New(RetimeItemType.Shake_Fg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.move_fg(id,time,act,to_size,easing,iswait)
	local data={};
	data["id"]=id;
	data["time"]=time;
	data["action"]=act;
	data["to_size"]=to_size;
	data["easing"]=easing;
	data["iswait"]=iswait;
	local ri=RetimeItem:New(RetimeItemType.Move_Fg,data);
	table.insert( this.RetimeItems, ri);
end


function RetimeLogic.lay(str,time,id,action,size,layer)
	local data={};
	data["str"]=str;
	data["time"]=time;
	data["id"]=id;
	data["action"]=action;
	data["size"]=size;
	data["layer"]=layer;
	local ri=RetimeItem:New(RetimeItemType.Lay,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.hide_lay(id)
	local data={};
	data["id"]=id;
	local ri=RetimeItem:New(RetimeItemType.Hide_Lay,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.cutin(str,time,mode)
	local data={};
	data["str"]=str;
	data["time"]=time;
	data["mode"]=mode;
	local ri=RetimeItem:New(RetimeItemType.CutIn,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.cutout(time,mode)
	local data={};
	data["time"]=time;
	data["mode"]=mode;
	local ri=RetimeItem:New(RetimeItemType.CutOut,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.cutmov(time,pos)
	local data={};
	data["time"]=time;
	data["pos"]=pos;
	local ri=RetimeItem:New(RetimeItemType.CutMov,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.bgm(...)

	local args = { ... }
	if #args ==1 then
		local data={};
		data["str"]=args[1];
		local ri=RetimeItem:New(RetimeItemType.Bgm,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==2 then
		local data={};
		data["str"]=args[1];
		data["duration"]=args[2];
		local ri=RetimeItem:New(RetimeItemType.Bgm_Duration,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==3 then
		local data={};
		data["str"]=args[1];
		data["duration"]=args[2];
		data["is_wait"]=args[3];
		local ri=RetimeItem:New(RetimeItemType.Bgm_Duration_Wait,data);
		table.insert( this.RetimeItems, ri);
	end
end

function RetimeLogic.stop_bgm(...)
	local args = { ... }
	if #args ==0 then
		local data={};
		local ri=RetimeItem:New(RetimeItemType.Stop_Bgm_Now,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==1 then
		local data={};
		data["duration"]=args[1];
		local ri=RetimeItem:New(RetimeItemType.Stop_Bgm,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==2 then
		local data={};
		data["duration"]=args[1];
		data["is_wait"]=args[2];
		local ri=RetimeItem:New(RetimeItemType.Stop_Bgm_Wait,data);
		table.insert( this.RetimeItems, ri);
	end
end

function RetimeLogic.se(str,id,duration)
	local data={};
	data["str"]=str;
	data["id"]=id;
	data["duration"]=duration;
	local ri=RetimeItem:New(RetimeItemType.Se,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.env(str)
	local data={};
	data["str"]=str;
	local ri=RetimeItem:New(RetimeItemType.Env,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.play_se_loop(str,id,duration)
	local data={};
	data["str"]=str;
	data["id"]=id;
	data["duration"]=duration;
	local ri=RetimeItem:New(RetimeItemType.Play_Se_Loop,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.stop_se_loop(id,duration)
	local data={};
	data["id"]=id;
	data["duration"]=duration;
	local ri=RetimeItem:New(RetimeItemType.Stop_Se_Loop,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.set_volumn_sfx(volumn)
	local data={};
	data["volumn"]=volumn;
	local ri=RetimeItem:New(RetimeItemType.Set_Volume_Sfx,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.set_volumn_bgm(volumn)
	local data={};
	data["volumn"]=volumn;
	local ri=RetimeItem:New(RetimeItemType.Set_Volume_Bgm,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.say_add(...)
	local args = { ... }
	if #args ==1 then
		local data={};
		data["txt"]=args[1];
		local ri=RetimeItem:New(RetimeItemType.Add_Say,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==2 then
		local data={};
		data["txt"]=args[1];
		data["voice"]=args[2];
		local ri=RetimeItem:New(RetimeItemType.Add_Say_Voice,data);
		table.insert( this.RetimeItems, ri);
	end
end

function RetimeLogic.say(...)
	local args = { ... }
	if #args ==2 then
		local data={};
		data["txt"]=args[1];
		data["fg_idx"]=args[2];
		local ri=RetimeItem:New(RetimeItemType.Say_Self,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==3 then
		local data={};
		data["name"]=args[1];
		data["txt"]=args[2];
		data["fg_idx"]=args[3];
		local ri=RetimeItem:New(RetimeItemType.Say_Other,data);
		table.insert( this.RetimeItems, ri);
	end
	if #args ==4 then
		local data={};
		data["name"]=args[1];
		data["txt"]=args[2];
		data["voice"]=args[3];
		data["fg_idx"]=args[4];
		local ri=RetimeItem:New(RetimeItemType.Say_Voice,data);
		table.insert( this.RetimeItems, ri);
	end
end

function RetimeLogic.move_bg(act,time,to_size,easing,iswait)
	local data={};
	data["action"]=act;
	data["time"]=time;
	data["to_size"]=to_size;
	data["easing"]=easing;
	data["iswait"]=iswait;
	local ri=RetimeItem:New(RetimeItemType.Move_Bg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.force_light_fg(idx)
	local data={};
	data["fg_idx"]=idx;
	local ri=RetimeItem:New(RetimeItemType.Force_Light_Fg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.move_cg(act,time,to_size,easing,iswait)
	local data={};
	data["action"]=act;
	data["time"]=time;
	data["to_size"]=to_size;
	data["easing"]=easing;
	data["iswait"]=iswait;
	local ri=RetimeItem:New(RetimeItemType.Move_Cg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.wait(str)
	local data={};
	data["str"]=str;
	local ri=RetimeItem:New(RetimeItemType.Wait,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.show_ui()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.Show_Ui,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.hide_ui()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.Hide_Ui,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.bg(str,time,mode,rule,action,zoom)
	local data={};
	data["str"]=str;
	data["time"]=time;
	data["mode"]=mode;
	data["rule"]=rule;
	data["action"]=action;
	data["zoom"]=zoom;
	local ri=RetimeItem:New(RetimeItemType.Bg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.hide_bg()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.Hide_Bg,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.move_lay(id,time,act,to_size,easing,iswait,layer)
	local data={};
	data["id"]=id;
	data["time"]=time;
	data["action"]=act;
	data["to_size"]=to_size;
	data["easing"]=easing;
	data["iswait"]=iswait;
	data["layer"]=layer;
	local ri=RetimeItem:New(RetimeItemType.Move_Lay,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.roate_lay(id,time,act,iswait)
	local data={};
	data["id"]=id;
	data["time"]=time;
	data["action"]=act;
	data["iswait"]=iswait;
	local ri=RetimeItem:New(RetimeItemType.Roate_Lay,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.shake_camera(time,dir)
	local data={};
	data["time"]=time;
	data["dir"]=dir;
	local ri=RetimeItem:New(RetimeItemType.Shake_Camera,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.allclear()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.Allclear,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.story(str)
	local data={};
	data["str"]=str;
	local ri=RetimeItem:New(RetimeItemType.Story,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.click()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.Click,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.clear_talk()
	local data={};
	local ri=RetimeItem:New(RetimeItemType.ClearTalk,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.open_particle(ty)
	local data={};
	data["ty"]=ty;
	local ri=RetimeItem:New(RetimeItemType.OpenParticle,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.close_particle(ty)
	local data={};
	data["ty"]=ty;
	local ri=RetimeItem:New(RetimeItemType.CloseParticle,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.choice(id,str1,script1,str2,script2,str3,script3,str4,script4)
	local data={};
	data["id"]=id;
	data["str1"]=str1;
	data["script1"]=script1;
	data["str2"]=str2;
	data["script2"]=script2;
	data["str3"]=str3;
	data["script3"]=script3;
	data["str4"]=str4;
	data["script4"]=script4;
	local ri=RetimeItem:New(RetimeItemType.Choice,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.blur(kg,time)
	local data={};
	data["kg"]=kg;
	data["time"]=time;
	local ri=RetimeItem:New(RetimeItemType.Blur,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.grey(kg,time)
	local data={};
	data["kg"]=kg;
	data["time"]=time;
	local ri=RetimeItem:New(RetimeItemType.Grey,data);
	table.insert( this.RetimeItems, ri);
end

function RetimeLogic.set_fg_posy(name,scale,y)
	RetimeFgConfig.instance():addPosy(name,scale,y);
end

function RetimeLogic.set_fg_facepos(name,x,y)
	RetimeFgConfig.instance():addFgFacepos(name,x,y);
end