using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class RenderUpdater : MonoBehaviour
{

    public Material update_mat;

    // Start is called before the first frame update
    void Start()
    {
        //this.gameObject.ren
        UnityEngine.UI.Image img = gameObject.GetComponent<UnityEngine.UI.Image>();
        //rd.material.renderQueue = 6000;
        img.material.renderQueue = 3000;
        //UnityEngine.Canvas
        //UnityEngine.UI.Mask um;um.enabled
        //UnityEngine.UI.GraphicRaycaster
    }

    // Update is called once per frame
    void Update()
    {
        //if (update_mat != null) {
            
        //}
    }
}
