using System.Collections.Generic;
using UnityEngine;

public class AudioFile
{
    public static readonly Dictionary<string, string> Dic = new Dictionary<string, string>();
    
    public static string SE_APP_COMMON_BUTTON = "Computer_Calculation_Notificaiton_2";

    public static string SE_COMMON_BUTTON = "Hi_Tech_Alert_14";

    public static string SE_DEFAULT = "se_button";

    public static string SE_WARN = "Airy_Star_Burst_Transition";

    public static string SE_SWITCH_TAB = "Clean_Chalk_Coin_2";

    public static string SE_LASER1 = "Icicle_Laser_Notification";

    public static string SE_LASER2 = "Collect_Material_15";

    public static string SE_DIALOG_POP = "Icicle_Laser_Notification";
    
    public static string SE_UI_POP = "uipop";
    
    public static string SE_HOME_ICON_INFO = "Deep_Tone_Bubble_Pop";

    public static string SE_HOME_ICON_LEFT1 = "Airy_Tone_Item_2";

    public static string SE_HOME_ICON_LEFT2 = "Cardboard_Box_Positive_Game_2";

    public static string SE_PROFILE_ICON_DRUG = "Epic_Arcade_Game_Pick_Up";
    
    public static string SE_PLOT_SKIP = "Hi_Tech_Alert_14";
    
    public static string SE_BATTLE_WIN = "shou_skill2";
    public static string SE_SKILL_CUTIN = "se_skill_cutin";
    public static string SE_ALIEN_UI_SOUND_3 = "Alien_UI_Sound_3";
    public static string SE_14= "se14";
    public static string SE_MELODIC_POWER_ON_5= "Melodic_Power_On_5";
    public static string SE_FUTURISTIC_TAB_BUTTON= "Futuristic_Tab_Button";
    public static string SE_GAME_NOTIFICATION_20= "Game_Notification_20";
    public static string SE_CERAMIC_MENU_BUTTON= "Ceramic_Menu_Button";
    public static string SE_3= "se3";
    public static string SE_16= "se16";
    public static string SE_APP_GAME_TECH_BUTTON= "App_Game_Tech_Button";
    public static string SE_BUTTON_NAVIGATION_SELECT_TEAM_21= "Button_Navigation_Select_Team_21";
    public static string SE_DEEP_HITECH_UI_SOUND_4= "Deep_HiTech_UI_Sound_4";
    public static string SE_RELOAD_SKILL= "se_reload_skill";
    public static string SE_ERROR= "Error";
    
    public static string SE_LOW_SUBTLE_DRONE_ALARM= "Low_Subtle_Drone_Alarm";
    public static string SE_RESEARCH_FINISH= "se_research_finish";

    public static string SE_BATTLE_SKILL_CARD = "se_button";
    public static string SE_BATTLE_FAIL="Airy_Star_Burst_Transition";

    public static string SE_EVOUP_SUCCESS= "se_evoup_success";
    public static string SE_EVOUP_FAIL= "Airy_Star_Burst_Transition";

    public static string SE_FILTER_FOLD= "Alien_UI_Sound_3";
    public static string SE_FILTER_UNFOLD= "se_button";

    public static string SE_AWARD_DIALOG_POP = "Icicle_Laser_Notification";

    public static string SE_GET_NEWHERO_1="se_get_newhero_1_2";
    public static string SE_GET_NEWHERO_POP="se_get_newhero_pop";
    public static string SE_TUTORIAL_AWARD_BG="se_tutorial_award_bg";
    public static string SE_TUTORIAL_AWARD_BOX="se_tutorial_award_box";
    public static string SE_BOX_OPEN="se_box_open";
    public static string BGM_MAIN="bgm_main";
    public static string BGM_OP =  "op_bgm";
    public static string BGM_BATTLE_PVE_BOSS="battle_bgm_PVE_BOSS";
    public static string BGM_BATTLE_PVE="battle_bgm_PVE";
    public static string BGM_BATTLE_PVP="battle_bgm_PVP";
    public static string BGM_ENTER_PVE="bgm_enter_pve";


    public static WWW GetWWW(string url)
    {
#if UNITY_IOS 
        url = "file://"+url;
		return new WWW(url.Replace(" ","%20"));
#else
        url = "file:///" + url;
        return new WWW(url);
#endif
    }

    public static AudioClip GetAduioClip(WWW www)
    {
#if UNITY_IOS 
        return www.GetAudioClip(true, false);
#else
        return www.GetAudioClip();
#endif
    }

}