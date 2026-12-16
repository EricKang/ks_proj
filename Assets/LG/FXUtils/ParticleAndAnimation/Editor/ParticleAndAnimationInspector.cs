using UnityEditor;
using UnityEngine;
using Spine.Unity;

[CustomEditor(typeof(ParticleAndAnimation))]
public class ParticleAndAnimationInspector : Editor
{
	private ParticleAndAnimation pa { get { return target as ParticleAndAnimation; } }
	private SkeletonAnimation skeletonAnimation;

	private string[] animations;

	private float animTime { get { return skeletonAnimation.state.GetCurrent(0) != null ?
                skeletonAnimation.state.GetCurrent(0).TrackTime : 0f; } }

	void OnEnable()
	{
		skeletonAnimation = pa.GetComponent<SkeletonAnimation>();
	}

	public override void OnInspectorGUI()
	{
        DrawDefaultInspector();
		if (animations == null)
		{
			animations = new string[skeletonAnimation.skeleton.Data.Animations.Count + 1];
			animations[0] = "<None>";
			for (int i = 0; i < animations.Length - 1; i++)
			{
				string name = skeletonAnimation.skeleton.Data.Animations.Items[i].Name;
				animations[i + 1] = name;
			}
		}

		if (pa.instancedParticleCtrl == null && pa.particleCtrl != null)
		{
			if (EditorUtility.IsPersistent(pa.particleCtrl))
			{
				pa.instancedParticleCtrl = GameObject.Instantiate(pa.particleCtrl.gameObject).GetComponent<ParticleEffectPlayCtrl>();
			}
			else
			{
				pa.instancedParticleCtrl = pa.particleCtrl;
			}

			pa.instancedParticleCtrl.transform.SetParent(pa.transform, true);
			pa.instancedParticleCtrl.gameObject.SetActive(true);
		}

		int newAnimIndex = EditorGUILayout.Popup("角色动画", pa.animationIndex, animations);
		if (newAnimIndex != pa.animationIndex)
		{
			skeletonAnimation.AnimationName = null; //Clear Anim
			skeletonAnimation.skeleton.SetToSetupPose();

			pa.animationIndex = newAnimIndex;
		}

		var newParticle = (ParticleEffectPlayCtrl)EditorGUILayout.ObjectField("粒子特效", pa.particleCtrl, typeof(ParticleEffectPlayCtrl), true);
		if (newParticle != pa.particleCtrl)
		{
			if (pa.instancedParticleCtrl != null)
			{
				pa.instancedParticleCtrl.gameObject.SetActive(false);
				pa.instancedParticleCtrl = null;
			}

			pa.particleCtrl = newParticle;
		}

		if (Application.isPlaying)
		{

            GUI.enabled = string.IsNullOrEmpty(skeletonAnimation.AnimationName) || skeletonAnimation.timeScale <= 0f;
			if (pa.animationIndex >= 1)
			{
				Spine.Animation anim = skeletonAnimation.skeleton.Data.Animations.Items[pa.animationIndex - 1];
				float time = EditorGUILayout.Slider("时间", animTime, 0f, anim.Duration + pa.timeAdd - 0.01f);
				if (time != animTime && time < anim.Duration + pa.timeAdd - 0.01f)
				{
					SimulateAtTime(time);
				}
				if (GUILayout.Button("播放", GUILayout.Height(30f)))
				{
					if (time > 0)
						SimulateAtTime(0); // Reset particle time

					Play();
				}
			}

			if (!GUI.enabled)
				Repaint();

			GUI.enabled = true;
		}

	}

	public void Play()
	{
		// spine Animation
		skeletonAnimation.timeScale = 1f;
		skeletonAnimation.skeleton.SetToSetupPose();
		skeletonAnimation.state.SetAnimation(0, animations[pa.animationIndex], false);

		// particle animtion
		if (pa.instancedParticleCtrl != null)
		{
			if (pa.instancedParticleCtrl.isPlaying)
				pa.instancedParticleCtrl.StopEffect();

			pa.instancedParticleCtrl.gameObject.SetActive (false);
			pa.instancedParticleCtrl.gameObject.SetActive (true);
			pa.instancedParticleCtrl.PlayEffect();
		}
	}

	public void SimulateAtTime(float time)
	{
		skeletonAnimation.timeScale = 0f;

		if (skeletonAnimation.AnimationName != animations[pa.animationIndex])
		{
			skeletonAnimation.skeleton.SetToSetupPose();
			skeletonAnimation.state.SetAnimation(0, animations[pa.animationIndex], false);
		}

		skeletonAnimation.state.Apply(skeletonAnimation.skeleton);

		if (pa.instancedParticleCtrl != null)
		{
			if (pa.instancedParticleCtrl.isPlaying)
				pa.instancedParticleCtrl.StopEffect();

			pa.instancedParticleCtrl.SimulateAtTime(time);
		}
	}
}

