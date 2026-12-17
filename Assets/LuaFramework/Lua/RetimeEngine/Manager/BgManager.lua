local BgManager = {}
local LuaResManager = require("Utils.LuaResManager");
BgManager.__index = BgManager

function BgManager:New(tr)
    local self = {};
    setmetatable(self, BgManager);
    self.afterChange=nil;

    self.gameObject=tr.gameObject;
    self.transform=tr;

    self.bg=self.transform:Find("bg"):GetComponent("Image");--背景
    self.temp_bg=self.transform:Find("tempbg"):GetComponent("Image");--临时背景

    self.kg=0;--开关

    self.val_rule=0;--rule渐变
    self.val_alpha=0;--alpha 渐变

    self.tw_bg={};

    self.m_mode=0;

    self.OnFinish=nil;

    UpdateBeat:Add(self.OnUpdate,self);
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    return self;    --返回自身
end


function BgManager:HideBg()
    self:ClearTween();
    self.bg.gameObject:SetActive (false);
    self.temp_bg.gameObject:SetActive(false);
end


function BgManager:ClearTween()
    for i=1,#self.tw_bg do
        self.tw_bg[i]:Kill();
    end
    table.Clear(self.tw_bg);
end

function BgManager:MoveBg(action, time ,to_size,easing,isWait,onfinish)
    self:ClearTween();

    if isWait==0 then
        if onfinish~= nil then
            onfinish();
        end
    end


    local s = to_size / 100.0;
    local aim_scale = Vector3(s, s, 1);

    local es = Ease.Linear;
    if easing == "ease-in-out" then

        es = Ease.InOutSine;
    end
    if easing == "ease-out" then

        es = Ease.OutSine;
    end
    if easing == "ease-liner" then

        es = Ease.Linear;
    end

    local tw = nil;

    if action~="" then

        local path = {};
        local acts = GetActions(action);

        --位移
        for i =1,#acts do

            local act = acts[i];
            --绝对位置
            local aim_pos = Vector3(act.x, act.y, 0);
            table.insert( path, aim_pos);
        end

        --转换table为Array
        local path2=Util.TableToArray(path);

        tw = self.bg.transform:DOLocalPath(path2, time / 1000.0):SetEase(es);
        table.insert( self.tw_bg, tw);

        --明暗
        for i =1,#acts do
            local act = acts[i];
            local alpha = act.z;
            tw = self.bg:GetComponent("CanvasGroup"):DOFade(alpha, time / 1000.0 / #acts):SetDelay(time / 1000.0/ #acts * (i-1)):SetEase(es);
            table.insert( self.tw_bg, tw);
        end
    end


    tw = self.bg.transform:DOScale(aim_scale, time / 1000.0):SetEase(es):OnComplete(
        funcToTweenAction(
            function(  )
                if isWait == 1 then

                    if onfinish~= nil then
                        onfinish();
                    end
                end
            end
    ));
    table.insert( self.tw_bg, tw);
end


function BgManager:ChangeBg(name,time,mode,rule,action,zoom,onfinish)
    return runSpriteSequence(function()

        self.OnFinish=onfinish;

        self:ClearTween();

        self.bg.gameObject:SetActive (true);
        self.m_mode = mode;

        local acts = GetActions(action);
        local act = acts[#acts];
        local p = Vector3(act.x, act.y, 0);


        local scale = zoom / 100.0;
        local oldScale = self.bg.transform.localScale.x;
        local oldP = self.bg.transform.localPosition;
        self.bg.transform.localPosition = p;
        self.bg.transform.localScale = Vector3(scale, scale,1);



        if self.m_mode == 1  then
            self.temp_bg.transform.localScale = Vector3(oldScale, oldScale, 1);
            self.temp_bg.transform.localPosition = oldP;
            self.temp_bg.gameObject:SetActive(true);
            self.val_rule = 0;
            self.val_alpha = 0;
            self.kg = 0;
            self:ChangeRuleImg (self.bg.material, rule);
            if self.temp_bg.sprite ~=nil then
                self.temp_bg.sprite = nil;
                --Resources.UnloadUnusedAssets();
            end
            awaitSprite(self.temp_bg, "storybg_"..name,name,"StoryBg");
            if self.m_mode == 1 then self.kg = 1 end
            --self.temp_bg:SetNativeSize();

        else
            if self.m_mode == 0 then
                self:ResetRule(self.bg.material);
                self.temp_bg.gameObject:SetActive(false);
                if self.bg.sprite ~= nil then
                    self.bg.sprite = null;
                    --Resources.UnloadUnusedAssets();
                end
                awaitSprite(self.bg, "storybg_"..name,name,"StoryBg");
                --self.bg:SetNativeSize();
                if onfinish~= nil then
                    if onfinish~= nil then
                        onfinish();
                    end
                end
            --淡入
            elseif self.m_mode == 2 then

                self.temp_bg.transform.localScale =  Vector3(oldScale, oldScale, 1);
                self.temp_bg.transform.localPosition = oldP;
                self.temp_bg.gameObject:SetActive(true);
                if self.temp_bg.sprite ~= nil then
                    self.temp_bg.sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end
                copySprite(self.temp_bg, self.bg)
                --self.temp_bg:SetNativeSize();
                self.bg.color =  Color(1,1,1,0);
                if self.bg.sprite ~= nil then
                    self.bg.sprite = nil;
                end
                awaitSprite(self.bg, "storybg_"..name,name,"StoryBg");
                --self.bg:SetNativeSize();
                self.bg:DOFade(act.z/255,time / 1000.0):OnComplete(funcToTweenAction(function ( )
                    if onfinish~= nil then
                        onfinish();
                    end
                    self.temp_bg.gameObject:SetActive(false);
                end));
            --淡出
            elseif self.m_mode == 3 then

                self.temp_bg.transform.localScale =  Vector3(oldScale, oldScale, 1);
                self.temp_bg.transform.localPosition = oldP;
                self.temp_bg.gameObject:SetActive(true);
                if self.temp_bg.sprite ~= nil then
                    self.temp_bg.sprite = null;
                    --Resources.UnloadUnusedAssets();
                end
                awaitSprite(self.temp_bg, "storybg_"..name,name,"StoryBg");
                --self.temp_bg:SetNativeSize();
                self.bg.color =  Color(1, 1, 1, act.z/255);
                self.bg:DOFade(0, time / 1000.0):OnComplete(
                    funcToTweenAction(
                        function(  )
                            if onfinish~= nil then
                                onfinish();
                            end
                            self.bg.color =  Color(1, 1, 1, 1);
                            copySprite(self.bg, self.temp_bg)
                            --self.bg:SetNativeSize();
                            self.temp_bg.gameObject:SetActive(false);
                        end
                    ));
            end
        end


    end)
end

function BgManager:GreyBg()
    --MaterialManager.MakeGrey(bg);
end

function BgManager:ColorBg()
    --MaterialManager.MakeColor(bg);
end


function BgManager:ResetRule( mat)

    mat:SetFloat("_ColorChange",0);
    mat:SetFloat("_AlphaValue",0);
end

function BgManager:ChangeRuleImg(mat, rule)
    local thread = coroutine.running()
    assert(thread, "Story texture loading requires runSpriteSequence")
    LuaFramework.RuntimeAssets.LoadMaterialTexture(mat, "_Mask",
        "Assets/LuaFramework/AB_Datas/StoryRule/"..rule, function(success, message)
            if not success and (message == "cancelled" or message == "superseded" or message == "material destroyed") then return end
            if coroutine.status(thread) ~= "suspended" then return end
            local ok, err = coroutine.resume(thread, success, message)
            if not ok then error(debug.traceback(thread, err)) end
        end)
    local success, message = coroutine.yield()
    if not success then error(message or "Story texture load failed") end
    self:ResetRule(mat)
end

function BgManager:ClearRuleImg( mat)
    --Debug.Log ("GameRes/rule/"+rule);
    mat:SetTexture ("_Mask",nil);
    self:ResetRule(mat);
end


function BgManager:ChangeRuleValue( mat, val)
    mat:SetFloat("_ColorChange",val);
end


function BgManager:ChangeRuleAlphaValue( mat, val)
    mat:SetFloat("_AlphaValue",val);
end

function BgManager:onDestroy()
    self:ClearRuleImg( self.bg.material);
end

function BgManager:OnUpdate()

    --转场特效调用
    if self.m_mode == 1 then

        if self.kg == 1 then
            if self.val_rule < 1.0 then
                self.val_rule =self.val_rule+ 0.02;
                if self.val_rule > 1.0 then
                    self.val_rule = 1.0;
                end
                self:ChangeRuleValue (self.bg.material, self.val_rule);
            end
            if self.val_alpha < 1.0 then
                if self.val_rule < 1.0 then
                    self.val_alpha =self.val_alpha+ 0.01;--rule还在的时候速度变慢
                else
                    self.val_alpha = self.val_alpha+0.03;--rule完成后速度加快
                end
                if self.val_alpha > 1.0 then
                    self.val_alpha = 1.0;
                end
                self:ChangeRuleAlphaValue (self.bg.material, self.val_alpha);
            end

            if self.val_alpha >= 1.0 then
                --交换
                local temp = self.bg.sprite;
                copySprite(self.bg, self.temp_bg)
                self.temp_bg.sprite = temp;
                --self.bg:SetNativeSize();

                --重置shader
                self:ResetRule (self.bg.material);

                self.kg = 0;
                self.OnFinish();

            end
        end
    end

end

return BgManager;