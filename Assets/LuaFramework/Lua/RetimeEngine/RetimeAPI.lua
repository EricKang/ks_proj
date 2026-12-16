function bg(str,time,mode,rule,action,zoom)
    RetimeLogic.bg(str,time,mode,rule,action,zoom)
    --print("bg");
end

function hide_bg()
    RetimeLogic.hide_bg()
    --print("hide_bg");
end

function fg(str,face,time,id,action,size)
	RetimeLogic.fg(str,face,time,id,action,size)
end

function hide_fg(id)
	RetimeLogic.hide_fg(id)
end

function move_fg(id,time,act,to_size,easing,iswait)
	RetimeLogic.move_fg(id,time,act,to_size,easing,iswait)
end

function shake_fg(id,time,dir)
	RetimeLogic.shake_fg(id,time,dir)
end

function lay(str,time,id,action,size,layer)
	RetimeLogic.lay(str,time,id,action,size,layer)
end

function hide_lay(id)
	RetimeLogic.hide_lay(id)
end

function cutin(str,time,mode)
	RetimeLogic.cutin(str,time,mode)
end

function cutout(time,mode)
	RetimeLogic.cutout(time,mode)
end

function cutmov(time,pos)
	RetimeLogic.cutmov(time,pos)
end

function bgm(...)
	RetimeLogic.bgm(...)
end

function stop_bgm(...)
	RetimeLogic.stop_bgm(...)
end

function se(str,id,duration)
	RetimeLogic.se(str,id,duration)
end

function env(str)
	RetimeLogic.env(str)
end

function play_se_loop(str,id,duration)
	RetimeLogic.play_se_loop(str,id,duration)
end

function stop_se_loop(id,duration)
	RetimeLogic.stop_se_loop(id,duration)
end

function set_volumn_sfx(volumn)
	RetimeLogic.set_volumn_sfx(volumn)
end

function set_volumn_bgm(volumn)
	RetimeLogic.set_volumn_bgm(volumn)
end

function say_add(...)
	RetimeLogic.say_add(...)
end

function force_light_fg(idx)
	RetimeLogic.force_light_fg(idx)
end

function move_bg(act,time,to_size,easing,iswait)
	RetimeLogic.move_bg(act,time,to_size,easing,iswait)
end

function say(...)
	RetimeLogic.say(...)
end

function wait(str)
	RetimeLogic.wait(str)
end

function show_ui()
	RetimeLogic.show_ui()
end

function hide_ui()
	RetimeLogic.hide_ui()
end

function move_lay(id,time,act,to_size,easing,iswait,layer)
	RetimeLogic.move_lay(id,time,act,to_size,easing,iswait,layer)
end

function roate_lay(id,time,act,iswait)
	RetimeLogic.roate_lay(id,time,act,iswait)
end

function shake_camera(time,dir)
	RetimeLogic.shake_camera(time,dir)
end


function allclear()
	RetimeLogic.allclear()
end

function story(str)
	RetimeLogic.story(str)
end


function jump(str)
	RetimeLogic.jump(str)
end

function click()
	RetimeLogic.click()
end

function clear_talk()
	RetimeLogic.clear_talk()
end

function open_particle(ty)
	RetimeLogic.open_particle(ty)
end

function close_particle(ty)
	RetimeLogic.close_particle(ty)
end

function choice(id,str1,script1,str2,script2,str3,script3,str4,script4)
	RetimeLogic.choice(id,str1,script1,str2,script2,str3,script3,str4,script4)
end

function choice_event(id,str1,script1,str2,script2,str3,script3,str4,script4)
	RetimeLogic.choice_event(id,str1,script1,str2,script2,str3,script3,str4,script4)
end


function blur(kg,time)
	RetimeLogic.blur(kg,time)
end

function grey(kg,time)
	RetimeLogic.grey(kg,time)
end

function set_fg_posy(name,scale,y)
	RetimeLogic.set_fg_posy(name,scale,y)
end

function set_fg_facepos(name,x,y)
	RetimeLogic.set_fg_facepos(name,x,y)
end

function play_movie(name,time)
	RetimeLogic.play_movie(name,time)
end

function nickname()
	RetimeLogic.nickname()
end

function set_skip(kg)
	RetimeLogic.set_skip(kg)
end