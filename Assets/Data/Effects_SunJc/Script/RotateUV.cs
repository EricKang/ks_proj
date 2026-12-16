using UnityEngine;
using System.Collections;

public class RotateUV : MonoBehaviour {

	public float mfSpeed = 10.0f;
	public Vector2 mRotationCenter = new Vector2(0.5f,0.5f);


	void Update()
	{
		Quaternion rot = Quaternion.Euler (0.0f, 0.0f, Time.time * mfSpeed);
		Matrix4x4 m = Matrix4x4.TRS (Vector3.zero, rot, Vector3.one);
		Matrix4x4 t = Matrix4x4.TRS (-mRotationCenter, Quaternion.identity, Vector3.one);
		Matrix4x4 t_inverse = Matrix4x4.TRS (mRotationCenter, Quaternion.identity, Vector3.one);
		GetComponent<Renderer>().sharedMaterial.SetMatrix ("_Rotation", t_inverse * m * t);
	}
}