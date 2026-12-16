local BaseBuilding2 = {
  {
    id = 101,
    name = "司令部",
    desc = "司令部にキャラを派遣すると、各キャラは6分毎に1ポイントの貢献度を獲得できます",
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
    level_desc = "勤務キャラ<color=#FFFF00>2</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>30</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>10</color>回"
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
    level_desc = "勤務キャラ<color=#FFFF00>3</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>40</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>11</color>回"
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
    level_desc = "勤務キャラ<color=#FFFF00>4</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>50</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>12</color>回"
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
    level_desc = "勤務キャラ<color=#FFFF00>5</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>60</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>13</color>回"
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
    level_desc = "勤務キャラ<color=#FFFF00>6</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>70</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>14</color>回"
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
    level_desc = "勤務キャラ<color=#FFFF00>7</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>80</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>15</color>回"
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
    level_desc = "勤務キャラ<color=#FFFF00>8</color>名派遣可能\nキャラ貢献度保有上限<color=#FFFF00>90</color>ポイント\n施設被訪問報酬受領上限<color=#FFFF00>16</color>回"
  }
}
  },
  {
    id = 102,
    name = "資料室",
    desc = "キャラ、敵、物語などの情報を調べられます",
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
    name = "宿舎",
    desc = "キャラ好感度やステータスの上昇、専用記憶装置の可能などが可能です",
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
    name = "浴場",
    desc = "浴場にキャラを入浴させると、各キャラは6分毎に好感度や経験値、クレジットなどの報酬を獲得できます",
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
    level_desc = "<color=#FFFF00>浴場I</color>開放\n入浴上限<color=#FFFF00>2</color>人"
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
    level_desc = "<color=#FFFF00>浴場I</color>開放\n入浴上限<color=#FFFF00>3</color>人、報酬保有上限上昇"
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
    level_desc = "<color=#FFFF00>浴場II</color>開放\n入浴上限<color=#FFFF00>3</color>人、報酬保有上限上昇"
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
    level_desc = "<color=#FFFF00>浴場II</color>開放\n入浴上限<color=#FFFF00>4</color>人、報酬保有上限上昇"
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
    level_desc = "<color=#FFFF00>浴場III</color>開放\n入浴上限<color=#FFFF00>4</color>人、報酬保有上限上昇"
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
    level_desc = "<color=#FFFF00>浴場III</color>開放\n入浴上限<color=#FFFF00>5</color>人、報酬保有上限上昇"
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
    level_desc = "<color=#FFFF00>浴場III</color>開放\n入浴上限<color=#FFFF00>6</color>人、報酬保有上限上昇"
  }
}
  },
  {
    id = 105,
    name = "ダイナー",
    desc = "料理人としてキャラを派遣すると、任務委託に使用するお弁当を獲得できます。また、体力補給で受領できるスタミナも増えます",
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
    level_desc = "料理人<color=#FFFF00>2</color>名\nお弁当箱<color=#FFFF00>1</color>個（上限<color=#FFFF00>60</color>）"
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
    level_desc = "料理人<color=#FFFF00>2</color>名\nお弁当箱<color=#FFFF00>2</color>個（上限<color=#FFFF00>80</color>）\n体力補給でスタミナ<color=#FFFF00>10</color>追加獲得可"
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
    level_desc = "料理人<color=#FFFF00>3</color>名\nお弁当箱<color=#FFFF00>2</color>個（上限<color=#FFFF00>150</color>）\n体力補給でスタミナ<color=#FFFF00>20</color>追加獲得可"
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
    level_desc = "料理人<color=#FFFF00>3</color>名\nお弁当箱<color=#FFFF00>3</color>個（上限<color=#FFFF00>180</color>）\n体力補給でスタミナ<color=#FFFF00>30</color>追加獲得可"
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
    level_desc = "料理人<color=#FFFF00>4</color>名\nお弁当箱<color=#FFFF00>3</color>個（上限<color=#FFFF00>280</color>）\n体力補給でスタミナ<color=#FFFF00>40</color>追加獲得可"
  }
}
  },
  {
    id = 106,
    name = "任務委託",
    desc = "キャラや傭兵を派遣し、任務を委託することができます",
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
    level_desc = "<color=#FFFF00>緑色任務</color>派遣可能"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "<color=#FFFF00>緑色任務</color>派遣可能\n一定確率で<color=#FFFF00>青色任務</color>が出現"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "<color=#FFFF00>緑色任務</color>派遣可能\n<color=#FFFF00>青色任務</color>の出現率上昇"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "<color=#FFFF00>緑色任務</color>派遣可能\n<color=#FFFF00>青色任務</color>の出現率上昇\n一定確率で<color=#FFFF00>紫色任務</color>が出現"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "<color=#FFFF00>緑色任務</color>派遣可能\n<color=#FFFF00>青色任務</color>の出現率上昇\n<color=#FFFF00>紫色任務</color>の出現率上昇"
  }
}
  },
  {
    id = 107,
    name = "コンビニ",
    desc = "各アイテムを購入することができます",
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
    name = "研究所",
    desc = "通用モジュールの研究及び編集が可能です。",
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
    level_desc = "モジュール<color=#FFFF00>2</color>個編入可能。"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 3,
    level_desc = "モジュール<color=#FFFF00>3</color>個編入可能。"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 4,
    level_desc = "モジュール<color=#FFFF00>4</color>個編入可能。"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 5,
    level_desc = "モジュール<color=#FFFF00>5</color>個編入可能。"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 6,
    level_desc = "モジュール<color=#FFFF00>6</color>個編入可能。"
  }
}
  }
}

return BaseBuilding2
