using UnityEngine;

namespace LG
{
    public class RandomRotate : MonoBehaviour
    {
        public Vector2 RandomRotateZ;
        protected void OnEnable()
        {
            var r = Random.Range(RandomRotateZ.x, RandomRotateZ.y);
            var ea =transform.localEulerAngles;
            ea.z = r;
            transform.localEulerAngles = ea;
        }
    }
}
