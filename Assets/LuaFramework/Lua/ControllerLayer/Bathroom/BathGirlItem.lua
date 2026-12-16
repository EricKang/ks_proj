local BathGirlItem = {
}

BathGirlItem.__index = BathGirlItem;


function BathGirlItem:New(go,btc)
    local self = {}; 
    setmetatable(self, BathGirlItem); 

    self.bathroom=btc;

    self.gameObject = go;
    self.transform = self.gameObject.transform;


    local tr=self.transform;


    self.selfBtn=tr:Find("Click"):GetComponent("JButton"):SetOnClickLuaCallback(function ()
        self:onSelectBtnClick()
    end);

    --self.happy=tr:Find("AddPoint").gameObject;
    --self.happy:SetActive(false);
    --self.addHappyNum=tr:Find("AddPoint/root/add"):GetComponent("Text");
    self.img=tr:Find("img"):GetComponent("Image");
    self.img.gameObject:SetActive(false);

    self.go_emoj=tr:Find("emoj").gameObject;
    self.go_emoj:SetActive(false);
    self.emoj=tr:Find("emoj/eicon"):GetComponent("Image");

    self.arrow=tr:Find("arrow").gameObject;
    self.arrow:SetActive(false);

    self.Jid=0;
    self.Index=0;

    self.continue=nil;
    self.continue2=nil;

    self.anim= self.img:GetComponent("Animator");

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    return self;
end


--设置
function BathGirlItem:SetItem(idx,jid)
    self.Jid=jid;
    self.Index=idx;
    self.img.gameObject:SetActive(false);
    self.arrow:SetActive(false);
    if self.Jid > 0 then
        local spID="ys_"..tostring(self.Jid);
        if DD.SkillAtlas:ContainsKey(spID) then
            self.img.sprite = DD.SkillAtlas:get_Item(spID);
        else
            self.img.sprite = nil;
        end
        self.img.gameObject:SetActive(true);
    else

    end
end

--打开入浴提示（蓝色箭头）
function BathGirlItem:SetArrow()
    self.arrow:SetActive(true);
end


--选中
function BathGirlItem:onSelectBtnClick()
    if self.Jid==0 then
        self.bathroom:onGirlClick(self); 
    else
        if not self.go_emoj.activeSelf then
            self:StopAnim();
            self.go_emoj:SetActive(true);
            math.randomseed(os.time());
            local eid=math.random(8);
            self.emoj.sprite=DD.SkillAtlas:get_Item("emoji_0"..eid);

            --发送好感度请求
            -- if self.bathroom.MaxHappyNum>self.bathroom.HappyNum and (eid==3 or eid==4 or eid==5 or eid==6) then
            if self.bathroom.MaxHappyNum>self.bathroom.HappyNum then
                self.bathroom.HappyNum=self.bathroom.HappyNum+1;

                GBIns:clickBath(self.bathroom.selectedBuild.id,self.Index,function(point)
                    self.bathroom:ShowHappyAnim(self.transform.position,point);
                    self.bathroom:RefeshRoom();

                    --点击次数                    int(level*0.3)+5
                    --单次点击提供好感度值  MAX(10,level)点击次数，，

                    --获得好感度的表现


                    -- print("获得好感度成功");
                end,
                function()
                    -- print("获得好感度失败");
                end);
            end

            self.anim:SetInteger("state", 1);
            if self.coroutine~= nil then
                coroutine.stop(self.coroutine)
                self.coroutine=nil;
            end
            self.continue=coroutine.start(
                function()      
                    coroutine.wait(0.3);
                    self.anim:SetInteger("state", 0);       
                end, self.transform
            )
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
                end, self.transform
            )
        end
        
    end
end


function BathGirlItem:StopAnim()
    if self.continue~=nil then
        coroutine.stop(self.continue);
        self.continue=nil;
    end

    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2=nil;
    end
end

function BathGirlItem:onDestroy( )
    if self.continue~=nil then
        coroutine.stop(self.continue);
        self.continue=nil;
    end

    if self.cor2 ~= nil then
        coroutine.stop(self.cor2)
        self.co2=nil;
    end
end


return BathGirlItem