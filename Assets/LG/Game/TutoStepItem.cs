using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
public class TutoStepItem : MonoBehaviour {
	private Animator anim;
	private Text tex_title;
	private Text tex_content;


	// Use this for initialization
	public void Init () {
		anim = transform.GetComponent<Animator>();
		tex_title = transform.Find("wct1").GetComponent<Text>();
	}
	
	// Update is called once per frame
	public void Show (string tex) {
		anim.SetInteger("state",1);
		tex_title.text = tex;
	}

	// Update is called once per frame
	public void Finish()
	{
		anim.SetInteger("state", 2);
	}
}
