--Author : Administrator
--Date   : 2014/11/25

--声明，这里声明了类名还有属性，并且给出了属性的初始值。
local User = {
	id=0,
	token = "",
	ItemList = {};
	tiliInfo = nil,
}

--这句是重定义元表的索引，就是说有了这句，这个才是一个类。
User.__index = User

local NetMgr = require("Utils.NetMgr");
local GameConfig = require("Common.GameConfig");
local json = require "cjson"
local Item = require ("Entity.Item");
--local UserTiliInfo = require(".UserTiliInfo");
local print_r = require "3rd/sproto/print_r"
local WebSocket = require("Utils.WebSocket")

function User.Me()
	
	if User._instance == nil then
		User._instance = User:New() --新注册用户
	end

	return User._instance;

end

function User:New() 
    local self = {}; 
    setmetatable(self, User); 


    return self;
end


function User:initLoginInfo(resp)


	--CommonResp
	-- local commonresp = user_pb.CommonResp();
	-- LuaHelper.OnCallLuaFunc(resp.Data, function ( data )
	-- 	-- body
	-- 	print("#data:"..#data );
	-- 	commonresp:ParseFromString(data);
	-- end);
	-- -- commonresp:ParseFromString(resp.DataAsText);
	
	-- print_r(commonresp);
	-- print( "commonresp.Token:"..commonresp.Token.Token );

	--[[
	local str_json = MessagePack.MessagePackSerializer.ToJson(resp.Data);

	print("str_json:"..str_json);
	--Util.CreateOrOPenFileStr("C:/KSClient/Client/Assets/StreamingAssets/","login.txt",str_json);
	local jobj = json.decode(str_json);
	print("tttoken:"..jobj["0"]["0"]);

	self.token = jobj["0"]["0"];
	self.id = "2211";
	NetMgr.token = self.token;
	NetMgr.id = self.id;

	local jobj_items = jobj["A"];
	self.ItemList = {}
	for k,iv in pairs(jobj_items) do
		local it = Item:New(iv);
		self.ItemList["item_"..it.ItemID] = it;
	end
	]]
	--[[
public class Item : IPack
	{
		public ushort ItemID { get; set; }
		public int Count { get; set; }
		public ushort Var { get; set; }
		public bool Unpack(MPack mp)
		{
			if (mp.ValueType != MPackType.Map) return false;
			ItemID = mp["1"].To<ushort>();
			Count = mp["2"].To<int>();
			Var = mp["3"].To<ushort>();
			return true;
		}
		public MPack Pack()
		{
			var mp = new MPackMap();
			mp["1"] = MPack.From(ItemID);
			mp["2"] = MPack.From(Count);
			mp["3"] = MPack.From(Var);
			return mp;
		}
	}]]

	local data = json.decode(resp.DataAsText)
	self.token = data.token
	self.id = data.id
	NetMgr.id = data.id
	NetMgr.token = data.token
end

function User:getItemWithId(_id)
	-- body
	return self.ItemList["item_".._id];
end

function User:login(account , _pwd , onsuccess , onfaild)
	
	NetMgr:CommonReq( GameConfig.OP.Login ,{id=account,pwd=_pwd,type=2  } , function (resp)
		self:initLoginInfo(resp);
		WebSocket.Instance():login(self.id, self.token);
		onsuccess();
	end,function ( resp )
		onfaild(resp);
	end);
end
  
function User:UseItemReq(UnitID ,itemid , count  , onsuccess , onfaild)

	local item_entity = self:getItemWithId(itemid);
	
	if UnitID ~= nil then
		item_entity.Var = UnitID;
	end

	local mp = CreateLuaMPack();
	local ma = CreatePackArray(); 
	local mp_item = CreateLuaMPack();

	mp_item:AdduShort("0",itemid);
	mp_item:AddInt("1",count);
	mp_item:AddLong("2",item_entity.Var);

	ma:Add( mp_item );
	mp:AddMPackArray("0",ma);


    NetMgr:CommonReq( GameConfig.OP.ProcessItem ,nil , function (resp)
    	item_entity:DelItem(count);
		onsuccess();
	end,function ( resp )
		onfaild(resp);  
	end,mp:GetEncodeToBytes());
end


return User;

--endregion
