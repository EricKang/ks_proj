using LitJson;
using System.Collections.Generic;
using UnityEngine;

public class GameConfig
{
    public static string StreamAssetsPath="";

    //public static float NormalTimeScale = 1.3f;
    public static float NormalTimeScale = 1.0f;
    public static float MaxTimeScale = 2.0f;
    //public static float TimeScale = 1.3f;
    public static float TimeScale = 1.0f;

	/// <summary>
	/// 音效开关
	/// </summary>
    public static int SE_KG = 1;
	/// <summary>
	/// bgm开关
	/// </summary>
    public static int BGM_KG = 1;
	/// <summary>
	/// cv开关
	/// </summary>
	public static int VOICE_KG = 1;

	/// <summary>
	/// 整体音量
	/// </summary>
	public static float ALL_vol = 1.0f;
	/// <summary>
	/// BGM音量
	/// </summary>
	public static float BGM_vol = 0.6f;
	/// <summary>
	/// 音效音量
	/// </summary>
	public static float SE_vol = 1.0f;
	/// <summary>
	/// cv音量
	/// </summary>
	public static float VOICE_vol = 1.0f;
	/// <summary>
	/// 画面表现等级
	/// </summary>
	public static int Effect_lv = 1;



	public static string FilePath;
    public static string Platform;


	public static void LoadSetting()
	{
		int haveSetting = PlayerPrefs.GetInt("Setting");
		if (haveSetting == 0)
		{
			SaveSetting();
			
		}
		else
		{
			ALL_vol = PlayerPrefs.GetFloat("ALL_vol");
			BGM_vol = PlayerPrefs.GetFloat("BGM_vol");
			SE_vol = PlayerPrefs.GetFloat("SE_vol");
			VOICE_vol = PlayerPrefs.GetFloat("VOICE_vol");
			Effect_lv = PlayerPrefs.GetInt("Effect_lv");


		}
		AudioManager.Instance.SetVol();
		VoiceManager.Instance.SetVol();
		SeManager.Instance.SetVol();
	}

	public static void SaveSetting()
	{
		PlayerPrefs.SetInt("Setting",1);
		PlayerPrefs.SetFloat("ALL_vol", ALL_vol);
		PlayerPrefs.SetFloat("BGM_vol", BGM_vol);
		PlayerPrefs.SetFloat("SE_vol", SE_vol);
		PlayerPrefs.SetFloat("VOICE_vol", VOICE_vol);
		PlayerPrefs.SetInt("Effect_lv", Effect_lv);
	}

}
