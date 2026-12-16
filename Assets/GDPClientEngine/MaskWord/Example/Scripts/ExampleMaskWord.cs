using UnityEngine;
using UnityEngine.UI;
using System.Text;
using System;
using System.Net.Sockets;
using GDP.ClientEngine.Plugins;

public class ExampleMaskWord : MonoBehaviour
{
	public InputField input;  // 输入框
	public Text output;  // 输出框
	public Text error;  // 错误提示

	// 用户自定义字库 ID（可以不用）
	// 有效值范围 ID >= 0
	public static int userDefinedDictID = 1;

	// 初始化设置（初始化已包含自动更新标准词库）
	public void TInit()
	{
		try
		{
			DateTime dSt = DateTime.Now;

			// 设置屏蔽字库所有文件的地址目录
			//string dictPath = Application.persistentDataPath + "/默认屏蔽字库.txt";  // 中文名字测试
			string dictPath = Application.persistentDataPath + "/mw_default.txt";  // 建议使用英文
			// IInit 内部不会创建目录结构，请确保目录结构存在！
			//string dictPath = Application.persistentDataPath + "/盛大游戏/辐射避难所OL/mw_default.txt";

			// 设置字典树查找时可忽略的特殊字符
			string specialChars = "-.,，。";
			//string specialChars = "";

			// 设置屏蔽字库服务器地址
			//string dictURL = "http://gdc.taodu.com";  // 无法连接的网址测试！！！
			string dictURL = "http://gdc.jijiagames.com/maskword";  // 可以连接的外网地址
			//string dictURL = "http://172.30.10.155/maskword";  // 可以连接的内网地址

			// 初始化测试
			int res = MaskWord.IInit(specialChars, dictPath, dictURL);  // 默认异步测试
			//int res = MaskWord.IInit(specialChars, dictPath, dictURL, false);  // 同步测试
			//int res = MaskWord.IInit("", "", "");  // 极端测试

			if (res > 0)
			{
				output.text = dictPath + "\n";
				output.text += "Init Success.\n";
				output.text += "0x" + res.ToString("X8") + "\n";
			}
			else
				output.text = "Init Failed.\n";

			// 以下创建自定义字库（可以不用）
			// 文本内容要求 UTF8 无 BOM 格式编码，因为这边解析使用 UTF8 方式解析
			TextAsset dictText = Resources.Load<TextAsset>("UserDefinedDict");
			string selfDictWords = Encoding.UTF8.GetString(dictText.bytes);
			if (MaskWord.ICreateSelfDict(userDefinedDictID, selfDictWords) > 0)
				output.text += "CreateSelfDict Success.\n";
			else
				output.text += "CreateSelfDict Failed.\n";
			Resources.UnloadAsset(dictText);

			DateTime dEd = DateTime.Now;
			TimeSpan ts = dEd - dSt;

			error.text = String.Format("Elapsed: {0:f}ms", ts.TotalMilliseconds);
		}
		catch (Exception e)
		{
			error.text = e.ToString();
		}
	}

	// 示例：查找输入语句是否存在屏蔽字
	public void TSearchWord()
	{
		try
		{
			DateTime dSt = DateTime.Now;

			string targetWord = input.text;
			// 使用默认字库
			output.text = "0x" + MaskWord.ISearchWord(targetWord).ToString("X8");
			// 使用自定义字库（先使用默认字库查找，再使用自定义字库查找）
			//output.text = "0x" + MaskWord.ISearchWord2(targetWord, userDefinedDictID).ToString("X8");

			DateTime dEd = DateTime.Now;
			TimeSpan ts = dEd - dSt;

			error.text = String.Format("Length: {0}\n", targetWord.Length);
			error.text += String.Format("Elapsed: {0:f}ms", ts.TotalMilliseconds);
		}
		catch (Exception e)
		{
			error.text = e.ToString();
		}
	}

	// 示例：替换输入语句中的屏蔽字（不用先调用查找接口）
	public void TReplaceWord()
	{
		try
		{
			DateTime dSt = DateTime.Now;

			string targetWord = input.text;
			string outputWord = "";
			int res = 0;
			// 使用默认字库
			res = MaskWord.IReplaceWord(targetWord, ref outputWord);
			if (res >= 0)
				output.text = outputWord + "\n";
			else
				output.text = "0x" + res.ToString("X8") + "\n";

			// 使用自定义字库（先使用默认字库替换，再使用自定义字库替换）
			//res = MaskWord.IReplaceWord2(targetWord, ref outputWord, userDefinedDictID);
			//if (res >= 0)
			//	output.text = outputWord += "\n";
			//else
			//	output.text = "0x" + res.ToString("X8") + "\n";

			DateTime dEd = DateTime.Now;
			TimeSpan ts = dEd - dSt;

			error.text = String.Format("Length: {0}\n", targetWord.Length);
			error.text += String.Format("Elapsed: {0:f}ms", ts.TotalMilliseconds);
		}
		catch (Exception e)
		{
			error.text = e.ToString();
		}
	}

	public void TGetInitRes()
	{
		int res = MaskWord.IGetInitRes();
		output.text = "0x" + res.ToString("X8") + "\n";
		output.text += MaskWord.init_str_info;
	}

	// 以下通过连接文本服务器，获得字符串
	public void TAutoLoadText()
	{
		try
		{
			Socket s = new Socket(AddressFamily.InterNetwork, SocketType.Stream, ProtocolType.Tcp);
			s.Connect("10.246.60.153", 8810);

			byte[] msg = Encoding.UTF8.GetBytes("This is a test.中文测试");
			s.Send(msg);

			int lenNovel = 0;
			byte[] bytesNovel = new byte[1024 * 1024 * 4];
			for (int i = 0; i < 1024 * 1024 * 4; ++i)
				bytesNovel[i] = 0;
			byte[] bytes = new byte[1024 * 4];
			int len = 0;
			do
			{
				len = s.Receive(bytes);
				for (int i = 0; i < len; ++i)
					bytesNovel[lenNovel++] = bytes[i];
			} while (len != 0);

			byte[] bytesDebug = new byte[32];
			for (int i = 0; i < 32; ++i)
				bytesDebug[i] = bytesNovel[i];

			//string strFromNovel = Encoding.GetEncoding("gb2312").GetString(bytesNovel);
			string strFromNovel = Encoding.UTF8.GetString(bytesNovel);
			input.text = strFromNovel;

			{
				bool s_con = false;
				bool part1 = s.Poll(1000, SelectMode.SelectRead);
				bool part2 = (s.Available == 0);
				if (part1 && part2)
					s_con = false;
				else
					s_con = true;

				if (s_con)
				{
					s.Shutdown(SocketShutdown.Both);
				}
			}
			s.Close();
		}
		catch (Exception e)
		{
			error.text = e.ToString();
		}
	}
}
