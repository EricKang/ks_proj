using UnityEngine;

public class RandomTransform : MonoBehaviour {

	public Vector3 rotateFrom = Vector3.zero;
	public Vector3 rotateTo = Vector3.zero;
	public Vector3 scaleFrom = Vector3.one;
	public Vector3 scaleTo = Vector3.one;
	
	void OnEnable()
	{
		var r = new Vector3(Random.Range(rotateFrom.x, rotateTo.x), 
							Random.Range(rotateFrom.y, rotateTo.y),
							Random.Range(rotateFrom.z, rotateTo.z) );
		var rot = gameObject.transform.localRotation;
		rot.eulerAngles = r;
		gameObject.transform.localRotation = rot;
		
		var s = new Vector3(Random.Range(scaleFrom.x, scaleTo.x), 
		                    Random.Range(scaleFrom.y, scaleTo.y),
		                    Random.Range(scaleFrom.z, scaleTo.z) );
		gameObject.transform.localScale = s;
	}
}
