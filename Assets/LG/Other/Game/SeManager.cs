using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using DG.Tweening;
using LG;
using LuaFramework;
using UnityEditor;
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
                GameObject go = Instantiate(Resources.Load("Game/SeManager")) as GameObject;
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
		audioMgr.Stop();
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
			Debug.LogError(string.Format("AB加载了错误的Se:{0}", abname));
			return null;
		}
		AudioClip ac = ret.LoadAsset<AudioClip>(abname);
		//ret.Unload(false);

		return ac;
	}
	/// <summary>
	/// 加载windows的Se
	/// </summary>
	/// <param name="path"></param>
	/// <returns></returns>
	public AudioClip LoadWindowsSe(string path)
	{
		AudioClip prefab = null;
#if UNITY_EDITOR
		prefab = AssetDatabase.LoadAssetAtPath<AudioClip>(path);
#endif
		return prefab;
	}

	public void LoadSkillAc(string fileName)
	{
#if UNITY_EDITOR
		string path = "Assets/LuaFramework/AB_Datas/Sound/Skill/" + fileName + ".mp3";
		ac = LoadWindowsSe(path);
		if (ac == null)
		{
			path = "Assets/LuaFramework/AB_Datas/Sound/Skill/" + fileName + ".wav";
			ac = LoadWindowsSe(path);
		}


		return;
#endif
		string bname = "sound_skill_" + fileName + ".unity3d";
		string abname = fileName;
		ac = LoadMobileSe(bname, abname);
	}

	public void PlaySkillSe(string fileName)
	{
		if (GameConfig.SE_KG == 1)
		{
			try
			{
				LoadSkillAc(fileName);
				if (ac != null)
				{
					audioMgr.clip = ac;
					audioMgr.loop = false;
					audioMgr.Play();
				}
			}
			catch (Exception e)
			{
				Debug.LogError(e.Message);	
			}
			
		}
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
        ac = LoadSeAc(fileName);
        if(ac!=null)
            AudioSource.PlayClipAtPoint(ac,new Vector3(0,0,0), GameConfig.ALL_vol*GameConfig.SE_vol);
        //audioMgr.clip = ac;
        //audioMgr.loop = false;
        //audioMgr.Play();
    }

    IEnumerator MakeSe(string fileName)
    {
        string url = GameConfig.FilePath + "/sound/Se/" + fileName + ".mp3";

        WWW www = AudioFile.GetWWW(url);


        yield return www;

        if (www.error != null)
        {
	        Debug.LogError("Couldn't Load se file:"+www.error);
            ac = LoadSeAc(fileName);
        }
        else
        {
            ac = AudioFile.GetAduioClip(www);
        }
        if (ac != null)
        {
           
            audioMgr.clip = ac;
            audioMgr.loop = false;
            audioMgr.Play();
           
        }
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
        return Resources.Load<AudioClip>("Se/" + fileName);
    }



    public void AfterPlayLoopSe(AudioClip ac)
    {
	    TryPlayLoopSe(ac);
    }

    public void LoadFile(string fileName,  UnityAction<AudioClip> finish)
    {

#if UNITY_EDITOR
	    if (AppConst.DebugMode)
	    {
		    string bname = "sound_se_" + fileName + ".unity3d";
			string abname = fileName;
		    finish(LoadMobileSe(bname, abname));
		    return;
	    }
	    else
	    {
		    string path = "Assets/LuaFramework/AB_Datas/Sound/Se/" + fileName + ".mp3";
		    if (!File.Exists(path))
		    {
			    path = "Assets/LuaFramework/AB_Datas/Sound/Se/" + fileName + ".wav";
		    }
		    finish(LoadWindowsSe(path));
		    return;
	    }
#endif


	    string bname2 = "sound_se_" + fileName + ".unity3d";
		string abname2 = fileName;
	    finish(LoadMobileSe(bname2, abname2));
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

	    if (GameConfig.SE_KG == 1)
	    {
		    if (GameConfig.SE_KG == 1)
		    {
			    try
			    {
				    loopSeId = id;
				    loopSeTime = time;
				    LoadSeFile(fileName, AfterPlayLoopSe);		
				}
			    catch (Exception e)
			    {
				    Debug.LogError(e.Message);
			    }

		    }
	    }

    }

	public void PlayLoopSe2(string fileName)
	{
		AudioClip audioSource = LoadSeAc(fileName);

		ac = audioSource;
		if (ac != null)
		{

			audioMgr.clip = ac;
			audioMgr.loop = true;
			audioMgr.Play();

		}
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
		    ads.loop = true;
		    ads.DOFade(GameConfig.ALL_vol * GameConfig.SE_vol, loopSeTime);
		    ads.Play();
		    loopSes.Add(loopSeId, go);

	    }
    }

    //Se_player_levelup
    public void StopLoopSe(string filename)
    {
	    audioMgr.Stop();
	    audioMgr.clip = null;
	    audioMgr.loop = false;
	}

	//Se_player_levelup
	public void StopStoryLoopSe(int id, float time)
    {

	    if (loopSes.ContainsKey(id))
	    {
		    if (time != 0)
		    {
			    loopSes[id].GetComponent<AudioSource>().DOFade(0, time).OnComplete(() =>
			    {
				    Destroy(loopSes[id]);
				    loopSes.Remove(id);
			    });
		    }
		    else
		    {
			    Destroy(loopSes[id]);
			    loopSes.Remove(id);
		    }

	    }
    }

    //Se_player_levelup
    public void StopAllLoopSe()
    {
	    foreach (var item in loopSes)
	    {
		    Destroy(loopSes[item.Key]);
	    }
	    loopSes.Clear();

    }


}
