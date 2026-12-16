using LuaFramework;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.Events;

public class ProviderService : MonoBehaviour {


    public static ProviderService _Instance;
    public Dictionary<string, string> org_file_dic;
    private static Dictionary<string, byte[]> cached_files = new Dictionary<string, byte[]>();

    private UnityAction oncacheend;
    private string[] cache_files_arr;

    private int start_num = 0;
    private int finish_num = 0;

    public static ProviderService Instance
    {
        get
        {

            if (_Instance == null)
            {
                GameObject go = new GameObject();
                _Instance = go.AddComponent<ProviderService>();
            }
            return _Instance;
        }
    }

    // Use this for initialization
    void Awake () {
        DontDestroyOnLoad(gameObject);  //防止销毁自己

    }



    public void CacheFiles(UnityAction oncleanend)
    {

        //string[] files = new string["",""];

        this.oncacheend = oncleanend;

        string file_txt = Resources.Load<TextAsset>("cache_files").text;

        cache_files_arr = file_txt.Split('\n');

        //start_num
        List<List<string>> arr = new List<List<string>>();

        for (int i = 1; i <= 5; i++) {
            arr.Add(new List<string>());
        }
        int num = 0;
        while (true) {
            
            int idx = num % arr.Count;
            arr[idx].Add(cache_files_arr[num]);

            num = num + 1;

            if (num >= cache_files_arr.Length) {
                break;
            }

        }

        //CacheFilesStep

        for (int i = 1; i <= 5; i++)
        {
            StartCoroutine(CacheFilesStep(arr[i - 1] ,()=> { this.FinishUnm(); } ) );
        }


    }

    private void FinishUnm() {
        this.finish_num = this.finish_num + 1;

        if (this.finish_num >= 5) {

            foreach (var filekv in cached_files) {
                //Debug.Log("FinishUnm:" + filekv.Key+":"+ filekv.Value.Length);
            }

            this.oncacheend.Invoke();
        }
    }


    void SaveToCacheFile(string filename , byte[] data) {
        string key = filename.Replace('/', '_');
        key = key.Replace('\\', '_');
        key = key.Replace('.', '_'); key = key.Replace("\r", ""); key = key.Replace("\n", ""); key.Trim();
         cached_files[key] = data;
    }

    public static bool IsCacheFileExit(string filename)
    {
        string key = filename.Replace('/', '_');
        key = key.Replace('\\', '_');

        key = key.Replace('.', '_');
        key = key.Replace("\r", ""); key = key.Replace("\n", ""); key.Trim();
        /*foreach (var filekv in cached_files)
        {
            if (filekv.Key.Equals(key))
            {
                return true;
            }
            Debug.Log("IsCacheFileExit:" + filekv.Key + ":" + filekv.Value.Length);
        }

        Debug.Log("IsCacheFileExit filename key:" + key);
        */
        //Debug.Log("IsCacheFileExit filename key:" + key);
        return cached_files.ContainsKey(key);
    }
    public static byte[] GetCacheFile(string filename)
    {
        string key = filename.Replace('/', '_');
        key = key.Replace('\\', '_');
        key = key.Replace('.', '_');
        return cached_files[(key)];
    }
    public static void CleanCacheFile()
    {
        cached_files = new Dictionary<string, byte[]>();
    }

    public IEnumerator CacheFilesStep(List<string> fileName_list  , UnityAction oncleanend)
    {

        for (int i = 0; i < fileName_list.Count; i++) {

            string fileName = fileName_list[i];
            fileName = fileName.Replace("\r", "");
            fileName = fileName.Replace("\n", "");

            string uri = Util.DataPath + fileName;
            //Debug.Log("cachefile:"+ uri);
            //Util.DataPath + abname
            if (File.Exists(uri))
            {

                WWW t_WWW = new WWW("file:///"+uri);
            
                yield return t_WWW;

                //cached_files[fileName] = t_WWW.bytes;

                
                //Debug.Log("save :"+ fileName +" url: " + t_WWW.url );
                if (t_WWW.error == null)
                {
                    //Debug.Log("save :" + fileName + " url: " + t_WWW.url);
                    SaveToCacheFile(fileName, t_WWW.bytes);
                }
                else {
                    //Debug.Log("aaaa:"+t_WWW.error);
                }
            }
            else {

                string localPath = "";
                if (Application.platform == RuntimePlatform.Android)
                {
                    localPath = Application.streamingAssetsPath + "/" + fileName;
                }
                else
                {
                    localPath = "file://" + Application.streamingAssetsPath + "/" + fileName;
                }


                WWW t_WWW = new WWW(localPath);

                yield return t_WWW;

                //Debug.Log("save :" + fileName + " localPath: " + localPath);
                if (t_WWW.error == null)
                {
                    SaveToCacheFile(fileName, t_WWW.bytes);
                    //cached_files[fileName] = t_WWW.bytes;
                }
                else {
                    //Debug.Log(t_WWW.error);
                }

            }

        }
        oncleanend.Invoke();


    }




    //读取StreamingAssets中的文件   参数 StreamingAssets下的路径
    public byte[] ReadBytes(string fileName)
    {
        if (IsCacheFileExit(fileName))
        {
            //Debug.Log("contains key :" + fileName);
            return GetCacheFile(fileName);
        }
        else {
            //Debug.Log("ps not contains key :" + fileName);
        }


	    string localPath = "";
	    if (Application.platform == RuntimePlatform.Android)
	    {
		    localPath = Application.streamingAssetsPath+"/" + fileName;
	    }
	    else
	    {
		    localPath = "file://" + Application.streamingAssetsPath + "/" + fileName;
	    }

	    /*WWW t_WWW = new WWW(localPath);     //格式必须是"ANSI"，不能是"UTF-8"

	    if (t_WWW.error != null)
	    {
		    Debug.LogError("error : " + localPath);
		    return null;          //读取文件出错
	    }

	    while (!t_WWW.isDone)
	    {

	    }*/

        int try_times = 0;

        while (try_times < 10) {

            try_times = try_times + 1;

            bool need_retry = false;
            WWW t_WWW = new WWW(localPath);

            while (true) {
                if (t_WWW.error != null) {
                    need_retry = true;
                    break;
                }

                if (t_WWW.isDone) {
                    return t_WWW.bytes;
                }

            }

            if (need_retry) {
                continue;
            }

            //return t_WWW.bytes;
        }

        return null;
	    //return t_WWW.bytes;
    }




    public void setOrgFileDic(Dictionary<string,string> _org_file_dic ) {

		this.org_file_dic =new Dictionary<string, string>();

		foreach (var v in _org_file_dic)
	    {
		    this.org_file_dic[v.Key] = v.Value;

	    }
    }

    public bool isFileInPkg(string _file) {
        return this.org_file_dic.ContainsKey(_file);
    }

}
