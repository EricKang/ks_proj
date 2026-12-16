using System;
using System.IO;
using System.Net;
using System.Text;
using System.Collections.Generic;
using System.Security.Cryptography;

using UnityEngine;

namespace GDP.ClientEngine.Plugins
{
	public partial class MaskWord
	{
		// HttpWebResponse.GetResponse() 会抛出异常
		private static string GetHttpContent(string strURL)
		{
			// Create a request for the URL.         
			WebRequest request = WebRequest.Create(strURL);
			// Gets or sets the length of time, in milliseconds, before the request times out.
			request.Timeout = 3 * 1000;
			// If required by the server, set the credentials.
			request.Credentials = CredentialCache.DefaultCredentials;

			// Get the response.
			HttpWebResponse response = (HttpWebResponse)request.GetResponse();
			// Get the stream containing content returned by the server.
			Stream dataStream = response.GetResponseStream();

			// Open the stream using a StreamReader for easy access.
			StreamReader reader = new StreamReader(dataStream);
			// Read the content. 
			string responseFromServer = reader.ReadToEnd();

			// Cleanup the streams and the response.
			reader.Close();
			dataStream.Close();
			response.Close();
			return responseFromServer;
		}

		private static volatile int init_res = kInitializeError;  // 初始值设为 未初始化

		// 对应 http://xxx.xxx.xxx/md5 路径下的结构
		[Serializable]
		private class Md5Info
		{
			public string version;
			public string md5;
		}

		// 对应 http://xxx.xxx.xxx/data 路径下的结构
		[Serializable]
		private class DictInfo
		{
			public string version;
			public string md5;
			public string data;
		}

		private static string std_dict_file;  // 本地屏蔽字库路径
		private static string special_chars;  // 可忽略的特殊字符
		private static DictInfo dictInfo = null;
		private static StringSearch string_search = null;  // 默认的 高速字符串搜索结构
		private static Dictionary<int, StringSearch> dicID2SS =
			new Dictionary<int, StringSearch>();  // 自定义的 高速字符串搜索结构

		private static MD5 md5Hash = MD5.Create();

		// 从成员变量 dictInfo.data 中构建默认 string_search
		private static void InitFromDictInfo()
		{
			string[] maskwords = dictInfo.data.Split(new char[] { '\n' }, StringSplitOptions.RemoveEmptyEntries);
			string_search.Keywords = maskwords;
		}

		// 从 DefaultDict.cs 中初始化成员变量 dictInfo
		private static void InitFromDefaultDict()
		{
			string default_dict_str = Encoding.UTF8.GetString(default_dict);
			dictInfo = JsonUtility.FromJson<DictInfo>(default_dict_str);
			InitFromDictInfo();
		}

		private static void Init(string specialChars, string stdDictFile)
		{
			std_dict_file	= stdDictFile;
			special_chars	= specialChars;
			dictInfo		= null;
			string_search	= new StringSearch();
			dicID2SS.Clear();

			// 读取 std_dict_file 文件
			try
			{
				FileStream fs = new FileStream(std_dict_file, FileMode.Open, FileAccess.Read);
				byte[] bytes = new byte[fs.Length];
				int numBytesToRead = (int)fs.Length;
				int numBytesRead = 0;
				while (numBytesToRead > 0)
				{
					// Read may return anythong from 0 to numBytesToRead
					int n = fs.Read(bytes, numBytesRead, numBytesToRead);
					if (n == 0) break;
					numBytesRead += n;
					numBytesToRead -= n;
				}
				fs.Close();

				string dict_str = Encoding.UTF8.GetString(bytes);
				// 从 std_dict_file 文件中初始化 dictInfo
				dictInfo = JsonUtility.FromJson<DictInfo>(dict_str);
				InitFromDictInfo();
				init_res = kOK;  // 设置初始化状态
			}
			catch (Exception e)
			{
				// 读取 std_dict_file 出现错误（可能是第一次启动）
				// 尝试从 default_dict 读取
				InitFromDefaultDict();
				init_res = kLocalDictError;  // 设置初始化状态
			}
		}

		private static bool IsStandardDicNewest(string md5Content)
		{
			Md5Info md5Info = JsonUtility.FromJson<Md5Info>(md5Content);
			// 当前 dictInfo 中 data 的 MD5 判断
			byte[] data = md5Hash.ComputeHash(Encoding.UTF8.GetBytes(dictInfo.data));
			// 判断 MD5 是否相等
			// Create a new StringBuilder to collect the bytes and create a string
			StringBuilder sBuilder = new StringBuilder();
			// Loop through each byte of the hashed data and format each one as a hexadecimal string
			for (int i = 0; i < data.Length; ++i)
				sBuilder.Append(data[i].ToString("x2"));
			// Create a StringComparer and compare the hashes
			StringComparer comparer = StringComparer.OrdinalIgnoreCase;
			if (0 == comparer.Compare(md5Info.md5, sBuilder.ToString()))
				return true;
			return false;
		}

		// 保存从 http 下载下来的最新的屏蔽字库
		// 最新的字库将在下次启动时加载，本次不加栽
		private static void DownloadNewestStdDict(string dictContent)
		{
			// Validate data's MD5 value（暂时忽略）
			// 写入 std_dict_file 文件
			try
			{
				FileStream fs = new FileStream(std_dict_file, FileMode.Create, FileAccess.Write);
				fs.Write(Encoding.UTF8.GetBytes(dictContent), 0, Encoding.UTF8.GetByteCount(dictContent));
				fs.Close();
			}
			catch (Exception e)
			{
			}
		}

		private static char[] FilterSpecialChars(ref string targetString)
		{
			if (string.IsNullOrEmpty(special_chars)) return null;

			char[] targetChAr = targetString.ToCharArray();
			char[] filtedTargetChAr = new char[targetChAr.Length];
			char[] refChAr = new char[targetChAr.Length];

			int filtedTargetChArLen = 0;
			for (int i = 0; i < targetChAr.Length; ++i)
			{
				if (special_chars.IndexOf(targetChAr[i]) != -1)
					refChAr[i] = targetChAr[i];
				else
				{
					refChAr[i] = '\0';
					filtedTargetChAr[filtedTargetChArLen] = targetChAr[i];
					++filtedTargetChArLen;
				}
			}
			targetString = new string(filtedTargetChAr, 0, filtedTargetChArLen);
			return refChAr;
		}

		private static void RestoreSpecialChars(ref string targetString, char[] refChAr)
		{
			if (string.IsNullOrEmpty(special_chars)) return;

			Debug.Assert(targetString.Length <= refChAr.Length);
			char[] targetChAr = targetString.ToCharArray();
			char[] oriTargetChAr = new char[refChAr.Length];

			int count = 0;
			for (int i = 0; i < refChAr.Length; ++i)
			{
				if (refChAr[i] != '\0')
					oriTargetChAr[i] = refChAr[i];
				else
				{
					oriTargetChAr[i] = targetChAr[count];
					++count;
				}
			}
			targetString = new string(oriTargetChAr);
		}

		// ==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字
		private static int ReplaceWordExBase(ref string str, char replaced_char, StringSearch ss)
		{
			StringSearchResult[] ssrArray = ss.FindAll(str);
			if (ssrArray.Length == 0)
				return 0;

			char[] charArray = str.ToCharArray();
			for (int i = 0; i < ssrArray.Length; ++i)
				for (int j = 0; j < ssrArray[i].Keyword.Length; ++j)
					charArray[ssrArray[i].Index + j] = replaced_char;
			str = new string(charArray);
			return 1;
		}
	}
}
