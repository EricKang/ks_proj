local AsyncUI = require("Utils.AsyncUI")
local AITuto = {}


AITuto.__index = AITuto
local EventDispatcher = require("Common.EventDispatcher")
local LuaResManager = require("Utils.LuaResManager")


function AITuto:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, AITuto)
    self.parentTransform = parentTransform
    self._uiClass = AITuto
    return AsyncUI.begin(self, "Scenes.BattleScene.BattleSceneView.AITuto", AsyncUI.pack(parentTransform), onloadcomplete)
end

function AITuto:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/tuto_ai/AI_Tuto"
    }, oncomplete)
end

function AITuto:afterpreload(parentTransform)


    

    
    self.sq_hands = DG.Tweening.DOTween.Sequence();
    LuaResManager:loadRes(
            "tuto_ai",
            "AI_Tuto",
            AsyncUI.action(function(_prefab)
                
                local _go = newObject(_prefab);
                self.gameobject = _go;

                _go.transform:SetParent(parentTransform);

                _go.transform.localPosition = Vector3.zero
                _go.transform.localScale = Vector3.one
                _go.transform.localPosition = Vector3.one

            end, true, false)
    );

    self:initHand();

    self.gameobject:SetActive(false);
    return self

end


function AITuto:initHand()

    self.tutoHand = self.gameobject.transform:Find("TutoTalkHand");
    self.tutoHand_hand = self.tutoHand:Find("img"):GetComponent("Image");
    self.tutoHand_handPoint1 = self.tutoHand:Find("img2"):GetComponent("Image");
    self.tutoHand_handPoint2 = self.tutoHand:Find("img3"):GetComponent("Image");
    

end


function AITuto:ShowHands(hand_pos , drag )
    
    self.gameobject:SetActive(true);
    self.sq_hands:Kill();
    self.tutoHand.gameObject:SetActive(true);
    self:MakeHandEvent(hand_pos , drag)
end

function AITuto:MakeHandEvent( s,d)
    self.sq_hands:Kill();

    --self.tutoDragGo:SetActive(false);

    local sss = string.split(s,'|')
    
    local f1 = tonumber(sss[1]);
    local f2 = tonumber(sss[2]);
    local f3 = tonumber(sss[3]);
    local f4 = tonumber(sss[4]);



    local pos1 = Vector3(f1, f2, 0);
    local pos2 = Vector3(f3, f4, 0);
    --[[
    if d > 0 then
        --self.tutoDragGo:SetActive(true);

        --self.tutoDragImg.fillAmount = 0;
        --self.tutoDragImg.transform.localScale = Vector3(d/100,1,1);
        --self.tutoDragGo.transform.localPosition = pos1;
    end]]

    self.tutoHand_handPoint1.color = Color(1,1,1,0);
    self.tutoHand_handPoint2.color = Color(1,1,1,0);
    self.sq_hands =  DG.Tweening.DOTween.Sequence();
    
    local tw_hand = nil;
    tw_hand = self.tutoHand_hand:DOFade(1, 0.233);
    self.sq_hands:Append(tw_hand);

    self.tutoHand.position = pos1;
    self.tutoHand_hand.sprite = DD.Atlas["hand1"];
    self.sq_hands:AppendInterval(0.167);
    self.sq_hands:AppendCallback(funcToTweenAction(AsyncUI.action(function()
        self.tutoHand_hand.sprite = DD.Atlas["hand2"];
    end, true, false)));
    self.sq_hands:AppendInterval(0.3);
    tw_hand = self.tutoHand:DOMove(pos2, 0.4);
    self.sq_hands:Append(tw_hand);
    

    self.sq_hands:AppendInterval(0.667);
    self.sq_hands:AppendCallback(funcToTweenAction(AsyncUI.action(function()
        self.tutoHand_hand.sprite = DD.Atlas["hand1"];
    end, true, false)));
    self.sq_hands:AppendInterval(1.167);
    tw_hand = self.tutoHand_hand:DOFade(0, 0.233);
    self.sq_hands:Append(tw_hand);
    self.sq_hands:AppendInterval(0.067);
    
    self.sq_hands:SetLoops(1); 

end


AsyncUI.install(AITuto, "Scenes.BattleScene.BattleSceneView.AITuto", 2, true)
return AITuto