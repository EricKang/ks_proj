local StageCond = {
  {
    id = 10001,
    desc = "เอาชนะศัตรูทั้งหมด",
    type = 0,
    cneed = "",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10002,
    desc = "ฝ่ายเราไม่มีคนตาย",
    type = 6,
    cneed = "LT|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10003,
    desc = "ยืนหยัดเฝ้า 4 รอบ",
    type = 3,
    cneed = "GT|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10004,
    desc = "เอาชนะศัตรูอย่างน้อย 1 คน",
    type = 1,
    cneed = "GE|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10005,
    desc = "เอาชนะอาซาโนะ",
    type = 2,
    cneed = "EQ|30008",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10007,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10008,
    desc = "เอาชนะศัตรู 8 คน",
    type = 1,
    cneed = "GE|8",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10011,
    desc = "ผ่านด่านภายใน 3 รอบ",
    type = 5,
    cneed = "LE|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10012,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|0",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10013,
    desc = "เอาชนะโคบุ",
    type = 2,
    cneed = "EQ|30007",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10014,
    desc = "เอาชนะศัตรู 6 คน",
    type = 1,
    cneed = "GE|6",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10015,
    desc = "เอาชนะทรราช",
    type = 2,
    cneed = "EQ|30018",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10016,
    desc = "เอาชนะศัตรู 5 คน",
    type = 1,
    cneed = "GE|5",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10017,
    desc = "ผ่านด่านภายใน 1 รอบ",
    type = 5,
    cneed = "LE|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10018,
    desc = "ผ่านด่านภายใน 2 รอบ",
    type = 5,
    cneed = "LE|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10019,
    desc = "เอาชนะคินอัน",
    type = 2,
    cneed = "EQ|30034",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10020,
    desc = "เอาชนะคิชิอุ",
    type = 2,
    cneed = "EQ|30035",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10021,
    desc = "เอาชนะริน",
    type = 2,
    cneed = "EQ|30036",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10022,
    desc = "เอาชนะยูกิมิ",
    type = 2,
    cneed = "EQ|30037",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10023,
    desc = "เอาชนะโกยะ",
    type = 2,
    cneed = "EQ|30038",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10024,
    desc = "เอาชนะซาร่า",
    type = 2,
    cneed = "EQ|30041",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10026,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|2",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10027,
    desc = "ยืนหยัดเฝ้า 6 รอบ",
    type = 3,
    cneed = "GT|4",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10028,
    desc = "เอาชนะโทโบะ",
    type = 2,
    cneed = "EQ|30043",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10029,
    desc = "ยืนหยัดเฝ้า 7 รอบ",
    type = 3,
    cneed = "GT|5",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10030,
    desc = "ยืนหยัดเฝ้า 9 รอบ",
    type = 3,
    cneed = "GT|7",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10031,
    desc = "ยืนหยัดเฝ้า 11 รอบ",
    type = 3,
    cneed = "GT|9",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10032,
    desc = "เอาชนะศัตรู 7 คน",
    type = 1,
    cneed = "GE|7",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10033,
    desc = "เอาชนะโทโบะ",
    type = 2,
    cneed = "EQ|30032",
    rewards = "{2|3}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10034,
    desc = "เอาชนะไฟโทสะเทพ",
    type = 2,
    cneed = "EQ|30062",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10035,
    desc = "เอาชนะศัตรู 10 คน",
    type = 1,
    cneed = "GE|10",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10036,
    desc = "เอาชนะศัตรู 4 คน",
    type = 1,
    cneed = "GE|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10037,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10038,
    desc = "เอาชนะผนังเหล็ก",
    type = 2,
    cneed = "EQ|30011",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10039,
    desc = "ผ่านด่านภายใน 6 รอบ",
    type = 5,
    cneed = "LE|6",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10040,
    desc = "เอาชนะฮากุโระ 7",
    type = 2,
    cneed = "EQ|30081",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10041,
    desc = "เอาชนะบอสเก็บตก",
    type = 2,
    cneed = "EQ|30031",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10042,
    desc = "เอาชนะบอสหมาป่าเน่า",
    type = 2,
    cneed = "EQ|30046",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10043,
    desc = "เอาชนะ Null",
    type = 2,
    cneed = "EQ|30094",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10044,
    desc = "เอาชนะศัตรู 12 คน",
    type = 1,
    cneed = "GE|12",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10045,
    desc = "เอาชนะซูมินะ",
    type = 2,
    cneed = "EQ|30101",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10046,
    desc = "เอาชนะฟุมิโยะ",
    type = 2,
    cneed = "EQ|30102",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10047,
    desc = "เอาชนะเอนชู",
    type = 2,
    cneed = "EQ|30105",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10048,
    desc = "เอาชนะฮาคุมุ",
    type = 2,
    cneed = "EQ|30106",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10049,
    desc = "ผ่านด่านภายใน 8 รอบ",
    type = 5,
    cneed = "LE|8",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10050,
    desc = "ยืนหยัดเฝ้า 5 รอบ",
    type = 3,
    cneed = "GT|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10051,
    desc = "เอาชนะศัตรู 15 คน",
    type = 1,
    cneed = "GE|15",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10052,
    desc = "เอาชนะศัตรู 18 คน",
    type = 1,
    cneed = "GE|18",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10053,
    desc = "เอาชนะศัตรู 19 คน",
    type = 1,
    cneed = "GE|19",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10054,
    desc = "เอาชนะศัตรู 20 คน",
    type = 1,
    cneed = "GE|20",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10055,
    desc = "เอาชนะศัตรู 23 คน",
    type = 1,
    cneed = "GE|23",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10056,
    desc = "ผ่านด่านภายใน 4 รอบ",
    type = 5,
    cneed = "LE|4",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10057,
    desc = "เอาชนะกัปตัน",
    type = 2,
    cneed = "EQ|30115",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10058,
    desc = "เอาชนะโทมุริ",
    type = 2,
    cneed = "EQ|30202",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10059,
    desc = "เอาชนะศัตรู 4 คน",
    type = 30,
    cneed = "GE|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10060,
    desc = "เอาชนะศัตรู 5 คน",
    type = 30,
    cneed = "GE|5",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10061,
    desc = "เอาชนะคินอัน",
    type = 2,
    cneed = "EQ|30235",
    rewards = "{2|2}",
    rep_rewards = "{2|2#100}"
  },
  {
    id = 10101,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|7|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10102,
    desc = "เอาชนะกัปตัน",
    type = 2,
    cneed = "EQ|30006",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10103,
    desc = "เอาชนะผนังเหล็ก",
    type = 2,
    cneed = "EQ|30002",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10104,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10105,
    desc = "เอาชนะภัย",
    type = 2,
    cneed = "EQ|30026",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10106,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|6|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10107,
    desc = "เอาชนะลูเซีย",
    type = 2,
    cneed = "EQ|30204",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10108,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|6|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10109,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10110,
    desc = "เอาชนะคลั่ง",
    type = 2,
    cneed = "EQ|30003",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10111,
    desc = "เอาชนะกัปตัน",
    type = 2,
    cneed = "EQ|30009",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10112,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|4|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10113,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|8|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10114,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|3|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10115,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|0|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10116,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|5|0",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10117,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|0|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10118,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|7|0",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10119,
    desc = "รอดชีวิตอย่างต่ำ 2 คน",
    type = 26,
    cneed = "GE|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10120,
    desc = "รอดชีวิตอย่างต่ำ 3 คน",
    type = 26,
    cneed = "GE|3",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10121,
    desc = "รอดชีวิตอย่างต่ำ 4 คน",
    type = 26,
    cneed = "GE|4",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10122,
    desc = "สังหารโรฟ",
    type = 2,
    cneed = "EQ|30027",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10123,
    desc = "เอาชนะศัตรูทั้งหมดใน 1 รอบ",
    type = 0,
    cneed = "",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10124,
    desc = "เอาชนะบอสเก็บตก",
    type = 2,
    cneed = "EQ|30504",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 10125,
    desc = "เอาชนะกัปตัน",
    type = 2,
    cneed = "EQ|30547",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10126,
    desc = "ฆ่าแปลงร่าง-II",
    type = 2,
    cneed = "EQ|30245",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10127,
    desc = "เอาชนะศัตรู 9 คน",
    type = 1,
    cneed = "GE|9",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10128,
    desc = "เอาชนะเอียน",
    type = 2,
    cneed = "EQ|30544",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10129,
    desc = "เอาชนะเอียน",
    type = 2,
    cneed = "EQ|30545",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10130,
    desc = "เอาชนะโอลิเวีย",
    type = 2,
    cneed = "EQ|30244",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10131,
    desc = "เอาชนะอายาเมะ",
    type = 2,
    cneed = "EQ|30314",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10132,
    desc = "เอาชนะอายาเมะ",
    type = 2,
    cneed = "EQ|30305",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10133,
    desc = "ตัวละครถึงจุดที่กำหนด",
    type = 4,
    cneed = "V2EQ|5|2",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 10134,
    desc = "เกิน 1 รอบ",
    type = 0,
    cneed = "",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  },
  {
    id = 20001,
    desc = "สมาชิกตายหมด",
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
    desc = "โกยะตาย",
    type = 101,
    cneed = "GE|30117|1",
    rewards = "",
    rep_rewards = ""
  },
  {
    id = 40008,
    desc = "โคโกโนเอะหรือชิโระตาย",
    type = 101,
    cneed = "GE|30557&30558|1",
    rewards = "{2|1}",
    rep_rewards = "{2|1#100}"
  }
}

return StageCond
