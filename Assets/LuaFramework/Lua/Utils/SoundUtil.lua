local SoundUtil = {
}


SoundUtil.__index = SoundUtil;

function SoundUtil.instance()
	if SoundUtil.__instance == nil then
        SoundUtil.__instance = SoundUtil:New()
    end

    return SoundUtil.__instance
end

function SoundUtil:New( )
	local self = {}
    setmetatable(self, SoundUtil)

	self.curMusicName = ""
	self.bgmCo = nil
	self.bgmStopCo = nil

	return self
end

--音效文件
function SoundUtil:PlayEffect(path , loop  )
	-- body

	local arr = self:split( path,"/" )
	local fn = arr[2];
	path = string.lower(path);
	path = string.gsub(path,"/","_");
	path = "sound_"..path
	
	soundMgr:PlayBacksoundAB(path,fn,loop,true);
end

function SoundUtil:split( str,reps )
    local resultStrList = {}
    string.gsub(str,'[^'..reps..']+',function ( w )
        table.insert(resultStrList,w)
    end)
    return resultStrList
end

function SoundUtil:playBGM(filename, fadeTime)
	if not string.IsNullOrEmpty(filename) and filename ~= self.curMusicName then
		self.curMusicName = filename;
		if self.bgmCo ~= nil then
			coroutine.stop(self.bgmCo)
			self.bgmCo =nil;
		end
		if self.bgmStopCo ~= nil then
			coroutine.stop(self.bgmStopCo)
			self.bgmStopCo = nil
		end

		if fadeTime == nil then
			fadeTime = 0.8
		end

		AudioManager.Instance:LoadBgmAc(filename)

		self.bgmCo = coroutine.start(function()
			local audioMgr = AudioManager.Instance.audioMgr
			if audioMgr and audioMgr.volume ~= 0 then
				self:fadeOutBGM(fadeTime)
			end

			if AudioManager.Instance.ac ~= nil then
				audioMgr.volume = 0
				audioMgr.clip = AudioManager.Instance.ac
				audioMgr:Play()

				if self.fadeDt ~= nil then
					self.fadeDt:Kill()
					self.fadeDt = nil
				end

				self.fadeDt = audioMgr:DOFade(AudioManager.Instance.bgmVolumeTarget, fadeTime)
			end
		end)
	end
end

function SoundUtil:fadeOutBGM(fadeTime)
	local audioMgr = AudioManager.Instance.audioMgr
	if self.fadeDt ~= nil then
		self.fadeDt:Kill()
		self.fadeDt = nil
	end
	if audioMgr and audioMgr.volume ~= 0 then
		self.fadeDt = audioMgr:DOFade(0, fadeTime)
		
		coroutine.wait(fadeTime)
	end
end

function SoundUtil:stopBGM(fadeTime)
	if self.bgmCo ~= nil then
		coroutine.stop(self.bgmCo)
		self.bgmCo =nil;
	end
	if self.bgmStopCo ~= nil then
		coroutine.stop(self.bgmStopCo)
		self.bgmStopCo = 0
	end

	if fadeTime == nil then
		fadeTime = 0
	end
	
	self.curMusicName = nil
	self.bgmStopCo = coroutine.start(
		function()
			self:fadeOutBGM(fadeTime)
			local audioMgr = AudioManager.Instance.audioMgr
			audioMgr:Stop()
		end
	)

end


function SoundUtil:doPlayBGM(filename)
	
end


return SoundUtil;