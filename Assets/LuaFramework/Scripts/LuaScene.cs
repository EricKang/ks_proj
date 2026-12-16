using LuaFramework;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;

public class LuaScene : MonoBehaviour {


    

	// Use this for initialization
	void Start () {
        Scene scene = SceneManager.GetActiveScene();

        Util.CallMethod("Game", "OnSceneStart" , scene.name );

    }
	
	// Update is called once per frame
	void Update () {
		
	}
}
