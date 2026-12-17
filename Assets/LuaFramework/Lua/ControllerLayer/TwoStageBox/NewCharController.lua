local AsyncUI = require("Utils.AsyncUI")
local NewCharController = {
}

NewCharController.__index = NewCharController;

local LuaResManager = require("Utils.LuaResManager");

local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local ItemDic = require "Config.ItemDic"
local RoleCvJoDic = require "Config.RoleCvConfig"
local ShareBoxLayer= import(".ShareBoxLayer")
local SkinConfig = import("Config.SkinConfig")
function NewCharController:New(parentTransform, onfinished, onSkipClick, onloadcomplete)
    local self = {}
    setmetatable(self, NewCharController)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onSkipClick = onSkipClick
    self._uiClass = NewCharController
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.NewCharController", AsyncUI.pack(parentTransform, onfinished, onSkipClick), onloadcomplete)
end

function NewCharController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/TwoStage/NewCharController"
    }, oncomplete)
end

function NewCharController:afterpreload(parentTransform, onfinished, onSkipClick)


    self.onfinished = onfinished;
    self.onSkipClick = onSkipClick;

    LuaResManager:loadRes("TwoStage",'NewCharController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        --copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler( self, self.onDestroy))

    end, true, false));

    self.anim = self.transform:GetComponent("Animator");


    self.skipBtn = self.transform:Find("skipBtn")
    self.skipBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnSkipClick()
    end, true, false));

    self.go_niudan0_char = self.transform:Find("cniudan_1").gameObject;
    self.go_niudan0_char:SetActive(false);
    self.go_niudan1_char = self.transform:Find("cniudan_2").gameObject;
    self.go_niudan1_char:SetActive(false);
    self.go_niudan2_char = self.transform:Find("cniudan_3").gameObject;
    self.go_niudan2_char:SetActive(false);
    self.go_niudan3_char = self.transform:Find("cniudan_4").gameObject;
    self.go_niudan3_char:SetActive(false);

    self.go_hero = self.transform:Find("HeroBase").gameObject;
    self.go_hero:SetActive(false);
    self.go_dress = self.transform:Find("DressBase").gameObject;
    self.go_dress:SetActive(false);
    self.go_new = self.transform:Find("HeroBase/bluebg/new").gameObject;
    self.go_suipian = self.transform:Find("HeroBase/suipian").gameObject;
    self.img_suipian = self.transform:Find("HeroBase/suipian/content/img"):GetComponent("Image");
    self.tex_suipian_name = self.transform:Find("HeroBase/suipian/content/namebg/name"):GetComponent("Text");
    self.tex_suipian_num = self.transform:Find("HeroBase/suipian/content/nus/num"):GetComponent("Text");

    self.getBtn = self.transform:Find("HeroBase/suipian/out/btn"):GetComponent("JButton");
    self.getBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        -- self:OnGetClick()
    end, true, false));
    self.tex_get_num = self.transform:Find("HeroBase/suipian/out/num"):GetComponent("Text");

    self.tx_h_name = self.transform:Find("HeroBase/name"):GetComponent("Text");
    self.tx_h_talk_name = self.transform:Find("HeroBase/talkBox/name"):GetComponent("Text");
    self.tx_h_talk = self.transform:Find("HeroBase/talkBox/text"):GetComponent("Text");
    self.tx_h_job = self.transform:Find("HeroBase/job"):GetComponent("Text");
    self.img_h_job = self.transform:Find("HeroBase/jobIcon/jobIcon"):GetComponent("Image");

    self.img_rarity = self.transform:Find("HeroBase/rare"):GetComponent("Image");
    self.img_rarity2 = self.transform:Find("DressBase/rare"):GetComponent("Image");

    self.tx_d_name = self.transform:Find("DressBase/name"):GetComponent("Text");
    self.img_d_img = self.transform:Find("DressBase/lizhuang"):GetComponent("Image");

    self.img_element = self.transform:Find("HeroBase/element"):GetComponent("Image");


    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()
    self.ItemJoDic = ItemDic.instance()
    self.RoleCvJoDic = RoleCvJoDic.instance()

    self.tw_danim = nil

        
    local shareBtn = Util.FindChild(self.transform,"shareBtn")
    shareBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            AsyncUI.new(ShareBoxLayer, getRootPos());
        end, true, false)
    )
    shareBtn.gameObject:SetActive(isBiliBiliChannel())
    shareBtn.gameObject:SetActive(false)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        --shareBtn.gameObject:SetActive(true)
    end

    self.gameObject:SetActive(false);

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:OnClose()
    end, true, false));

    self.LeftIdx=0;
    self.HeroList=nil;

    self.nextBtn = self.transform:Find("bg")
    self.nextBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        if self.LeftIdx>0 then
            self:ShowNext();
        else
            self:OnClose()
        end
    end, true, false));


    return self

end


function NewCharController:ShowList(Grs)
    self.LeftIdx=#Grs;
    self.HeroList=Grs
    self:ShowNext();
end
function NewCharController:ShowNext()
    local Gr=self.HeroList[self.LeftIdx];
    self:Show(true , Gr);
    self.LeftIdx=self.LeftIdx-1;
end

function NewCharController:Show(bool , Gr)
    self.Gr = Gr

    self.gameObject:SetActive(bool);
    if bool then
        self.skipBtn.gameObject:SetActive(true)

        self.canClose = false;

        self.go_hero:SetActive(false);
        self.go_dress:SetActive(false);
        if self.Spine ~= nil then
            self.Spine.gameObject:SetActive(false)
        end

        self.go_niudan0_char:SetActive(false);
        self.go_niudan1_char:SetActive(false);
        self.go_niudan2_char:SetActive(false);
        self.go_niudan3_char:SetActive(false);

        local close_time = 4.0

        if self.tw_danim ~= nil then
            self.tw_danim:Kill(); 
        end
        self.tw_danim = nil

        local starNum = 0;
        --礼装
        if self.Gr > 20000 then 
            close_time = 3.0
            
            local dress = GBIns:getDressById(self.Gr)
            local dJo = self.DressJoDic:getDressById(dress.did)
            starNum = dJo.star;
            self.tx_d_name.text = dJo.name;

            loadSprite(self.img_d_img, "dress_".. dress.did, dress.did, "Dress");
            

            if dJo.rarity == 3 then
                self.img_rarity2.sprite = DD.Atlas["rare1"]
                --self.go_niudan1:SetActive(true);
            elseif dJo.rarity == 4 then
                self.img_rarity2.sprite = DD.Atlas["rare2"]
                --self.go_niudan1:SetActive(true);
            elseif dJo.rarity == 5 then
                self.img_rarity2.sprite = DD.Atlas["rare3"]
                --self.go_niudan2:SetActive(true);
            elseif dJo.rarity == 6 then
                self.img_rarity2.sprite = DD.Atlas["rare4"]
                --self.go_niudan3:SetActive(true);
            end

            if dJo.rarity ==3 or dJo.rarity ==4 then
                SeManager.Instance:PlaySe("gacha_find_r");
            end
            if dJo.rarity ==5 then
                SeManager.Instance:PlaySe("gacha_find_ur");
            end
            if dJo.rarity ==6 then
                SeManager.Instance:PlaySe("gacha_find_mr");
            end

            if dJo.rarity < 5 then
                self.go_dress:SetActive(true);
                self.anim:SetInteger("state",2);
                self.anim.enabled = false;
                self.anim:Update(0);
                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self.anim.enabled = true;        
                        end, true, false)
                    )    
                ):Play();
                
            else
                self.go_dress:SetActive(false);
                if self.tw ~= nil then
                    self.tw:Kill()
                end
                self.tw = self.transform:DOScaleZ(1,0):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self.go_dress:SetActive(true);
                            self.anim:SetInteger("state",2);
                            self.anim.enabled = false;
                            self.anim:Update(0);
                            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                funcToTweenAction(
                                    AsyncUI.action(function()
                                        self.anim.enabled = true;        
                                    end, true, false)
                                )    
                            ):Play();
                        end, true, false)
                    )
                );
            end
        else
            local hJo = nil
            --角色
            if self.Gr > 10000 and self.Gr < 20000 then 
                self:LoadHeroFg(Gr,0);
                hJo = self.UnitJoDic:getCfgWithId(self.Gr)
                self.tx_h_name.text = hJo.name;

                self.go_new:SetActive(true);
                self.go_suipian:SetActive(false);





                
            else
                --皮肤

                local skJo = SkinConfig.instance():getCfgBySkinId(self.Gr);
                hJo = self.UnitJoDic:getCfgWithId(skJo.hero_id)


                self.tx_h_name.text = skJo.name;

                self:LoadHeroFg(hJo.id,self.Gr);
                self.go_new:SetActive(true);
                self.go_suipian:SetActive(false);

            end

            self.starNum = hJo.rarity;
            self.tx_h_job.text = hJo.job_name;
            self.img_h_job.sprite = DD.Atlas["b" .. hJo.job];
            
            self.tx_h_talk_name.text = hJo.name;
            

            if hJo.rarity == 3 then
                self.img_rarity.sprite = DD.Atlas["rare1"]
                self.go_niudan0_char:SetActive(true);
            elseif hJo.rarity == 4 then
                self.img_rarity.sprite = DD.Atlas["rare2"]
                self.go_niudan1_char:SetActive(true);
            elseif hJo.rarity == 5 then
                self.img_rarity.sprite = DD.Atlas["rare3"]
                self.go_niudan2_char:SetActive(true);
            elseif hJo.rarity == 6 then
                self.img_rarity.sprite = DD.Atlas["rare4"]
                self.go_niudan3_char:SetActive(true);
            end

            self.img_element.sprite =DD.SkillAtlas["attr_" .. hJo.element]


            if hJo.rarity ==3 or hJo.rarity ==4 then
                SeManager.Instance:PlaySe("gacha_find_r");
            end
            if hJo.rarity ==5 then
                SeManager.Instance:PlaySe("gacha_find_ur");
            end
            if hJo.rarity ==6 then
                SeManager.Instance:PlaySe("gacha_find_mr");
            end

            if hJo.rarity < 5 then
                self.go_hero:SetActive(true);
                self.Spine.gameObject:SetActive(true)


                    --角色
                if self.Gr > 10000 and self.Gr < 20000 then 
                    local cvStr = hJo.id .. "_get"
                    local cvGetCfg = self.RoleCvJoDic:getCfgWithId(cvStr)
                    if cvGetCfg then
                        self.close_time = 0
            LuaResManager:PlayVoice(cvStr, AsyncUI.action(function(duration)
                self.close_time = (duration or 0) + 1.0
            end, true, false))
                        self.tx_h_talk.text = cvGetCfg.desc;
                    else
                        self.tx_h_talk.text = hJo.role_lines;
                    end

                    
                else
                    --皮肤
                    local skJo = SkinConfig.instance():getCfgBySkinId(self.Gr);
                    self.tx_h_talk.text = skJo.skin_dialogue;
                end


                if self.tx_h_talk.text~= nil then
                    self.tx_h_talk.text = string.gsub(self.tx_h_talk.text, "{player}", GBIns:getUserName())
                end
                

                self.anim:SetInteger("state",1);
                self.anim.enabled = false;
                self.anim:Update(0);
                DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self.anim.enabled = true;        
                        end, true, false)
                    )    
                ):Play();
            else
                self.go_hero:SetActive(true);
                self.Spine.gameObject:SetActive(false)
                self.tw_danim = self.transform:DOScaleZ(1,0.2):OnComplete(
                    funcToTweenAction(
                        AsyncUI.action(function()
                            self.Spine.gameObject:SetActive(true)



                            --角色
                            if self.Gr > 10000 and self.Gr < 20000 then 
                                local cvStr = hJo.id .. "_get"
                                local cvGetCfg = self.RoleCvJoDic:getCfgWithId(cvStr)
                                if cvGetCfg then
                                    self.close_time = 0
            LuaResManager:PlayVoice(cvStr, AsyncUI.action(function(duration)
                self.close_time = (duration or 0) + 1.0
            end, true, false))
                                    self.tx_h_talk.text = cvGetCfg.desc;
                                else
                                    self.tx_h_talk.text = hJo.role_lines;
                                end
                            else
                                --皮肤
                                local skJo = SkinConfig.instance():getCfgBySkinId(self.Gr);
                                self.tx_h_talk.text = skJo.skin_dialogue;
                            end

                            if self.tx_h_talk.text~= nil then
                                self.tx_h_talk.text = string.gsub(self.tx_h_talk.text, "{player}", GBIns:getUserName())
                            end
                            

                            self.anim:SetInteger("state",2);
                            self.anim.enabled = false;
                            self.anim:Update(0);
                            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                                funcToTweenAction(
                                    AsyncUI.action(function()
                                        self.anim.enabled = true;        
                                    end, true, false)
                                )    
                            ):Play();
                        end, true, false)
                    )
                );
            end
        end
    elseif not(bool) then
        
    end
end

function NewCharController:LoadHeroFg(sid,skinid)


    --卸载spine
    self:UnLoadHeroFg();
    self.NowFg = sid;

    local fgName = ""..self.NowFg
    if skinid > 0 then
        fgName = fgName .. "_" .. skinid
    end

    local go = newSpine("home", fgName)
    self.Spine = go
    self.Spine:SetActive(true)
    self.Spine.transform:SetParent(self.transform);
    self.Spine.transform.localPosition = Vector3(322, 0, 0);
    self.Spine.transform.localScale = Vector3(0.85, 0.85, 1);
    self.Spine.transform:GetChild(0):GetComponent("SkeletonAnimation"):GetComponent("Renderer").sortingOrder =32;



    self.Spine.gameObject:SetActive(false)
end

--卸载spine
function NewCharController:UnLoadHeroFg(sid)
    self.NowFg = 0;

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject);
    end

    self.Spine = nil;        
    --Resources.UnloadUnusedAssets();

end

function NewCharController:SetInfo(_ID)
    self:Show(true, _ID);
end

function NewCharController:HideSkip()
    self.skipBtn.gameObject:SetActive(false)
end

function NewCharController:OnClose( )
                    --删除一个返回键
                    DD:DelOneBackBtn()
    destroy( self.gameObject )
    self.onfinished(0)
end

function NewCharController:OnSkipClick( )
                    --删除一个返回键
                    DD:DelOneBackBtn()
    --self.gameObject:SetActive(false)
    destroy( self.gameObject )
    self.onSkipClick(self)
end

function NewCharController:Destory( )
    destroy(self.gameObject)
end

function NewCharController:onDestroy( )
    if self.tw ~= nil then
        self.tw:Kill()
    end

    if self.tw_danim ~= nil then
        self.tw_danim:Kill()
    end
end


AsyncUI.install(NewCharController, "ControllerLayer.TwoStageBox.NewCharController", 4, true)
return NewCharController