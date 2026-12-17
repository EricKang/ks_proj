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
            LuaFramework.RuntimeAssets.Run(AwaitRuntimeCatalog(oncleanend));
        }

    private IEnumerator AwaitRuntimeCatalog(UnityAction completed){yield return LuaFramework.RuntimeAssets.Initialize();if(this&&LuaFramework.RuntimeAssets.IsReady&&completed!=null)completed();}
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
            yield return LuaFramework.RuntimeAssets.Initialize();
            if(this&&LuaFramework.RuntimeAssets.IsReady&&oncleanend!=null)oncleanend();
        }




    //读取StreamingAssets中的文件   参数 StreamingAssets下的路径
    public byte[] ReadBytes(string fileName)
    {
            if(fileName=="files.txt")return System.Text.Encoding.UTF8.GetBytes(LuaFramework.RuntimeAssets.ResourceFiles());
            var script=LuaFramework.RuntimeAssets.ReadLua(fileName);if(script!=null)return script;
            string address;if(!LuaFramework.RuntimeAssets.TryResolve(fileName,out address))return new byte[0];
            return LuaFramework.RuntimeAssets.GetCached<TextAsset>(address).bytes;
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
