using System;

public interface IEffectCtrl
{
	void PlayEffect();
	void StopEffect();

	void SetEffectSpeed(float v);
	void PauseEffect();
	void ResumeEffect();

	bool isPlaying { get; }

	event Action onEffectPlay;
	event Action onEffectStop;
}