using System;
using System.Text;
using UnityEngine;

namespace LG
{
	public partial class GB : MonoBehaviour
	{

		public static void Log(StringBuilder str)
		{
			if (Instance.NeedLog)
			{
				Debug.Log(str);
			}
		}
		public static void Log(Exception str)
		{
			if (Instance.NeedLog)
			{
				Debug.Log(str);
			}
		}
		public static void Log(bool str)
		{
			if (Instance.NeedLog)
			{
				Debug.Log(str);
			}
		}
		public static void Log(long str)
		{
			if (Instance.NeedLog)
			{
				Debug.Log(str);
			}
		}
		public static void Log(int str)
		{
			if (Instance.NeedLog)
			{
				Debug.Log(str);
			}
		}
		public static void Log(string str)
		{
			if (Instance.NeedLog)
			{
				Debug.Log(str);
			}
		}
		public static void LogError(string str)
		{
			if (Instance!=null && Instance.NeedLog)
			{
				Debug.LogError(str);
			}
		}
		public static void LogError(int str)
		{
			if (Instance.NeedLog)
			{
				Debug.LogError(str);
			}
		}
		public static void LogError(bool str)
		{
			if (Instance.NeedLog)
			{
				Debug.LogError(str);
			}
		}


		public bool NeedLog = false;


		public static GB Instance { get; private set; }
		public static bool LockUI { get; set; }
		public static int LockUINum { get; set; }

	}

}


