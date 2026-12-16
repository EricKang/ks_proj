using LuaInterface;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class LowMemoryManager : MonoBehaviour  
{

    public static LowMemoryManager _Instance;
    LuaFunction _luafunc;
    public static LowMemoryManager Instance
    {
        get
        {

            if (_Instance == null)
            {
                GameObject go = new GameObject();
                _Instance = go.AddComponent<LowMemoryManager>();
            }
            return _Instance;
        }
    }

    // Use this for initialization
    void Awake()
    {
        Application.lowMemory += OnLowMemory;

        DontDestroyOnLoad(gameObject);  //防止销毁自己 
    }

    public void SetLowMemoryLuaFunc(LuaFunction _luafunc) {
        _luafunc.AddRef();
        this._luafunc = _luafunc;
    }

    private void OnLowMemory()
    {
        // release all cached textures
        /*_textures = new List<Texture2D>();
        Resources.UnloadUnusedAssets();*/

        if (this._luafunc != null) {
            _luafunc.Call();
        }

    }


    // Start is called before the first frame update
    void Start()
    {
        
    }

    // Update is called once per frame
    void Update()
    {
        
    }
}
