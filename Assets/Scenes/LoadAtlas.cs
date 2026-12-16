using UnityEditor;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;


public class LoadAtlas : MonoBehaviour
{
    private class  TTDD
    {
        public int Id;
        public bool OK;

        public UnityAction A1 { get; set; }

    }

    public string Path;
    private TTDD td;


    private void TTT(TTDD ttdd)
    {
        td = ttdd;
    }




    private void HHH()
    {
        var ttt = new TTDD {Id = 1};

        var a1 = ttt.A1;


        a1 = () =>
        {
            Debug.Log("haha");
        };

        ttt.A1();



    }

    

    //public Sprite Atlas;

    protected void Start()
    {

		// HHH();




		
		//var ss = AssetDatabase.LoadAllAssetsAtPath("Assets/LuaFramework/AB_Datas/TpAtlas/" + Path  + ".png");
		var ss = Resources.LoadAll<Sprite>(Path);

       // Texture.
        
        //SpriteUtility.GetSpriteTexture()
        for (var i = 0; i < ss.Length; i++)
		{
			//Debug.LogError(ss[i].name);
			var s = ss[i];
            var g = new GameObject(s.name);
            var img = g.AddComponent<Image>();
            img.sprite = (Sprite)s;
            img.SetNativeSize();
            g.transform.SetParent(transform, false);
            //var rt= g.GetComponent<RectTransform>()
        }


        //var imgs = GetComponents<Image>();
        //Debug.LogError(imgs.Length);

        Destroy(this);

//
//        var list = new List<TTDD>
//        {
//            new TTDD {Id = 1, OK =  false},
//            new TTDD {Id = 2, OK =  true},
//            new TTDD {Id = 3, OK =  false},
//            new TTDD {Id = 4, OK =  true},
//            new TTDD {Id = 5, OK =  true},
//            new TTDD {Id = 6, OK =  false},
//        };

        
//        var l2 = list.OrderByDescending(u => u.OK).ToList();
//        //Debug.Log(l2.Count);
//        //Debug.Log("hmmm");
//        for (var i = 0; i < l2.Count; i++)
//        {
//            Debug.Log(l2[i].Id);
//        }



    }





}

