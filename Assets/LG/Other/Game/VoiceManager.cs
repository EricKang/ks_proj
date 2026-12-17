using System;
using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using LG;
using LuaFramework;
using LuaInterface;
#if UNITY_EDITOR
using UnityEditor;
#endif
using UnityEngine.Events;

public class VoiceManager : MonoBehaviour {
	private static VoiceManager instance = null;
	
	public AudioSource audioMgr;
	
	public AudioClip ac;

	private static Dictionary<string, AssetBundle> _binCache = new Dictionary<string, AssetBundle>();     //  バイナリのキャッシュ
	private LuaFunction luaFunction;

	public static VoiceManager Instance
	{
		get
		{
			if(instance==null)
			{
				GameObject go = GameObject.Instantiate(LuaFramework.RuntimeAssets.GetCached<GameObject>("Game/VoiceManager")) as GameObject;
				instance=go.GetComponent<VoiceManager>();

			}
			return instance;
		}
	}

	void Awake()
	{
		if (instance != null && instance != this)
		{
			Destroy(this.gameObject);
		}
		else
		{
			instance = this;
		}
		
		DontDestroyOnLoad(this.gameObject);
		
	}
	
	LuaFunction addressableStarted;
    int voiceVersion;
    public void PlayVoiceAsync(string fileName,LuaFunction started,LuaFunction finished) {
        Stop();addressableStarted=started;luaFunction=finished;
        if(GameConfig.VOICE_KG==1)MakeVoice(fileName);else StartCoroutine(MissingVoice(voiceVersion));
    }
    IEnumerator MissingVoice(int request){yield return null;if(request==voiceVersion)PlayFile(null);}
    void Started(float duration){var fn=addressableStarted;addressableStarted=null;if(fn==null)return;try{if(fn.IsAlive)fn.Call(duration);}finally{fn.Dispose();}}
    void Finished(){var fn=luaFunction;luaFunction=null;if(fn==null)return;try{if(fn.IsAlive)fn.Call();}finally{fn.Dispose();}}
    void OnDestroy(){Stop();}
    public float PlayVoice(string fileName, LuaFunction lf)
	{
            PlayVoiceAsync(fileName,null,lf);return 0;
        }

	public void SetVol()
	{
		audioMgr.volume = GameConfig.ALL_vol * GameConfig.VOICE_vol;
	}

	public void MakeVoice(string fileName)
	{
		//中文
		if (LocalInfoMgr.Info.VoiceLanguage == 1)
		{
			
		}
		//日文
		if (LocalInfoMgr.Info.VoiceLanguage == 2)
		{
			fileName = "jp_" + fileName;
		}
		LoadVoiceFile(fileName, PlayFile);


	}

	public void PlayFile(AudioClip ac)
	{
            int request=voiceVersion;
            if(ac==null||GameConfig.VOICE_KG!=1){Started(0);if(request==voiceVersion)Finished();return;}
            StopCoroutine("AudioPlayFinished");audioMgr.loop=false;audioMgr.clip=ac;audioMgr.Play();
            Started(ac.length);if(request==voiceVersion)StartCoroutine("AudioPlayFinished");
        }

	private AudioClip LoadVoiceAc(string fileName) {
#if UNITY_EDITOR
		// Debug.Log("LoadVoiceAc!!!!!!!!!!!!");
		string path = "Assets/LuaFramework/AB_Datas/Sound/Voice/" + fileName + ".wav";
		return LoadWindowsSe(path);
#endif
		string bname = "sound_voice_" + fileName + ".unity3d";
		string abname = fileName;
		return LoadMobileSe(bname, abname);
	}

	private AudioClip TryLocalAcFromLocal(string fileName)
	{
		return LuaFramework.RuntimeAssets.GetCached<AudioClip>("Voice/" + fileName);
		
	}

	private void LoadVoiceFile(string fileName, UnityAction<AudioClip> finish)
	{
            string key=LuaFramework.RuntimeAudio.Path("Voice",fileName);
            string address;
            if(!LuaFramework.RuntimeAssets.TryResolve(key,out address)){StartCoroutine(MissingVoice(voiceVersion));return;}
            LuaFramework.RuntimeAssets.Load<AudioClip>(this,"voice",address,clip=>finish(clip),error=>{Debug.LogError(error);PlayFile(null);});
        }


	public AudioClip LoadWindowsSe(string path)
	{
            return LuaFramework.RuntimeResourceCache.Load<AudioClip>(path);
        }


	public AudioClip LoadMobileSe(string bname, string abname)
	{
            return LuaFramework.RuntimeAssets.GetCached<AudioClip>(LuaFramework.RuntimeLegacyResources.Key(bname,abname));
        }

	IEnumerator MakeVoice2(string fileName)
    {
            MakeVoice(fileName);yield break;
        }


    IEnumerator LoadIosAudio(string pathname)
    {
            MakeVoice(System.IO.Path.GetFileNameWithoutExtension(pathname));yield break;
        }


    //Se_player_levelup

    public void Stop()
	{
            voiceVersion++;
            if(audioMgr){audioMgr.Stop();audioMgr.clip=null;}
            StopCoroutine("AudioPlayFinished");LuaFramework.RuntimeAssets.Cancel(this,"voice");
            if(addressableStarted!=null){addressableStarted.Dispose();addressableStarted=null;}
            if(luaFunction!=null){luaFunction.Dispose();luaFunction=null;}
        }

    public bool IsPlayingVoice()
    {
	    //Debug.LogError(audioMgr.isPlaying);
	    return audioMgr.isPlaying;
    }

    private IEnumerator AudioPlayFinished()
    {
            int request=voiceVersion;
            if(audioMgr.clip!=null)yield return new WaitForSeconds(audioMgr.clip.length+0.05f);
            if(request==voiceVersion)Finished();
        }

}
