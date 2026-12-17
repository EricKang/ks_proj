using System;
using UnityEngine;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using DG.Tweening;
using LG;
#if UNITY_EDITOR
using UnityEditor;
#endif

public class AudioManager : MonoBehaviour {
    bool addressableBgmLoading;
    int addressableBgmVersion;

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
				GameObject go = GameObject.Instantiate(LuaFramework.RuntimeAssets.GetCached<GameObject>("Game/AudioManager")) as GameObject;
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
            return LuaFramework.RuntimeAssets.GetCached<AudioClip>(LuaFramework.RuntimeLegacyResources.Key(bname,abname));
        }
	/// <summary>
	/// 加载windows的Bgm
	/// </summary>
	/// <param name="path"></param>
	/// <returns></returns>
	public AudioClip LoadWindowsBgm(string path)
	{
            return LuaFramework.RuntimeResourceCache.Load<AudioClip>(path);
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
                audioMgr.DOKill();
                //加载BGM的AC
                LoadBgmAc(fileName);

                bgm = StartCoroutine(DoPlayBGM(fileName));
                 
            }
		}
	}

	public void LoadBgmAc(string fileName)
	{
            int request=++addressableBgmVersion;
            LuaFramework.RuntimeAssets.RetainAudio(audioMgr,audioMgr.clip);
            addressableBgmLoading=true;
            LuaFramework.RuntimeAssets.Load<AudioClip>(this,"bgm",LuaFramework.RuntimeAudio.Path("bgm",fileName),clip=>{
                if(request!=addressableBgmVersion)return;ac=clip;addressableBgmLoading=false;
            },error=>{if(request!=addressableBgmVersion)return;ac=null;addressableBgmLoading=false;Debug.LogError(error);});
        }

	IEnumerator DoPlayBGM(string fileName ){

		audioMgr.DOFade(0, CrossDuration);

		yield return new WaitForSeconds(CrossDuration);

		while(addressableBgmLoading)yield return null;
            curMusicName = fileName;
		if (ac!=null)
	    {
			audioMgr.volume = 0;
			audioMgr.DOFade(bgmVolumeTarget, CrossDuration);

			audioMgr.clip = ac;
                    LuaFramework.RuntimeAssets.Cancel(audioMgr,"retained-audio");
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
            int request=++addressableBgmVersion;
            addressableBgmLoading=false;
            if(bgm!=null)StopCoroutine(bgm);bgm=null;curMusicName="";
            audioMgr.DOKill();
            LuaFramework.RuntimeAssets.RetainAudio(audioMgr,audioMgr.clip);
            LuaFramework.RuntimeAssets.Cancel(this,"bgm");
            audioMgr.DOFade(0,time).OnComplete(()=>{
                if(request!=addressableBgmVersion)return;
                audioMgr.Stop();audioMgr.clip=null;ac=null;curMusicName="";
                LuaFramework.RuntimeAssets.Cancel(audioMgr,"retained-audio");
            });
        }


	
}
