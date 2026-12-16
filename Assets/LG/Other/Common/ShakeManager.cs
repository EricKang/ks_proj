using UnityEngine;

public class ShakeManager {


	public static void ShakeObj(GameObject obj,float time,int dir,float shakeNum=0.08f){

		//四周晃动
		if (dir == 0) {
			iTween.ShakePosition(obj,new Vector3(shakeNum, shakeNum, 0),time);
		}
		//上下晃动
		if (dir == 1) {
			iTween.ShakePosition(obj,new Vector3(0, shakeNum, 0),time);
		}
		//左右晃动
		if (dir == 2) {
			iTween.ShakePosition(obj,new Vector3(shakeNum, 0,0),time);
		}

	}


    public static void ShakeCamera(GameObject obj, float time, int dir, float shakeNum = 0.08f)
    {

        //四周晃动
        if (dir == 0)
        {
            iTween.ShakePosition(obj, new Vector3(shakeNum, shakeNum, 0), time);
        }
        //上下晃动
        if (dir == 1)
        {
            iTween.ShakePosition(obj, new Vector3(0, shakeNum, 0), time);
        }
        //左右晃动
        if (dir == 2)
        {
            iTween.ShakePosition(obj, new Vector3(shakeNum, 0, 0), time);
        }

    }

}
