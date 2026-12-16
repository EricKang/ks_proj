local NetMgr = {
	
	id = nil,
	token = nil,
	API_QUEUE = {}

}
local GameConfig = require("Common.GameConfig");
NetMgr.__index = NetMgr;
local json = require "cjson"
local print_r = require "3rd/sproto/print_r"
local MessagePack = require 'Common.MessagePack'
NetMgr.retry_times = 1

function NetMgr:CommonReq(op , header,onsuccess,onfaild , body )

    --string _url ,  LuaTable _posts  , LuaTable headers ,  LuaFunction _luafunc , byte[] body = null
	--coroutine.start(function ( )
            
		if header == nil then
			header = {}
		end
		if NetMgr.id ~= nil then
			header.id = NetMgr.id
		end
		if NetMgr.token ~= nil then
			header.token = NetMgr.token
		end
		header.op = tostring(op)
		-- header.lua = tostring(1)

		header.ts = os.time()

        for k,v in pairs(header) do
        	header[k] = tostring(v);
        end 
        LG.GB.LockUINum = LG.GB.LockUINum + 1;
        Util.CreateHttpDelegate(GameConfig.common_url,nil,header,function ( req,resp ) 
			LG.GB.LockUINum = LG.GB.LockUINum - 1;
            if resp == nil then 
                --print("resp is null");
                onfaild(resp)
                return
            end

        	if resp.StatusCode == 200 then
               --print("resp is onsuccess");
        		onsuccess(resp)
        	else
			   --print("resp is onfaild");
			    LG.GB.HandleCommonResp(req,resp)
        		onfaild(resp)
        	end
        	 
        end,body); 

end


function NetMgr:LockUI(  )
	-- body
	LOADING_NUM = LOADING_NUM + 1
	LG.GB.LockUINum = LG.GB.LockUINum + 1;
end
function NetMgr:UnLockUI(  )
	-- body
	LOADING_NUM = LOADING_NUM - 1
	LG.GB.LockUINum = LG.GB.LockUINum - 1;

	-- 防止ui 卡死
	if LOADING_NUM < 0 then
		LOADING_NUM = 0
	end
	-- 防止ui 卡死
	if LG.GB.LockUINum < 0 then
		LG.GB.LockUINum = 0
	end
end

function NetMgr:RequestAPI( api  , data , oncallback  )
	
	
	if data == nil then
		data = {}
	end
	local pre_succ = data.pre_succ;
	if not pre_succ then
		NetMgr:LockUI() --LG.GB.LockUINum = LG.GB.LockUINum + 1;
	end
	

	--[[]]
	table.insert( NetMgr.API_QUEUE,{ api_url = api, api_data = data , api_callback = oncallback  } );

	if #NetMgr.API_QUEUE == 1 then
		NetMgr:DoRequestAPI();
	end

end

function NetMgr:DoRequestAPI()
	
	--local queue_data = 
	
	if #NetMgr.API_QUEUE <= 0 then
		return
	end

	local queue_data = NetMgr.API_QUEUE[1];
	

	local api = queue_data.api_url;
	local data = queue_data.api_data;
	local oncallback = queue_data.api_callback;


	--  , data , oncallback
	if data == nil then
		data = {}
	end
	if NetMgr.session ~= nil then
		data.sessionid = NetMgr.session;
	end
	data.gz = 1;

	local pre_succ = data.pre_succ;


	--预处理， 不锁定ui
	--[[if not pre_succ then
		LG.GB.LockUINum = LG.GB.LockUINum + 1;
	end]]
	
	local url = GameConfig.API_ADDRESS .. "/"..api

	Util.CreateHttpDelegate(url,data,nil,function ( req,resp )
		if resp == nil then
			NetMgr.retry_times = NetMgr.retry_times + 1
			if NetMgr.retry_times >= 3 then
				if data.dont_logout == nil then
					NetMgr.retry_times = 0
					local EventDispatcher = require("Common.EventDispatcher")
					EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017);
					NetMgr.API_QUEUE = {}
					LG.GB.LockUINum = 0;
					LOADING_NUM = 0;
					PopBox:ShowPopID(30011) --网络连接错误
					SwitchToScene("LoginScene",1) --跳转到登录
					return;
				else
					if not pre_succ then
						NetMgr:UnLockUI()
					end
				end
			else--重试3次
				--NetMgr:DoRequestAPI()
				NetMgr:DelayTryagain()
				return;
			end
		else
			if not pre_succ then
				NetMgr:UnLockUI()
			end
		end

		NetMgr.retry_times = 1

		-- body
		table.remove( NetMgr.API_QUEUE , 1 );

		
		
		if #NetMgr.API_QUEUE > 0 then
			NetMgr:DoRequestAPI();
		end

		
		xpcall( function ()
            -- body
			-- 公共监听
			
            oncallback(resp);
        end, function (msg)
            -- body
            __G__TRACKBACK__(msg)
            logError(" 回调操作异常 ")
            
		end)
		
		
		
	end,nil);
end

-- 0.3 秒之后再尝试
function NetMgr:DelayTryagain()

	coroutine.start(
		function()
			-- body
			coroutine.wait(2)
			NetMgr:DoRequestAPI()
		end
	)
end

function NetMgr:CommonReqApi(api,header,onsuccess,onfaild , body)
	if header == nil then
		header = {}
	end

	for k,v in pairs(header) do
		header[k] = tostring(v);
	end
	Util.CreateHttpDelegate(GameConfig.common_url .. "/"..api,nil,header,function ( req,resp )
		-- body
		-- print("CreateHttpDelegate  call back");
		-- print( (resp.data));
		--LuaFramework.Util.CreateOrOPenFile("F:\\UnityWorkspace\\KSClient\\Client\\Assets\\StreamingAssets","test.log",resp.Data);

		if resp == nil then 
			print("resp is null");
			onfaild(resp)
			return
		end

		if resp.StatusCode == 200 then
		   print("resp is onsuccess"..resp.DataAsText);
		   local data = json.decode(resp.DataAsText)
		   if data.code == "0" then
				onsuccess(resp)
		   else
				onfaild()
		   end
		else
		   print("resp is onfaild");
			onfaild(resp)
		end
		
	end,body);
end

return NetMgr;