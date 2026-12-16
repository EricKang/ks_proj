using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class GBCrashReport : MonoBehaviour
{
    int frame = 0;
    // Start is called before the first frame update
    void Start()
    {
        
    }

    // Update is called once per frame
    void Update()
    {
        frame = frame + 1;

        if (frame > 200) {
            Debug.Log("Main Thread Alive");
            frame = 0;
        }

    }
}
