local AttrItemSimple = {}

AttrItemSimple.__index = AttrItemSimple

function AttrItemSimple:New(go)
    local self = {}
    setmetatable(self, AttrItemSimple)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    if self.transform:Find("up") ~= nil then
        self.img_up = self.transform:Find("up"):GetComponent("Image")
        self.img_up.gameObject:SetActive(false)
    end

    if self.transform:Find("icon") ~= nil then
        self.img_icon = self.transform:Find("icon"):GetComponent("Image")
    end
    self.tex_name = self.transform:Find("t"):GetComponent("Text")
    if self.transform:Find("add") ~= nil then
        self.tex_add = self.transform:Find("add"):GetComponent("Text")
    end
    self.tex_num = self.transform:Find("num"):GetComponent("Text")

    if self.transform:Find("up/num")~=nil then
        self.tex_up = self.transform:Find("up/num"):GetComponent("Text")
        self.tex_upNum =  self.transform:Find("up/num")
    end

    if self.transform:Find("lv_up_n") ~= nil then
        self.upEffect = self.transform:Find("lv_up_n").gameObject
        self.upEffect:SetActive(false)
    end
    self.Num = 0
    self.Add = 0

    return self
end

function AttrItemSimple:SetAdd(add)
    if self.tex_add ~= nil then
        self.Add = add

        if add > 0 then
            self.tex_add.gameObject:SetActive(true)
            self.tex_add.text = add
        else
            self.tex_add.gameObject:SetActive(false)
        end
    end
end

function AttrItemSimple:SetAttr(tp, val, attrType, doTweenTime)
    if tp == "" then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)

        self:SetAdd(0)

        if tp == "atk" then
            self.tex_name.text = GetUITransTex(10008)
            -- if attrType == 2 then
            --     self.tex_name.text = GetUITransTex(10547)
            -- end
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr1"]
            end
        end
        if tp == "def1" then
            self.tex_name.text = GetUITransTex(10009)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr2"]
            end
        end
        if tp == "def2" then
            self.tex_name.text = GetUITransTex(10010)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr3"]
            end
        end
        if tp == "luk" then
            self.tex_name.text = GetUITransTex(10011)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr4"]
            end
        end
        if tp == "hp" then
            self.tex_name.text = GetUITransTex(10007)
            if self.img_icon ~= nil then
                self.img_icon.sprite = DD.Atlas["attr5"]
            end
        end

        self.Num = val
        if doTweenTime ~= nil then
            if self.dtw ~= nil then
                self.dtw:Kill()
            end

            local duration = 0.4
            --@region
            --[[
            self.tex_num.text = val
            coroutine.start(function()
                if self.upEffect then
                    self.upEffect:SetActive(false)
                    self.upEffect:SetActive(true)
                end
                self.img_up.gameObject:SetActive(true)
                self.tex_num.transform.localScale = Vector3(1.2, 1.2, 1.2)
                coroutine.wait(duration)
                self.img_up.gameObject:SetActive(false)
                self.tex_num.transform.localScale = Vector3(1, 1, 1)
                self.upEffect:SetActive(false)
            end, self.transform)
            self.dtw = self.tex_num:DOText(val, doTweenTime):OnComplete(
                funcToTweenAction(
                    function()
                        self.img_up.gameObject:SetActive(false)
                        -- self.tex_num.transform.localScale = Vector3(1, 1, 1)
                    end
                )
            )
            ]]
            --@regionend
            if self.upEffect then
                self.upEffect:SetActive(false)
                self.upEffect:SetActive(true)
            end
            self.img_up.gameObject:SetActive(true)
            self.tex_num.transform.localScale = Vector3(1.2, 1.2, 1.2)
            self.dtw = self.tex_num:DOText(val, duration):OnComplete(
                funcToTweenAction(
                    function()
                        self.img_up.gameObject:SetActive(false)
                        self.tex_num.transform.localScale = Vector3(1, 1, 1)
                    end
                )
            )
            
        else
            self.tex_num.text = val
        end
    end
end

function AttrItemSimple:SetAttrUp(tp,val)
    if tp == "" then
        self.gameObject:SetActive(false)
    else      
        self:ShowAdd(true)
        self.gameObject:SetActive(true)
        if val~=0 then
            self.tex_up.text = val
        else
            self.gameObject:SetActive(false)
        end
       
    end
end

function AttrItemSimple:ShowAdd(b)
    self.img_up.gameObject:SetActive(b)
    self.tex_upNum.gameObject:SetActive(b)
    
end


function AttrItemSimple:SetUp(num)
    if self.Num > num then
        self.img_up.gameObject:SetActive(true)
        self.img_up.sprite = DD.Atlas["attr_up"]
    end

    if self.Num < num then
        self.img_up.gameObject:SetActive(true)
        self.img_up.sprite = DD.Atlas["attr_down"]
    end

    if self.Num == num then
        self.img_up.gameObject:SetActive(false)
    end
end

function AttrItemSimple:CopyAttr(air)
    self.tex_name.text = air.tex_name.text
    if self.img_icon ~= nil then
        if air.img_icon ~= nil then
            self.img_icon.gameObject:SetActive(true)
            self.img_icon.sprite = air.img_icon.sprite
        else
            self.img_icon.gameObject:SetActive(false)
        end
    end
    self.Num = air.Num
    self.tex_num.text = air.tex_num.text
end

return AttrItemSimple
