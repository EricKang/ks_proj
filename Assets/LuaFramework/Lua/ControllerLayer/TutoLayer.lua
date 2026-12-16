local AsyncUI = require("Utils.AsyncUI")
local TutoLayer = {

    isInited = false
}
TutoLayer.__index = TutoLayer;
local LuaResManager = require("Utils.LuaResManager")
local TutoMgr = import(".TutoLayer.TutoMgr")
TutoBox = nil;


function TutoLayer.instance(parent)



    --TutoLayer.__instance=nil;


    --if TutoLayer.__instance == nil then
        --TutoLayer.__instance = TutoLayer:New(GameObject.Find("GB/GBCVS").transform)
        TutoLayer.__instance = TutoLayer:New(parent)
        TutoBox = TutoLayer.__instance;
    --end
    return TutoLayer.__instance
end


function TutoLayer:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, TutoLayer)
    self.parentTransform = parentTransform
    self._uiClass = TutoLayer
    return AsyncUI.begin(self, "ControllerLayer.TutoLayer", AsyncUI.pack(parentTransform), onloadcomplete)
end

function TutoLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/tuto_c/Tuto",
        "UI/tuto_handcamera/tuto_handcamera"
    }, oncomplete)
end

function TutoLayer:afterpreload(parentTransform)

    -- if self.isInited then
    --     return
    -- end
    -- self.isInited = true



    
    local pct = UnityEngine.Screen.width/UnityEngine.Screen.height
    --pct = MAX_RESOLUTION 
        --UnityEngine.Screen.width/UnityEngine.Screen.height
    if pct > MAX_RESOLUTION then
        pct = MAX_RESOLUTION
    end
    
    self.scale_size = pct/(16.0/9.0);
    if self.scale_size < 1 then
        self.scale_size = 1
    end

    self.ui_add = (self.scale_size - 1)*1280;



    LuaResManager:loadRes("tuto_c","Tuto",AsyncUI.action(function(_prefab)
        -- body
        
        local _go = newObject(_prefab);

        local mask = _go.transform:Find("mask");
        local mask_btn = _go.transform:Find("mask_btn");

        local rt = mask.gameObject:GetComponent("RectTransform");
        local v2 = rt.sizeDelta
        self.mask_orgsize = v2;
        rt.sizeDelta = Vector2(v2.x * self.scale_size * 1.1, v2.y)
        self.mask_nowsize = rt.sizeDelta;

        self.gameObject = _go;
        self.transform = _go.transform;

        _go.transform:SetParent(parentTransform);

        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3.one
        

        self.jb_mask = mask_btn.gameObject:GetComponent("JButton");
        self.jb_mask.gameObject:SetActive(false)
        --self.jb_mask:

        self.tuto_mgr = AsyncUI.new(TutoMgr, _go);
        
    end, true, false))
    
    self.ui_reset_order = {}
    self.ui_reback_order = {}
    self.ui_reset_layer = {}

    self:show(false);

    return self

end


function TutoLayer:setCurrentScene(_scenename)
    self.scene_name = _scenename
end


function TutoLayer:ShowMovie(cfg,_onend)
    self:CloseAllTuto();
    self.gameObject:SetActive(true);
    
    self.tuto_mgr:ShowMovie( tonumber(cfg.var),cfg.content,_onend)
end



function TutoLayer:ShowBox( cfg )
    self.gameObject:SetActive(true);
    local str = cfg.talkbox_pos;
    local arr = string.split(str,"|")

    self.tuto_mgr:ShowHands(cfg.hand_pos,cfg.drag,cfg.drag_mode,cfg.dragalign)
    self.tuto_mgr:ShowTalkBox(cfg.content, tonumber(arr[1]),tonumber(arr[2]),cfg.dragalign,cfg.id);

end


function TutoLayer:ShowCfg(cfg,mask_obj,camera_type)
    self:CloseAllTuto();
    self.gameObject:SetActive(true);
    if cfg.hand_pos ~= "" then
        self.tuto_mgr:ShowHands(cfg.hand_pos,cfg.drag,cfg.drag_mode,cfg.dragalign)
    end
    if isENChannel() then
        if getCurrentLan() == "Thai" then
      
          self.tuto_mgr:LanguageAdapt(cfg.id)
        end
     
    end
 

    self:showTalkWithCfg(cfg);

    if cfg.square ~= nil and cfg.square ~= "" then
        local arr = string.split(cfg.square,"|")


        local pos=Vector3(tonumber(arr[1]),tonumber(arr[2]),0);
        local scale=Vector3(tonumber(arr[3]),tonumber(arr[4]),1)
    
        self.tuto_mgr:ShowSquareBox(pos,scale,cfg.align);
        
    end

    if cfg.arrow ~= nil and cfg.arrow ~= "" then
        local arr = string.split(cfg.arrow,"|")


        local pos=Vector3(tonumber(arr[1]),tonumber(arr[2]),0);
        local roat=tonumber(arr[3])
    
        self.tuto_mgr:ShowSquareBoxPs(pos,roat,cfg.align);
        
    end

    if cfg.circle ~= nil and cfg.circle ~= "" then
        local arr = string.split(cfg.circle,"|")


        local pos=Vector3(tonumber(arr[1]),tonumber(arr[2]),0);
        local scale=Vector3(tonumber(arr[3]),tonumber(arr[4]),1)
    
        self.tuto_mgr:ShowCirclePs(pos,scale,cfg.align);
    end

    
    if cfg.CV ~= "" and cfg.CV ~= nil then
        LuaResManager:PlayVoice(cfg.CV)
    end


    if mask_obj ~= nil then
        --[[if cfg.mask ~= ""  and string.find(cfg.mask, "|") ~= nil then

            self.tuto_mgr:ShowMask( 0 ,0,0,0);
            local canvas = mask_obj:GetComponent(typeof(UnityEngine.Canvas))
            if canvas ~= nil then
                --canvas = mask_obj:GetComponent(typeof(UnityEngine.Canvas))
                
                local gr = mask_obj:AddComponent(typeof(UnityEngine.UI.GraphicRaycaster))
                table.insert(self.ui_reset_order ,  gr)

                table.insert(self.ui_reback_order,{cvs = canvas , order = canvas.sortingOrder , sorting = canvas.overrideSorting})
                
                canvas.overrideSorting = true
                canvas.sortingOrder = 180
            else
                canvas = mask_obj:AddComponent(typeof(UnityEngine.Canvas))
                local gr = mask_obj:AddComponent(typeof(UnityEngine.UI.GraphicRaycaster))
                table.insert(self.ui_reset_order ,  gr)

                canvas.overrideSorting = true
                canvas.sortingOrder = 180
                table.insert(self.ui_reset_order ,  canvas)    
            end


            if camera_type == "MainScene" then

                if self.copy_homecamera == nil then
                    
                    local hc = GameObject.Find("HomeCamera").gameObject
                    local hc_copy = newObject(hc)
                    self.copy_homecamera = hc_copy:GetComponent(typeof(UnityEngine.Camera))
                    --print("self.copy_homecamera.cullingMask:"..self.copy_homecamera.cullingMask)
                    self.copy_homecamera.cullingMask = 262144
                    self.copy_homecamera.depth = 3

                end

                table.insert(self.ui_reset_layer,{ obj = mask_obj , layer = mask_obj.layer })
                setLayer(mask_obj,18,true)

            end
        end]]
        self:highLightMaskObj(cfg,mask_obj,camera_type)


    else

        if cfg.mask ~= ""  and string.find(cfg.mask, "|") ~= nil then
            --ShowMask
            local mask = string.gsub(cfg.mask, "^%s*(.-)%s*$", "%1")
            local arr = string.split(mask,"|")
            local _x = tonumber(arr[1])
            local _width = tonumber(arr[3])/self.scale_size

            if cfg.align == nil then
                local org_posx = self.mask_orgsize.x*_x;
                local now_posx = org_posx + (self.mask_nowsize.x - self.mask_orgsize.x)/2
                _x = now_posx/self.mask_nowsize.x;
            elseif cfg.align == 1 then--右对齐
                
                local org_posx = self.mask_orgsize.x*_x;
                local now_posx = org_posx + (self.mask_nowsize.x - self.mask_orgsize.x)/2  --中心点
                now_posx = now_posx + self.ui_add/2 --右边增加像素
                _x = now_posx/self.mask_nowsize.x;


            elseif cfg.align == -1 then
                
                local org_posx = self.mask_orgsize.x*_x;
                local now_posx = org_posx + (self.mask_nowsize.x - self.mask_orgsize.x)/2  --中心点
                now_posx = now_posx - self.ui_add/2 --右边增加像素
                _x = now_posx/self.mask_nowsize.x;
            end



            self.tuto_mgr:ShowMask( _x ,tonumber(arr[2]),_width,tonumber(arr[4]));
        end

    end

end

function TutoLayer:showTalkWithCfg(cfg)

    if cfg.talkbox_pos ~= "" then
        local arr = string.split(cfg.talkbox_pos,"|")
        self.tuto_mgr:ShowTalkBox(cfg.content, tonumber(arr[1]),tonumber(arr[2]),cfg.dragalign,cfg.id);
    end
end

function TutoLayer:highLightMaskObj( cfg , mask_obj , camera_type)
    if cfg.mask ~= ""  and string.find(cfg.mask, "|") ~= nil then

        self.tuto_mgr:ShowMask( 0 ,0,0,0);
        local canvas = mask_obj:GetComponent(typeof(UnityEngine.Canvas))
        if canvas ~= nil then
            --canvas = mask_obj:GetComponent(typeof(UnityEngine.Canvas))
            
            local gr = mask_obj:AddComponent(typeof(UnityEngine.UI.GraphicRaycaster))
            table.insert(self.ui_reset_order ,  gr)

            table.insert(self.ui_reback_order,{cvs = canvas , order = canvas.sortingOrder , sorting = canvas.overrideSorting})
            
            canvas.overrideSorting = true
            canvas.sortingOrder = 180
        else
            canvas = mask_obj:AddComponent(typeof(UnityEngine.Canvas))
            local gr = mask_obj:AddComponent(typeof(UnityEngine.UI.GraphicRaycaster))
            table.insert(self.ui_reset_order ,  gr)

            canvas.overrideSorting = true
            canvas.sortingOrder = 180
            table.insert(self.ui_reset_order ,  canvas)    
        end


        if camera_type == "MainScene" then

            if self.copy_homecamera == nil then
                
                local hc = GameObject.Find("HomeCamera").gameObject
                local hc_copy = newObject(hc)
                self.copy_homecamera = hc_copy:GetComponent(typeof(UnityEngine.Camera))
                --print("self.copy_homecamera.cullingMask:"..self.copy_homecamera.cullingMask)
                self.copy_homecamera.cullingMask = 262144
                self.copy_homecamera.depth = 3

            end

            table.insert(self.ui_reset_layer,{ obj = mask_obj , layer = mask_obj.layer })
            setLayer(mask_obj,18,true)

        end
    end

end

function TutoLayer:setBlankEvent(_evt)
    self.tuto_mgr.go_talk_click:SetActive(true);--显示点击任意处

    self.jb_mask.gameObject:SetActive(true)
    self.jb_mask:SetOnClickLuaCallback(AsyncUI.action(function ()
        self.jb_mask.gameObject:SetActive(false)
        _evt()
    end, true, false) )
end

function TutoLayer:CloseAllTuto()

    for k,v in pairs(self.ui_reset_order) do
        --v.gameob
        GameObject.Destroy(v)
    end
    self.ui_reset_order = {}

    for k,v in pairs(self.ui_reback_order) do
        --{cvs = canvas , order = canvas.sortingOrder , sorting = canvas.overrideSorting}
        v.cvs.sortingOrder = v.order
        v.cvs.overrideSorting = v.sorting
    end
    self.ui_reback_order = {}
    --[[

                table.insert(self.ui_reset_layer,{ obj = mask_obj , layer = mask_obj.layer })
                setLayer(mask_obj,18,true)]]

    for k,v in pairs(self.ui_reset_layer) do
        setLayer(v.obj,v.layer,true)
    end
    self.ui_reset_layer = {}

    self.jb_mask.gameObject:SetActive(false);
    self.tuto_mgr:CloseAllTuto();
end

function TutoLayer:onOkClick( )
    --[[if self.ok_delegate ~= nil then
        local okd = self.ok_delegate;
        self.ok_delegate = nil
        self:show(false);
        okd();
    end]]
    
end

function TutoLayer:show( bool)
    self.gameObject:SetActive(bool)


end

function TutoLayer:runCfg(cfg)

end

function TutoLayer:showFinger(cfg)
    --[[self.Text.text = cfg.content
    self.btn_ok:SetActive(true);]]
end

function TutoLayer:showButton( bool)
    --self.btn_ok:SetActive(bool);
end

function TutoLayer:showGIF( cfg,onend )
    --[[
    self.btn_ok:SetActive(true);
    self.Text.text = "显示GIF"

    self.ok_delegate = onend;]]
end

function TutoLayer:showDialog(cfg,onend)
    --self.Text.text = cfg
end

function TutoLayer:THLan(cfg_id)

    
end



AsyncUI.install(TutoLayer, "ControllerLayer.TutoLayer", 2, true)
return TutoLayer