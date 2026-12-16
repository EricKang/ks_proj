using UnityEngine;

public class DoTweemRoateLoop2 : MonoBehaviour
{

    public float spd = 10;
    // Use this for initialization
    void Start()
    {

    }

    void Update()
    {
        //transform.RotateAround(new Vector3(0, 1,0 ), spd);

        transform.Rotate(new Vector3(0, 1, 0), spd);
    }



}
