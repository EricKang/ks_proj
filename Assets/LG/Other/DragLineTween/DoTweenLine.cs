using System.Collections.Generic;
using UnityEngine;

using DG.Tweening;

public class DoTweenLine : MonoBehaviour {

    public List<Transform> tr_line;

    public Transform from;
    public Transform to;

    public Camera c;

    private List<Tweener> tw;

    public float speed = 0.1f;
    public float time = 0.8f;

    List<Vector3> path;
    // Use this for initialization
    void Start () {
        path = new List<Vector3>();
        path.Add(from.position);
        path.Add((from.position+ to.position)/2+new Vector3(0.5f,0.5f,0));
        path.Add(to.position);

        tw = new List<Tweener>();

        for (int i=0;i< tr_line.Count; i++)
        {
            var tw2=tr_line[i].DOPath(path.ToArray(), time, PathType.CatmullRom).SetLoops(-1).SetLookAt(to.position).SetDelay(speed * i);
            tw.Add(tw2);
        }
    }
	
	// Update is called once per frame
	void Update () {
		if(Input.GetMouseButtonDown(1))
        {

            Vector3 pos = c.ScreenToWorldPoint(Input.mousePosition);
            to.position = new Vector3(pos.x, pos.y, 0);

            for (int i = 0; i < tw.Count; i++)
            {
                tw[i].Kill();
            }
            tw.Clear();

            List<Vector3> path = new List<Vector3>();
            path.Add(from.position);
            path.Add((from.position + to.position) / 2 + new Vector3(0.5f, 0.5f, 0));
            path.Add(to.position);

            for (int i = 0; i < tr_line.Count; i++)
            {
                tr_line[i].eulerAngles = new Vector3(0,0,0);
                tr_line[i].position = from.position;
                var tw2 = tr_line[i].DOPath(path.ToArray(), time, PathType.CatmullRom).SetLoops(-1).SetLookAt(to.position).SetDelay(speed * i);
                tw.Add(tw2);
            }
        }
    }
}
