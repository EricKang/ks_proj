local CutInManager = {}
local LuaResManager = require("Utils.LuaResManager");
CutInManager.__index = CutInManager

function CutInManager:New(tr)
    local self = {};
    setmetatable(self, CutInManager);

    self.gameObject=tr.gameObject;
    self.transform=tr;


    self.img=self.transform:Find("img"):GetComponent("Image");
    self.rect_img=self.transform:Find("img"):GetComponent("RectTransform");
    self.tw=nil;

    self:Hide();

    return self;    --返回自身
end


function CutInManager:Hide()
    self.img.gameObject:SetActive(false);
end



function CutInManager:CutIn( name , time,  mode,onfinish)
    return runSpriteSequence(function()
        if self.tw ~= nil then
            self.tw:Kill();
        end



        self.img.gameObject:SetActive(true);
        awaitSprite(self.img, "storycutin_"..name,name,"StoryCutIn");

        local tt = time / 1000.0;

        --AVGManager.Instance.CanNext = false;

        if (mode == 0) then

            self.img.color =  Color(1, 1, 1, 1);
            self.rect_img.anchoredPosition = Vector2(0, 0);
            --AVGManager.Instance.CanNext = true;
            if onfinish~= nil then
                onfinish();
            end
        end
        if (mode==1) then

            self.img.color =  Color(1, 1, 1, 1);
            self.rect_img.anchoredPosition =  Vector2(1920,0);
            self.tw=self.rect_img:DOAnchorPosX(0, tt):OnComplete(funcToTweenAction(function ( )
                --AVGManager.Instance.CanNext = true;
                if onfinish~= nil then
                    onfinish();
                end
            end));

        end
        if (mode == 2) then

            self.img.color =  Color(1, 1, 1, 1);
            self.rect_img.anchoredPosition =  Vector2(-1920, 0);
            self.tw = self.rect_img:DOAnchorPosX(0, tt):OnComplete(funcToTweenAction(function ( )
                --AVGManager.Instance.CanNext = true;
                if onfinish~= nil then
                    onfinish();
                end
            end));
        end
        if (mode == 3) then

            self.rect_img.anchoredPosition =  Vector2(0, 0);
            self.img.color= Color(1,1,1,0);
            self.tw = self.img:DOFade(1, tt):OnComplete(funcToTweenAction(function ( )
                --AVGManager.Instance.CanNext = true;
                if onfinish~= nil then
                    onfinish();
                end
            end));
        end
    end)
end

function CutInManager:CutOut( time,mode,  onfinish)
    if self.tw ~= nil then
        self.tw:Kill();
    end

    local tt = time / 1000.0;

    --AVGManager.Instance.CanNext = false;

    if (mode == 0) then

        self:Hide();
        --AVGManager.Instance.CanNext = true;
        if onfinish~= nil then
            onfinish();
        end
    end
    if (mode==1) then
        self.tw=self.rect_img:DOAnchorPosX(1920, tt):OnComplete(funcToTweenAction(function ( )
            self:Hide();
            --AVGManager.Instance.CanNext = true;
            if onfinish~= nil then
                onfinish();
            end
        end));

    end
    if (mode == 2) then
        self.tw = self.rect_img:DOAnchorPosX(-1920, tt):OnComplete(funcToTweenAction(function ( )
            self:Hide();
            --AVGManager.Instance.CanNext = true;
            if onfinish~= nil then
                onfinish();
            end
        end));
    end
    if (mode == 3) then
        self.tw = self.img:DOFade(0, tt):OnComplete(funcToTweenAction(function ( )
            self:Hide();
            --AVGManager.Instance.CanNext = true;
            if onfinish~= nil then
                onfinish();
            end
        end));
    end
end

function CutInManager:CutMov( time,pos,  onfinish)
    --AVGManager.Instance.CanNext = false;

    if self.tw ~= nil then
        self.tw:Kill();
    end
    local tt = time / 1000.0;

    local tempP = string.split(pos, '_');
    local aim_pos = Vector3(tonumber(tempP[1]), -tonumber(tempP[2]), 0);
    self.tw = self.rect_img:DOAnchorPos(aim_pos, tt):OnComplete(funcToTweenAction(function ( )
        --AVGManager.Instance.CanNext = true;
        if onfinish~= nil then
            onfinish();
        end
    end));
end



return CutInManager;