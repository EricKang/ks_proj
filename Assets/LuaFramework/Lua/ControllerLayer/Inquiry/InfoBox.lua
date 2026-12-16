local InfoBox = {}

InfoBox.__index = InfoBox

local LuaResManager = import("Utils.LuaResManager")

function InfoBox:New(go)
    local self = {}
    setmetatable(self, InfoBox)

    self.gameObject = go
    self.transform = self.gameObject.transform
    local tr = self.transform

    --返回
    tr:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:OnBackClick()
        end
    )

    self.gameObject:SetActive(false)

    self.Img = tr:Find("ImgBg/img"):GetComponent("Image")

    self.Title = tr:Find("maintitle"):GetComponent("Text")

    self.go_img = tr:Find("ImgBg").gameObject

    self.infos = {}
    for i = 0, 3 do
        local tr_i = tr:Find("content/Mask/List/GInfoItem" .. i)
        table.insert(self.infos, tr_i)
    end

    return self
end

function InfoBox:SetContent(data)
    if #data == 0 then
        return
    end
    self.gameObject:SetActive(false)


    local url = data[1].pic
    self.Title.text = data[1].sub_title 

    if url ~= nil and url ~= "" then
        self.go_img:SetActive(true)
        -- local url="https://wx2.sinaimg.cn/mw690/0067Lrddgy1g1xqrkfzjhj30go0m8b2a.jpg";
        -- url = "challenge01"
        local sp = LG.AssetMgr.LoadAbSprite("inquiry_"..url, url, "Inquiry")
        if sp then
            self.Img.sprite = sp
        end
    else
        self.go_img:SetActive(false)
    end

    for i = 1, #self.infos do
        self.infos[i].gameObject:SetActive(false)
    end

    for i = 2, #data do
        if data[i].sub_title~= nil then
            local tr = self.infos[i]
            self.infos[i].gameObject:SetActive(true)
            local sub_title = data[i].sub_title
            local content = data[i].content
            tr:Find("bg/tex"):GetComponent("Text").text = sub_title
            tr:Find("bginfo"):GetComponent("Text").text = content
        end
    end

    --[[



    self.transform:DOScaleZ(1, 0.1):OnComplete(
        funcToTweenAction(
            function()
                for i = 2, #data do
                    if data[i].sub_title~= nil then
                        local tr = self.infos[i]
                        self.infos[i].gameObject:SetActive(true)
                        local sub_title = data[i].sub_title
                        local content = data[i].content
                        tr:Find("bg/tex"):GetComponent("Text").text = sub_title
                        tr:Find("bginfo"):GetComponent("Text").text = content
                    end
                end
            end
        )
    )
    ]]



    self.gameObject:SetActive(true)

    --返回键注册
    DD:AddBackBtn(function (  )
        self:OnBackClick();
    end);
end

function InfoBox:OnBackClick()

    self.gameObject:SetActive(false)
    --删除一个返回键
    DD:DelOneBackBtn()
end

--测试协同--
function InfoBox:LoadImg(url)
    print(url)
    local www = WWW(url)
    coroutine.www(www)
    coroutine.wait(1)
    local sp = UnityEngine.Sprite.Create(www.texture, Util.GetRect(0, 0, www.texture.width, www.texture.height), Vector2.zero)
    self.Img.sprite = sp
    --www.Dispose();
end

return InfoBox
