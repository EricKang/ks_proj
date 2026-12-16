using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;
using DG.Tweening;
using LG;
using LuaInterface;

public class TutoStep : MonoBehaviour {

	private List<TutoStepItem> steps;
	private GameObject go_step;
	private Transform tr_grid;

	private Text tex_title;
	private Text tex_content;

	private Animator anim;
	private UnityAction AfterMovieAction;
	private Animator anim_line;


	// Use this for initialization
	public void Init () {
		steps = new List<TutoStepItem>();
		go_step = transform.Find("grid/TutoBarItem").gameObject;
		go_step.SetActive(false);
		tr_grid = transform.Find("grid");

		tex_title=transform.Find("TutoBar/tt1").GetComponent<Text>();
		tex_content=transform.Find("TutoBar/t1").GetComponent<Text>();

		anim = transform.Find("TutoBar").GetComponent<Animator>();
		anim_line = transform.Find("lines").GetComponent<Animator>();

		anim.gameObject.SetActive(false);
		Show(false);

	}


	public void Show(bool b)
	{
		gameObject.SetActive(b);
		if (b)
		{
			Reset();
		}
	}

	/// <summary>
	/// 重置
	/// </summary>
	public void Reset()
	{
		for (int i = 0; i < steps.Count; i++)
		{
			Destroy(steps[i].gameObject);
		}
		steps.Clear();
		anim.gameObject.SetActive(false);

	}

	/// <summary>
	/// 添加新的step
	/// </summary>
	public void AddStep(string t, UnityAction ua)
	{


		string[] str = t.Split(':');

		tex_title.text = str[0];
		tex_content.text = str[1];

		AfterMovieAction = ua;

		GameObject go = Instantiate(go_step);
		go.SetActive(true);
		go.transform.SetParent(tr_grid);
		go.transform.localScale = new Vector3(1,1,1);
		go.transform.localPosition = new Vector3(0, 0,0);

		TutoStepItem tsi = go.GetComponent<TutoStepItem>();
		tsi.Init();
		tsi.Show(tex_content.text);

		steps.Add(tsi);

		anim.gameObject.SetActive(false);
		anim.gameObject.SetActive(true);
		anim.SetInteger("state",1);
		anim_line.gameObject.SetActive(false);
		anim_line.gameObject.SetActive(true);
		anim_line.SetInteger("state", steps.Count);

        LuaFramework.Util.FixAnimationFrame(anim_line);


        transform.DOScaleZ(1,2.5f).OnComplete(()=> {
			if (AfterMovieAction != null) 
			{
				AfterMovieAction.Invoke();

			}
		});
	}

    /// <summary>
    /// 添加新的step
    /// </summary>
    public void AddStepLua(string t, LuaFunction _onActionEnd)
    {
        //BattleController.ShowAllClider(false);

        string[] str = t.Split(':');

        tex_title.text = str[0];
        tex_content.text = str[1];

        //AfterMovieAction = ua;

        GameObject go = Instantiate(go_step);
        go.SetActive(true);
        go.transform.SetParent(tr_grid);
        go.transform.localScale = new Vector3(1, 1, 1);
        go.transform.localPosition = new Vector3(0, 0, 0);

        TutoStepItem tsi = go.GetComponent<TutoStepItem>();
        tsi.Init();
        tsi.Show(tex_content.text);

        steps.Add(tsi);

        anim.gameObject.SetActive(false);
        anim.gameObject.SetActive(true);
        anim.SetInteger("state", 1);
        anim.enabled = false;
        anim.Update(0f);
        DOTween.Sequence().AppendInterval(0).AppendCallback(() => {
            anim.enabled = true;
        }).Play();


        anim_line.gameObject.SetActive(false);
        anim_line.gameObject.SetActive(true);
        anim_line.SetInteger("state", steps.Count);
        anim_line.enabled = false;
        anim_line.Update(0f);
        DOTween.Sequence().AppendInterval(0).AppendCallback(() => {
            anim_line.enabled = true;
        }).Play();

        /*LuaFramework.Util.FixAnimationFrame(anim);
        LuaFramework.Util.FixAnimationFrame(anim_line);
        */
        transform.DOScaleZ(1, 2.5f).OnComplete(() => {
            if (_onActionEnd != null)
            {
                _onActionEnd.Call();
                //AfterMovieAction.Invoke();
                //BattleController.ShowAllClider(true);
            }
        });
    }

    public void FinishStep()
	{
		if (steps.Count > 0)
		{
			steps[steps.Count - 1].Finish();
		}
	}



}
