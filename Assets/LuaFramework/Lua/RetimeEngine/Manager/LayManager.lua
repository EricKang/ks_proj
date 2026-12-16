local LayManager = {}

LayManager.__index = LayManager
local LuaResManager = require("Utils.LuaResManager");

function LayManager:New(tr)
    local self = {};
    setmetatable(self, LayManager);
    self.afterChange=nil;

    self.gameObject=tr.gameObject;
    self.transform=tr;


    self.m_lay={};
    self.m_lay_old={};

    local go_lay=self.transform:Find("Lay").gameObject;

    local LayMaxNum=20;
    for i=1,LayMaxNum do
        local go1 = newObject(go_lay);
        go1.transform:SetParent(go_lay.transform.parent)
        --go1.transform:SetAsFirstSibling();
        go1.transform.localScale = Vector3(1,1,1);
        table.insert( self.m_lay, go1:GetComponent("Image") );

        local go2 = newObject(go_lay);
        go2.transform:SetParent(go_lay.transform.parent)
        go2.transform.localScale = Vector3(1, 1, 1);
        --go2.transform:SetAsFirstSibling();
        table.insert( self.m_lay_old, go2:GetComponent("Image") );
    end

    for i=1,# self.m_lay do
        self.m_lay[i].gameObject:SetActive(false);
        self.m_lay_old[i].gameObject:SetActive(false);
    end

    return self;    --返回自身
end

function LayManager:ChangeLayNow(name, time,index,action,size,layer)
    return runSpriteSequence(function()
        self.m_lay[index].gameObject:SetActive(true);
        self.m_lay[index]:GetComponent("Canvas").sortingOrder = layer;
        if self.m_lay[index].gameObject.name ~= name then

            if self.m_lay[index].sprite ~= nil then
                self.m_lay[index].sprite = nil;
                --Resources.UnloadUnusedAssets();
            end

            awaitSprite(self.m_lay[index], "storylay_"..name,name,"StoryLay");


            local fg_sp=string.split(name, '/');
            self.m_lay[index].gameObject.name = fg_sp[#fg_sp];
        end
        self.m_lay[index]:SetNativeSize();


        local fname = string.split(self.m_lay[index].gameObject.name, '_')[1];
        local s = size / 100.0;

        self.m_lay[index].transform.localScale = Vector3(s, s, 1);

        local acts = GetActions(action);
        local act = acts[#acts];
        self.m_lay[index].transform.localPosition =  Vector3(act.x, act.y, 0);
        self.m_lay[index]:GetComponent("CanvasGroup").alpha = act.z / 255.0;
    end)
end

function LayManager:ChangeLay(name,time,index,action,size,layer,afterChange)
    return runSpriteSequence(function()
        self.afterChange=afterChange;

        self:RaoteLayNow(index, "(0.5,0.5,0)");

        local fg_sp=string.split(name, '/');
        local newName= fg_sp[#fg_sp];

        local acts = GetActions(action);
        local act = acts[#acts];
        local fname =string.split(newName,'_')[1];

        local newPos =  Vector3(act.x, act.y , 0);

        --新老立绘的切换，老立绘淡出新立绘淡入
        if self.m_lay[index ].gameObject.activeSelf then

            self.m_lay[index]:GetComponent("Canvas").sortingOrder = layer;


            if self.m_lay[index ].gameObject.name ~= newName then

                self.m_lay_old[index]:GetComponent("Canvas").sortingOrder = layer;
                self.m_lay_old[index].transform.localPosition = self.m_lay[index].transform.localPosition;
                self.m_lay_old[index].transform.localScale = self.m_lay[index].transform.localScale;
                self.m_lay_old[index].gameObject:SetActive(true);


                if self.m_lay_old[index].sprite ~= nil then
                    self.m_lay_old[index ].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end

                awaitSprite(self.m_lay[index], "storylay_"..name,name,"StoryLay");
                self.m_lay[index].gameObject.name = newName;
                self.m_lay[index]:SetNativeSize();

                self.m_lay[index]:GetComponent("CanvasGroup").alpha = 0;
                local tt =time / 1000.0;
                self.m_lay[index]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt);



                copySprite(self.m_lay_old[index], self.m_lay[index])
                self.m_lay_old[index]:SetNativeSize();
                self.m_lay_old[index]:GetComponent("CanvasGroup").alpha = self.m_lay[index]:GetComponent("CanvasGroup").alpha;
                self.m_lay_old[index]:GetComponent("CanvasGroup"):DOFade(0, tt):OnComplete(
                    funcToTweenAction(
                        function (  )
                            self.m_lay_old[index].gameObject:SetActive(false);
                end));
            else
                self.m_lay[index]:GetComponent("CanvasGroup").alpha = act.z / 255.0;
            end
        else
        --新立绘淡入

            self.m_lay[index]:GetComponent("Canvas").sortingOrder = layer;

            --Debug.LogError("show2");
            self.m_lay[index].gameObject:SetActive(true);

            if self.m_lay[index].gameObject.name ~= name then

                if self.m_lay[index ].sprite ~=nil then

                    self.m_lay[index ].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end

                awaitSprite(self.m_lay[index ], "storylay_"..name,name,"StoryLay");
                self.m_lay[index ].gameObject.name = newName;
            end


            self.m_lay[index]:SetNativeSize();
            self.m_lay[index]:GetComponent("CanvasGroup").alpha = 0;

            local tt =time / 1000.0;
            self.m_lay[index]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt);
        end


        local s = size / 100.0;
        self.m_lay[index ].transform.localScale =  Vector3(s, s, 1);
        self.m_lay[index ].transform.localPosition = newPos;


        local ttt =time / 1000.0;
        local ttt =time / 1000.0;
        self.transform:DOScaleZ(1,0):SetDelay(ttt):OnComplete(
            funcToTweenAction(
                function()
                    --回调
                    if self.afterChange~= nil then
                        self.afterChange();
                    end
                end
            )
        )
    end)
end

function LayManager:RaoteLayNow( index,  action)
    if action~=nil and action~="" then

        local act = GetActions(action)[1];

        self:SetPivot(self.m_lay[index].transform:GetComponent("RectTransform"), Vector2(act.x, act.y));
        --旋转
        self.m_lay[index].transform.eulerAngles= Vector3(0,0, act.z);
        self:SetPivot(self.m_lay[index].transform:GetComponent("RectTransform"),  Vector2(0.5, 0.5));
    end
end

function LayManager:RoateLay( index,  time,  action,  iswait)


    if not self.m_lay[index].gameObject.activeSelf then
        do return; end
    end

    local fname= string.split(self.m_lay[index].gameObject.name, '_')[1];

    if iswait == 0 then
        --回调
        if self.afterMoveChange~= nil then
            self.afterChange();
        end
    end

    if action~=nil and action~="" then

        local act = GetActions(action)[1];

        local rt = self.m_lay[index].transform:GetComponent("RectTransform");
        self:SetPivot(rt,  Vector2(act.x, act.y));


        --旋转
        self.m_lay[index].transform:DOLocalRotate( Vector3(0,0, act.z), time / 1000.0):OnComplete(
        funcToTweenAction(
            function (  )
                if iswait == 1 then
                    --回调
                    if self.afterMoveChange~= nil then
                        self.afterChange();
                    end
                end

                self:SetPivot(rt, Vector2(0.5, 0.5));
        end));


    else
        --回调
        if self.afterMoveChange~= nil then
            self.afterChange();
        end
    end
end

function LayManager:SetPivot( rectTransform,  pivot)

    Util.SetPivot(rectTransform,  pivot);

end


function LayManager:MoveLay(index,time,action,to_size,easing,iswait,layer,afterChange)
    self.afterMoveChange=afterChange;

    if not self.m_lay[index].gameObject.activeSelf then
        do return; end
    end

    local fname= string.split(self.m_lay[index].gameObject.name, '_')[1];
    local s = to_size / 100.0;
    local aim_scale =  Vector3(s, s, 1);

    if iswait == 0 then
        --回调
        if self.afterMoveChange~= nil then
            self.afterChange();
        end
    end

    local es = Ease.Linear;
    if easing == "ease-in-out" then

        es = Ease.InOutSine;

    elseif easing == "ease-out" then

        es = Ease.OutSine;

    elseif easing == "ease-liner" then
        es = Ease.Linear;
    end

    if action~="" and action~=nil then
        local path = {};
        local acts = GetActions(action);

        --位移
        for i =1,#acts do

            local act = acts[i];
            --绝对位置
            local aim_pos = Vector3(act.x, act.y, 0);
            table.insert( path, aim_pos);
        end

        --转换table为Array
        local path2=Util.TableToArray(path);
        self.m_lay[index].transform:DOLocalPath(path2, time / 1000.0):SetEase(es);

        --明暗
        for i =1,#acts do
            local act = acts[i];
            local alpha = act.z / 255.0;
            self:TweenLayAlpha(index, alpha, time / 1000.0/ #acts * (i-1), time / 1000.0/ #acts,es);
        end

    end


    self.m_lay[index].transform:DOScale(aim_scale, time / 1000):SetEase(es):OnComplete(
        funcToTweenAction(
        function (  )
            self.m_lay[index]:GetComponent("Canvas").sortingOrder = layer;
            if iswait == 1 then
                --回调
                if self.afterMoveChange~= nil then
                    self.afterChange();
                end
            end
        end));

end

function LayManager:HideLay(index)
    if self.m_lay[index].gameObject.activeSelf then
        self.m_lay[index]:GetComponent("CanvasGroup"):DOFade(0,0.3):OnComplete(
            funcToTweenAction(
                function (  )
                    self.m_lay[index ].gameObject:SetActive(false);
            end));
    end
end

function LayManager:HideAllLay()
    for i=1,# self.m_lay do
        self:HideFg(i);
    end
end

function LayManager:HideAllLayNow()
    for i=1,# self.m_lay do
        self.m_lay[i].gameObject:SetActive(false);
    end
end

function LayManager:ShakeLay(index, time, mode)
    local t = time / 1000.0;
	--ShakeManager.Instance.ShakeObj (m_fg [index].gameObject,t,mode);
end

function LayManager:TweenLayAlpha(index, alpha, delay, time,  es)
    self.m_lay[index]:GetComponent("CanvasGroup"):DOFade(alpha, time):SetDelay(delay):SetEase(es);
end

function LayManager:ChangeEnv(env)
    local c = nil;

    if env == "d" then
        c =  Color(1,1,1);
    end

    if env == "pm" then

        c =  Color(1, 249/255, 1);
    end

    if env == "n" then

        c =  Color(184/255, 208/255, 240/255);
    end

    for i=1,#self.m_lay do
        self.m_lay[i].color = c;
        self.m_lay_old[i].color = c;
    end
end

return LayManager;