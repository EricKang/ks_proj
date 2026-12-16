local AsyncUI = require("Utils.AsyncUI")
local LetterBox = {
    
}

LetterBox.__index = LetterBox

local LuaResManager = require("Utils.LuaResManager")
local PopItem = import ("..PopItem.PopItem");

function LetterBox:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, LetterBox)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = LetterBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.LetterBox", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function LetterBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/LetterBox"
    }, oncomplete)
end

function LetterBox:afterpreload(parentTransform, onfinished)



    
    DD.CanClickBackBtn=false;
    LuaResManager:loadRes(
        "TwoStage",
        "LetterBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.anim= self.transform:GetComponent("Animator")

    self.title=self.transform:Find("title"):GetComponent("Text");
    self.content=self.transform:Find("content/Mask/List/mianinfo/tex"):GetComponent("Text");
    self.go_list=self.transform:Find("content").gameObject;

    --tag页面
    self.btnTag1 = self.transform:Find("tag1"):GetComponent("JButton");
    self.btnTag1:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnTagClick(1)
    end, true, false));
    self.btnTag2 = self.transform:Find("tag2"):GetComponent("JButton");
    self.btnTag2:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnTagClick(2)
    end, true, false));

    self.btnTag1.gameObject:SetActive(false);
    self.btnTag2.gameObject:SetActive(false);


    self.bg1= self.transform:Find("bg1").gameObject
    self.bg2= self.transform:Find("bg2").gameObject

    self.logo1= self.transform:Find("logo1").gameObject
    self.logo2= self.transform:Find("logo2").gameObject


    self.bg1:SetActive(true);
    self.bg2:SetActive(false);
    self.logo1:SetActive(true);
    self.logo2:SetActive(false);

    
    self.go_get1= self.transform:Find("getBtn/Get").gameObject
    self.go_get2= self.transform:Find("item/Get").gameObject
    self.go_get1:SetActive(false);
    self.go_get2:SetActive(false);

    --reward
    self.reward=PopItem:New(self.transform:Find("item"))

    --点击领取
    self.getBtn = self.transform:Find("getBtn"):GetComponent("JButton");
    self.getBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnGetMail()
    end, true, false));

    --点击关闭
    self.closeBtn = self.transform:Find("white"):GetComponent("JButton");
    self.closeBtn:SetOnClickLuaCallback(AsyncUI.action(function ()

        if not DD.CanClickBackBtn then

            DD.CanClickBackBtn=true;

            self.anim:SetInteger("state", 2)
            enableUICameraBlur(false)
            self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        
                        onfinished();
                        destroy( self.gameObject)
                    end, true, false)
                )
            )

        end


    end, true, false));

    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                enableUICameraBlur(true)
                self.anim.enabled = true
            end, true, false)
        )
    ):Play()

    self:LoadMails()

    

    return self

end

function LetterBox:OnGetMail()

    --领取邮件
    if self.letterNow.status== 2 then
        PopBox:ShowPopID(20121);
    else
        GBIns:getMailRewards(self.letterNow.id,AsyncUI.action(function (data)
            self.go_get1:SetActive(true);
            self.go_get2:SetActive(true);


            PopRewardBox:ShowPopItems(data,AsyncUI.action(function (  )
                --enableUICameraBlur(true)
            end, true, false))

            --self:LoadMails()
        end, true, false),AsyncUI.action(function (msg)
            -- PopBox:ShowPopTex(msg);
        end, true, false));
    end
end

function LetterBox:LoadMails()
    local mailNum=0;
    self.letter1=GBIns:GetSpecialMail(1);--K的信
    self.letter2=GBIns:GetSpecialMail(2);--大头的信
    if self.letter1 ~= nil and self.letter2 ~= nil then
        self.btnTag1.gameObject:SetActive(true);
        self.btnTag2.gameObject:SetActive(true);
        self:OnTagClick(1)
        return
    end
    self.btnTag1.gameObject:SetActive(false);
    self.btnTag2.gameObject:SetActive(false);
    if self.letter1 ~= nil then
        self:LaodLetter(self.letter1);
    end
    if self.letter2 ~= nil then
        self:LaodLetter(self.letter2);
    end
end

function LetterBox:LaodLetter(mail)

    self.letterNow=mail;

    self.bg1:SetActive(mail.mtype==1);
    self.bg2:SetActive(mail.mtype~=1);
    self.logo1:SetActive(mail.mtype==1);
    self.logo2:SetActive(mail.mtype~=1);

    self.title.text=mail.title;
    self.content.text=mail.content;
    self.go_list:SetActive(false)
    self.go_list:SetActive(true)

    self.go_get1:SetActive(self.letterNow.status== 2);
    self.go_get2:SetActive(self.letterNow.status== 2);

    local data = json.decode(mail.rewards)
    --物品
    if data.items~= nil then
        for k,v in pairs(data.items) do
            self.reward:SetItem(k,v);
        end
    end


    --已读邮件
    if self.letterNow.status== 0 then
        GBIns:readMail(mail.id,AsyncUI.action(function ()

        end, true, false),AsyncUI.action(function (msg)
            
        end, true, false));
    end

    --已领邮件
    if self.letterNow.status== 2 then
        self.go_get1:SetActive(true);
        self.go_get2:SetActive(true);
    else
        self.go_get1:SetActive(false);
        self.go_get2:SetActive(false);
    end

end

function LetterBox:OnTagClick(idx)
    --K的信
    if idx==1 then
        self.btnTag1.transform:Find("img1").gameObject:SetActive(true);
        self.btnTag1.transform:Find("img2").gameObject:SetActive(false);
        self.btnTag2.transform:Find("img1").gameObject:SetActive(false);
        self.btnTag2.transform:Find("img2").gameObject:SetActive(true);

        self:LaodLetter(self.letter1);
    --大头的信
    elseif idx==2 then
        self.btnTag1.transform:Find("img1").gameObject:SetActive(false);
        self.btnTag1.transform:Find("img2").gameObject:SetActive(true);
        self.btnTag2.transform:Find("img1").gameObject:SetActive(true);
        self.btnTag2.transform:Find("img2").gameObject:SetActive(false);

        self:LaodLetter(self.letter2);
    end
end


AsyncUI.install(LetterBox, "ControllerLayer.TwoStageBox.LetterBox", 3, true)
return LetterBox
