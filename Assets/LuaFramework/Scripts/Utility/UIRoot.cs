using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class UIRoot : MonoBehaviour
{
    // Start is called before the first frame update
    void Start()
    {
        transform.rectTransform().offsetMin = new Vector2(0.0f, 0.0f);
        transform.rectTransform().offsetMax = new Vector2(0.0f, 0.0f);
    }

    // Update is called once per frame
    void Update()
    {
        
    }
}
