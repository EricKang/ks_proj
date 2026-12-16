local AsyncUI = require("Utils.AsyncUI")
local TutoMgr = {}
TutoMgr.__index = TutoMgr;
local LuaResManager = require("Utils.LuaResManager");


function TutoMgr:New(_go, onloadcomplete)
    local self = {}
    setmetatable(self, TutoMgr)
    self._go = _go
    self._uiClass = TutoMgr
    return AsyncUI.begin(self, "ControllerLayer.TutoLayer.TutoMgr", AsyncUI.pack(_go), onloadcomplete)
end

function TutoMgr:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/tuto_handcamera/tuto_handcamera"
    }, oncomplete)
end

function TutoMgr:afterpreload(_go)



    self.gameobject = _go
    self.go_movie = nil;
    self.sq_hands = DG.Tweening.DOTween.Sequence();


    self.go_tutoMask = self.gameobject.transform:Find("TutoMask").gameObject;
    self.go_tutoMask:SetActive(false);

    self.maskImg = self.gameobject.transform:Find("mask"):GetComponent("Image");
    
    self.contentGo = self.gameobject.transform:Find("content").gameObject;
    self.contentTxt = self.contentGo.transform:Find("txt"):GetComponent("Text");

    self.TutoSquareBox=self.gameobject.transform:Find("TutoSquareBox");
    self.TutoSquareBox.gameObject:SetActive(false);


    self.TutoSquareBoxPs=self.gameobject.transform:Find("jiantou_xinshou");
    self.TutoSquareBoxPs.gameObject:SetActive(false);

    self.CirclePs=self.gameobject.transform:Find("CirclePs");
    self.CirclePs.gameObject:SetActive(false);

    self.scale_hand = 1;
    self.ui_add = 0;
    local pct = UnityEngine.Screen.width/UnityEngine.Screen.height
    --pct = MAX_RESOLUTION
    if pct > (17.0/9.0) then
        --UnityEngine.Screen.width/UnityEngine.Screen.height
        if pct > MAX_RESOLUTION then
            pct = MAX_RESOLUTION
        end
        self.scale_hand = 1.15;

        
        self.ui_add = ( ( pct/(16.0/9.0))- 1)*1280;
    end

    --TutoMovie
    self:initHand();
    self:initMovie();
    self:initTalkBox();
    return self

end


function TutoMgr:initTalkBox()

    self.tutoTalkBox = self.gameobject.transform:Find("TutoTalkBox");


    self.go_talk_click = self.tutoTalkBox:Find("Text").gameObject;
    self.go_talk_click:SetActive(false);


    self.talk_title = self.tutoTalkBox:Find("title"):GetComponent("Text");
    self.talk_content = self.tutoTalkBox:Find("content"):GetComponent("Text");
    self.talk_anim = self.tutoTalkBox:GetComponent("Animator");
    --self.talk_anim = self.tutoTalkBox:GetComponent("Animation");
    --self.talk_anim.clip.legacy = true

    self.talk_ss = self.tutoTalkBox:Find("scans"):GetComponent("scan");
    self.talk_ss:Init();

    self.tutoTalkBox.parent = self.tutoHand.parent
    
end

function TutoMgr:LanguageAdapt(cfg_id)
    self.tr_bg = self.tutoTalkBox:Find("bg")
    self.rect_bg = self.tutoTalkBox:Find("bg"):GetComponent("RectTransform")
    
    self.tr_line = self.tutoTalkBox:Find("line")
    self.tr_sound = self.tutoTalkBox:Find("sound")
    self.tr_laba = self.tutoTalkBox:Find("laba")
    self.tr_title = self.tutoTalkBox:Find("title")
    self.tr_scans = self.tutoTalkBox:Find("scans")
    self.tr_ui_yindao =self.tutoTalkBox:Find("ui_yindao")
    self.tr_content = self.tutoTalkBox:Find("content")
    self.tr_l = self.tutoTalkBox:Find("l3")
    if cfg_id == 13 then

        self.tr_content.transform.localPosition = Vector3(134,48,0)
        self.tr_bg.transform.localPosition = Vector3(120,-55.9,0)
        self.tr_l.transform.localPosition = Vector3(-131.7,48,0)
        self.rect_bg.sizeDelta = Vector2(595,352.7)


        self.tr_line.transform.localPosition = Vector3(-311,114,0)
        self.tr_sound.transform.localPosition = Vector3(-248,21.7,0)
        self.tr_laba.transform.localPosition = Vector3(-356,104.3,0)
        self.tr_title.transform.localPosition = Vector3(-177,109.1,0)
        self.tr_scans.transform.localPosition = Vector3(-252,29.3,0)
        self.tr_ui_yindao.transform.localPosition = Vector3(-252,28.8,0)
    else
        self.tr_content.transform.localPosition = Vector3(106.7,18.7)
        self.tr_bg.transform.localPosition = Vector3(92.5,-21.9,0)
        self.rect_bg.sizeDelta = Vector2(595,173)
        self.tr_l.transform.localPosition = Vector3(-159.2,22.1,0)
        self.tr_line.transform.localPosition = Vector3(-304,70.7,0)
        self.tr_sound.transform.localPosition = Vector3(-241,-21.6,0)
        self.tr_laba.transform.localPosition = Vector3(-349,61,0)
        self.tr_title.transform.localPosition = Vector3(-170,65.8,0)
        self.tr_scans.transform.localPosition = Vector3(-245,-14,0)
        self.tr_ui_yindao.transform.localPosition = Vector3(-245,-14.5,0)
    end
end

function TutoMgr:ShowSquareBoxPs(pos,args,align)
    self.TutoSquareBoxPs.gameObject:SetActive(true);

    if align == 1 then --右对齐
        pos.x = pos.x + self.ui_add/2
    elseif align == -1 then --左对齐
        pos.x = pos.x - self.ui_add/2
    end
    self.TutoSquareBoxPs.localPosition =pos;

    self.TutoSquareBoxPs.localEulerAngles=Vector3(0,0,args);
end



function TutoMgr:ShowSquareBox(pos,sacle,align)
    self.TutoSquareBox.gameObject:SetActive(true);

    if align == 1 then --右对齐
        pos.x = pos.x + self.ui_add/2
    elseif align == -1 then --左对齐
        pos.x = pos.x - self.ui_add/2
    end
    self.TutoSquareBox.localPosition =pos;

    self.TutoSquareBox.localScale=sacle;
end

function TutoMgr:ShowCirclePs(pos,sacle,align)
    self.CirclePs.gameObject:SetActive(true);

    if align == 1 then --右对齐
        pos.x = pos.x + self.ui_add/2
    elseif align == -1 then --左对齐
        pos.x = pos.x - self.ui_add/2
    end
    self.CirclePs.localPosition =pos;

    self.CirclePs.localScale=sacle;
end

function TutoMgr:ShowTalkBox(content,pos1,pos2,align,id)
    self.tutoTalkBox.gameObject:SetActive(true);
    self.go_talk_click:SetActive(false);

    if align == 1 then --右对齐
        pos1 = pos1 + self.ui_add/2
    elseif align == -1 then --左对齐
        pos1 = pos1 - self.ui_add/2
    end

    self.tutoTalkBox.transform.localPosition = Vector3(pos1, pos2, 0);
    
    self.contentTxt.text = "";

    self.tutoTalkBox.gameObject:SetActive(false);
    self.tutoTalkBox.gameObject:SetActive(true);

    local str = string.split(content,':' )--s.Split(':');

    self.talk_title.text = str[1];
    self.talk_content.text = "";

    self.talk_anim:SetInteger("state",1);
    Util.FixAnimationFrame(self.talk_anim);
    --self.talk_anim:Play(); dragalign

    if (self.tw_talk ~= nil) then
        self.tw_talk:Kill();
    end

    if isENChannel() then
        if getCurrentLan() =="English" then
            if id==13 then
                local tex = str[2]..str[3]
                self.tw_talk = self.talk_content:DOText(tex, 0.5):SetDelay(1);
            else
                self.tw_talk = self.talk_content:DOText(str[2], 0.5):SetDelay(1);
            end
        elseif  getCurrentLan() =="Thai" then
            no_breaking_space=""
            str[2] =string.gsub(str[2],"%s", no_breaking_space,10)
            self.tw_talk = self.talk_content:DOText(str[2], 0.5):SetDelay(1);
        else
            self.tw_talk = self.talk_content:DOText(str[2], 0.5):SetDelay(1);
        end
            

    else
        self.tw_talk = self.talk_content:DOText(str[2], 0.5):SetDelay(1);
    end

    

    self.talk_ss:Show(true);
    
end

function TutoMgr:function_name( )
    
end

function TutoMgr:initHand( )
    return AsyncUI.run(function()
    self.tutoHand = self.gameobject.transform:Find("TutoTalkHand");
    self.tutoHand_hand = self.tutoHand:Find("img"):GetComponent("Image");
    self.tutoHand_handPoint1 = self.tutoHand:Find("img2"):GetComponent("Image");
    self.tutoHand_handPoint2 = self.tutoHand:Find("img3"):GetComponent("Image");
    self.tutoDragGo = self.gameobject.transform:Find("TutoDrag").gameObject;
    self.tutoDragImg = self.tutoDragGo.transform:Find("img"):GetComponent("Image");
    self.tutoDragGo:SetActive(false);

    --tuto_handcamera
    LuaResManager:loadRes("tuto_handcamera","tuto_handcamera",AsyncUI.action(function(_prefab)
        local camerahand = newObject(_prefab)
        camerahand.transform.localPosition = Vector3.zero
        camerahand.transform.localScale = Vector3.one

        self.tutoHand.parent = camerahand.transform:Find("TutoHandCVS")
    end, true, false))
    --[[
    local scene_camera = GameObject.Find("UICam")
    local scene_camera = GameObject.Find("UICam")
]]


    end)
end

function TutoMgr:initMovie( )
    local tutoMovieGo = self.gameobject.transform:Find("TutoMovie");
    
    copyBlackBorder(tutoMovieGo.transform);
    self.movie_root = tutoMovieGo.gameObject;
    local confirmBtnGo = tutoMovieGo.transform:Find("confirmBtn");
    self.MovieConfirmBtn = confirmBtnGo:GetComponent("JButton");
    self.tr_movieRoot = tutoMovieGo.transform:Find("anim_root");
    self.movie_title = tutoMovieGo.transform:Find("title"):GetComponent("Text");
    self.movie_info = tutoMovieGo.transform:Find("content"):GetComponent("Text");
    self.movie_root:SetActive(false);
    self.anim = tutoMovieGo:GetComponent("Animator");
    --self.anim = tutoMovieGo:GetComponent("Animation");
    --self.anim.clip.legacy = true
    self.MovieConfirmBtn:SetOnClickLuaCallback(handler(self,self.onMovieConfirm))
end

function TutoMgr:onMovieConfirm()
    print("onMovieConfirm")
    if self.go_movie ~= nil then
        destroy(self.go_movie)
    end
    self.go_movie = nil;
    self.movie_root:SetActive(false);
    
    if self.onMovieEnd ~= nil then
        local onend = self.onMovieEnd;
        self.onMovieEnd = nil;
        onend();
    end
end




function TutoMgr:ShowMovie(_var , content , onend)
    
    local str = string.split( content ,':')
    self.movie_title.text = str[1];
    self.movie_info.text = str[2];
    self.movie_root:SetActive(true);
    self.anim:SetInteger("state",1);
    --logError("self.anim:SetInteger(state,1)")
    Util.FixAnimationFrame(self.anim);
    --self.anim:Play();

    if self.go_movie ~= nil then
        destroy(self.go_movie);
    end
    self.go_movie = nil;

    newEffect("path", "Common/TutoAnim/anim_".._var,AsyncUI.action(function ( effectRoot )
        local _go = effectRoot;
        self.go_movie = _go;
        self.go_movie.transform:SetParent(self.tr_movieRoot);
        self.go_movie.transform.localScale = Vector3(1,1,1)
        self.go_movie.transform.localPosition = Vector3(0,0,0)
    end, true, false));

    self.onMovieEnd = onend

    

end

--[[]]

function TutoMgr:ShowHands(hand_pos , drag , drag_mode, align)
    self.sq_hands:Kill();
    self.tutoHand.gameObject:SetActive(true);
    self:MakeHandEvent(hand_pos , drag, drag_mode, align)
end

function TutoMgr:MakeHandEvent( s,d, drag_mode, align)
    self.sq_hands:Kill();

    self.tutoDragGo:SetActive(false);

    if drag_mode == nil then
        drag_mode = "ui|ui"
    end
    local arr = string.split(drag_mode,"|")

    local sss = string.split(s,'|')
    if #sss == 2 then
        local f1 = tonumber(sss[1]);
        local f2 = tonumber(sss[2]);
        local start_mode = arr[1];
        if start_mode == "fight" then
            f1 = f1*self.scale_hand
            f2 = f2*self.scale_hand
        else
            if align == 1 then --右对齐
                f1 = f1 + self.ui_add/2
            elseif align == -1 then --左对齐
                f1 = f1 - self.ui_add/2
            end
        end
        self.tutoHand.localPosition = Vector3(f1,f2,0)
        self.tutoHand_handPoint1.color = Color(1,1,1,0)
        self.tutoHand_handPoint2.color = Color(1,1,1,0)
        self.sq_hands =  DG.Tweening.DOTween.Sequence();
        local tw_hand = nil;
        self.tutoHand_hand.sprite = DD.Atlas["hand1"];
        self.sq_hands:AppendInterval(0.167);
        self.sq_hands:AppendCallback(funcToTweenAction(AsyncUI.action(function ( )
            self.tutoHand_hand.sprite = DD.Atlas["hand2"];
        end, true, false)));
        self.sq_hands:AppendInterval(0.167);
        tw_hand = self.tutoHand_handPoint1:DOFade(1, 0.233);
        self.sq_hands:Append(tw_hand);
        self.sq_hands:AppendInterval(0.067);
        tw_hand = self.tutoHand_handPoint2:DOFade(1, 0.167);
        self.sq_hands:Append(tw_hand);
        self.sq_hands:AppendInterval(0.033);
        tw_hand = self.tutoHand_handPoint1:DOFade(0, 0.333);
        self.sq_hands:Append(tw_hand);
        tw_hand = self.tutoHand_handPoint2:DOFade(0, 0.333);
        self.sq_hands:Append(tw_hand);
        self.sq_hands:AppendInterval(0.1);
        self.sq_hands:AppendCallback(funcToTweenAction(AsyncUI.action(function ( )
            self.tutoHand_hand.sprite = DD.Atlas["hand1"];
        end, true, false)));
        self.sq_hands:AppendInterval(0.5);
        self.sq_hands:SetLoops(-1);
        --funcToTweenAction
    else

        local start_mode = arr[1];
        local end_mode = arr[2];
        local f1 = tonumber(sss[1]);
        local f2 = tonumber(sss[2]);
        if start_mode == "fight" then
            f1 = f1*self.scale_hand
            f2 = f2*self.scale_hand
        end
        local f3 = tonumber(sss[3]);
        local f4 = tonumber(sss[4]);
        
        if end_mode == "fight" then
            f3 = f3*self.scale_hand
            f4 = f4*self.scale_hand
        end



        local pos1 = Vector3(f1, f2, 0);
        local pos2 = Vector3(f3, f4, 0);

        if d > 0 then
            self.tutoDragGo:SetActive(true);
            self.tutoDragImg.fillAmount = 0;
            self.tutoDragImg.transform.localScale = Vector3((d/100)*self.scale_hand,1,1);
            self.tutoDragGo.transform.localPosition = pos1;
        end

        self.tutoHand_handPoint1.color = Color(1,1,1,0);
        self.tutoHand_handPoint2.color = Color(1, 1, 1, 0);
        self.sq_hands =  DG.Tweening.DOTween.Sequence();
        self.tutoHand.localPosition = pos1;
        local tw_hand = null;
        self.tutoHand_hand.sprite = DD.Atlas["hand1"];
        self.sq_hands:AppendInterval(0.167);
        self.sq_hands:AppendCallback(funcToTweenAction(AsyncUI.action(function()
            self.tutoHand_hand.sprite = DD.Atlas["hand2"];
        end, true, false)));
        self.sq_hands:AppendInterval(0.3);
        tw_hand = self.tutoHand:DOLocalMove(pos2, 0.4);
        self.sq_hands:Append(tw_hand);
        if (d > 0) then
            tw_hand = self.tutoDragImg:DOFillAmount(1, 0.2 );
            self.sq_hands:Append(tw_hand);
        end
        self.sq_hands:AppendInterval(0.667);
        self.sq_hands:AppendCallback(funcToTweenAction(AsyncUI.action(function()
            self.tutoHand_hand.sprite = DD.Atlas["hand1"];
        end, true, false)));
        self.sq_hands:AppendInterval(1.167);
        self.sq_hands:SetLoops(-1);
    end

end

function TutoMgr:ShowMask(x,y,width,height)
    --("showMask:"..x..y..width..height)
    self.maskImg.material:SetFloat("_X", x);
    self.maskImg.material:SetFloat("_Y", y);
    self.maskImg.material:SetFloat("_Width", width);
    self.maskImg.material:SetFloat("_Height", height);
    self.maskImg.gameObject:SetActive(true);
end

function TutoMgr:CloseAllTuto( )
    self.sq_hands:Kill();
    self.tutoDragGo:SetActive(false);
    self.tutoHand.gameObject:SetActive(false);
    self.tutoTalkBox.gameObject:SetActive(false);
    self.TutoSquareBox.gameObject:SetActive(false);
    self.TutoSquareBoxPs.gameObject:SetActive(false);
    self.CirclePs.gameObject:SetActive(false);
    self.maskImg.gameObject:SetActive(false);
    self.contentGo:SetActive(false);
    self.contentTxt.text = "";
		    --[[anyBtn.OnClick = null;
		    Showing = false;
		    anyBtn.Image.raycastTarget = false;]]
end

AsyncUI.install(TutoMgr, "ControllerLayer.TutoLayer.TutoMgr", 2, true)
return TutoMgr