local PathLineItemView = {
}
PathLineItemView.__index = PathLineItemView;

function PathLineItemView:New(go, isP1, isBigMap)
	-- body
	local self = {}; 
    setmetatable(self, PathLineItemView); 

	self.gameObject=go;
	self.isP1 = isP1
	self.isBigMap = isBigMap
	self:MakeShow(false);
	self.sr=self.gameObject:GetComponent("SpriteRenderer");

	self.eulerAngles={};
	self.eulerAngles[1]=Vector3(0, 0, 90);
	self.eulerAngles[2]=Vector3(0, 0, 180);
	self.eulerAngles[3]=Vector3(0, 0, 0);
	self.eulerAngles[4]=Vector3(0, 0, -90);


	self.scales={};
	local snum = 1.005
	if isBigMap then
		snum = 1.005 * 1.1 / 0.88
	end

	self.scales[5]=Vector3(snum, -snum, 1);
	self.scales[6]=Vector3(-snum, -snum, 1);
	self.scales[7]=Vector3(snum, snum, 1);
	self.scales[8]=Vector3(-snum, snum, 1);

    return self;
end

function PathLineItemView:MakeShow(s)
	self.isShow=s;
	self.gameObject:SetActive(s);
end

function PathLineItemView:SetDir(dir)
	

	if dir < 5 then
		local scale_dir = 7
		local angle_dir = dir
		if not self.isP1 then
			scale_dir = 8
			if dir == 1 then
				angle_dir = 4
			elseif dir == 4 then
				angle_dir = 1
			end
		end
		self.gameObject.transform.localEulerAngles = self.eulerAngles[angle_dir];
		
		self.gameObject.transform.localScale = self.scales[scale_dir];
	else
		
		local scale_dir = dir
		local angle_dir = 3
		if not self.isP1 then
			if dir == 5 then
				scale_dir = 6
			elseif dir == 6 then
				scale_dir = 5
			elseif dir == 7 then
				scale_dir = 8
			elseif dir == 8 then
				scale_dir = 7
			end
		end
		self.gameObject.transform.localEulerAngles = self.eulerAngles[angle_dir];
		self.gameObject.transform.localScale = self.scales[scale_dir];
	end
end


return PathLineItemView;