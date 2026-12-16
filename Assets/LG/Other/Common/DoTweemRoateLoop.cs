using UnityEngine;

public class DoTweemRoateLoop : MonoBehaviour
{

    public float spd = 10;
    // Use this for initialization
    void Start()
    {

    }

    void Update()
    {
        transform.Rotate(new Vector3(0, 0, spd));
    }



}
