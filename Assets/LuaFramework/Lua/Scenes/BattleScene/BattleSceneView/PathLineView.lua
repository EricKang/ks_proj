local PathLineView = {
}
PathLineView.__index = PathLineView;

local PathLineItemView = import(".PathLineItemView");

function PathLineView:New(tileManager , go,isBigMap)
	-- body
	local self = {}; 
    setmetatable(self, PathLineView); 
    self.isBigMap = isBigMap
    self.gameObject=go;


    self.tileManager = tileManager;
    self.line_items={};

    self.line_templet=self.gameObject.transform:Find("pf").gameObject;
    self.line_items = {};

    self.pathSelect=self.gameObject.transform:Find("pathSelect").gameObject;
    self.pathSelect:SetActive(false);

    if isBigMap then
        self.gameObject.layer = 0
        self.pathSelect.layer = 0
    end
    --图集
    self.lineAtlas = {};
    self.lineAtlas[1]=self.gameObject.transform:Find("line1"):GetComponent("SpriteRenderer").sprite;
    self.lineAtlas[2]=self.gameObject.transform:Find("line2"):GetComponent("SpriteRenderer").sprite;
    self.lineAtlas[3]=self.gameObject.transform:Find("line3"):GetComponent("SpriteRenderer").sprite;
    self.lineAtlas[4]=self.gameObject.transform:Find("line4"):GetComponent("SpriteRenderer").sprite;

    
    return self;
end


--获取对象池物体
function PathLineView:GetLineItem()
    --从对象池中取
    for i=1,#self.line_items do
        local line_item=self.line_items[i];
        if line_item.isShow==false then
            line_item:MakeShow(true);
            return line_item;
        end
    end
    --创建新的对象
    local _go=newObject(self.line_templet);
    local scaleNum = 1.005
    if self.isBigMap then
        _go.layer = 0
        scaleNum = 1.005 * 1.1 / 0.88
    end
    _go.transform:SetParent(self.line_templet.transform.parent);
    _go.transform.localPosition = Vector3( 0, 0, 0);
    _go.transform.localScale = Vector3( scaleNum, scaleNum, 1);
    local isP1 = self.tileManager:ImP1()
    local pli= PathLineItemView:New(_go,isP1, self.isBigMap);
    pli:MakeShow(true);
    table.insert(self.line_items , pli  );
    --self:SetEdgeSprite(ei,"m22");
    return pli;
end


function PathLineView:RecyclePathLine()
    self.pathSelect:SetActive(false);
    for i=1,#self.line_items do
        self.line_items[i]:MakeShow(false);
    end
end

function PathLineView:ShowPathLine(path)
    self:RecyclePathLine();

    --print("ShowPathLine")

    local pls={};

    if #path <2 then
        do return end
    end

    for i=1,#path do
        local pl= self:GetLineItem();
        table.insert(pls,pl);
    end

    for i=1,#path do
        local p =self.line_items[i];
        local t =self.tileManager:getTile(path[i].x,path[i].y).view;
        p.gameObject.transform.position = t.gameObject.transform.position;

        if i==1 then
            p.sr.sprite=self.lineAtlas[1];

            local _now=path[i];
            local _next=path[i+1];

            if _next.x>_now.x then
                p:SetDir(3);
            end
            if _next.x<_now.x then
                p:SetDir(2);
            end
            if _next.y>_now.y then
                p:SetDir(1);
            end
            if _next.y<_now.y then
                p:SetDir(4);
            end
        end


        if i>1 and i<#path then

            local _before=path[i-1];
            local _now=path[i];
            local _next=path[i+1];

            if _before.x==_now.x and _next.x==_now.x or _before.y==_now.y and _next.y==_now.y then
                
                p.sr.sprite=self.lineAtlas[2];

                if _next.x>_now.x then
                    p:SetDir(3);
                end
                if _next.x<_now.x then
                    p:SetDir(2);
                end                
                if _next.y>_now.y then
                    p:SetDir(1);
                end
                if _next.y<_now.y then
                    p:SetDir(4);
                end
            else
                p.sr.sprite=self.lineAtlas[3];

                if (_next.x<_now.x and _next.y==_now.y and 
                    _before.y<_now.y and _before.x==_now.x) or
                    (_before.x<_now.x and _before.y==_now.y and
                    _next.y<_now.y and _next.x==_now.x) then
                    p:SetDir(7);
                end

                if (_next.x>_now.x and _next.y==_now.y and 
                    _before.y<_now.y and _before.x==_now.x) or
                    (_before.x>_now.x and _before.y==_now.y and
                    _next.y<_now.y and _next.x==_now.x) then
                    p:SetDir(8);
                end

                if (_next.x<_now.x and _next.y==_now.y and 
                    _before.y>_now.y and _before.x==_now.x) or
                    (_before.x<_now.x and _before.y==_now.y and
                    _next.y>_now.y and _next.x==_now.x) then
                    p:SetDir(5);
                end

                if (_next.x>_now.x and _next.y==_now.y and 
                    _before.y>_now.y and _before.x==_now.x) or
                    (_before.x>_now.x and _before.y==_now.y and
                    _next.y>_now.y and _next.x==_now.x) then
                    p:SetDir(6);
                end
            end            
        end

        if i==#path then
            p.sr.sprite=self.lineAtlas[4];
            local _now=path[i];
            local _before=path[i-1];

            if _before.x>_now.x then
                p:SetDir(2);
            end
            if _before.x<_now.x then
                p:SetDir(3);
            end
            if _before.y>_now.y then
                p:SetDir(4);
            end
            if _before.y<_now.y then
                p:SetDir(1);
            end
        end



    end

    --print(#self.line_items)
    self.pathSelect:SetActive(true);
    self.pathSelect.transform.position =pls[#pls].gameObject.transform.position;


end

return PathLineView;