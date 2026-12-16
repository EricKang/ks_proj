using System;
using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using DG.Tweening;
using LG;
using UnityEditor;

public class AudioManager : MonoBehaviour {
	private static AudioManager instance = null;
	
	public AudioSource audioMgr;
	
	public AudioClip ac;

    private Coroutine bgm  = null;

    private string curMusicName = "";

	public float bgmVolumeTarget;
	public float CrossDuration = 1.5f;

	private static Dictionary<string, AssetBundle> _binCache = new Dictionary<string, AssetBundle>();     //  バイナリのキャッシュ

	public static AudioManager Instance
	{
		get
		{
			if(instance==null)
			{
				GameObject go = GameObject.Instantiate(Resources.Load("Game/AudioManager")) as GameObject;
				instance=go.GetComponent<AudioManager>();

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
	

	public void SetVol()
	{
		bgmVolumeTarget = GameConfig.ALL_vol * GameConfig.BGM_vol;
		audioMgr.volume = bgmVolumeTarget;
	}




	/// <summary>
	/// 加载下载文件夹下的手机端ab Bgm
	/// </summary>
	/// <param name="bname"></param>
	/// <param name="abname"></param>
	/// <returns></returns>
	public AudioClip LoadMobileBgm(string bname, string abname)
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
                /*
				byte[] data = File.ReadAllBytes(path_);
				ret = AssetBundle.LoadFromMemory(data);
                */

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
						Debug.LogError(e);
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
						Debug.LogError(e);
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
			Debug.LogError(string.Format("AB加载了错误的Bgm:{0}", abname));
			return null;
		}
		AudioClip acc = ret.LoadAsset<AudioClip>(abname);
		//ret.Unload(false);

		return acc;
	}
	/// <summary>
	/// 加载windows的Bgm
	/// </summary>
	/// <param name="path"></param>
	/// <returns></returns>
	public AudioClip LoadWindowsBgm(string path)
	{
		AudioClip prefab = null;
#if UNITY_EDITOR
		prefab = AssetDatabase.LoadAssetAtPath<AudioClip>(path);
#endif
		return prefab;
	}

	public void PlayBGM(string fileName)
	{
		if (GameConfig.BGM_KG ==0)
		{
			return;
		}

		if (!fileName.Equals(curMusicName))
		{
			if (fileName != "")
			{
                if (bgm != null)
                {
                    StopCoroutine(bgm);
                }
                //加载BGM的AC
                LoadBgmAc(fileName);

                bgm = StartCoroutine(DoPlayBGM(fileName));
                 
            }
		}
	}

	public void LoadBgmAc(string fileName)
	{

#if UNITY_EDITOR
		string path = "Assets/LuaFramework/AB_Datas/Sound/bgm/" + fileName + ".mp3";
		ac = LoadWindowsBgm(path);
		return;
#endif
		string bname = "sound_bgm_" + fileName + ".unity3d";
		string abname = fileName;
		ac = LoadMobileBgm(bname, abname);
	}

	IEnumerator DoPlayBGM(string fileName ){

		audioMgr.DOFade(0, CrossDuration);

		yield return new WaitForSeconds(CrossDuration);

		curMusicName = fileName;
		if (ac!=null)
	    {
			audioMgr.volume = 0;
			audioMgr.DOFade(bgmVolumeTarget, CrossDuration);

			audioMgr.clip = ac;
	        audioMgr.Play();
	    }
	    else
	    {
	        yield break;
	    }
        
        if (GameConfig.BGM_KG == 1)
		{
			audioMgr.volume = bgmVolumeTarget;
        }
        else
        {
            audioMgr.volume = 0;
        }

    }



	public void Stop(float time=0)
	{
		audioMgr.DOFade(0, time).OnComplete(() =>
		{
			audioMgr.Stop();
			curMusicName = "";
		});
	}


	
}
