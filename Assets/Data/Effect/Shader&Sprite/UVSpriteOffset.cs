using UnityEngine;
using System.Collections;

public class UVSpriteOffset : MonoBehaviour 
{
	public bool UseX = false;
	public bool UseY = false;

	public float SpeedX = 1.0f;
	public float SpeedY = 1.0f;

	public float StartOffsetX = 0.0f;
	public float StartOffsetY = 0.0f;

    public float EndOffsetX = 0.0f;
    public float EndOffsetY = 0.0f;

    float OffsetX = 1.0f;
	float OffsetY = 1.0f;

    public float delay = 0.0f;

    Vector2 originalTextureOffset;

	Vector2 currentTextureOffset 
	{
		get
		{
			if (Application.isEditor)
				return GetComponent<Renderer>().sharedMaterial.mainTextureOffset;
			else
				return GetComponent<Renderer>().material.mainTextureOffset;
		}
		set
		{
			if (Application.isEditor)
				GetComponent<Renderer>().sharedMaterial.mainTextureOffset = value;
			else
				GetComponent<Renderer>().material.mainTextureOffset = value;
		}
	}

	void OnEnable() 
	{
		OffsetX = StartOffsetX;
		OffsetY = StartOffsetY;

		originalTextureOffset = currentTextureOffset;

		if (UseX || UseY)
			StartCoroutine(AnimUV());
	}

	void OnDisable()
	{
		StopAllCoroutines();

		currentTextureOffset = originalTextureOffset;
	}



    void OnDestory()
    {
        StopAllCoroutines();

        currentTextureOffset = new Vector2(0,0);
    }


    IEnumerator AnimUV()
	{
        yield return new WaitForSeconds(delay);


        while(true)
        {
            if (UseX)
            {
                OffsetX += SpeedX * Time.deltaTime;
                if (OffsetX >= EndOffsetX)
                {
                    break;
                }
            }
            if (UseY)
            {
                OffsetY += SpeedY * Time.deltaTime;
                if (OffsetY >= EndOffsetY)
                {
                    break;
                }
            }
            currentTextureOffset = new Vector2(OffsetX, OffsetY);

            yield return null;


        }

    }
}