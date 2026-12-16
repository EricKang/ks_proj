using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Threading;
using LG;
using UnityEngine;
using UnityEngine.UI;
using Util = LuaFramework.Util;

public class TestDownLoad : MonoBehaviour
{
	private static bool finishDL;


	List<string> update_list = null;
	private object update_list_o = new object();

	string thread_dataPath;
	Dictionary<string, string> thread_update_file_dic;

	protected static bool initialize = false;
	private List<string> downloadFiles = new List<string>();
	int downloadedcount = 0;

	public Slider slider;

	void Awake()
	{
		StartCoroutine(OnUpdateResource());
	}

	public IEnumerator OnUpdateResource()
    {

	    string url = "http://47.103.25.86/20191023_JP_Android";
#if UNITY_ANDROID
		url = url + "/Android/";
#endif

#if UNITY_IOS
            url = url + "/IOS/";
#endif


		//读取包外的
		byte[] file_bytes = File.ReadAllBytes(Util.DataPath2 + "files.txt");

		string str_files = System.Text.Encoding.UTF8.GetString(file_bytes);

		Dictionary<string, string> org_file_dic = new Dictionary<string, string>();
		if (!string.IsNullOrEmpty(str_files))
		{
			//Debug.Log("str_files2:"+ str_files);
			string[] files_org = str_files.Split('\n');//File.ReadAllLines(str_files);
			//Debug.Log("files_org length:" + files_org.Length);
			foreach (var file in files_org)
			{
				if (string.IsNullOrEmpty(file)) continue;
				string[] fs = file.Split('|');
				org_file_dic[fs[0]] = fs[1];
			}
		}
		Debug.Log("org_file_dic.Count:" + org_file_dic.Count);


		var wait = new WaitUntil(() => finishDL);

		//新的下载方法开始
		finishDL = false;
		string listUrl = url + "files.txt";
		string filesText = null;
		ResDownloadMgr.ResDownloadReq(listUrl, (req, resp) =>
		{
			if (resp != null && resp.IsSuccess)
			{
				filesText = resp.DataAsText;
				//Debug.Log(filesText);
				finishDL = true;
			}
			else
			{
				ResDownloadMgr.ReSendResReq();
			}
		});
		yield return wait;
		//新的下载方法结束

		//Debug.Log("str_files3:" + filesText);
		string[] files_new = filesText.Split('\n');
		Dictionary<string, string> new_file_dic = new Dictionary<string, string>();
		foreach (var file in files_new)
		{
			if (string.IsNullOrEmpty(file)) continue;
			string[] fs = file.Split('|');
			new_file_dic[fs[0]] = fs[1];
		}

		Dictionary<string, string> update_file_dic = new Dictionary<string, string>();

		foreach (var new_dic in new_file_dic)
		{

			if (!org_file_dic.ContainsKey(new_dic.Key))
			{
				update_file_dic[new_dic.Key] = new_dic.Value;
			}
			else
			{

				if (!org_file_dic[new_dic.Key].Equals(new_dic.Value))
				{
					update_file_dic[new_dic.Key] = new_dic.Value;
				}
			}

			//update_file_dic[new_dic.Key] = new_dic.Value;//临时
		}

		string dataPath = Util.DataPath2;  //数据目录
		if (!Directory.Exists(dataPath))
		{
			Directory.CreateDirectory(dataPath);
		}


		this.update_list = null;


		this.thread_dataPath = dataPath;
		this.thread_update_file_dic = update_file_dic;

		Thread recvThread = new Thread(this.GetUpdateList);
		recvThread.IsBackground = true;
		recvThread.Start();



		while (true)
		{
			lock (this.update_list_o)
			{
				if (this.update_list != null)
				{
					Debug.LogError("this.update_list != null");
					break;
				}
			}

			yield return new WaitForSeconds(0.1f);
			//Debug.Log("after download ok :" + fileUrl);
		}


		//新的下载方法开始
		slider.maxValue = update_list.Count;
		slider.minValue = 0;
		slider.value = 0;


		List<List<string>> threadlist = new List<List<string>>();

		int thread_count = 5;// 5个线程下载
		for (int i = 1; i <= thread_count; i++)
		{
			threadlist.Add(new List<string>());
		}

		int thread_idx = 0;
		for (int i = 0; i < update_list.Count; i++)
		{
			//var wait = new WaitUntil(() => finishDL);
			finishDL = false;


			string tmp = update_list[i];
			//Debug.Log("tmp>>>:" + tmp);
			string fileUrl = url + tmp + "";
			string localfile = (dataPath + tmp).Trim();

			string path = Path.GetDirectoryName(localfile);
			if (!Directory.Exists(path))
			{
				Directory.CreateDirectory(path);
			}

			threadlist[thread_idx].Add(fileUrl + "|" + localfile);


			thread_idx = thread_idx + 1;
			if (thread_idx >= thread_count)
			{
				thread_idx = 0;
			}


		}

		for (int i = 1; i <= thread_count; i++)
		{
			Thread recvThreadDownload = new Thread(this.AsyncDownloadFile);
			recvThreadDownload.IsBackground = true;
			recvThreadDownload.Start(threadlist[i - 1]);
		}

		while (true)
		{
			lock (update_list_o)
			{
				slider.value = downloadedcount;
				if (downloadedcount >= update_list.Count)
				{
					Debug.LogError("downloadedcount >= update_list.Count");
					break;
				}
			}

			
			yield return new WaitForSeconds(0.1f);

		}


		Debug.Log("DownloadBox.Hide()");
		//新的下载方法结束




		Debug.Log("OnResourceInited()");


		yield return 0;
    }

	void AsyncDownloadFile(object filemixlist)
	{
		List<string> filemixlistres = (List<string>)filemixlist;

		Debug.Log("filemixlistres.Count:" + filemixlistres.Count);

		for (int i = 0; i < filemixlistres.Count; i++)
		{


			string tmpfile = filemixlistres[i];

			string[] arr = tmpfile.Split('|');
			string fileUrlStr = arr[0];
			string localfileStr = arr[1];

			/*
			lock (update_list_o)
			{
				downloadedcount = downloadedcount + 1;
			}
			*/

			
			Debug.LogError(fileUrlStr);
			WWW t_WWW = new WWW(fileUrlStr);
			while (true)
			{


				if (t_WWW.error != null)
				{
					Debug.Log("fileUrlStr Error:" + fileUrlStr);
					t_WWW = new WWW(fileUrlStr);
					continue;
				}

				if (t_WWW.isDone)
				{

					File.WriteAllBytes(localfileStr, t_WWW.bytes);

					lock (update_list_o)
					{
						downloadedcount = downloadedcount + 1;
					}

					break;
				}

			}
		


		}


	}


	void GetUpdateList()
    {
	    List<string> update_list = new List<string>();

	    foreach (var up_dic in thread_update_file_dic)
	    {
		    string localfile = (thread_dataPath + up_dic.Key).Trim();
		    if (File.Exists(localfile))
		    {
			    string localMd5 = Util.md5file(localfile);
			    if (!up_dic.Value.Trim().Equals(localMd5.Trim()))
			    {
				    update_list.Add(up_dic.Key);
			    }
		    }
		    else
		    {
			    update_list.Add(up_dic.Key);
		    }

	    }
	    lock (update_list_o)
	    {
		    this.update_list = update_list;
	    }
		Debug.LogError("GetUpdateList() Finish");

    }



}
