using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using UnityEngine.Video;
using static UnityEngine.Video.VideoPlayer;

public class LogoVideo : MonoBehaviour
{

    public VideoPlayer vp;

    public VideoClip luling_clip;

    public GameObject[] show_list;
    
    public CanvasScaler canvas_scaler;

    public bool isLulingPlayed = false;

    // Start is called before the first frame update
    void Start()
    {
        float tmp = (Screen.width * 1.0f) / (Screen.height * 1.0f);
        Debug.Log("tmp:"+ tmp);
        if (tmp <= 1.59 )
        {
            canvas_scaler.matchWidthOrHeight = 1;
        }
        else {
            canvas_scaler.matchWidthOrHeight = 0;
        }
        //StartCoroutine(DeleteVedeoContinue());
        vp.seekCompleted += new EventHandler((VideoPlayer source) => {
            
        });

        vp.clockResyncOccurred += new TimeEventHandler((VideoPlayer source, double seconds) =>
        {
            //Debug.Log("seconds:" + seconds);
        });
        vp.prepareCompleted += new EventHandler((VideoPlayer source) =>
        {
            //Debug.Log("prepareCompleted   ");
        });
        vp.loopPointReached += new EventHandler((VideoPlayer source) =>
        {
            Debug.Log("loopPointReached   ");
            //this.DeleteVedeoContinue();
            if (isLulingPlayed)
            {
                this.DeleteVedeoContinue();

            }
            else {

                isLulingPlayed = true;
                PlayLulingVedio();
            }
        });

    }

    void PlayLulingVedio() {
        vp.clip = this.luling_clip;
        vp.Play();

    }

    void DeleteVedeoContinue()
    {
        //yield return new WaitForSeconds(5f);

        for (int i = 0; i < show_list.Length; i++) {
            show_list[i].SetActive(true);
        }
        GameObject.Destroy(this.gameObject);
    }
    
    // Update is called once per frame
    void Update()
    {
        
    }
}
