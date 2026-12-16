local TeamLvupAnimLayer = {}
TeamLvupAnimLayer.__index = TeamLvupAnimLayer
local LuaResManager = require("Utils.LuaResManager")

local PortraitConfig = require "Config.PortraitConfig"

function TeamLvupAnimLayer:New(parentTransform, data, onend)
    local self = {}
    setmetatable(self, TeamLvupAnimLayer)

    LuaResManager:loadRes(
        "TeamLvupAnim",
        "TeamLvupAnim",
        function(_prefab)
            -- body

            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform

            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            --copyBlackBorder(self.transform);
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local backbtn = self.transform:Find("white"):GetComponent("JButton")
            if self.coroutine~= nil then
                coroutine.stop(self.coroutine)
                self.coroutine=nil;
            end
            self.continue =coroutine.start(function()
                coroutine.wait(1)
                backbtn:SetOnClickLuaCallback(handler(self, self.onBackClick))
            end, self.transform)

            local bg = self.transform:Find("bg")

            self.go_tr = bg:Find("content/List/Mask/GetList")
            self.go_item = bg:Find("content/List/Mask/GetList/ItemGet").gameObject
            self.go_item:SetActive(false)

            self.lv1 = bg:Find("lvupInfo/info1/num1"):GetComponent("Text")
            self.lv2 = bg:Find("lvupInfo/info1/num2"):GetComponent("Text")

            self.lvmax1 = bg:Find("lvupInfo/info2/num1"):GetComponent("Text")
            self.lvmax2 = bg:Find("lvupInfo/info2/num2"):GetComponent("Text")

            self.tili1 = bg:Find("lvupInfo/info3/num1"):GetComponent("Text")
            self.tili2 = bg:Find("lvupInfo/info3/num2"):GetComponent("Text")

            self.tilimax1 = bg:Find("lvupInfo/info4/num1"):GetComponent("Text")
            self.tilimax2 = bg:Find("lvupInfo/info4/num2"):GetComponent("Text")

            --头像头像框
            self.HandblankIcon = bg:Find("Head/blank"):GetComponent("Image")
            self.HandIcon = bg:Find("Head/handicon"):GetComponent("Image")

            self:showInfo(data)
        end
    )

    self.onend = onend
    --self:show(false);

            --返回键注册
            DD:AddBackBtn(function (  )
                self:onBackClick()
            end);

    return self
end

function TeamLvupAnimLayer:showInfo(data)
    SeManager.Instance:PlaySe("lvup");
    --获取当前头像框
    self.HandBlankID = GBIns.fhead
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandBlankID)
    self.HandblankIcon.sprite = DD.HeroAtlas[questJo.icon]
    self.HandblankIcon:SetNativeSize()
    --获取当前头像
    self.HandID = GBIns.head
    local questJo = PortraitConfig.instance():getCfgWithId(self.HandID)
    self.HandIcon.sprite = DD.HeroAtlas[questJo.icon]

    self.lv = data.lv
    self.oldlv = data.oldlv

    --升级信息

    --当前等级
    self.lv1.text = self.oldlv
    self.lv2.text = self.lv

    --角色等级上线
    self.lvmax1.text = self.oldlv
    self.lvmax2.text = self.lv

    --体力增加
    self.tili1.text=  data.physic_old --GBIns:getPhysic()-GBIns:getMaxPhysic();
    self.tili2.text= data.physic -- GBIns:getPhysic();

    --体力上限
    self.tilimax1.text = GBIns:getMaxPhysicLv(self.oldlv)
    self.tilimax2.text = GBIns:getMaxPhysicLv(self.lv)

    --解锁信息
    local newfunc = {
        
    }

    local dic = {
        team3 = 10696,
        quest = 10697,
        roleLvUp = 10677,
        roleStarUp = 10678,
        base = 10679,
        friend = 10680,
        team4 = 10681,
        novice = 10682,
        dressLvUp = 10683,
        dressEnhance = 10684,
        talent = 10685,
        dressAtr = 10687,
        dressAffix = 10688,
        lvupQuest = 10689,
        dailyAct = 10691,
        infinity = 10907,
        tower = 10695
    }

    for k,v in pairs(dic) do
        if self.lv == SYSLOCK[k] then
            table.insert(newfunc, GetUITransTex(v))
        end
    end


    
    for i = 1, #newfunc do
        local _go = newObject(self.go_item)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_tr)
        _go.transform.localScale = Vector3(1, 1, 1)
        _go.transform.localPosition = Vector3(0, 0, 0)
        local tex = _go.transform:Find("info"):GetComponent("Text")
        tex.text = newfunc[i]
    end

    enableUICameraBlur(true)
end

function TeamLvupAnimLayer:onBackClick()

    DD:DelOneBackBtn()
    enableUICameraBlur(false)
    
    --print( 'onBackClick' );
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine=nil;
    end
    destroy(self.gameObject)

    if self.onend ~= nil then
        self.onend()
    end
end

return TeamLvupAnimLayer
