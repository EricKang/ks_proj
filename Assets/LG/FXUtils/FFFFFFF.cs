using UnityEngine;


public class FFFFFFF : MonoBehaviour
{



    public void Start()
    {
        Loop(transform);
    }


    private void Loop(Transform t)
    {
        if (t.name.StartsWith("3"))
        {
            t.name = string.Format("4{0}", t.name.Substring(1));
        }

        for (var i = 0; i < t.childCount; i++)
        {
            Loop(t.GetChild(i));
        }

    }

}

