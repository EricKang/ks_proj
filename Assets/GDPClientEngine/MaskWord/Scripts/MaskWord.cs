using System;
using System.Threading;
using System.Collections.Generic;

// V 3.0.1
// 版本历史
// V 3.0.0：改为纯 C# 
// V 3.0.1：GDP 名空间修改
// V 3.0.2：dictURL 域名修改

// 需修改上传屏蔽字库请联系 游戏技术中心-沈煜（服务器开发）
namespace GDP.ClientEngine.Plugins
{
	public static partial class MaskWord
	{
		/* 错误编码 */
		private static int kOK		= unchecked((int)0x00000001);
		private static int kWaiting = unchecked((int)0x00000100);  // 屏蔽字库正在异步处理中

		private static int kSelfDictIdError	= unchecked((int)0x80000001);  // 自定义字库 id 错误
		private static int kLocalDictError	= unchecked((int)0x80000002);  // 读取本地字库失败
		private static int kInitializeError = unchecked((int)0x80000003);  // 屏蔽字库未初始化
		private static int kExceptionError	= unchecked((int)0x80100000);  // C# 异常
		private static int kKernelInitError = unchecked((int)0x80200000);  // 核心AC自动机正在初始化中，无法提供服务

		public static string init_str_info = "";

		/// <summary>
		/// 获取异步初始化结果
		/// </summary>
		/// <returns>==1 表示成功; <=0 表示失败，具体值为 error code</returns>
		public static int IGetInitRes()
		{
			return init_res;
		}

		/// <summary>
		/// 初始化接口
		/// </summary>
		/// <param name="specialChars">查找、替换时可忽略的特殊字符（可以为空）</param>
		/// <param name="stdDictFile">屏蔽字库所在文件的路径（如果空的话，则会存放在内存中。项目中不建议这么做！）</param>
		/// <param name="dictURL">屏蔽字库服务器地址</param>
		/// <param name="async">是否使用异步线程加载</param>
		/// <returns>==1 表示成功; <=0 表示失败，具体值为 error code</returns>
		public static int IInit(string specialChars, string stdDictFile, string dictURL, bool async=true)
		{
			init_res		= kKernelInitError;
			init_str_info	= "";

			Thread thread = new Thread(() =>
			{
				Init(specialChars, stdDictFile);
				if (init_res == kOK) init_str_info = "Read Local Dict OK.\n";
				else init_str_info = "Read Local Dict Error.\n";

				try
				{
					string md5 = GetHttpContent(dictURL + "/md5");
					if (IsStandardDicNewest(md5)==false
						|| init_res == kLocalDictError)  // 本地字库有问题也尝试重新下载
					{
						init_str_info += "Local Dict is Old.\n";

						string dictContent = GetHttpContent(dictURL + "/data");
						DownloadNewestStdDict(dictContent);
					}
					else
					{
						init_str_info += "In Memory Dict is New.\n";
						init_res = kOK;
					}
				}
				catch (Exception e)
				{
					init_str_info += "Maybe Http Exception.\n";
					init_str_info += e.ToString();
					init_res = kExceptionError;
				}
			});
			thread.Start();
			if (!async)
			{
				thread.Join();
				return init_res;
			}
			return kWaiting;
		}

		/// <summary>
		/// 删除自定义字库
		/// </summary>
		/// <param name="id">删除编号为 id 的自定义字库</param>
		/// <returns>==1 表示成功; ==0 表示失败</returns>
		public static int IDelSelfDict(int id)
		{
			if (id < 0) return kSelfDictIdError;

			if (dicID2SS.ContainsKey(id))
				dicID2SS.Remove(id);
			return kOK;
		}

		/// <summary>
		/// 创建自定义字库
		/// </summary>
		/// <param name="id">创建编号为 id 的自定义字库</param>
		/// <param name="selfDictWords">\n 或者 \r\n 分割的单词组</param>
		/// <returns>==1 表示成功; <0 表示失败，具体值为 error code</returns>
		public static int ICreateSelfDict(int id, string selfDictWords)
		{
			if (id < 0) return kSelfDictIdError;

			string[] words = selfDictWords.Split(new char[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
			dicID2SS[id] = new StringSearch(words);
			return kOK;
		}

		/// <summary>
		/// 查找屏蔽字接口
		/// </summary>
		/// <param name="targetString">需要查找的字符串（使用默认字库）</param>
		/// <returns>==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字; <0 表示失败，具体值为 error code</returns>
		public static int ISearchWord(string targetString)
		{
			if (init_res == kKernelInitError) return kKernelInitError;
			if (string_search == null) return kInitializeError;

			FilterSpecialChars(ref targetString);
			bool result = string_search.ContainsAny(targetString);
			return result==true ? 1 : 0;
		}

		/// <summary>
		/// 查找屏蔽字接口
		/// </summary>
		/// <param name="targetString">需要查找的字符串（先使用默认字库查找，再使用自定义字库查找）</param>
		/// <param name="id">使用编号为 id 的自定义字库</param>
		/// <returns>==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字; <0 表示失败，具体值为 error code</returns>
		public static int ISearchWord2(string targetString, int id)
		{
			if (init_res == kKernelInitError) return kKernelInitError;
			if (string_search == null) return kInitializeError;

			FilterSpecialChars(ref targetString);
			bool result = string_search.ContainsAny(targetString);
			if (result == true) return 1;

			StringSearch ss = null;
			if (dicID2SS.TryGetValue(id, out ss))
				result = ss.ContainsAny(targetString);
			return result==true ? 1 : 0;
		}

		/// <summary>
		/// 替换屏蔽字接口
		/// </summary>
		/// <param name="targetString">需要查找的字符串（使用默认字库）</param>
		/// <param name="replacedString">替换后的字符串</param>
		/// <returns>==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字; <0 表示失败，具体值为 error code</returns>
		public static int IReplaceWord(string targetString, ref string replacedString)
		{
			return IReplaceWordEx(targetString, ref replacedString, '*');
		}

		/// <summary>
		/// 替换屏蔽字接口
		/// </summary>
		/// <param name="targetString">需要查找的字符串（先使用默认字库查找，再使用自定义字库查找）</param>
		/// <param name="replacedString">替换后的字符串</param>
		/// <param name="id">使用编号为 id 的自定义字库</param>
		/// <returns>==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字; <0 表示失败，具体值为 error code</returns>
		public static int IReplaceWord2(string targetString, ref string replacedString, int id)
		{
			return IReplaceWordEx2(targetString, ref replacedString, '*', id);
		}

		/// <summary>
		/// 替换屏蔽字接口
		/// </summary>
		/// <param name="targetString">需要查找的字符串（使用默认字库）</param>
		/// <param name="replacedString">替换后的字符串</param>
		/// <param name="replaced_char">使用该字符替换屏蔽字</param>
		/// <returns>==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字; <0 表示失败，具体值为 error code</returns>
		public static int IReplaceWordEx(string targetString, ref string replacedString, char replaced_char)
		{
			if (init_res == kKernelInitError) return kKernelInitError;
			if (string_search == null) return kInitializeError;

			replacedString = targetString;

			char[] refChAr = FilterSpecialChars(ref replacedString);
			int result = ReplaceWordExBase(ref replacedString, replaced_char, string_search);
			if (result == 0)
			{
				replacedString = targetString;
				return 0;  // 没有发现屏蔽字
			}
			RestoreSpecialChars(ref replacedString, refChAr);
			return 1;
		}

		/// <summary>
		/// 替换屏蔽字接口
		/// </summary>
		/// <param name="targetString">需要查找的字符串（先使用默认字库查找，再使用自定义字库查找）</param>
		/// <param name="replacedString">替换后的字符串</param>
		/// <param name="replaced_char">使用该字符替换屏蔽字</param>
		/// <param name="id">使用编号为 id 的自定义字库</param>
		/// <returns>==1 表示发现屏蔽字; ==0 表示没有发现屏蔽字; <0 表示失败，具体值为 error code</returns>
		public static int IReplaceWordEx2(string targetString, ref string replacedString, char replaced_char, int id)
		{
			if (init_res == kKernelInitError) return kKernelInitError;
			if (string_search == null) return kInitializeError;

			StringSearch ss_user = null;
			if (dicID2SS.TryGetValue(id, out ss_user) == false)
				return kSelfDictIdError;

			replacedString = targetString;

			char[] refChAr = FilterSpecialChars(ref replacedString);
			int result = ReplaceWordExBase(ref replacedString, replaced_char, string_search);
			result += ReplaceWordExBase(ref replacedString, replaced_char, ss_user);
			if (result == 0)
			{
				replacedString = targetString;
				return 0;  // 没有发现屏蔽字
			}
			RestoreSpecialChars(ref replacedString, refChAr);
			return 1;
		}
	}
}
