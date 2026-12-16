local FgManager = {}

FgManager.__index = FgManager
local LuaResManager = require("Utils.LuaResManager");
local RetimeFgConfig=require("Config.RetimeFgConfig");

function FgManager:New(tr)
    local self = {};
    setmetatable(self, FgManager);
    self.afterChange=nil;

    self.gameObject=tr.gameObject;
    self.transform=tr;

    self.m_fg={};
    self.m_fg_face={};
    self.m_fg_old={};
    self.m_fg_face_old={};

    local go_fg=self.transform:Find("Fg").gameObject;

    local FgMaxNum=10;
    for i=1,FgMaxNum do
        local go1 = newObject(go_fg);
        go1.transform:SetParent(go_fg.transform.parent)
        go1.transform:SetAsFirstSibling();
        go1.transform.localScale = Vector3(1,1,1);
        table.insert( self.m_fg, go1:GetComponent("Image") );
        table.insert( self.m_fg_face, go1.transform:Find("Face"):GetComponent("Image") );

        local go2 = newObject(go_fg);
        go2.transform:SetParent(go_fg.transform.parent)
        go2.transform.localScale = Vector3(1, 1, 1);
        go2.transform:SetAsFirstSibling();
        table.insert( self.m_fg_old, go2:GetComponent("Image") );
        table.insert( self.m_fg_face_old, go2.transform:Find("Face"):GetComponent("Image") );
    end

    for i=1,# self.m_fg do
        self.m_fg[i].gameObject:SetActive(false);
        self.m_fg_old[i].gameObject:SetActive(false);
    end

    return self;    --返回自身
end

function FgManager:ChangeFgNow(name, face,time,index,action,size)
    return runSpriteSequence(function()
        self.m_fg[index].gameObject:SetActive(true);

        local fname = string.split(self.m_fg[index].gameObject.name, '_')[1];
        local s = size / 100.0;

        local cfg=RetimeFgConfig.instance():getCfgWithId(fname);
        --local ypos =cfg["scale_" .. size];
        local ypos =-380;

        if self.m_fg[index].gameObject.name ~= name then

            if self.m_fg[index].sprite ~= nil then
                self.m_fg[index].sprite = nil;
                --Resources.UnloadUnusedAssets();
            end

            if self.m_fg_face[index].sprite ~= nil then
                self.m_fg_face[index].sprite = nil;
                --Resources.UnloadUnusedAssets();
            end

            if face~= "" then
                self.m_fg_face[index]:GetComponent("RectTransform").anchoredPosition =  Vector2(cfg.facex, cfg.facey);
                awaitSprite(self.m_fg_face[index], "storyhero_"..face,face,"StoryHero");
                self.m_fg_face[index].gameObject:SetActive(true);
            else
                self.m_fg_face[index].gameObject:SetActive(false);
                self.m_fg_face[index].gameObject.name = "null";
            end

            awaitSprite(self.m_fg[index], "storyhero_"..name,name,"StoryHero");

            local face_sp=string.split(face, '/');
            self.m_fg_face[index].gameObject.name = face_sp[#face_sp];
            local fg_sp=string.split(name, '/');
            self.m_fg[index].gameObject.name = fg_sp[#fg_sp];
        end
        self.m_fg[index]:SetNativeSize();
        self.m_fg_face[index]:SetNativeSize();




        self.m_fg[index].transform.localScale = Vector3(s, s, 1);

        local acts = GetActions(action);
        local act = acts[#acts];
        self.m_fg[index].transform.localPosition =  Vector3(act.x, act.y+ypos, 0);
        self.m_fg[index]:GetComponent("CanvasGroup").alpha = act.z / 255.0;
    end)
end

function FgManager:ChangeFg(name, face,time,index,action,size,afterChange)
    return runSpriteSequence(function()
        self.afterChange=afterChange;


        local fg_sp=string.split(name, '/');
        local newName= fg_sp[#fg_sp];
        local fname =string.split(newName,'_')[1];

        local cfg=RetimeFgConfig.instance():getCfgWithId(fname);
        --local ypos =cfg["scale_" .. size];
        local ypos =-380;


        if face== "" then
            self.m_fg_face[index].gameObject:SetActive(false);
            self.m_fg_face[index].gameObject.name = "null";
        else
            self.m_fg_face[index]:GetComponent("RectTransform").anchoredPosition =  Vector2(cfg.facex, cfg.facey);
            self.m_fg_face[index].gameObject:SetActive(true);
        end
        local face_sp=string.split(face, '/');
        local newface = face_sp[#face_sp];

        local acts = GetActions(action);
        local act = acts[#acts];


        local newPos =  Vector3(act.x, act.y + ypos, 0);

        --新老立绘的切换，老立绘淡出新立绘淡入
        if self.m_fg[index ].gameObject.activeSelf then

            self.m_fg_old[index].transform.localPosition = self.m_fg[index].transform.localPosition;
            self.m_fg_old[index].transform.localScale = self.m_fg[index].transform.localScale;
            self.m_fg_old[index].gameObject:SetActive(true);

            if self.m_fg[index ].gameObject.name ~= newName then
                if self.m_fg_old[index].sprite ~= nil then
                    self.m_fg_old[index ].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end
                if self.m_fg_face_old[index].sprite ~= nil then
                    self.m_fg_face_old[index].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end
            end


            copySprite(self.m_fg_old[index], self.m_fg[index])
            copySprite(self.m_fg_face_old[index], self.m_fg_face[index])
            self.m_fg_face_old[index].transform.localPosition = self.m_fg_face[index].transform.localPosition;
            self.m_fg_old[index]:SetNativeSize();
            self.m_fg_face_old[index]:SetNativeSize();
            self.m_fg_old[index]:GetComponent("CanvasGroup").alpha = self.m_fg[index]:GetComponent("CanvasGroup").alpha;

            --立绘变化
            if self.m_fg[index].gameObject.name ~= newName then

                if self.m_fg[index].sprite ~= nil then

                    self.m_fg[index].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end

                awaitSprite(self.m_fg[index], "storyhero_"..name,name,"StoryHero");
                self.m_fg[index].gameObject.name = newName;
                self.m_fg[index]:SetNativeSize();

                --改变了表情
                if newface ~= self.m_fg_face[index].gameObject.name then

                    if self.m_fg_face[index].sprite ~= nil then
                        self.m_fg_face[index].sprite = nil;
                        --Resources.UnloadUnusedAssets();
                    end

                    if face~="" then
                        awaitSprite(self.m_fg_face[index], "storyhero_"..face,face,"StoryHero");
                        self.m_fg_face[index].gameObject.name = newface;
                        self.m_fg_face[index]:SetNativeSize();
                        self.m_fg_face[index].gameObject:SetActive(true);
                    else
                        self.m_fg_face[index].gameObject:SetActive(false);
                    end

                end

                --改变坐标直接淡入
                if self.m_fg[index].transform.localPosition ~= newPos then

                    self.m_fg_old[index].gameObject:SetActive(false);

                    self.m_fg[index]:GetComponent("CanvasGroup").alpha = 0;
                    local tt = time / 1000.0;
                    self.m_fg[index]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt);

                else

                    self.m_fg[index]:GetComponent("CanvasGroup").alpha = 0;
                    local tt =time / 1000.0;
                    self.m_fg[index]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt):OnComplete(funcToTweenAction(function (  )
                        self.m_fg_old[index].gameObject:SetActive(false);
                    end));

                    self.m_fg_old[index]:GetComponent("CanvasGroup"):DOFade(0, tt / 4):SetDelay(tt / 4 * 3);
                end


            --立绘不变
            else


                --改变坐标直接淡入
                if self.m_fg[index].transform.localPosition ~= newPos then

                    --老立绘消失
                    self.m_fg_old[index].gameObject:SetActive(false);
                    --新立绘出现
                    --改变了表情
                    if newface ~= self.m_fg_face[index].gameObject.name then

                        if self.m_fg_face[index].sprite ~= nil then

                            self.m_fg_face[index].sprite = nil;
                            --Resources.UnloadUnusedAssets();
                        end

                        if face~= "" then
                            awaitSprite(self.m_fg_face[index], "storyhero_"..face,face,"StoryHero");
                            self.m_fg_face[index].gameObject.name = newface;
                            self.m_fg_face[index]:SetNativeSize();
                            self.m_fg_face[index].gameObject:SetActive(true);
                        else
                            self.m_fg_face[index].gameObject:SetActive(false);
                        end


                    end

                    self.m_fg[index]:GetComponent("CanvasGroup").alpha = 0;
                    local tt = time / 1000.0;
                    self.m_fg[index]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt);


                else

                    --改变了表情
                    if newface ~= self.m_fg_face[index].gameObject.name then

                        if self.m_fg_face[index ].sprite ~= nil then

                            self.m_fg_face[index ].sprite = nil;
                            --Resources.UnloadUnusedAssets();
                        end
                        if face~= "" then
                            awaitSprite(self.m_fg_face[index], "storyhero_"..face,face,"StoryHero");
                            self.m_fg_face[index].gameObject.name = newface;
                            self.m_fg_face[index]:SetNativeSize();
                            self.m_fg_face[index].gameObject:SetActive(true);
                        else
                            self.m_fg_face[index].gameObject:SetActive(false);
                        end


                        self.m_fg[index]:GetComponent("CanvasGroup").alpha = 0;
                        local tt = time / 1000.0;
                        self.m_fg[index ]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt):OnComplete(
                            funcToTweenAction(
                                function()
                                self.m_fg_old[index].gameObject:SetActive(false);
                        end));

                    --没改变表情
                    else
                        self.m_fg_old[index].gameObject:SetActive(false);
                    end
                end


            end




        else
        --新立绘淡入

            --Debug.LogError("show2");
            self.m_fg[index].gameObject:SetActive(true);

            if self.m_fg[index].gameObject.name ~= name then

                if self.m_fg[index ].sprite ~=nil then

                    self.m_fg[index ].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end

                if self.m_fg_face[index ].sprite ~=nil then

                    self.m_fg_face[index ].sprite = nil;
                    --Resources.UnloadUnusedAssets();
                end

                if face~= "" then
                    awaitSprite(self.m_fg_face[index ], "storyhero_"..face,face,"StoryHero");
                    self.m_fg_face[index ].gameObject.name = newface;
                    self.m_fg_face[index].gameObject:SetActive(true);
                else
                    self.m_fg_face[index].gameObject:SetActive(false);
                end
                awaitSprite(self.m_fg[index ], "storyhero_"..name,name,"StoryHero");
                self.m_fg[index ].gameObject.name = newName;
            end


            self.m_fg[index]:SetNativeSize();
            self.m_fg_face[index]:SetNativeSize();
            self.m_fg[index]:GetComponent("CanvasGroup").alpha = 0;

            local tt =time / 1000.0;
            self.m_fg[index]:GetComponent("CanvasGroup"):DOFade(act.z / 255.0, tt);
        end


        local s = size / 100.0;
        self.m_fg[index ].transform.localScale =  Vector3(s, s, 1);
        self.m_fg[index ].transform.localPosition = newPos;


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

function FgManager:MoveFg(index,time,action,to_size,easing,iswait,afterChange)
    self.afterMoveChange=afterChange;

    if not self.m_fg[index].gameObject.activeSelf then
        do return; end
    end

    local fname= string.split(self.m_fg[index].gameObject.name, '_')[1];
    local s = to_size / 100.0;
    local cfg=RetimeFgConfig.instance():getCfgWithId(fname);
    --local ypos =cfg["scale_" .. to_size];
    local ypos =-380;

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
            local aim_pos = Vector3(act.x, act.y+ ypos, 0);
            table.insert( path, aim_pos);
        end

        --转换table为Array
        local path2=Util.TableToArray(path);
        self.m_fg[index].transform:DOLocalPath(path2, time / 1000.0):SetEase(es);

        --明暗
        for i =1,#acts do
            local act = acts[i];
            local alpha = act.z;
            self:TweenFgAlpha(index, alpha, time / 1000.0/ #acts * (i-1), time / 1000.0/ #acts,es);
        end

    end


    self.m_fg[index].transform:DOScale(aim_scale, time / 1000):SetEase(es):OnComplete(
    funcToTweenAction(
        function (  )

        if iswait == 1 then
            --回调
            if self.afterMoveChange~= nil then
                self.afterChange();
            end
        end
    end));

end

function FgManager:ForceLightFg(index)
    self.m_fg[index].color=Color(1,1,1,1);
    self.m_fg_face[index].color=Color(1,1,1,1);
end

function FgManager:DarkFg(index)

    if index==-1 then
        for i=1,#self.m_fg do
            self.m_fg[i].color=Color(0.5,0.5,0.5,1);
            self.m_fg_face[i].color=Color(0.5,0.5,0.5,1);
        end
    elseif index==0 then
        for i=1,#self.m_fg do
            self.m_fg[i].color=Color(1,1,1,1);
            self.m_fg_face[i].color=Color(1,1,1,1);
        end
    else
        for i=1,#self.m_fg do
            self.m_fg[i].color=Color(0.5,0.5,0.5,1);
            self.m_fg_face[i].color=Color(0.5,0.5,0.5,1);
        end
        self.m_fg[index].color=Color(1,1,1,1);
        self.m_fg_face[index].color=Color(1,1,1,1);
    end

end

function FgManager:HideFg(index)
    if self.m_fg[index].gameObject.activeSelf then
        self.m_fg[index]:GetComponent("CanvasGroup"):DOFade(0,0.3):OnComplete(
            funcToTweenAction(
                function (  )
                self.m_fg[index ].gameObject:SetActive(false);
        end));
    end
end

function FgManager:HideAllFg()
    for i=1,# self.m_fg do
        self:HideFg(i);
    end
end

function FgManager:HideAllFgNow()
    for i=1,# self.m_fg do
        self.m_fg[i].gameObject:SetActive(false);
    end
end

function FgManager:ShakeFg(index, time, mode)
    local t = time / 1000.0;
	ShakeObj (self.m_fg [index].gameObject,t,mode);
end

function FgManager:TweenFgAlpha(index, alpha, delay, time,  es)
    self.m_fg[index]:GetComponent("CanvasGroup"):DOFade(alpha, time):SetDelay(delay):SetEase(es);
end

function FgManager:ChangeEnv(env)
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

    for i=1,#self.m_fg do
        self.m_fg[i].color = c;
        self.m_fg_old[i].color = c;
        self.m_fg_face[i].color = c;
        self.m_fg_face_old[i].color = c;
    end
end

return FgManager;