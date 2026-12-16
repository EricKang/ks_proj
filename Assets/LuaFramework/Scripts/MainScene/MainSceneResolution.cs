using LuaInterface;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class MainSceneResolution : MonoBehaviour
{


    public AlignType alignType;
    public ImgFixType fixType = ImgFixType.NONE;

    public bool max_size = false;

    public enum AlignType : byte
    {
        LEFT,
        RIGHT,
        Middle
    }
    public enum ImgFixType : byte
    {
        NONE,
        WIDTH,
        HEIGHT,
        WIDTHONNY,//不规则缩放
        HEIGHTONNY, //不规则缩放
        WIDTHPLUS, //加法括大
        HEIGHTPLUS //加法括大
    }

    private static LuaFunction resolution;

    public static void SetResolutionLuaDelegate(LuaFunction _resolution) {
        _resolution.AddRef();
        resolution = _resolution;
    }

    private void Awake()
    {

        /*
        float pct = (Screen.width * 1.0f / Screen.height);
        if (pct > (16.0 / 9)) {
            float width = pct * 720f;
            float tmp = (width - 1280f)/2.0f;
            if (alignType == AlignType.LEFT)
            {
                this.gameObject.transform.localPosition = new Vector3(this.gameObject.transform.localPosition.x - tmp, this.gameObject.transform.localPosition.y, this.gameObject.transform.localPosition.z);
            }
            if (alignType == AlignType.RIGHT)
            {
                this.gameObject.transform.localPosition = new Vector3(this.gameObject.transform.localPosition.x + tmp, this.gameObject.transform.localPosition.y, this.gameObject.transform.localPosition.z);
            }

            if (fixType == ImgFixType.WIDTH)
            {
                //UnityEngine.UI.Image img = GetComponent<UnityEngine.UI.Image>();
                Vector2 sizeDelta = gameObject.GetComponent<RectTransform>().sizeDelta;// = new Vector2(200f, 30f)
                gameObject.GetComponent<RectTransform>().sizeDelta = new Vector2(sizeDelta.x * (pct / (16.0f / 9f)), sizeDelta.y * (pct / (16.0f / 9f)));
            }
            if (fixType == ImgFixType.WIDTHONNY)
            {
                //UnityEngine.UI.Image img = GetComponent<UnityEngine.UI.Image>();
                Vector2 sizeDelta = gameObject.GetComponent<RectTransform>().sizeDelta;// = new Vector2(200f, 30f)
                gameObject.GetComponent<RectTransform>().sizeDelta = new Vector2(sizeDelta.x * (pct / (16.0f / 9f)), sizeDelta.y  );
            }

        }*/

        resolution.Call(this.gameObject , (int)alignType ,  (int)fixType , max_size);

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
