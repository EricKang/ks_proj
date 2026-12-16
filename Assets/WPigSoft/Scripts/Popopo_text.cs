using UnityEngine;
using System.Collections;
using UnityEngine.UI;
using System.Collections.Generic;

namespace WPigSoft
{
	[RequireComponent (typeof(AudioSource))]
	public class Popopo_text : MonoBehaviour
	{
		public Text TargetText;
		public Image TargetImage;
		public Font DefaultFont;
		[Tooltip ("When you wish for starting by manual, MessageStart(), please call.")]public bool AutoStart;
		public bool MouseFeed;
		public KeyCode SkipKey;
		public Sprite DefaultSplite;
		public string NotPronunciation;
		public bool EndStopThis = true;
		public Dictionary[] Dictionary;
		public Messages[] Messages;
		private int mes_num;
		private int mes_num_now;
		private AudioSource audioSource;
		private bool col_flg = false;
		private int s_c = 0;
		private List<float> defa_t_sp;
		private float pre_sp = 0;
		private bool t_sp = false;
		private bool t_end_flg = false;
		private bool t_start_flg = false;
		private int mes_num_pre = -1;

		void Start ()
		{
			StartCoroutine ("deray_start");

		}
		IEnumerator deray_start(){
			yield return new WaitForSeconds (0.05f);
			if (AutoStart) {
				MessageStart ();
			} else {
				if(audioSource!=null){
					audioSource.Stop ();
				}
				this.enabled = false;
				/*
				if (GetComponent<MultiLanguage> () == null) {
					this.enabled = false;
				} else if (!GetComponent<MultiLanguage> ().enabled) {
					this.enabled = false;
				}
				*/
			}
		}
		void Update ()
		{
			if ((Input.GetKeyDown (KeyCode.Mouse0) && MouseFeed) || Input.GetKeyDown (SkipKey)) {
				
				if (mes_num_now <= Messages.Length - 1) {
					if (TargetText.text != Messages [mes_num_now].Text) {
						if (t_start_flg && !t_end_flg) {
							pre_sp = 0;
							t_sp = false;
							if (mes_num_now != mes_num_pre) {
								Messages [mes_num_now].TextSpeed = 0f;
								Messages [mes_num_now].AutoFeed = false;
							}
						} else if (!t_start_flg && t_end_flg) {
							StopCoroutine ("string_send");
							StartCoroutine ("string_send");
							try {
								Messages [mes_num_now].TextSpeed = defa_t_sp [mes_num_now];
								Messages [mes_num_now].AutoFeed = Messages [mes_num_now].DefaultFeed;
							} catch {
							}
						} else {
							Messages [mes_num_now].TextSpeed = 0f;
							Messages [mes_num_now].AutoFeed = false;
						}
					} else {
						if (mes_num_now < Messages.Length - 1) {
							if (t_end_flg && !t_start_flg) {
									mes_num_now++;
									mes_num_pre++;
								StopCoroutine ("string_send");
								StartCoroutine ("string_send");
								Messages [mes_num_now].TextSpeed = defa_t_sp [mes_num_now];
								Messages [mes_num_now].AutoFeed = Messages [mes_num_now].DefaultFeed;
							}
						}

					}
				
				} else {
				
					StopCoroutine ("string_send");
					TargetText.text = "";
					if (TargetImage != null) {
						TargetImage.sprite = DefaultSplite;
					}

					if (EndStopThis) {
						audioSource.Stop ();
						this.enabled = false;
					}
				}
			}

		}

		public void MessageStart ()
		{

			this.enabled = true;
			if (TargetText == null) {
				TargetText = transform.GetComponent<Text> ();
			}
			audioSource = GetComponent<AudioSource> ();
			mes_num_now = -1;
			mes_num = Messages.Length;

			if (defa_t_sp == null) {
				defa_t_sp = new List<float> ();
			}
			mes_num_now = 0;
			mes_num = Messages.Length;
			mes_num_pre = -1;
			t_start_flg = false;
			t_end_flg = false;
			s_c = 0;
				for (int i = 0; i < Messages.Length; i++) {
					defa_t_sp.Add (Messages [i].TextSpeed);
				}

			for (int j = 0; j < Messages.Length; j++) {
				for (int i = 0; i < Dictionary.Length; i++) {
					Messages [j].Text = Messages [j].Text.Replace (Dictionary [i].BeforeConversion, Dictionary [i].AfterConversion);
				}
			}
				if (!col_flg) {
				StopCoroutine ("string_send");
				StartCoroutine ("string_send");
			}
		}

		bool check_last (string str)
		{
			int str_len = str.Length;
			return str.Substring (str_len - 1, 1) == ">";
		}

		IEnumerator string_send ()
		{
			col_flg = true;
			t_start_flg = true;
			for (int j = mes_num_now; j < mes_num; j++) {
				Messages [j].AutoFeed = Messages [j].DefaultFeed;
				Messages [j].TextSpeed = defa_t_sp [j];
				if (audioSource != null) {
					audioSource.Stop ();
				}
				bool LongV_flg = true;
				if (Messages [j].ChangeFont != null) {
					TargetText.font = Messages [j].ChangeFont;
				} else if (DefaultFont != null) {
					TargetText.font = DefaultFont;
				}
				if (Messages [j].FontSize != 0 && Messages [j].FontSize != null ) {
					TargetText.fontSize = Messages [j].FontSize;
				}
				if (TargetImage != null) {
					TargetImage.sprite = Messages [j].Face;
				}
				TargetText.color = Messages [j].TextColor;

				TargetText.text = "";
				List<string> list_text = new List<string> ();
				float[] list_time = new float[Messages [j].Text.Length];
				bool tag_flg = false;
				int m_str_c = 0;
				int chara_count = 0;
				string tag = "";
				for (int i = 0; i < Messages [j].Text.Length; i++) {


					string ms = Messages [j].Text.Substring (i, 1);

					if (ms == "<") {
						tag_flg = true;
						tag = "<";
						try {
							if (Messages [j].Text.Substring (i + 1, 1) == "<" && tag.Length == 1) {
								tag_flg = false;
							}
						} catch {
							tag_flg = false;
						}
					}
					if (tag_flg) {

						bool safe_tag = false;
						if (ms != "<") {
							tag += ms;
						
						}
						if (ms == ">") {
							tag_flg = false;
							bool adv_tag = false;
							if (tag.Length > 6 && !safe_tag) {
								safe_tag = tag.Substring (0, 6) == "<color";
							}
							if (tag.Length > 5 && !safe_tag) {
								safe_tag = tag.Substring (0, 5) == "<size";
							}
							if (tag.Length > 2 && !safe_tag) {
								safe_tag = tag.Substring (0, 2) == "<b";
							}
							if (tag.Length > 2 && !safe_tag) {
								safe_tag = tag.Substring (0, 2) == "<i";
							}
							if (tag.Length > 5 && !safe_tag) {
								safe_tag = tag.Substring (0, 5) == "<time";
								if (safe_tag) {
									adv_tag = true;
								}
							}

							if (tag.Length == 8 && !safe_tag) {
								safe_tag = tag.Substring (0, 8) == "</color>";
							}
							if (tag.Length == 7 && !safe_tag) {
								safe_tag = tag.Substring (0, 7) == "</size>";
							}
							if (tag.Length == 4 && !safe_tag) {
								safe_tag = tag.Substring (0, 4) == "</b>";
							}
							if (tag.Length == 4 && !safe_tag) {
								safe_tag = tag.Substring (0, 4) == "</i>";
							}
							if (tag.Length == 7 && !safe_tag) {
								safe_tag = tag.Substring (0, 7) == "</time>";
								if (safe_tag) {
									adv_tag = true;
								}
							}
							if (check_last (tag) && !safe_tag) {
								safe_tag = false;
							} else {
								safe_tag = true;
							}
							if (safe_tag) {
								if (!adv_tag) {
									list_text.Add (tag);
									m_str_c++;
								} else {
									if (tag.Substring (0, 5) == "<time") {
										list_time [m_str_c] = float.Parse (tag.Substring (6, tag.IndexOf (">") - 6));
									} else if (tag.Substring (0, 7) == "</time>") {
										list_time [m_str_c-1] = Messages [j].TextSpeed;
									}
								}
							}
						}
					} else {
						list_text.Add (ms);
						if (list_time [m_str_c] == 0) {
							list_time [m_str_c] = -1f;
						}
						chara_count++;
						m_str_c++;
					}

				}
				string all_text = "";
				if (Messages [j].LongVoice != null && LongV_flg) {
					LongV_flg = false;
					audioSource.clip = Messages [j].LongVoice;
					//Messages [j].TextSpeed=(audioSource.clip.length / chara_count);
					audioSource.Play ();
				}
				pre_sp = 0;
				t_sp = false;
				for (int i = 0; i < list_text.ToArray ().Length; i++) {
					all_text = "";
					for (int b = 0; b < list_text.ToArray ().Length; b++) {
						if (list_text [b].Length > 1) {
							all_text += list_text [b];	
						} else {
							if (b <= s_c) {
								all_text += list_text [b];	

							}
						}
					}
					TargetText.text = all_text;
					s_c++;
					if (s_c > list_text.ToArray ().Length) {
						s_c = list_text.ToArray ().Length;
					}
					if (list_text [s_c - 1].Length == 1) {
						string[] ngs = new string[NotPronunciation.Length];
						for (int n = 0; n < NotPronunciation.Length; n++) {
							ngs [n] = NotPronunciation.Substring (n, 1);
						}
						string ng = "%,%" + string.Join ("%,%", ngs) + "%,%";
						if (ng.IndexOf ("%,%" + list_text [s_c - 1] + "%,%") == -1) {
							if (Messages [j].ShortVoice.Length > 0) {
								audioSource.clip = Messages [j].ShortVoice [Random.Range (0, Messages [j].ShortVoice.Length)];
								if (!audioSource.isPlaying) {
									audioSource.Play ();
								}
							}
						}
						if (list_time [s_c - 1] != -1 && !t_sp) {
							t_sp = true;
							pre_sp = list_time [s_c - 1];
						}
						if (t_sp && Messages [j].TextSpeed != 0) {
							yield return new WaitForSeconds (pre_sp);
						}
						if (list_time [s_c - 1] != -1 && t_sp && pre_sp != list_time [s_c - 1]) {
							t_sp = false;
						}
						if (Messages [j].TextSpeed != 0) {
							yield return new WaitForSeconds (Messages [j].TextSpeed);
						}


					}

				}
				t_end_flg = true;
				t_start_flg = false;
				col_flg = false;
				if (Messages [mes_num_now].AutoFeed) {
					yield return new WaitForSeconds (Messages [j].FeedSpeed);

					t_start_flg = false;
					s_c = 0;
					mes_num_now++;
					mes_num_pre++;
					TargetText.text = "";

					if (TargetImage != null) {
						TargetImage.sprite = DefaultSplite;
					}
				} else {
					s_c = 0;
					break;
				}
			}
			if (mes_num_now < Messages.Length - 1) {
				if (!Messages [mes_num_now].AutoFeed) {
					mes_num_now++;
					mes_num_pre++;
				}
			} else {
				mes_num_now++;
				mes_num_pre++;

			}
			if (mes_num_now > Messages.Length) {
				mes_num_now = 0;
				mes_num_pre = -1;		
				TargetText.text = "";
				if (TargetImage != null) {
					TargetImage.sprite = DefaultSplite;
				}
				col_flg = false;
				if (EndStopThis) {
					audioSource.Stop ();
					this.enabled = false;
				}
				yield break;
			}
			yield return null;

		}
	}

	[System.Serializable]
	public class Messages
	{

		[TextArea (4, 4)] public string Text;
		[Range (0.0f, 20.0f)]public float TextSpeed = 0.2f;
		[Range (0.0f, 60.0f)]public float FeedSpeed = 5.0f;
		public AudioClip LongVoice;
		public AudioClip[] ShortVoice;
		public Sprite Face;
		public bool DefaultFeed;
		public Font ChangeFont;
		[Range (8, 100)]public int FontSize = 30;
		public Color TextColor;
		[HideInInspector]public bool AutoFeed;

	}

	[System.Serializable]
	public class Dictionary
	{

		public string BeforeConversion;
		public string AfterConversion;

	}
}

