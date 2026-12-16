using UnityEngine;
using System;

public class EffectPlayCtrl : MonoBehaviour, IEffectCtrl
{
	public bool PlayWhenEnabled = false;
	public bool ignoreTimeScale = false;

	public event Action onEffectPlay;
	public event Action onEffectStop;

	private ISimpleEffect[] _simpleFxs;

	public float time { get; protected set; }

	private bool _isPlaying;
	public bool isPlaying { get { return _isPlaying; } }

	private float _speedScale = 1.0f;
	public float speedScale { get { return _speedScale; } }

	void Awake()
	{
		CollectEffectComponents();
	}

	void OnEnable()
	{
		if (PlayWhenEnabled)
			PlayEffect();
	}

	void OnTransformChildrenChanged()
	{
		CollectEffectComponents();
	}

	void Update()
	{
		if (_isPlaying)
			time += Time.deltaTime * speedScale;
	}

	void OnDisable()
	{
		if (isPlaying)
			StopEffect();

		SetEffectSpeed(1.0f);
	}

	protected virtual void CollectEffectComponents()
	{
		
		_simpleFxs = this.GetComponentsInChildren<ISimpleEffect>(true);
	}
	
	public virtual void PlayEffect()
	{
		time = 0f;

		if (onEffectPlay != null)
			onEffectPlay();

		
		if (_simpleFxs != null)
		{
			var max = _simpleFxs.Length;
			for (int i = 0; i < max; i++)
			{
				_simpleFxs[i].Play();
			}
		}

		_isPlaying = true;
	}

	public virtual void StopEffect()
	{
		
		
		if (_simpleFxs != null)
		{
			var max = _simpleFxs.Length;
			for (int i = 0; i < max; i++)
			{
				_simpleFxs[i].Stop();
			}
		}

		if (onEffectStop != null)
			onEffectStop();

		_isPlaying = false;
	}

	public virtual void SetEffectSpeed(float v)
	{
		if (ignoreTimeScale)
			return;

		_speedScale = v;

		
	}

	public void PauseEffect()
	{
		SetEffectSpeed(0f);
	}

	public void ResumeEffect()
	{
		SetEffectSpeed(1f);
	}
}

