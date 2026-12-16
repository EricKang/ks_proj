using UnityEngine;
using System.Collections;

public class LcPlayPNG : MonoBehaviour {
    public Texture2D[] pngList;
    private int totalPin = 0;
    private MeshRenderer renders;
    public float changeSpeed = 2.0f;
    private float currTime;
    public bool isLoop = true;
	// Use this for initialization
	void Awake () {
        //totalPin = pngList.Length;
        renders = this.GetComponent<MeshRenderer>();
        currTime = changeSpeed;
	}

    IEnumerator Start()
    {
        while (true)
        {
            if (pngList != null && pngList.Length > 0)
            {
                currTime -= Time.deltaTime;
                if (currTime <= 0)
                {
                    totalPin++;
                    if (totalPin >= pngList.Length)
                    {
                        totalPin = 0;
                        if (!isLoop)
                        {
                            break;
                        }
                    }
                    renders.material.mainTexture = pngList[totalPin];
                    currTime = changeSpeed;
                }
            }
            yield return new WaitForEndOfFrame();
        }
    }
}
