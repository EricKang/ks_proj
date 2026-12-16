using System.Collections;
using System.Collections.Generic;
using LuaFramework;
using UnityEngine;

public class IsHexie : MonoBehaviour
{
	public bool isHexie = false;
    // Start is called before the first frame update
    void Awake()
    {
	    AppConst.IsHexie = isHexie;

    }

    // Update is called once per frame
    void Update()
    {
        
    }
}
