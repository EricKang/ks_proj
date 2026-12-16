local DamageView = {}
--这句是重定义元表的索引，就是说有了这句，这个才是一个类。
DamageView.__index = DamageView

local ObjectPool = import("...Utils.ObjectPool")
local GameManager = import ".....Common.GameManager"

--构造体，构造体的名字是随便起的，习惯性改为New()
function DamageView:New(transform)
    local self = {} --初始化self，如果没有这句，那么类所建立的对象改变，其他对象都会改变
    setmetatable(self, DamageView) --将self的元表设定为Class

    self.transform = transform
    local typeImgPf = transform:Find("TypeImg")
    local valueTxtPf = transform:Find("ValueTxt")
    local typeMissPf = transform:Find("TypeMiss")
    local damageUp = transform:Find("damageUp")
    local damageDown = transform:Find("damageDown")

    self.typeMissPool = ObjectPool:New(typeMissPf.gameObject, 8, transform)
    self.valueTxtPool = ObjectPool:New(valueTxtPf.gameObject, 16, transform)
    self.typeImgPool = ObjectPool:New(typeImgPf.gameObject, 8, transform)
    self.damageUpPool = ObjectPool:New(damageUp.gameObject, 8, transform)
    self.damageDownPool = ObjectPool:New(damageDown.gameObject, 8, transform)

    local dp = transform.gameObject:GetComponent("DamagePop")
    self.tfList = dp.tfList
    --print("-------------------DamageView init success!!!!!!!!!!!!!!!!!!!!!!!")

    return self --返回自身
end

--unit:show damage 的单位
--dtype: 伤害类型： 暴击，普通，miss，治疗
--val：伤害值
--iswuli:是否物理伤害
--属性
function DamageView:Show(unit, dtype, val, isWuli, rest_type)
    -- 是否是miss
    if unit == nil then
        return
    end

    -- if ele == nil then
    --     ele = 0
    -- end

    -- local bhLogic = unit.bhlogic
    -- local eleRelation = bhLogic:getElementRelationByElement(ele)
    local eleRelation = rest_type or 0

    local u_t = unit.gameObject.transform
    if dtype == "Miss" then
        local tm_g = self.typeMissPool:Get()
        local tm = tm_g:GetComponent("Image")
        tm.color = Color(1, 1, 1, 1)

        local p3 = u_t.position
        p3.x = p3.x + math.random(-1, 0)
        p3.y = p3.y + math.random(1, 2)

        local big2 = 0.8
        local t = tm.transform

        local seq = DG.Tweening.DOTween.Sequence()
        seq:Append(t:DOScale(Vector3(big2, big2, 1), 0.1)):Append(t:DOMove(p3, 0.2)):SetEase(Ease.OutBounce):AppendInterval(
            1.5
        ):Append(t:DOScale(Vector3.zero, 0.1)):Append(tm:DOFade(0, 0.1)):OnComplete(
            funcToTweenAction(
                function()
                    self.typeMissPool:Put(tm_g)
                end
            )
        )
        seq:Play()
    end
    if val == 0 or val == nil then
        return
    end

    local tobj = self.valueTxtPool:Get()
    local txt = tobj:GetComponent("Text")
    txt.text = tostring(val)

    local delay = 0

    local big = 0.5
    txt.color = Color(1, 1, 1, 1)
    -- 不同的dtype做处理
    if dtype == "Crit" then
        -- crit camera
        local battleScene = GameManager.instance():getInstanceByKey("BattleScene")
        battleScene:CritCamera()

        txt.font = self.tfList[3];
        delay = 0.2
        big = 0.7
    elseif dtype == "Heal" then
        txt.font = self.tfList[2];
    elseif (dtype == "Hit" or dtype == "Thorns") then
        if (isWuli) then
            txt.font = self.tfList[0];
        else
            txt.font = self.tfList[1];
        end
    end

    local eleGo = nil
    local elePool = nil
    if dtype == "Crit" or dtype == "Hit" or dtype == "Thorns" then
        if eleRelation == 1 then
            eleGo = self.damageUpPool:Get()
            elePool = self.damageUpPool
            delay = 0.1
            big = 0.6
        elseif eleRelation == 2 then
            eleGo = self.damageDownPool:Get()
            elePool = self.damageDownPool
            big = 0.5
        end
    end

    local t = txt.transform
    t:SetAsLastSibling()

    t.position = unit.gameObject.transform.position
    t.transform.localScale = Vector3(0.1, 0.1, 1)

    local p2 = unit.gameObject.transform.position
    p2.x = p2.x + math.random(-1, 0)
    p2.y = p2.y + math.random(1, 2)

    local seq = DG.Tweening.DOTween.Sequence()
    seq:Append(t:DOScale(Vector3(big, big, 1), 0.1)):Append(t:DOMove(p2, 0.2):SetEase(Ease.OutBounce)):AppendInterval(
        1.5
    ):Append(t:DOScale(Vector3.zero, 0.1)):Append(
        txt:DOFade(0, 0.1):SetDelay(delay):OnComplete(
            funcToTweenAction(
                function()
                    self.valueTxtPool:Put(tobj)
                end
            )
        )
    )

    seq:Play()

    if dtype == "Crit" then
        local tc_g = self.typeImgPool:Get()
        local tc = tc_g:GetComponent("Image")
        tc.color = Color(1, 1, 1, 1)

        local p3 = u_t.position
        p3.x = p3.x + math.random(-1, 0)
        p3.y = p3.y + math.random(1, 2)

        local big2 = 0.8
        local t2 = tc.transform

        local seq2 = DG.Tweening.DOTween.Sequence()
        seq2:Append(t2:DOScale(Vector3(big2, big2, 1), 0.1)):Append(t2:DOMove(p3, 0.2)):SetEase(Ease.OutBounce):AppendInterval(
            1.5
        ):Append(t2:DOScale(Vector3.zero, 0.1)):Append(tc:DOFade(0, 0.1)):OnComplete(
            funcToTweenAction(
                function()
                    self.typeImgPool:Put(tc_g)
                end
            )
        )
        seq2:Play()
    end

    if eleGo ~= nil then
        local seq3 = DG.Tweening.DOTween.Sequence()
        local p4 = u_t.position
        local t = eleGo.transform
        t.position = unit.gameObject.transform.position
        t.transform.localScale = Vector3(0.1, 0.1, 1)
        p4.x = p2.x - 1
        p4.y = p2.y
        
        seq3:Append(t:DOScale(Vector3(big, big, 1), 0.1)):Append(t:DOMove(p4, 0.2):SetEase(Ease.OutBounce)):AppendInterval(
            1.5
        ):Append(t:DOScale(Vector3.zero, 0.1)):Append(
            txt:DOFade(0, 0.1):SetDelay(delay):OnComplete(
                funcToTweenAction(
                    function()
                        elePool:Put(eleGo)
                    end
                )
            )
        )

        seq3:Play()
    end
end

function DamageView:RecyleAll()
    self.valueTxtPool:Clear()
    self.typeImgPool:Clear()
    self.typeMissPool:Clear()
    self.damageUpPool:Clear()
    self.damageDownPool:Clear()
end

return DamageView

--endregion
