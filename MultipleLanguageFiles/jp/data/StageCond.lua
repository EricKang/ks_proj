local StageCond = {
  {
    id = 10001,
    desc = "敵全滅",
    type = 0,
    cneed = "",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10002,
    desc = "味方全員生存",
    type = 6,
    cneed = "LT|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10003,
    desc = "4ターン堅守",
    type = 3,
    cneed = "GT|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10004,
    desc = "敵を1体以上撃破",
    type = 1,
    cneed = "GE|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10005,
    desc = "アサノ撃破",
    type = 2,
    cneed = "EQ|30008",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10007,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10008,
    desc = "敵8人撃破",
    type = 1,
    cneed = "GE|8",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10011,
    desc = "3ターン以内クリア",
    type = 5,
    cneed = "LE|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10012,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|0",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10013,
    desc = "コウブ撃破",
    type = 2,
    cneed = "EQ|30007",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10014,
    desc = "敵6人撃破",
    type = 1,
    cneed = "GE|6",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10015,
    desc = "タイラント撃破",
    type = 2,
    cneed = "EQ|30018",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10016,
    desc = "敵5人撃破",
    type = 1,
    cneed = "GE|5",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10017,
    desc = "1ターン以内クリア",
    type = 5,
    cneed = "LE|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10018,
    desc = "2ターン以内クリア",
    type = 5,
    cneed = "LE|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10019,
    desc = "キンウン撃破",
    type = 2,
    cneed = "EQ|30034",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10020,
    desc = "キシウ撃破",
    type = 2,
    cneed = "EQ|30035",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10021,
    desc = "リン撃破",
    type = 2,
    cneed = "EQ|30036",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10022,
    desc = "ユウギミ撃破",
    type = 2,
    cneed = "EQ|30037",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10023,
    desc = "ゴウヤ撃破",
    type = 2,
    cneed = "EQ|30038",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10024,
    desc = "サラ撃破",
    type = 2,
    cneed = "EQ|30041",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10026,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|2",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10027,
    desc = "6ターン堅守",
    type = 3,
    cneed = "GT|4",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10028,
    desc = "ショウコウ撃破",
    type = 2,
    cneed = "EQ|30043",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10029,
    desc = "7ターン堅守",
    type = 3,
    cneed = "GT|5",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10030,
    desc = "9ターン堅守",
    type = 3,
    cneed = "GT|7",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10031,
    desc = "11ターン堅守",
    type = 3,
    cneed = "GT|9",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10032,
    desc = "敵7人撃破",
    type = 1,
    cneed = "GE|7",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10033,
    desc = "ショウコウ撃破",
    type = 2,
    cneed = "EQ|30032",
    rewards = "{2|3}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10034,
    desc = "神の怒り撃破",
    type = 2,
    cneed = "EQ|30062",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10035,
    desc = "敵10人撃破",
    type = 1,
    cneed = "GE|10",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10036,
    desc = "敵4人撃破",
    type = 1,
    cneed = "GE|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10037,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10038,
    desc = "シールダー撃破",
    type = 2,
    cneed = "EQ|30011",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10039,
    desc = "6ターン以内クリア",
    type = 5,
    cneed = "LE|6",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10040,
    desc = "ハクロ7式撃破",
    type = 2,
    cneed = "EQ|30081",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10041,
    desc = "スキッパーボス撃破",
    type = 2,
    cneed = "EQ|30031",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10042,
    desc = "ウルフボス撃破",
    type = 2,
    cneed = "EQ|30046",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10043,
    desc = "NULL撃破",
    type = 2,
    cneed = "EQ|30094",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10044,
    desc = "敵12人撃破",
    type = 1,
    cneed = "GE|12",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10045,
    desc = "スミナ撃破",
    type = 2,
    cneed = "EQ|30101",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10046,
    desc = "フミヨ撃破",
    type = 2,
    cneed = "EQ|30102",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10047,
    desc = "エンシュ撃破",
    type = 2,
    cneed = "EQ|30105",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10048,
    desc = "ハクム撃破",
    type = 2,
    cneed = "EQ|30106",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10049,
    desc = "8ターン以内クリア",
    type = 5,
    cneed = "LE|8",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10050,
    desc = "5ターン堅守",
    type = 3,
    cneed = "GT|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10051,
    desc = "敵15体撃破",
    type = 1,
    cneed = "GE|15",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10052,
    desc = "敵18体撃破",
    type = 1,
    cneed = "GE|18",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10053,
    desc = "敵19体撃破",
    type = 1,
    cneed = "GE|19",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10054,
    desc = "敵20体撃破",
    type = 1,
    cneed = "GE|20",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10055,
    desc = "敵23体撃破",
    type = 1,
    cneed = "GE|23",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10056,
    desc = "4ターン以内クリア",
    type = 5,
    cneed = "LE|4",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10057,
    desc = "隊長死亡",
    type = 2,
    cneed = "EQ|30115",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10058,
    desc = "トムリ撃破",
    type = 2,
    cneed = "EQ|30202",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10059,
    desc = "敵4人撃破",
    type = 30,
    cneed = "GE|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10060,
    desc = "敵5人撃破",
    type = 30,
    cneed = "GE|5",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10061,
    desc = "キンウン撃破",
    type = 2,
    cneed = "EQ|30235",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10101,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|7|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10102,
    desc = "隊長死亡",
    type = 2,
    cneed = "EQ|30006",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10103,
    desc = "シールダー撃破",
    type = 2,
    cneed = "EQ|30002",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10104,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10105,
    desc = "カラミティ撃破",
    type = 2,
    cneed = "EQ|30026",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10106,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|6|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10107,
    desc = "ルシア撃破",
    type = 2,
    cneed = "EQ|30204",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10108,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|6|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10109,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10110,
    desc = "フレンジ撃破",
    type = 2,
    cneed = "EQ|30003",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10111,
    desc = "隊長死亡",
    type = 2,
    cneed = "EQ|30009",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10112,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|4|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10113,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|8|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10114,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|3|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10115,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|0|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10116,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|5|0",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10117,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|0|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10118,
    desc = "指定地点到達",
    type = 4,
    cneed = "V2EQ|7|0",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10119,
    desc = "キャラ2名以上生存",
    type = 26,
    cneed = "GE|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10120,
    desc = "キャラ3名以上生存",
    type = 26,
    cneed = "GE|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10121,
    desc = "キャラ4名以上生存",
    type = 26,
    cneed = "GE|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10122,
    desc = "ナイトメア撃破",
    type = 2,
    cneed = "EQ|30027",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10123,
    desc = "1ターン内敵全滅",
    type = 0,
    cneed = "",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10124,
    desc = "スキッパーボス撃破",
    type = 2,
    cneed = "EQ|30504",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 20001,
    desc = "全員死亡",
    cneed = "",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 30001,
    desc = "杀死指定敌人10个",
    type = 21,
    cneed = "GE|30008|10",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 30002,
    desc = "杀死A或B 3个",
    type = 22,
    cneed = "GE|30008&30009|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 30003,
    desc = "累计2个到达位置",
    type = 24,
    cneed = "GE|2",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 30004,
    desc = "指定位置都有我方角色",
    type = 25,
    cneed = "0|1|1|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40001,
    desc = "指定队友（A|B）死亡",
    type = 101,
    cneed = "GE|30008&30009|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40002,
    desc = "指定队友（A*B）死亡",
    type = 102,
    cneed = "GE|30008*30009|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40003,
    desc = "任意N个角色阵亡",
    type = 103,
    cneed = "GE|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40004,
    desc = "指定角色血量少于XX",
    type = 104,
    cneed = "LT|10002|99",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40005,
    desc = "N个敌人逃跑",
    type = 105,
    cneed = "GE|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40006,
    desc = "指定敌人逃跑",
    type = 106,
    cneed = "30014",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40007,
    desc = "コウブ死亡",
    type = 101,
    cneed = "GE|30117|1",
    rewards = "",
    rep_rewards = ""
  }
}

return StageCond
