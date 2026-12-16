using UnityEngine;
using System.Collections;
using LG;

public class TextureGyro : MonoBehaviour
{
	//陀螺仪是否存在
	private bool gyroBool;
	//陀螺仪
	private Gyroscope gyro;
	//X轴方向移动的速度参数
	public float xSpeed = 200;
	//X轴方向移动的速度参数
	public float ySpeed = 100;
	//移动方向的三维向量
	private Vector3 directionV3;
	private Vector3 OldPos;
	void Awake()
	{
		//给陀螺仪复制
		gyro = Input.gyro;
		gyro.enabled = true;
		OldPos = transform.localPosition;
		directionV3 = new Vector3(0, 0, 0);
	}


	// Update is called once per frame
	void Update()
	{


		//位置随着陀螺仪重力感应的X轴变化而变化
		directionV3.x = gyro.gravity.x* xSpeed;
		directionV3.y = gyro.gravity.y* ySpeed;

		transform.localPosition = OldPos+directionV3;
		
	}
}
