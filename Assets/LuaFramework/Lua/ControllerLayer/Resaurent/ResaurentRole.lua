
local ResaurentRole = {}

ResaurentRole.__index = ResaurentRole

local LuaResManager = require("Utils.LuaResManager")
local UnitConfig = import("Config.UnitConfig")
local GameConfig = require "Config.data.GameConfig"

function ResaurentRole:New(data , parentTransform ,emoj,uiCam,bgCam)
    local self = {}
    setmetatable(self, ResaurentRole)

    local hid=data.hid;

    local hInfo=GBIns:getHeroById(tonumber(hid));
    if hInfo.skin>0 then
        hid=data.hid.."_"..hInfo.skin
    end

    
    self.hid=data.hid--角色id
    self.start=data.start--开始时间
    self.isCooker=data.isCooker--是否是厨师
    self.idx=data.idx--角色idx

    LuaResManager:loadHeroRoomRes(hid , function ( _prefab )
        local _go = newObject(_prefab)
        self.gameObject = _go
        self.transform = _go.transform
        self.parentTransform = parentTransform
        _go.transform:SetParent(parentTransform)
        _go.transform.localPosition = Vector3(0,-1.72,0)
        _go.transform.localScale =Vector3(0.8,0.8,1)




        local spine_go = Util.FindChild(_go.transform, "Spine")
        self.spin_anim = spine_go:GetComponent("SkeletonAnimation")
        self.spine_go = spine_go

        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        
    end)

    --ui摄像机
    self.UICam=uiCam;
    self.BGCam=bgCam


    --表情气泡
    local _go3 = newObject(emoj)
    _go3:SetActive(false);
    self.go_emoj = _go3
    _go3.transform:SetParent(emoj.transform.parent)
    _go3.transform.localPosition = Vector3(0,-1.72,0)
    _go3.transform.localScale =Vector3(1,1,1)
    self.emoj=self.go_emoj.transform:Find("eicon"):GetComponent("Image");



    if self.isCooker then
        self:ToCook(self.idx);
    else
        self:ToWalk();
    end

    self:SyncPos( );


    self.state = "idle"
    self.tw_move=nil;



    return self
end



function ResaurentRole:ToCook(idx)
    self.isCooker=true;
    self.idx=idx
    self.spin_anim:GetComponent("Renderer").sortingOrder=0;
    
    if self.tw_move~= nil then
        self.tw_move:Kill();
        self.tw_move=nil;
    end

    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end

    if idx==1 then
        self.transform.localPosition = Vector3( -3.32,0,0)
    elseif idx==2 then
        self.transform.localPosition = Vector3( -1.9,0,0)
    elseif idx==3 then
        self.transform.localPosition = Vector3( -0.55,0,0)
    elseif idx==4 then
        self.transform.localPosition = Vector3( 0.58,0,0)
    end

    self:SetDir(1)
    self.spin_anim.state:SetAnimation(0,"idle", true)
    self:SyncPos( );
end


function ResaurentRole:ToWalk()
    self.isCooker=false;
    self.idx=1000
    self.spin_anim:GetComponent("Renderer").sortingOrder=2;

    local x=math.random(-58,58)/10;
    local y=math.random(-20,-17)/10;
    self.transform.localPosition = Vector3( x,y,y*0.001)
    self:SyncPos( );

    self:SetDir(math.random(0,2))
    self:readyToMove( );
end



function ResaurentRole:SyncPos( )
    local pos = self.transform.position + Vector3(0,1.5,0)
    local pos1 = self.BGCam:WorldToScreenPoint(pos)
    local pos2 = self.UICam:ScreenToWorldPoint(pos1)
    pos2.z = 0.5
    self.go_emoj.transform.position = pos2

end


function ResaurentRole:moveToPos(topos, onend)


    local spd = 5
    local unitCfg = UnitConfig.instance():getCfgWithId(self.hid)
    if unitCfg ~= nil then
        spd = unitCfg.mov_spd/100
    end

    self:SetDir(topos.x>self.transform.localPosition.x)

    self.spin_anim.state:SetAnimation(0,"walk",true);
    self.gameObject.transform:DOKill()
    self.tw_move=self.gameObject.transform:DOLocalMove(Vector3(topos.x, topos.y, topos.y*0.001), spd):SetSpeedBased(true):SetEase(Ease.Linear):OnUpdate(handler(self,self.SyncPos)):OnComplete(
        funcToTweenAction(
            function()
                self:backToIdle();
                if onend ~= nil then 
                    onend()
                end
                --SeManager.Instance:StopLoopSe("run");
            end
        )
    )
end

function ResaurentRole:SetDir(dir)
    if dir == 1 or dir == true then
        self.spine_go.transform.localEulerAngles = Vector3(0, 0, 0)
    else
        self.spine_go.transform.localEulerAngles = Vector3(0, 180, 0)
    end
end


function ResaurentRole:readyToMove( )

    
    
    local waitTime=math.random(50,130)/10;
    local x=math.random(-58,58)/10;
    local y=math.random(-20,-17)/10;
    local topos=Vector3(x,y,1)
    --logError(waitTime);

    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
    self.coroutine=coroutine.start(
        function()
            -- body
            coroutine.wait(waitTime)
            self:moveToPos(topos, nil)
        end
    )

end

function ResaurentRole:backToIdle( )
    self.spin_anim.state:SetAnimation(0,"idle", true)
    if not self.isCooker then
        self:readyToMove();
    end
end


function ResaurentRole:OnClick( )

    if self.tw_move~= nil then
        self.tw_move:Kill();
        self.tw_move=nil;
    end

    local click_anim = "click";

    local te = self.spin_anim.state:SetAnimation(0, click_anim, false)

    LuaResManager:PlayVoice(self.hid.."_yes");



    te:ClearComplete()

    te.Complete =
        te.Complete +
        Util.ToSpineEntryDelegate(
            function(_te)
                -- body
                self:backToIdle()
                te:ClearComplete()
            end
        )


    if not self.go_emoj.activeSelf then
        self:StopAnim();
        self.go_emoj:SetActive(true);
        math.randomseed(os.time());
        local eid=math.random(8);
        self.emoj.sprite=DD.SkillAtlas:get_Item("emoji_0"..eid);

        --一段时间后关闭
        if self.co2~= nil then
            coroutine.stop(self.co2)
            self.co2=nil;
        end
        self.cor2=coroutine.start(
            function()
                coroutine.wait(2);
                if self.go_emoj then
                    self.go_emoj:SetActive(false);  
                end
            end
        )
    end
end

function ResaurentRole:StopAnim()

    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2=nil;
    end
end


function ResaurentRole:onDestroy( )
    destroy(self.go_emoj)

    self:StopAnim();
    if self.tw_move~= nil then
        self.tw_move:Kill();
        self.tw_move=nil;
    end
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
end


return ResaurentRole