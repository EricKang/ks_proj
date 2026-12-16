local BaseBuilding2 = {
  {
    id = 101,
    name = "ศูนย์บัญชาการ",
    desc = "หลังจากส่งตัวละครเข้าสู่ศูนย์บัญชาการแล้ว ทุก 6 นาทีตัวละครทุกตัวจะได้รับค่าคุณูปการ 1 แต้ม",
    type = 1,
    BuildingFun = {
  {
    level = 1,
    build_cost = "{1|1000}",
    rooms = 1,
    rooms_id = 10101,
    heroes = 2,
    hero_capacity = 30,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|20}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>2</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>30</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>10</color> ครั้ง"
  },
  {
    level = 2,
    build_cost = "{1|2000}",
    build_cost2 = 60,
    rooms = 1,
    rooms_id = 10101,
    heroes = 3,
    hero_capacity = 40,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|30}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>3</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>40</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>11</color> ครั้ง"
  },
  {
    level = 3,
    build_cost = "{1|3000}",
    build_cost2 = 480,
    rooms = 1,
    rooms_id = 10101,
    heroes = 4,
    hero_capacity = 50,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|40}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>4</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>50</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>12</color> ครั้ง"
  },
  {
    level = 4,
    build_cost = "{1|4000}",
    build_cost2 = 2000,
    rooms = 1,
    rooms_id = 10101,
    heroes = 5,
    hero_capacity = 60,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|50}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>5</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>60</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>13</color> ครั้ง"
  },
  {
    level = 5,
    build_cost = "{1|5000}",
    build_cost2 = 6000,
    rooms = 1,
    rooms_id = 10101,
    heroes = 6,
    hero_capacity = 70,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|60}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>6</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>70</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>14</color> ครั้ง"
  },
  {
    level = 6,
    build_cost = "{1|6000}",
    build_cost2 = 12600,
    rooms = 1,
    rooms_id = 10101,
    heroes = 7,
    hero_capacity = 80,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|70}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>7</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>80</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>15</color> ครั้ง"
  },
  {
    level = 7,
    build_cost = "{1|7000}",
    build_cost2 = 22400,
    rooms = 1,
    rooms_id = 10101,
    heroes = 8,
    hero_capacity = 90,
    output = "{302|1}",
    output_interval = 360,
    visit_rew = "{302|80}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถตั้งค่าตัวละครเฝ้ายาม <color=#FFFF00>8</color> คน\nทุกตัวละครจัดเก็บค่าคุณูปการได้ <color=#FFFF00>90</color> แต้ม\nสิ่งอำนวยความสะดวกฐานแต่ละวันจะได้รับรางวัลถูกเยี่ยม <color=#FFFF00>16</color> ครั้ง"
  }
}
  },
  {
    id = 102,
    name = "ฐานข้อมูล",
    desc = "สามารถค้นหาตัวละคร ศัตรู และเนื้อเรื่องด่าน",
    type = 2,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|1",
    build_cost = "{302|30}",
    rooms = 1,
    rooms_id = 10201,
    heroes = 0,
    hero_capacity = 0
  }
}
  },
  {
    id = 103,
    name = "หอพัก",
    desc = "สามารถอัปเลเวลค่ามิตรภาพของตัวละคร เพิ่มสเตตัสตัวละครเพื่อปลดล็อกเกียร์ประจำตัว",
    type = 3,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|1",
    build_cost = "{302|30}",
    rooms = 1,
    rooms_id = 10301,
    heroes = 0,
    hero_capacity = 0
  }
}
  },
  {
    id = 104,
    name = "โรงอาบน้ำ",
    desc = "หลังจากส่งตัวละครไปอาบน้ำในห้องอาบน้ำที่สอดคล้องแล้ว ทุก 6 นาทีตัวละครทุกตัวจะได้รับรางวัลแต้มค่ามิตรภาพ แต้ม EXP ตัวละคร และแต้มเครดิต",
    type = 4,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|2",
    build_cost = "{302|60}",
    rooms = 1,
    rooms_id = 10401,
    heroes = 2,
    hero_capacity = 1800,
    output = "{61|30}",
    output_interval = 360,
    visit_rew = "{7|5}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>1#</color> ห้อง\nห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>2</color> คน"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10401,
    heroes = 3,
    hero_capacity = 3600,
    output = "{61|30}",
    output_interval = 360,
    visit_rew = "{7|7}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>1#</color> ห้อง\nห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>3</color> คน ขีดจำกัดการจัดเก็บรายได้เพิ่มขึ้น"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 2,
    rooms_id = "10401|10402",
    heroes = 3,
    hero_capacity = "4500|750",
    output = "{61|30}{62|5}",
    output_interval = 360,
    visit_rew = "{7|10}|{4108|2}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>2#</color> ห้อง\nทุกห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>3</color> คน ขีดจำกัดการจัดเก็บรายได้เพิ่มขึ้น"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 2,
    rooms_id = "10401|10402",
    heroes = 4,
    hero_capacity = "7200|1200",
    output = "{61|30}{62|5}",
    output_interval = 360,
    visit_rew = "{7|12}|{4108|2}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>2#</color> ห้อง\nทุกห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>4</color> คน ขีดจำกัดการจัดเก็บรายได้เพิ่มขึ้น"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 3,
    rooms_id = "10401|10402|10403",
    heroes = 4,
    hero_capacity = "8400|1400|14000",
    output = "{61|30}{62|5}{1|50}",
    output_interval = 360,
    visit_rew = "{7|15}|{4108|3}|{1|3000}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>3#</color> ห้อง\nทุกห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>4</color> คน ขีดจำกัดการจัดเก็บรายได้เพิ่มขึ้น"
  },
  {
    level = 6,
    build_cost = "{302|5000}",
    rooms = 3,
    rooms_id = "10401|10402|10403",
    heroes = 5,
    hero_capacity = "12000|2000|20000",
    output = "{61|30}{62|5}{1|50}",
    output_interval = 360,
    visit_rew = "{7|17}|{4108|3}|{1|3500}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>3#</color> ห้อง\nทุกห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>5</color> คน ขีดจำกัดการจัดเก็บรายได้เพิ่มขึ้น"
  },
  {
    level = 7,
    build_cost = "{302|10000}",
    rooms = 3,
    rooms_id = "10401|10402|10403",
    heroes = 6,
    hero_capacity = "16200|2700|27000",
    output = "{61|30}{62|5}{1|50}",
    output_interval = 360,
    visit_rew = "{7|20}|{4108|4}|{1|4000}",
    bevisit_rew = "{302|10}",
    level_desc = "สามารถเปิดห้องอาบน้ำ <color=#FFFF00>3#</color> ห้อง\nทุกห้องอาบน้ำสามารถรองรับได้ <color=#FFFF00>6</color> คน ขีดจำกัดการจัดเก็บรายได้เพิ่มขึ้น"
  }
}
  },
  {
    id = 105,
    name = "ร้านอาหาร",
    desc = "ส่งตัวละครรับตำแหน่งเชฟทำเบนโตะ ใช้สำหรับส่งเควสมอบหมาย เพิ่มพลังปฏิบัติการที่ได้รับจากเสบียงพลังปฏิบัติการ",
    type = 5,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|3",
    build_cost = "{302|60}",
    rooms = 1,
    rooms_id = 10501,
    heroes = 2,
    hero_capacity = 0,
    buding_capacity = "1|60",
    output = "{301|1}",
    output_interval = 360,
    level_desc = "ตำแหน่งเชฟ <color=#FFFF00>2</color> ตำแหน่ง\nกล่องข้าวเบนโตะ <color=#FFFF00>1</color> กล่อง (ความจุ <color=#FFFF00>60</color> )"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10501,
    heroes = 2,
    hero_capacity = 0,
    buding_capacity = "2|80",
    output = "{301|1}",
    output_interval = 360,
    ex_fun = "{4|10}",
    level_desc = "ตำแหน่งเชฟ <color=#FFFF00>2</color> ตำแหน่ง\nกล่องข้าวเบนโตะ <color=#FFFF00>2</color> กล่อง (ความจุ <color=#FFFF00>80</color> )\nเสบียงพลังปฏิบัติการได้รับพลังปฏิบัติการ <color=#FFFF00>10</color> แต้มเพิ่มเติม"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10501,
    heroes = 3,
    hero_capacity = 0,
    buding_capacity = "2|150",
    output = "{301|1}",
    output_interval = 360,
    ex_fun = "{4|20}",
    level_desc = "ตำแหน่งเชฟ <color=#FFFF00>3</color> ตำแหน่ง\nกล่องข้าวเบนโตะ <color=#FFFF00>2</color> กล่อง (ความจุ <color=#FFFF00>150</color> )\nเสบียงพลังปฏิบัติการได้รับพลังปฏิบัติการ <color=#FFFF00>20</color> แต้มเพิ่มเติม"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10501,
    heroes = 3,
    hero_capacity = 0,
    buding_capacity = "3|180",
    output = "{301|1}",
    output_interval = 360,
    ex_fun = "{4|30}",
    level_desc = "ตำแหน่งเชฟ <color=#FFFF00>3</color> ตำแหน่ง\nกล่องข้าวเบนโตะ<color=#FFFF00>3</color> กล่อง (ความจุ <color=#FFFF00>180</color> )\nเสบียงพลังปฏิบัติการได้รับพลังปฏิบัติการ <color=#FFFF00>30</color> แต้มเพิ่มเติม"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10501,
    heroes = 4,
    hero_capacity = 0,
    buding_capacity = "3|280",
    output = "{301|1}",
    output_interval = 360,
    ex_fun = "{4|40}",
    level_desc = "ตำแหน่งเชฟ <color=#FFFF00>4</color> ตำแหน่ง\nกล่องข้าวเบนโตะ <color=#FFFF00>3</color> กล่อง (ความจุ <color=#FFFF00>280</color> )\nเสบียงพลังปฏิบัติการได้รับพลังปฏิบัติการ <color=#FFFF00>40</color> แต้มเพิ่มเติม"
  }
}
  },
  {
    id = 106,
    name = "ศูนย์มอบหมาย",
    desc = "สามารถส่งตัวละครและทหารรับจ้างทำเควสมอบหมายได้",
    type = 6,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|3",
    build_cost = "{302|60}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "สามารถส่งเควส<color=#FFFF00>คุณภาพสีเขียว</color>ได้"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "สามารถส่งเควส<color=#FFFF00>คุณภาพสีเขียว</color>ได้\nมีโอกาสปรากฏเควส<color=#FFFF00>คุณภาพสีฟ้า</color>"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "สามารถส่งเควส<color=#FFFF00>คุณภาพสีเขียว</color>ได้\nโอกาสปรากฏเควส<color=#FFFF00>คุณภาพสีฟ้า</color>เพิ่มขึ้น"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "สามารถส่งเควส<color=#FFFF00>คุณภาพสีเขียว</color>ได้\nโอกาสปรากฏเควส<color=#FFFF00>คุณภาพสีฟ้า</color>เพิ่มขึ้น\nมีโอกาสปรากฏเควส<color=#FFFF00>คุณภาพสีม่วง</color>"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "สามารถส่งเควส<color=#FFFF00>คุณภาพสีเขียว</color>ได้\nโอกาสปรากฏเควส<color=#FFFF00>คุณภาพสีฟ้า</color>เพิ่มขึ้น\nโอกาสปรากฏเควส<color=#FFFF00>คุณภาพสีม่วง</color>เพิ่มขึ้น"
  }
}
  },
  {
    id = 107,
    name = "ร้านค้า",
    desc = "ซื้อไอเทมปลูกฝังต่างๆ",
    type = 7,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|2",
    build_cost = "{302|120}",
    rooms = 1,
    rooms_id = 10701,
    heroes = 0,
    hero_capacity = 0
  }
}
  },
  {
    id = 108,
    name = "ศูนย์วิจัยโมดูล",
    desc = "สามารถดำเนินการวิจัยและแก้ไขโมดูลทั่วไปได้",
    type = 8,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|2",
    build_cost = "{302|60}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 2,
    level_desc = "สามารถรวมโมดูลได้ <color=#FFFF00>2</color> ชิ้น"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 3,
    level_desc = "สามารถรวมโมดูลได้ <color=#FFFF00>3</color> ชิ้น"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 4,
    level_desc = "สามารถรวมโมดูลได้ <color=#FFFF00>4</color> ชิ้น"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 5,
    level_desc = "สามารถรวมโมดูลได้ <color=#FFFF00>5</color> ชิ้น"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 6,
    level_desc = "สามารถรวมโมดูลได้ <color=#FFFF00>6</color> ชิ้น"
  }
}
  }
}

return BaseBuilding2
