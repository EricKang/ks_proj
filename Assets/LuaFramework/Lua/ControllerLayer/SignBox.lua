local AsyncUI = require("Utils.AsyncUI")
local SignBox = {}

local QuestConfig = import("Config.QuestConfig")
local ItemDic = import("Config.ItemDic")
local TeamHeroItem = import("ControllerLayer.Team.TeamHeroItem")
local DressItem = import("ControllerLayer.DressSelect.DressItem")
--local BagItem = import("ControllerLayer.Bag.BagItem")
local EventSignItem = import (".Sign.EventSignItem");
-- local 
local LuaResManager = require("Utils.LuaResManager");
SignBox.__index = SignBox
local ActiveConfig = import("Config.ActiveConfig")
function SignBox:New(parentTransform, onFinish, isRegSign, onloadcomplete)
    local self = {}
    setmetatable(self, SignBox)
    self.parentTransform = parentTransform
    self.onFinish = onFinish
    self.isRegSign = isRegSign
    self._uiClass = SignBox
    return AsyncUI.begin(self, "ControllerLayer.SignBox", AsyncUI.pack(parentTransform, onFinish, isRegSign), onloadcomplete)
end

function SignBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/signbox/SignBox"
    }, oncomplete)
end

function SignBox:afterpreload(parentTransform, onFinish, isRegSign)



    self.isRegSign = isRegSign

    LuaResManager:loadRes(
        "signbox",
        "SignBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            --copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
        end, true, false)
    )

    local transform = self.transform


    self.banner= transform:Find("banner"):GetComponent("Image")
    self.img_banner2= transform:Find("banner2"):GetComponent("Image")
    self.tex_time = transform:Find("EventTime"):GetComponent("Text")


    self.onFinish=onFinish;
    -- self.itemRoot = 

    self.btn_confirm = transform:Find("bot/confirmBtn"):GetComponent("JButton")
    self.btn_confirm:SetOnClickLuaCallback(handler(self, self.OnConfirmClick))
    self.btn_cancel = transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.btn_cancel:SetOnClickLuaCallback(handler(self, self.OnCancelClick))

    self.btn_confirm.gameObject:SetActive(true);
    self.btn_cancel.gameObject:SetActive(false);

    self.items2 = {}
    self.go_item2 = self.transform:Find("items/BagItem").gameObject
    self.go_item2:SetActive(false)
    self.go_hero = self.transform:Find("items/TeamHeroItemPop").gameObject
    self.go_hero:SetActive(false)
    self.go_dress = self.transform:Find("items/DressItemPop").gameObject
    self.go_dress:SetActive(false)

    self.go_bg1=self.transform:Find("bg4").gameObject;
    self.go_bg2=self.transform:Find("bg4_2").gameObject;

    self:InitSignItem()
    self.gameObject:SetActive(true)


    DD.CanClickBackBtn=false;
    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:OnCancelClick()
    end, true, false));


    return self

end

function SignBox:OnConfirmClick()


    local index = GBIns.activity.even_signdays+1;
    if self.isRegSign then
        index = GBIns.activity.createrole_sign + 1
    end
    self.items2[index]:SetGet(true);
    self.items2[index]:ShowPs();
    self.btn_confirm.gameObject:SetActive(false);
    self.btn_cancel.gameObject:SetActive(false);

    self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function (  )
                if self.isRegSign then
                    GBIns:regSign( AsyncUI.action(function (  )
    
                        DD.CanClickBackBtn=true;
                        self.btn_confirm.gameObject:SetActive(false);
                        self.btn_cancel.gameObject:SetActive(true);
                
                    end, true, false) , AsyncUI.action(function (  )
                        --删除一个返回键
                        DD:DelOneBackBtn()
                        self.gameObject:SetActive(false)
                        -- logError("签到失败");
                    end, true, false) )
                else
                    GBIns:evenSign( AsyncUI.action(function (  )
    
                        DD.CanClickBackBtn=true;
                        self.btn_confirm.gameObject:SetActive(false);
                        self.btn_cancel.gameObject:SetActive(true);
                
                    end, true, false) , AsyncUI.action(function (  )
                        --删除一个返回键
                        DD:DelOneBackBtn()
                        self.gameObject:SetActive(false)
                        -- logError("签到失败");
                    end, true, false) )
                end
            end, true, false)
        )
    );

end

function SignBox:OnCancelClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self.gameObject:SetActive(false)
    self.onFinish();
end



function SignBox:InitSignItem()


    for i, v in ipairs(self.items2) do
        destroy(v.gameObject)
    end
    table.Clear(self.items2)

    local act = ActiveConfig:getEventSignCfg()
    local index = GBIns.activity.even_signdays+1
    if self.isRegSign then
        act = ActiveConfig:getCreateRoleSignCfg()
        index = GBIns.activity.createrole_sign + 1
        self.tex_time.text = ""
    else
        local d1 = timeStampToDay(ActiveConfig.evenSignCfg.startTime, ".")
        local d2 = timeStampToDay(ActiveConfig.evenSignCfg.endTime, ".")
        self.tex_time.text = GetUITransTex(10708)..": " ..d1 .. " - " .. d2
    end
    
    self.img_banner2.gameObject:SetActive(false);
    if act.panel_img~= nil then
        loadSprite(self.banner, "eventbanner_"..act.panel_img, act.panel_img, "EventBanner")

        loadEventSprite(self.img_banner2, act.panel_img.."_2", AsyncUI.action(function(image, sprite)

            self.img_banner2.gameObject:SetActive(true);
    end, true, false))
    end


    local its = act.rewards

    if #act.rewards>7 then
        self.root=self.transform:Find("items_2");
        self.go_bg1:SetActive(false)
        self.go_bg2:SetActive(true)
    else
        self.root=self.transform:Find("items");
        self.go_bg1:SetActive(true)
        self.go_bg2:SetActive(false)
    end

    for i, v in ipairs(its) do
        local itemJo = ItemDic.instance():getItemCfgWithId(v.id)

        if itemJo.type == ItemType.ItemHero then
            local go = newObject(self.go_hero)
            go.transform:SetParent(self.root)
            go.transform.localScale = Vector3(0.92, 0.92, 1)
            go:SetActive(true)
            local psi = TeamHeroItem:New(go.transform)
            psi:ShowGet(i < index)
            psi:SetGetHero(v.count)
            table.insert(self.items2, psi)
        elseif itemJo.type == ItemType.ItemDress then
            local go = newObject(self.go_dress)
            go.transform:SetParent(self.root)
            go.transform.localScale = Vector3(0.92, 0.92, 1)
            go:SetActive(true)
            local psi = DressItem:New(go, nil)
            psi:Init(0)
            psi:ShowGet(i < index)
            psi:SetGetDress(v.count)
            table.insert(self.items2, psi)
        else
            local go = newObject(self.go_item2)
            go.transform:SetParent(self.root)
            go.transform.localScale = Vector3.one
            go:SetActive(true)
            local psi = EventSignItem:SetItem(go.transform.gameObject,i,v);
            --psi:setUpItem(v, 0, false)
            psi:SetGet(i < index)

            table.insert(self.items2, psi)
        end
    end
end


AsyncUI.install(SignBox, "ControllerLayer.SignBox", 4, true)
return SignBox
