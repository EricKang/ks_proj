using UnityEngine;

//[RequireComponent(typeof(SkeletonAnimation))]
public class ParticleAndAnimation : MonoBehaviour
{
    [HideInInspector]
	public int animationIndex;
    [HideInInspector]
    public ParticleEffectPlayCtrl particleCtrl;
    [HideInInspector]
    public ParticleEffectPlayCtrl instancedParticleCtrl;
    public float timeAdd=0;

}
