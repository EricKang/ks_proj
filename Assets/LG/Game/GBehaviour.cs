using UnityEngine;

namespace LG
{
    public abstract class GBehaviour : MonoBehaviour
    {
        private static readonly Vector3 defaultVisiblePos = Vector3.zero;
        private static readonly Vector3 defaultInvisiblePos = new Vector3(0, 0, -1000);
//        public virtual int ActiveLayer()
//        {
//            return GLayer.Default;
//        }

        public virtual Vector3 VisiblePos()
        {
            return defaultVisiblePos;
        }
        public virtual Vector3 InvisiblePos()
        {
            return defaultInvisiblePos;
        }
        public virtual void Init()
        {

        }
    }
}
