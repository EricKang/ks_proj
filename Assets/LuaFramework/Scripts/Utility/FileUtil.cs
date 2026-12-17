using LuaInterface;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.Events;

namespace LuaFramework {
    public class FileUtil : MonoBehaviour
    {

        public static readonly string PathURL =
#if UNITY_ANDROID && !UNITY_EDITOR  //安卓
		"jar:file://" + Application.dataPath + "!/assets/";
#elif UNITY_IPHONE && !UNITY_EDITOR //iPhone
	    Application.dataPath + "/Raw/";
#elif UNITY_STANDALONE_WIN || UNITY_EDITOR  //windows平台和web平台
		Application.dataPath + "/StreamingAssets/";
#else
            string.Empty;
#endif

	    public static readonly string FilePathURL = Application.persistentDataPath+"/";


		public static FileUtil _Instance;
    

        public static FileUtil Instance
        {
            get
            {

                if (_Instance == null)
                {
                    GameObject go = new GameObject();
                    _Instance = go.AddComponent<FileUtil>();
                }
                return _Instance;
            }
        }

        void Awake()
        {
            DontDestroyOnLoad(gameObject);  //防止销毁自己
        }


        // Start is called before the first frame update
        void Start()
        {
        
        }

        // Update is called once per frame
        void Update()
        {
        
        }


        public void SaveFile(string data , string name) {


            //文件流信息
            Debug.Log(FilePathURL + "/" + name);
            StreamWriter sw;
            FileInfo t = new FileInfo(FilePathURL + "/" + name);
            if (!t.Exists)
            {
                //如果此文件不存在则创建
                sw = t.CreateText();
            }
            else
            {
                //如果此文件存在则打开
                
                sw = t.CreateText();
            }
            //以行的形式写入信息
            sw.WriteLine(data);
            //关闭流
            sw.Close();
            //销毁流
            sw.Dispose(); 
        }

        public string LoadFileInPackage(string filename)
        {
            if(filename=="files.txt")return RuntimeAssets.ResourceFiles();
            string address;if(!RuntimeAssets.TryResolve(filename,out address))return "";
            return RuntimeAssets.GetCached<TextAsset>(address).text;
        }

        public void LoadFile(string name , LuaFunction _luafunc)
        {
            RuntimeTextFiles.Load(System.IO.Path.Combine(FilePathURL,name),_luafunc);
        }

        //读取模型文件
        IEnumerator LoadModelFromLocal(  string name , LuaFunction _luafunc)
        {
            RuntimeTextFiles.Load(System.IO.Path.Combine(FilePathURL,name),_luafunc);yield break;
        }

    }
}



