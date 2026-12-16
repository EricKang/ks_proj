using UnityEngine;

namespace LG
{
    public class AutoDeactive : MonoBehaviour
    {
	    public bool isNeedHitAnim = true;

        public bool isNeedFlip = false;

        public float ActiveDelay = -1f;

        public float LifeTime = -1f;

        //public UnityAction OnComplete { get; set; }

        //public bool Pause { get; set; }


        private float tick = -1f;

        //private void Start()
        //{

        //    if (isNeedFlip)
        //    {

        //        transform.localEulerAngles = transform.parent.localEulerAngles;
        //    }
        //}

        public void SetDir()
        {
            if (isNeedFlip)
            {
                transform.localEulerAngles = transform.parent.localEulerAngles;
            }
        }

        protected void OnEnable()
        {
            tick = LifeTime;
        }



        protected void Update()
        {
            // if (Pause) return;

            //if (tick > 0)
            //{
            //    tick -= Time.deltaTime;
            //    if (tick < 0)
            //    {
            //        if (gameObject.activeSelf) gameObject.SetActive(false);
            //    }
            //}
        }


    }
}
