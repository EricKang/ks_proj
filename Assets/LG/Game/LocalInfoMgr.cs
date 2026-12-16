using System;
using LitJson;
using UnityEngine;

namespace LG
{

    public class LocalInfoMgr
    {
        public const string PREF_KEY = "KS.SAVE";
        public static LocalInfo Info { get; set; }


        public static void Load()
        {
	        var now = DateTime.Now;
			if (PlayerPrefs.HasKey(PREF_KEY))
            {
                var s = PlayerPrefs.GetString(PREF_KEY);
                Info = JsonMapper.ToObject<LocalInfo>(s);


				//默认日语
	            if (Info.VoiceLanguage == 0)
	            {
		            Info.VoiceLanguage = 2;
				}

				//已有帐号
				//LoginReq();
			}
            else
            {
                //自动注册
                var info = new LocalInfo();
	            info.VoiceLanguage = 2;
				info.CurChap = 1;
                info.CurStage = 101;
                info.Token = "";
				Info = info;

            }
        }

        public static void Save()
        {
            PlayerPrefs.SetString(PREF_KEY, JsonMapper.ToJson(Info));
            PlayerPrefs.Save();
        }

      

    }
}
