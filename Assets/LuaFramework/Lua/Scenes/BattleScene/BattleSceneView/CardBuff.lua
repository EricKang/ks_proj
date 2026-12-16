local CardBuff = {}

CardBuff.__index = CardBuff

function CardBuff:New(tr)
    local self = {}
    setmetatable(self, CardBuff)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.tex_name = tr:Find("top/buffName1"):GetComponent("Text")
    self.tex_turn = tr:Find("top/buffName2"):GetComponent("Text")
    self.tex_info = tr:Find("bg/buff"):GetComponent("Text")
    self.gameObject:SetActive(false)

    return self
end

function CardBuff:SetBuff(bjo)
    self.gameObject:SetActive(true)
    self.tex_name.text = bjo.name

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_name = self.transform:Find("top/buffName1")
            self.tr_name.transform.localPosition = Vector3(-17.4,11.6,0)
            self.tex_name.fontSize = 18
        end
    end

    if bjo.buff_show_type == "immediately" then
        --10558 增益效果(立即)
        --10562 减益效果(立即)
        local strId = 10437
        if bjo.type_tag == 1 then
            strId = 10558
        elseif bjo.type_tag == 2 then
            strId = 10562
        end
        self.tex_turn.text = GetUITransTex(strId) 
    elseif bjo.buff_show_type == "forever" then
        --10559 增益效果(永久)
        --10563 减益效果(永久)
        local strId = 10438
        if bjo.type_tag == 1 then
            strId = 10559
        elseif bjo.type_tag == 2 then
            strId = 10563
        end
        self.tex_turn.text = GetUITransTex(strId) 
    elseif bjo.buff_show_type == "round" then
        if bjo.count_ti == "NextDmgSkill" or bjo.count_ti == "NextSkill" or bjo.count_ti == "AnyNextSkill" or bjo.count_ti == "NextAtk" or bjo.count_ti == "NextTakeDmg" or bjo.count_ti == "NextPA"  then
            --10561 增益效果(%d次)
            --10565 减益效果(%d次)
            local strId = 10440
            if bjo.type_tag == 1 then
                strId = 10561
            elseif bjo.type_tag == 2 then
                strId = 10565
            end
            self.tex_turn = string.format(GetUITransTex(strId), bjo.count)
        else
            --10560 增益效果(%d回合)
            --10564 减益效果(%d回合)
            local strId = 10439
            if bjo.type_tag == 1 then
                strId = 10560
            elseif bjo.type_tag == 2 then
                strId = 10564
            end
            self.tex_turn.text = string.format(GetUITransTex(strId), bjo.count)
        end
    else
        if bjo.count_ti == "NextDmgSkill" or bjo.count_ti == "NextSkill" or bjo.count_ti == "AnyNextSkill" or bjo.count_ti == "NextAtk" or bjo.count_ti == "NextTakeDmg" or bjo.count_ti == "NextPA" then
            --10561 增益效果(%d次)
            --10565 减益效果(%d次)
            local strId = 10440
            if bjo.type_tag == 1 then
                strId = 10561
            elseif bjo.type_tag == 2 then
                strId = 10565
            end
            self.tex_turn.text = string.format(GetUITransTex(strId), bjo.count)
        end
    end

    self.tex_info.text = bjo.desc
end

function CardBuff:SetTileObj(bjo)
    self.gameObject:SetActive(true)

    self.tex_name.text = bjo.name
    if bjo.buff_show_type == "immediately" then
        self.tex_turn.text = GetUITransTex(10467) 
    elseif bjo.buff_show_type == "forever" then
        self.tex_turn.text = GetUITransTex(10465) 
    elseif bjo.buff_show_type == "round" then
        self.tex_turn.text = string.format(GetUITransTex(10468) , bjo.count / 2)
    end

    self.tex_info.text = bjo.desc
end

return CardBuff
