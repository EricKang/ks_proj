using System.Collections;
using System.Collections.Generic;
using UnityEngine;


namespace LuaFramework
{
    public class BattleResetZOrder : MonoBehaviour
    {

        // Use this for initialization
        void Start()
        {

        }

        // Update is called once per frame
        void Update()
        {
            transform.localPosition = new Vector3(transform.localPosition.x, transform.localPosition.y,   transform.localPosition.y);
        }
    }

}