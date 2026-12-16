using UnityEngine;
using UnityEngine.UI;

public enum State
{
  
}

public class AnimeADT : MonoBehaviour {

	public enum SportsMode
	{
		RANDOMLOOP,
		LOOP,
		ONCE,
		STOP
	}

	public SportsMode playMode = SportsMode.LOOP; //原则运动模式
	#region
	public Sprite[] gameAnime; //游戏物体动画
	#endregion
	public int fps; //动画播放的帧率
	//public int PlayMode; //播放动画的模式
	
	private Sprite[] currentAnime; //当前播放动画
	private float currentTime =0; //当前播放的时间
	private int currentFrame =0; //动画播放的当前帧，开始为0
	private Image mysprite;

	//某个动画播放结束后调用的委托
	public delegate void OverDelegate();
	public OverDelegate MyOverDelegate;
	
	
	
	void Awake()
	{
		mysprite = gameObject.GetComponent<Image>();
		currentAnime = gameAnime;
	}
	void FixedUpdate()
	{
		switch (playMode)
		{
		case SportsMode.STOP:
			break;
		case SportsMode.RANDOMLOOP:
			currentTime += Time.deltaTime;
			if (currentTime >= (float)1 / fps)
			{
				mysprite.sprite = currentAnime[Random.Range(0,currentAnime.Length)];
				currentTime = 0;
			}
			break;
		case SportsMode.LOOP:
			currentTime += Time.deltaTime;
			if (currentTime >= (float)1 / fps)
			{
				if (currentFrame == currentAnime.Length) { currentFrame = 0; }
				mysprite.sprite = currentAnime[currentFrame];
				currentFrame++;
				currentTime = 0;
			}
			break;
		case SportsMode.ONCE:
			currentTime += Time.deltaTime;
			if (currentTime >= (float)1 / fps)
			{
				if (currentFrame == currentAnime.Length)
				{
					currentFrame = 0;
					playMode = SportsMode.STOP;
					if (MyOverDelegate != null)
					{
						MyOverDelegate();
					}
				}
				else
				{
					mysprite.sprite = currentAnime[currentFrame];
					currentFrame++;
					currentTime = 0;
				}
			}
			break;
		}
	}
	
	public void Reset()
	{
		playMode = SportsMode.ONCE;
		currentTime = 0;
		currentFrame =1;
	}

	public void Stop()
	{
		playMode = SportsMode.STOP;
		currentTime = 0;
		currentFrame =1;
	}

}
