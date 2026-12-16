using UnityEngine;
using System.Collections;

public class UVSpriteDetail : MonoBehaviour 
{
	public bool UseX = false;
	public bool UseY = false;

	public float SpeedX = 1.0f;
	public float SpeedY = 1.0f;

	public float StartX = 0.0f;
	public float StartY = 0.0f;

	float OffsetX = 1.0f;
	float OffsetY = 1.0f;

	Vector2 originalTextureOffset;

	Vector2 currentTextureOffset 
	{
		get
		{
			if (Application.isEditor)
            {

                return GetComponent<Renderer>().sharedMaterial.GetTextureOffset("_MaskTex");


                //return GetComponent<Renderer>().sharedMaterial.mainTextureOffset;
            }
            else
            {

                return GetComponent<Renderer>().material.GetTextureOffset("_MaskTex");

                //return GetComponent<Renderer>().material.mainTextureOffset;
            }
        }
		set
		{
			if (Application.isEditor)
            {

                GetComponent<Renderer>().sharedMaterial.SetTextureOffset("_MaskTex", value);

                //GetComponent<Renderer>().sharedMaterial.mainTextureOffset = value;
            }
            else
            {
                GetComponent<Renderer>().material.SetTextureOffset("_MaskTex", value);

                //GetComponent<Renderer>().material.mainTextureOffset = value;
            }
        }
	}

	void OnEnable() 
	{
        


		OffsetX = StartX;
		OffsetY = StartY;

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

        currentTextureOffset = new Vector2(0, 0);
    }

    IEnumerator AnimUV()
	{
		while (true)
		{
			if (UseX)
				OffsetX += SpeedX * Time.deltaTime;

			if (UseY)
				OffsetY += SpeedY * Time.deltaTime;

			currentTextureOffset = new Vector2(OffsetX, OffsetY);

            

            yield return null;			
		}
	}
}