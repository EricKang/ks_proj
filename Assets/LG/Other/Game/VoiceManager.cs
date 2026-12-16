using System;
using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using LG;
using LuaFramework;
using LuaInterface;
using UnityEditor;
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
				GameObject go = GameObject.Instantiate(Resources.Load("Game/VoiceManager")) as GameObject;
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
	
	public float PlayVoice(string fileName, LuaFunction lf)
	{

		luaFunction = lf;
		if (GameConfig.VOICE_KG == 1)
        {
	        try
	        {
		        // Debug.Log("Voice Switch is OPEN");
		        //StartCoroutine(MakeVoice2(fileName));
		        MakeVoice(fileName);
			}
	        catch (Exception e)
	        {
		        Debug.Log(e.Message);
	        }


        }
		// Debug.Log("Voice Switch is Close");

		return 0;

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
		if (ac != null)
		{
			StopCoroutine("AudioPlayFinished");
			audioMgr.loop = false;
			audioMgr.clip = ac;
			audioMgr.Play();
			StartCoroutine("AudioPlayFinished");
		}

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
		return Resources.Load<AudioClip>("Voice/" + fileName);
		
	}

	private void LoadVoiceFile(string fileName, UnityAction<AudioClip> finish)
	{

#if UNITY_EDITOR

		if (AppConst.DebugMode)
		{
			string bname = "gameres_sound_voice_" + fileName + ".unity3d";
			string abname = fileName;
			finish(LoadMobileSe(bname, abname));
			return;
		}
		else
		{
			string path = "Assets/LuaFramework/AB_Datas/Sound/Voice/" + fileName + ".mp3";
			if (!File.Exists(path))
			{
				path = "Assets/LuaFramework/AB_Datas/Sound/Voice/" + fileName + ".wav";
			}
			finish(LoadWindowsSe(path));
			return;
		}
#endif

		string bname2 = "sound_voice_" + fileName + ".unity3d";
		string abname2 = fileName;
		finish(LoadMobileSe(bname2, abname2));
	}


	public AudioClip LoadWindowsSe(string path)
	{
		AudioClip prefab = null;
#if UNITY_EDITOR
		prefab = AssetDatabase.LoadAssetAtPath<AudioClip>(path);
#endif
		return prefab;
	}


	public AudioClip LoadMobileSe(string bname, string abname)
	{
		AssetBundle ret = null;

		bname = bname.ToLower();
		var path_ = string.Format("{0}{1}",
			LuaFramework.Util.DataPath,
			bname);
		if (_binCache.ContainsKey(bname))
		{
			ret = _binCache[bname];
		}
		else
		{
			if (File.Exists(path_))
			{
                /*byte[] data = File.ReadAllBytes(path_);
				ret = AssetBundle.LoadFromMemory(data);*/
                ret = AssetBundle.LoadFromFile(path_);
            }
			else
			{
				//安卓
				if (Application.platform == RuntimePlatform.Android)
				{

					string path = Application.dataPath + "!assets/" + bname;
					try
					{
						ret = AssetBundle.LoadFromFile(path);
					}
					catch (Exception e)
					{
						Debug.Log(e);
					}
				}
				//ios
				else
				{
					string path = Application.dataPath + "/Raw/" + bname;
					try
					{
						ret = AssetBundle.LoadFromFile(path);
					}
					catch (Exception e)
					{
						Debug.Log(e);
					}
				}
			}
			if (ret != null)
			{
				_binCache[bname] = ret;
			}
		}


		if (ret == null)
		{
			Debug.Log(string.Format("AB加载了错误的Se:{0}", abname));
			return null;
		}
		AudioClip ac = ret.LoadAsset<AudioClip>(abname);
		//ret.Unload(false);

		return ac;
	}

	IEnumerator MakeVoice2(string fileName)
    {
		string path="";
		//中文
	    if (LocalInfoMgr.Info.VoiceLanguage == 1)
	    {
			path = GameConfig.FilePath + "/ab/" + fileName + ".wav";
		}
	    //日文
	    if (LocalInfoMgr.Info.VoiceLanguage == 2)
	    {
		    path = GameConfig.FilePath + "/ab/jp_" + fileName + ".wav";
		}

		string url = path;


    #if UNITY_IOS
		url="file://"+url;
		WWW www = new WWW(url.Replace(" ","%20"));
        yield return www;
        if (www.error != null)
        {
            Debug.Log("Couldn't Load file");
        }
        else
        {
            audioMgr.clip = www.GetAudioClip(true, false);
            audioMgr.loop = false;
            audioMgr.Play();
        }
    #else
        url = "file:///" + url;
        WWW www = new WWW(url);
        yield return www;

        if (www.error == null)
        {
            ac = www.GetAudioClip();
            audioMgr.loop = false;
            audioMgr.clip = ac;
            audioMgr.Play();
        }
        else
        {
	        Debug.LogError(www.error);
        }
    #endif
    }


    IEnumerator LoadIosAudio(string pathname)
    {
        WWW www = new WWW(Path.Combine("file://", pathname));
        yield return www;
        if (www.error != null)
        {
	        GB.Log("Couldn't Load file");
        }
        else
        {
            audioMgr.clip = www.GetAudioClip(true, false);
        }
    }


    //Se_player_levelup

    public void Stop()
	{
		audioMgr.Stop();
		StopCoroutine("AudioPlayFinished");
	}

    public bool IsPlayingVoice()
    {
	    //Debug.LogError(audioMgr.isPlaying);
	    return audioMgr.isPlaying;
    }

    private IEnumerator AudioPlayFinished()
    {
	    if (audioMgr.clip == null)
	    {
		    if (luaFunction != null)
		    {
			    luaFunction.Call();
		    }
		}
	    else
	    {
		    yield return new WaitForSeconds(audioMgr.clip.length + 0.05f);
		    if (luaFunction != null)
		    {
			    luaFunction.Call();
		    }
		}


    }

}
