using UnityEngine;
using System.Collections;
using UnityEngine.UI;
using System.Collections.Generic;
using WPigSoft;
public class Button_toggle : MonoBehaviour {
	[Tooltip ("Please designate Button which does a toggle.")]public Button TargetButton;
	[Tooltip ("Please designate GameObject where Popopo_txt is added.")]public GameObject TargetObject;
	// Use this for initialization
	void Start () {
		TargetButton.transform.GetComponent<Button> ().enabled = !TargetObject.transform.GetComponent<Popopo_text> ().enabled;
	
	}
	
	// Update is called once per frame
	void Update () {
		TargetButton.transform.GetComponent<Button> ().enabled = !TargetObject.transform.GetComponent<Popopo_text> ().enabled;
	}
}
