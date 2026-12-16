using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class UDPTest : MonoBehaviour
{
    // Start is called before the first frame update
    void Start()
    {
        UdpDelegate.Instance();
        UdpDelegate.Instance().InitSocket("127.0.0.1",1314);
        UdpDelegate.Instance().SendMsg("fffffffuccckk");
    }

    // Update is called once per frame
    void Update()
    {
        
    }
}
