using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using DG.Tweening;
using LG;
using LuaFramework;
#if UNITY_EDITOR
using UnityEditor;
#endif
using UnityEngine;
using UnityEngine.Events;

public class SeManager : MonoBehaviour {
    private static SeManager instance = null;
    
    public AudioSource audioMgr;

    public AudioClip ac;

    private static Dictionary<string, AssetBundle> _binCache = new Dictionary<string, AssetBundle>();     //  バイナリのキャッシュ

    private int loopSeId = 0;
    private float loopSeTime = 0;
    private GameObject go_loopSeItem;
    private Dictionary<int, GameObject> loopSes;

	public static SeManager Instance
    {
        get
        {
            if(instance==null)
            {
                GameObject go = Instantiate(LuaFramework.RuntimeAssets.GetCached<GameObject>("Game/SeManager")) as GameObject;
                instance = go.GetComponent<SeManager>();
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

        go_loopSeItem = transform.Find("LoopSeItem").gameObject;
        go_loopSeItem.SetActive(false);
        loopSes = new Dictionary<int, GameObject>();

		DontDestroyOnLoad(this.gameObject);
		
    }

	public void StopSkillSe()
	{
            LuaFramework.RuntimeAssets.Cancel(this,"playback");
            LuaFramework.RuntimeAssets.Cancel(this,"skill");
            if(audioMgr){audioMgr.Stop();audioMgr.clip=null;}ac=null;
        }

	public void SetSkillSePitch(float pth)
	{
		if (GameConfig.SE_KG == 1)
		{
			audioMgr.pitch= pth;
		}
	}
	/// <summary>
	/// 加载下载文件夹下的手机端ab Se
	/// </summary>
	/// <param name="bname"></param>
	/// <param name="abname"></param>
	/// <returns></returns>
	public AudioClip LoadMobileSe(string bname, string abname)
	{
            return LuaFramework.RuntimeAssets.GetCached<AudioClip>(LuaFramework.RuntimeLegacyResources.Key(bname,abname));
        }
	/// <summary>
	/// 加载windows的Se
	/// </summary>
	/// <param name="path"></param>
	/// <returns></returns>
	public AudioClip LoadWindowsSe(string path)
	{
            return LuaFramework.RuntimeResourceCache.Load<AudioClip>(path);
        }

	public void LoadSkillAc(string fileName)
	{
            LuaFramework.RuntimeAssets.Load<AudioClip>(this,"skill",LuaFramework.RuntimeAudio.Path("Skill",fileName),clip=>ac=clip);
        }

	public void PlaySkillSe(string fileName)
	{
            if(GameConfig.SE_KG!=1)return;
            LuaFramework.RuntimeAssets.Load<AudioClip>(this,"playback",LuaFramework.RuntimeAudio.Path("Skill",fileName),clip=>{
                if(GameConfig.SE_KG!=1)return;ac=clip;audioMgr.clip=clip;audioMgr.loop=false;audioMgr.Play();
            });
        }

	public void SetVol()
	{
		audioMgr.volume = GameConfig.ALL_vol * GameConfig.SE_vol;
	}

	public void PlaySe(string fileName )
    {
        if (GameConfig.SE_KG == 1)
        {
	        try
	        {
		        PlaySe2(fileName);
		        //StartCoroutine(MakeSe(fileName));
			}
			catch (Exception e)
	        {
		        //Debug.LogError(e.Message);
	        }

        }
    }

    public void PlaySe2(string fileName)
    {
            LuaFramework.RuntimeAudio.PlayOneShot("Se",fileName,Vector3.zero,GameConfig.ALL_vol*GameConfig.SE_vol);
        }

    IEnumerator MakeSe(string fileName)
    {
            PlaySe2(fileName);yield break;
        }

    private AudioClip LoadSeAc(string fileName) {
        #if UNITY_EDITOR
		string path = "Assets/LuaFramework/AB_Datas/Sound/Se/" + fileName + ".mp3";
		var ac2= LoadWindowsSe(path);
		if (ac2 == null)
		{
			path = "Assets/LuaFramework/AB_Datas/Sound/Se/" + fileName + ".wav";
			ac2 = LoadWindowsSe(path);
		}
		return ac2;
#endif
		string bname = "sound_se_" + fileName + ".unity3d";
		string abname = fileName;
		return LoadMobileSe(bname, abname);
    }


    private AudioClip TryLocalAcFromLocal(string fileName)
    {
        return LuaFramework.RuntimeAssets.GetCached<AudioClip>("Se/" + fileName);
    }



    public void AfterPlayLoopSe(AudioClip ac)
    {
	    TryPlayLoopSe(ac);
    }

    public void LoadFile(string fileName,  UnityAction<AudioClip> finish)
    {
            LuaFramework.RuntimeAssets.Load<AudioClip>(this,"se-file",LuaFramework.RuntimeAudio.Path("Se",fileName),clip=>finish(clip));
        }


	private void LoadSeFile(string fileName, UnityAction<AudioClip> finish)
    {
	    LoadFile(fileName, finish);
    }


	public void PlayLoopSe(string fileName)
	{
		//ac = Resources.Load("Sound/se/" + fileName) as AudioClip;		
		//AudioSource.PlayClipAtPoint (ac,transform.position);


		if (GameConfig.SE_KG == 1)
		{
			if (GameConfig.SE_KG == 1)
			{
				try
				{
					PlayLoopSe2(fileName);
					//StartCoroutine(MakeLoopSe(fileName));
				}
				catch (Exception e)
				{
					Debug.LogError(e.Message);
				}

			}
		}

	}

	public void PlayStoryLoopSe(string fileName, int id, float time)
    {
            if(GameConfig.SE_KG!=1)return;
            StopStoryLoopSe(id,0);
            var go=Instantiate(go_loopSeItem);
            go.transform.SetParent(go_loopSeItem.transform.parent,false);
            go.transform.localPosition=Vector3.zero;go.SetActive(true);
            var source=go.GetComponent<AudioSource>();source.volume=0;source.loop=true;
            loopSes[id]=go;
            LuaFramework.RuntimeAssets.Load<AudioClip>(source,"clip",LuaFramework.RuntimeAudio.Path("Se",fileName),clip=>{
                if(!source||GameConfig.SE_KG!=1)return;
                source.clip=clip;source.DOFade(GameConfig.ALL_vol*GameConfig.SE_vol,time);source.Play();
            },error=>{
                Debug.LogError(error);
                GameObject current;if(loopSes.TryGetValue(id,out current)&&current==go)loopSes.Remove(id);
                if(go)Destroy(go);
            });
        }

	public void PlayLoopSe2(string fileName)
	{
            LuaFramework.RuntimeAssets.Load<AudioClip>(this,"playback",LuaFramework.RuntimeAudio.Path("Se",fileName),clip=>{
                if(GameConfig.SE_KG!=1)return;ac=clip;audioMgr.clip=clip;audioMgr.loop=true;audioMgr.Play();
            });
        }



	private void TryPlayLoopSe(AudioClip ac)
    {
	    if (ac != null)
	    {
		    StopStoryLoopSe(loopSeId, 0);

		    GameObject go = Instantiate(go_loopSeItem);
		    go.transform.SetParent(go_loopSeItem.transform.parent);
		    go.transform.localPosition = new Vector3(0, 0, 0);
		    go.SetActive(true);
		    AudioSource ads = go.GetComponent<AudioSource>();
		    ads.volume = 0;
		    ads.clip = ac;
                LuaFramework.RuntimeAssets.RetainAudio(ads,ac);
		    ads.loop = true;
		    ads.DOFade(GameConfig.ALL_vol * GameConfig.SE_vol, loopSeTime);
		    ads.Play();
		    loopSes.Add(loopSeId, go);

	    }
    }

    //Se_player_levelup
    public void StopLoopSe(string filename)
    {
            LuaFramework.RuntimeAssets.Cancel(this,"playback");
            audioMgr.Stop();audioMgr.clip=null;audioMgr.loop=false;ac=null;
        }

	//Se_player_levelup
	public void StopStoryLoopSe(int id, float time)
    {
            GameObject go;if(!loopSes.TryGetValue(id,out go))return;
            loopSes.Remove(id);if(!go)return;
            var source=go.GetComponent<AudioSource>();
            source.DOKill();
            if(time>0&&source.isPlaying)source.DOFade(0,time).OnComplete(()=>{if(go)Destroy(go);});
            else {LuaFramework.RuntimeAssets.Cancel(source,"clip");Destroy(go);}
        }

    //Se_player_levelup
    public void StopAllLoopSe()
    {
            foreach(var item in loopSes.Values)if(item)Destroy(item);
            loopSes.Clear();
        }


}
