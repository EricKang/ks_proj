using System;
using System.Collections;
using System.Collections.Generic;
using BestHTTP;
using UnityEngine;

public class ResDownloadMgr
{

	public static HTTPRequest ResReq;
	public static void ReSendResReq()
	{
		ResReq.Send();
	}

	public static void ResDownloadReq(string url, OnRequestFinishedDelegate cb)
    {
	    //Debug.Log(url);
	    var req = new HTTPRequest(new Uri(url), HTTPMethods.Get, cb);
	    ResReq = req;
	    req.Timeout = TimeSpan.FromSeconds(60 * 10);
	    req.Send();
    }
}
