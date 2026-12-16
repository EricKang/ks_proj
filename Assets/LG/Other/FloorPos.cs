using System.Collections;
using System.Collections.Generic;
using LG;
using UnityEngine;

public class FloorPos : MonoBehaviour
{

	public Transform tr;
	public float basePosY = 359;
	public float per = 0.2f;

	public float perX = 0.6f;

	// Update is called once per frame
	void Update ()
	{
		Vector3 pos = tr.localPosition + new Vector3(150 * perX+ tr.position.x*100, basePosY, 0);
		//Vector3 pos = tr.localPosition + new Vector3(PveController.Instance.Big_Event.EDPanel.XOffSet* perX,  basePosY,0);
		Vector3 pos2 = new Vector3(pos.x, pos.y* per, pos.z);
		 transform.localPosition= pos2;
	}
}
