using System;
using System.Collections;
using System.Collections.Generic;
using DG.Tweening;
using LG;
using UnityEngine;
using UnityEngine.UI;

public class ComicBox : MonoBehaviour
{
	private JButton btnLeft;
	private JButton btnRight;

	public Text tip;

	public Sprite[] sps;
	public string[] tips;

    private Image img;
    private Image img_2;

    public static ComicBox Instance;

	private int ImgIdx;
	private int TipIdx;

	private List<GameObject> grids;

	public GameObject go_grid;
	private Tweener tw;

    private Tweener ImgTw;

    // Use this for initialization
    private void Awake ()
	{
		Instance = this;
#if JP || JP_IOS
        tips = new string[15];
        tips[0] = "体力補給は1日3回受領可能、ぜひお忘れなく受け取ってください";
        tips[1] = "特殊条件達成でクリアすると、追加で無償コアキーなどの特別報酬を獲得できます";
        tips[2] = "チーム編成とキャラ位置の配置は戦闘の流れを決めることもあるため、ぜひご注意ください";
        tips[3] = "相関関係を合理的利用すると、不利な局面を逆転させることも可能です";
        tips[4] = "基地の建設は長期的な利益に繋がります。基地のレベルを上げると得られる報酬も増えます";
        tips[5] = "コンテンツ毎に適性を持つ通感者がいるため、レア度など気にせず状況に応じて育成しましょう";
        tips[6] = "記憶装置を強化し装備することで通感者のステータスを向上させることができます。";
        tips[7] = "同名記憶装置や強化素材を消費するとこで、記憶装置の星数を上げることができます。";
        tips[8] = "通感者にスキル-特性強化を行うことで、従来と異なる場面で活躍できる場合もあります";
        tips[9] = "異なる職業にそれぞれの攻撃範囲と移動範囲があります。キャラの詳細情報画面で確認可能です";
        tips[10] = "異なる職業にそれぞれの攻撃範囲と移動範囲があります。キャラの詳細情報画面で確認可能です";
        tips[11] = "毎日任務は毎日の0時に更新されます。完了任務がある場合、ぜひ’更新前に報酬受領してください";
        tips[12] = "救助ミッションの途中でミスなどが発生した場合、画面左上の更新ボタンで、全キャラの状態や階層数のリセットができます（更新可能回数は毎週月曜０時にリセット）";
        tips[13] = "キャラの好感度を一定まで上げると、基地の宿舎で専用記憶装置を開放することができます";
        tips[14] = "特殊な天気や地形で戦闘を行う場合もあるため、慎重に行動しましょう";

#elif EN || EN_IOS

        tips = new string[15];
        if (NativeCenter.Instance.GetCurrentLan().Equals("Thai"))
        {

            tips[0] = "แต่ละวันสามารถรับเสบียงกำลังกายได้มากสุด 3 ครั้ง ผู้บัญชาการโปรดรับให้ทันเวลา";
            tips[1] = "บรรลุเงื่อนไขผ่านด่านพิเศษ จะได้รับรางวัลพิเศษกุญแจแกนเพิ่มเติม";
            tips[2] = "การจับคู่และตำแหน่งของทีมจะกำหนดทิศทางของสถานการณ์ต่อสู้ได้ ผู้บัญชาการโปรดระวังให้มากๆ";
            tips[3] = "ใช้ระบบแพ้ชนะอนุภาคพิเศษอย่างเหมาะสม จะมีเอฟเฟกต์ในการพลิกสถานการณ์ต่อสู้";
            tips[4] = "สร้างฐานจะได้รับรายได้อย่างต่อเนื่อง อัตรารายได้จะเพิ่มขึ้นตามเลเวลฐาน";
            tips[5] = "ผู้เชื่อมสัมผัสระดับหายากต่างกันจะเหมาะกับการเล่นที่ต่างกัน ผู้บัญชาการสามารถดำเนินการพัฒนาได้ตามความต้องการ";
            tips[6] = "อัปเลเวลเวทมนตร์และติดตั้ง จะสามารถเพิ่มพลังต่อสู้ของผู้เชื่อมสัมผัสได้จำนวนมาก";
            tips[7] = "ใช้เวทมนตร์ชื่อเดียวกันและวัสดุ สามารถเพิ่มระดับดาวของเวทมนตร์ได้";
            tips[8] = "ทำการดัดแปลงอนุภาคพิเศษต่อผู้เชื่อมสัมผัส จะมอบความสามารถในการต่อสู้พิเศษให้กับผู้เชื่อมสัมผัสได้";
            tips[9] = "อาชีพต่างกันจะมีขอบเขตโจมตีและขอบเขตเคลื่อนที่ต่างกัน ผู้บัญชาการสามารถทำการยืนยันได้ที่หน้าข้อมูลตัวละคร";
            tips[10] = "ใช้สกิลทั่วไปของทีมอย่างคล่องแคล่ว เพื่อรับมือกับกลยุทธ์ที่ต่างกัน!";
            tips[11] = "เควสประจำวันจะรีเฟรชทุกวัน 00:00 น. ผู้บัญชาการโปรดทำและรับรางวัลให้ทันเวลา";
            tips[12] = "ในปฏิบัติการช่วยเหลือ สามารถรีเซ็ตสถานะตัวละครทั้งหมดและชั้นผ่านด่านได้ด้วยตนเอง (แต่ละวันมีโอกาส 1 ครั้ง)";
            tips[13] = "หลังจากเลเวลค่ามิตรภาพของผู้เชื่อมสัมผัสตรงตามความต้องการแล้ว สามารถเปิดใช้เวทมนตร์ประจำตัว ได้ที่หอพักของฐาน";
            tips[14] = "การต่อสู้ส่วนหนึ่งอาจจะพบกับอากาศหรือภูมิประเทศที่พิเศษ ผู้บัญชาการโปรดรับมือด้วยความระมัดระวัง";


        }
        else if (NativeCenter.Instance.GetCurrentLan().Equals("Chinese")) {
            tips[0] = "每八小时可回复一次体力补给，请指挥官及时领取。";
            tips[1] = "达成特殊通关条件，可额外获得核心秘钥等特殊奖励。";
            tips[2] = "队伍的搭配及站位将决定战局的走向，请指挥官多多注意。";
            tips[3] = "合理利用异质相克系统，将起到扭转战局的效果。";
            tips[4] = "建设基地可获得持续性收益，收益率会将随着基地等级提升而增加。";
            tips[5] = "不同稀有度的通感者适用于不同玩法，指挥官可根据需求进行培养。";
            tips[6] = "提升纪年等级并装备，能够大幅提升通感者的战斗力。";
            tips[7] = "消耗同名纪年与素材，可提升纪年的星级。";
            tips[8] = "对通感者进行异质改造，能够赋予通感者特别的作战能力。";
            tips[9] = "不同职业有着不同的攻击范围和移动范围，指挥官可在角色信息界面进行确认。";
            tips[10] = "灵活运用队伍的通用技能，以应对不同的战术策略！";
            tips[11] = "日常任务将在每日0点刷新，请指挥官及时完成并领取奖励。";
            tips[12] = "营救行动中，可手动重置全角色状态及通关层数（每天1次机会）。";
            tips[13] = "通感者的好感度等级达到要求后，可在基地的宿舍中，激活专属纪年。";
            tips[14] = "部分战斗可能会遭遇特殊的天气或地形，请指挥官谨慎应对。";
        }
        else
        {

            tips[0] = "You can claim up to 3 Stamina Supplies every day, don't miss it.";
            tips[1] = "Fulfill requirements to obtain Core Keys and other special rewards";
            tips[2] = "As a commander, you need to know that team composition and positioning will determine the momentum of battle.";
            tips[3] = "Use Element EFF. well to change the momentum of battle";
            tips[4] = "Build the base to further improve the periodical benefits";
            tips[5] = "As a commander, you should know that Sensates of different rarities are used for various features, plan your training depending on your needs.";
            tips[6] = "By leveling and using Gear, you can greatly improve the power of Sensates.";
            tips[7] = "Gear Ascension can be done with synonym Gear and materials.";
            tips[8] = "With Element MOD you can provide your Sensates with special abilities.";
            tips[9] = "Attack Range and Movement Range vary with classes, you can check through Character Info page.";
            tips[10] = "Use the team Modules wisely for the best strategic value!";
            tips[11] = "The daily quests will refresh daily at 0:00, make sure you complete the quests and claim rewards before they expire.";
            tips[12] = "In the Rescue Mission, you can reset all character status and stage progress manually (once daily).";
            tips[13] = "By reaching specific Intimacy with Sensates, you can activate exclusive Gear in the Dorm.";
            tips[14] = "You as a commander should adapt to certain weathers or Terrains.";
        }


#endif

        btnLeft = transform.Find("lBtn").GetComponent<JButton>();
		btnLeft.OnClick = OnLeftClick;
		btnRight = transform.Find("rBtn").GetComponent<JButton>();
		btnRight.OnClick = OnRightClick;

		ImgIdx = 0;
		TipIdx = 0;

        img = transform.Find("content/img").GetComponent<Image>();
        img_2 = transform.Find("content/img_2").GetComponent<Image>();
        RandomArr1(tips);
		RandomArr2(sps);

		grids = new List<GameObject>();
		for (int i=0;i< sps.Length;i++)
		{
			GameObject go = Instantiate(go_grid);
			go.transform.SetParent(go_grid.transform.parent);
			go.transform.localScale = new Vector3(1,1,1);
			go.SetActive(true);
			GameObject go_seleft = go.transform.Find("img2").gameObject;
			go_seleft.SetActive(false);
			grids.Add(go_seleft);
		}
		go_grid.SetActive(false);

         //vc = null;


        ChangeImg(ImgIdx);
		AutoChange();
	}

	//随机打乱数组元素
	private void RandomArr1(string[] arr)
	{
		for (int i = 0; i < arr.Length; i++)
		{
			int index = UnityEngine.Random.Range(0,arr.Length);//随机获得0（包括0）到arr.Length（不包括arr.Length）的索引
			string temp = arr[i];  //当前元素和随机元素交换位置
			arr[i] = arr[index];
			arr[index] = temp;
		}
	}
	private void RandomArr2(Sprite[] arr)
	{
		for (int i = 0; i < arr.Length; i++)
		{
			int index = UnityEngine.Random.Range(0, arr.Length);//随机获得0（包括0）到arr.Length（不包括arr.Length）的索引
			Sprite temp = arr[i];  //当前元素和随机元素交换位置
			arr[i] = arr[index];
			arr[index] = temp;
		}
	}

	private void AutoChange()
	{
		tw=transform.DOScaleZ(1, 6.0f).OnComplete(() =>
		{
			ImgIdx++;
			if (ImgIdx > sps.Length - 1)
			{
				ImgIdx = 0;
			}
			TipIdx++;
			if (TipIdx > tips.Length - 1)
			{
				TipIdx = 0;
			}

			ChangeImg(ImgIdx);
			AutoChange();
		});
	}

	public void OnLeftClick(GameObject go)
	{
		ImgIdx++;
		if (ImgIdx > sps.Length-1)
		{
			ImgIdx = 0;
		}
		TipIdx++;
		if (TipIdx > tips.Length - 1)
		{
			TipIdx = 0;
		}
		ChangeImg(ImgIdx);

		if(tw != null)
		{
			tw.Kill();
		}
		AutoChange();
	}

	public void OnRightClick(GameObject go)
	{
		ImgIdx--;
		if (ImgIdx <0 )
		{
			ImgIdx = sps.Length-1;
		}
		TipIdx--;
		if (TipIdx < 0)
		{
			TipIdx = tips.Length - 1;
		}
		ChangeImg(ImgIdx);
		if (tw != null)
		{
			tw.Kill();
		}
		AutoChange();
	}

	public void ChangeImg(int id)
	{


        img_2.sprite = img.sprite;
        img.sprite = sps[id];
        for (int i = 0; i < grids.Count; i++)
		{
			grids[i].SetActive(false);
		}
		grids[id].SetActive(true);

        if (ImgTw != null) {
            this.ImgTw.Kill();
        }
        img.color = new Color(1,1,1,0);
        this.ImgTw = img.DOFade(1, 0.3f);


        tip.text ="TIPS:"+ tips[TipIdx];
	}



}
