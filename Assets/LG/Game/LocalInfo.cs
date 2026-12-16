using System.Collections.Generic;

namespace LG
{
//    public class LocalSetting : SerializeObject
//    {
//        public  bool UseLocalRes { get; set; }
//        //public bool Skip { get; set; }
//
//       // public bool UseLocalRes { get; set; }
//       // public bool UseLocalRes { get; set; }
//
//    }

    public class LocalInfo :SerializeObject
    {
        public string Name { get; set; }
        public long UserID { get; set; }
        public long Phone { get; set; }
        public string Invite { get; set; }
	    public string Pwd { get; set; }
        public string Token { get; set; }
        public int CurChap { get; set; }
        public int CurStage { get; set; }

        public List<int> Guidedesces { get; set; }

        public int VoiceLanguage { get; set; }//1中文 2日文
        public int UG_SortH { get; set; }
        public int UG_SortD { get; set; }
        public int SortS { get; set; }
        public int UG_SortUD { get; set; }
        public List<int> UG_ScreenH { get; set; }
        public List<int> UG_ScreenD { get; set; }
        public List<int> ScreenS { get; set; }
        //public ServerType ServerType { get; set; }

        //public  string CurBattleAddr { get; set; }

        //public LoginType LoginType { get; set; }
        //public LocalSetting Setting { get; set; }
        bool init = false;
        
        public void Awake() {
            if (!init)
            {
                UG_SortH = 1;
                UG_SortD = 1;
                SortS = 1;
                UG_SortUD = 1;
                UG_ScreenH = new List<int>();
                UG_ScreenD = new List<int>();
                ScreenS = new List<int>();
                for (int i = 1; i <= 20; i++)
                {
                    LocalInfoMgr.Info.UG_ScreenH.Add(i);
                }
                for (int i = 1; i <= 12; i++)
                {
                    LocalInfoMgr.Info.UG_ScreenD.Add(i);
                }
                for (int i = 1; i <= 21; i++)
                {
                    LocalInfoMgr.Info.ScreenS.Add(i);
                }

                init = true;
            }
        }
    }
   }
