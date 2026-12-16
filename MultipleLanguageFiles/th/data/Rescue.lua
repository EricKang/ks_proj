local Rescue = {
      floor_height = 50,
      day_refresh = 1,
      back_floor = 7,
      begin = "2019.04.29-11:00",
      length = 4320,
      store_length = 4320,
      min_desc = "รวมตัว! ช่วยโลกะ",
      min_png = "yingjiuxingdong_min",
      tab_name = "ทำการกู้ภัย",
      max_desc = "เพื่อตรวจสอบแกนหลักอุกกาบาตที่ทุกท่านได้รับมาก่อนหน้านี้เพิ่มเติม ตอนนี้จึงต้องการเทคโนโลยีพิเศษบางอย่าง……และตอนนี้ ผู้ที่เชี่ยวชาญเทคโนโลยีด้านนี้อย่างเพอร์เฟคก็อยู่ที่ชั้นบนสุดของสิ่งอำนวยความสะดวกในองค์กรการเงิน P.T.H. ทุกท่านโปรดพาเธอออกมาจากสิ่งอำนวยความสะดวกได้มั้ย?",
      max_png = "yingjiuxingdong_max",
      max_title = "เปิดมอลล์จำกัดเวลาพร้อมกัน",
      rule_desc = "1. เมื่อเริ่มกิจกรรมจะสามารถจัดสรรผู้เชื่อมสัมผัสได้<color=#FFFF00>8 คน</color> เลือก<color=#FFFF00> 4 คน</color>มาจัดตั้งทีมเพื่อทำการต่อสู้\n2. <color=#FFFF00>HP</color>และ<color=#FFFF00>พลังงานบัลลังก์</color>ที่สูญเสียขณะต่อสู้จะ<color=#FFFF00>ถ่ายโอน</color>ไปยังด่านต่อไป\n3. ในด่านสามารถจัดสรรทีมต่อสู้ใหม่จากผู้เชื่อมสัมผัส 8 คนได้ตลอดเวลา\n4. ทุกด่านต่อสู้จะมีโอกาสท้าทาย<color=#FFFF00> 2 ครั้ง</color> ล้มเหลวหรือยอมแพ้จะสูญเสียจำนวนท้าทาย\n5. ด่านทำการกู้ภัยไม่สูญเสีย<color=#FFFF00>พลังปฏิบัติการ</color> และไม่เพิ่ม EXP ผู้บัญชาการ\n6. ทำการกู้ภัยทุกสัปดาห์จะมีโอกาสรีเฟรชการท้าทาย<color=#FFFF00> 8 ครั้ง</color> หลังจากรีเฟรชแล้วสถานะของตัวละครทั้งหมดจะรีเซ็ตเป็น<color=#FFFF00>สถานะเริ่มต้น</color>\n7. ด่านของทำการกู้ภัยแบ่งเป็นชั้นสืบสวน ชั้นเสบียงและชั้น BUFF หลังจากรีเซ็ตด้วยตนเองแล้ว ชั้นสืบสวนและชั้น BUFF จะถูกรีเซ็ต ชั้นเสบียงจะไม่ถูกรีเซ็ต\n8. ทำการกู้ภัยทุกสัปดาห์จะรีเซ็ตระบบ หลังจากรีเซ็ตระบบแล้ว ชั้นสืบสวน ชั้นเสบียงและชั้น BUFF จะถูกรีเซ็ต และจำนวนรีเฟรชด้วยตนเองก็จะฟื้นฟูเป็น 8 ครั้ง\n9. เสบียงช่วยเหลือที่ได้รับจากทำการกู้ภัยสามารถแลกไอเทมต่างๆได้ที่<color=#FFFF00>คลังเสบียง</color> คลังเสบียง<color=#FFFF00>ทุกเดือน</color>จะรีเซ็ต 1 ครั้ง",
      rank_desc = "อัปเดตอันดับทุกวันเวลา 0:00 น.",
      reset_rule = "2|8",
      reset_cost = "{2|0}{2|0}{2|0}{2|40}{2|60}{2|80}{2|100}{2|120}",
      rescue_stage = {
{
      id = 1,
      type = 1,
      stageid = "9001|9001|9001|9001|9001|9001",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 2,
      type = 2,
      unlock = 1,
      stageid = "",
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 3,
      type = 3,
      unlock = 2,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 4,
      type = 1,
      unlock = 3,
      stageid = "9002|9002|9002|9002|9002|9002",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 5,
      type = 3,
      unlock = 4,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 6,
      type = 1,
      unlock = 5,
      stageid = "9003|9003|9003|9003|9003|9003",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 7,
      type = 2,
      unlock = 6,
      stageid = "",
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 8,
      type = 1,
      unlock = 7,
      stageid = "9004|9004|9004|9004|9004|9004",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 9,
      type = 1,
      unlock = 8,
      stageid = "9005|9031|9037|9043|9005|9005",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 10,
      type = 3,
      unlock = 9,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 11,
      type = 1,
      unlock = 10,
      stageid = "9006|9006|9006|9006|9006|9006",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 12,
      type = 2,
      unlock = 11,
      stageid = "",
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 13,
      type = 1,
      unlock = 12,
      stageid = "9007|9007|9007|9007|9007|9007",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 14,
      type = 1,
      unlock = 13,
      stageid = "9008|9008|9008|9008|9008|9008",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 15,
      type = 3,
      unlock = 14,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 16,
      type = 1,
      unlock = 15,
      stageid = "9009|9009|9009|9009|9009|9009",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 17,
      type = 2,
      unlock = 16,
      stageid = "",
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 18,
      type = 1,
      unlock = 17,
      stageid = "9010|9010|9010|9010|9010|9010",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 19,
      type = 1,
      unlock = 18,
      stageid = "9011|9032|9038|9044|9011|9011",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 20,
      type = 3,
      unlock = 19,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 21,
      type = 1,
      unlock = 20,
      stageid = "9012|9012|9012|9012|9012|9012",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 22,
      type = 2,
      unlock = 21,
      stageid = "",
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 23,
      type = 1,
      unlock = 22,
      stageid = "9013|9013|9013|9013|9013|9013",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 24,
      type = 1,
      unlock = 23,
      stageid = "9014|9014|9014|9014|9014|9014",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 25,
      type = 3,
      unlock = 24,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 26,
      type = 1,
      unlock = 25,
      stageid = "9015|9015|9015|9015|9015|9015",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 27,
      type = 2,
      unlock = 26,
      stageid = "",
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 28,
      type = 1,
      unlock = 27,
      stageid = "9016|9016|9016|9016|9016|9016",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 29,
      type = 1,
      unlock = 28,
      stageid = "9017|9033|9039|9045|9017|9017",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 30,
      type = 3,
      unlock = 29,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 31,
      type = 1,
      unlock = 30,
      stageid = "9018|9018|9018|9018|9018|9018",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 32,
      type = 2,
      unlock = 31,
      stageid = "",
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 33,
      type = 1,
      unlock = 32,
      stageid = "9019|9019|9019|9019|9019|9019",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 34,
      type = 1,
      unlock = 33,
      stageid = "9020|9020|9020|9020|9020|9020",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 35,
      type = 3,
      unlock = 34,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 36,
      type = 1,
      unlock = 35,
      stageid = "9021|9021|9021|9021|9021|9021",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 37,
      type = 2,
      unlock = 36,
      stageid = "",
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 38,
      type = 1,
      unlock = 37,
      stageid = "9022|9022|9022|9022|9022|9022",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 39,
      type = 1,
      unlock = 38,
      stageid = "9023|9034|9040|9046|9023|9023",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 40,
      type = 3,
      unlock = 39,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 41,
      type = 1,
      unlock = 40,
      stageid = "9024|9024|9024|9024|9024|9024",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 42,
      type = 2,
      unlock = 41,
      stageid = "",
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 43,
      type = 1,
      unlock = 42,
      stageid = "9025|9025|9025|9025|9025|9025",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 44,
      type = 1,
      unlock = 43,
      stageid = "9026|9026|9026|9026|9026|9026",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 45,
      type = 3,
      unlock = 44,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 46,
      type = 1,
      unlock = 45,
      stageid = "9028|9028|9028|9028|9028|9028",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 47,
      type = 2,
      unlock = 46,
      stageid = "",
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 48,
      type = 1,
      unlock = 47,
      stageid = "9029|9035|9041|9047|9029|9029",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 49,
      type = 1,
      unlock = 48,
      stageid = "9030|9036|9042|9048|9030|9030",
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 50,
      type = 3,
      unlock = 49,
      stageid = "",
      rewards = "{17|1}",
      buff = "",
      win_cond = "",
      cond1 = ""
}
  },
      rescue_store = {
{
      id = 1,
      item_id = 3001,
      num = 1,
      unlock_floor = 5,
      buy_limit = 2,
      price = 40
},
{
      id = 2,
      item_id = 3017,
      num = 1,
      unlock_floor = 10,
      buy_limit = 2,
      price = 100
},
{
      id = 3,
      item_id = 3006,
      num = 1,
      unlock_floor = 15,
      buy_limit = 2,
      price = 40
},
{
      id = 4,
      item_id = 3017,
      num = 1,
      unlock_floor = 20,
      buy_limit = 2,
      price = 100
},
{
      id = 5,
      item_id = 3012,
      num = 1,
      unlock_floor = 25,
      buy_limit = 2,
      price = 40
},
{
      id = 6,
      item_id = 3017,
      num = 1,
      unlock_floor = 30,
      buy_limit = 2,
      price = 100
},
{
      id = 7,
      item_id = 3001,
      num = 1,
      unlock_floor = 35,
      buy_limit = 2,
      price = 40
},
{
      id = 8,
      item_id = 3006,
      num = 1,
      unlock_floor = 40,
      buy_limit = 2,
      price = 40
},
{
      id = 9,
      item_id = 3012,
      num = 1,
      unlock_floor = 45,
      buy_limit = 2,
      price = 40
},
{
      id = 10,
      item_id = 3017,
      num = 1,
      unlock_floor = 50,
      buy_limit = 2,
      price = 100
},
{
      id = 11,
      item_id = 2,
      num = 150,
      unlock_floor = 9,
      buy_limit = 1,
      price = 50
},
{
      id = 12,
      item_id = 2,
      num = 150,
      unlock_floor = 19,
      buy_limit = 1,
      price = 50
},
{
      id = 13,
      item_id = 2,
      num = 150,
      unlock_floor = 29,
      buy_limit = 4,
      price = 50
},
{
      id = 14,
      item_id = 2,
      num = 150,
      unlock_floor = 39,
      buy_limit = 8,
      price = 50
},
{
      id = 15,
      item_id = 2001,
      num = 5,
      unlock_floor = 24,
      buy_limit = 2,
      price = 100
},
{
      id = 16,
      item_id = 2002,
      num = 5,
      unlock_floor = 24,
      buy_limit = 2,
      price = 50
},
{
      id = 17,
      item_id = 2003,
      num = 5,
      unlock_floor = 24,
      buy_limit = 2,
      price = 60
},
{
      id = 18,
      item_id = 2004,
      num = 5,
      unlock_floor = 24,
      buy_limit = 2,
      price = 70
},
{
      id = 19,
      item_id = 2005,
      num = 5,
      unlock_floor = 24,
      buy_limit = 2,
      price = 80
},
{
      id = 20,
      item_id = 2001,
      num = 5,
      unlock_floor = 39,
      buy_limit = 5,
      price = 100
},
{
      id = 21,
      item_id = 2002,
      num = 5,
      unlock_floor = 39,
      buy_limit = 5,
      price = 50
},
{
      id = 22,
      item_id = 2003,
      num = 5,
      unlock_floor = 39,
      buy_limit = 5,
      price = 60
},
{
      id = 23,
      item_id = 2004,
      num = 5,
      unlock_floor = 39,
      buy_limit = 5,
      price = 70
},
{
      id = 24,
      item_id = 2005,
      num = 5,
      unlock_floor = 39,
      buy_limit = 5,
      price = 80
},
{
      id = 25,
      item_id = 14,
      num = 10,
      unlock_floor = 10,
      buy_limit = 2,
      price = 60
},
{
      id = 26,
      item_id = 14,
      num = 10,
      unlock_floor = 20,
      buy_limit = 2,
      price = 60
},
{
      id = 27,
      item_id = 14,
      num = 10,
      unlock_floor = 30,
      buy_limit = 2,
      price = 60
},
{
      id = 28,
      item_id = 14,
      num = 10,
      unlock_floor = 40,
      buy_limit = 2,
      price = 60
},
{
      id = 29,
      item_id = 14,
      num = 10,
      unlock_floor = 50,
      buy_limit = 2,
      price = 60
}
  }
}

return Rescue
