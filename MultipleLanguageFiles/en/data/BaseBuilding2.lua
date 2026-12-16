local BaseBuilding2 = {
  {
    id = 101,
    name = "Command Center",
    desc = "By dispatching characters to the Command Center, each character gains 1 Contribution every 6 mins.",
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
    level_desc = "Allows the deployment of <color=#FFFF00>2</color> for the duty \n <color=#FFFF00>30</color> Contributions can be retained for each character. \n <color=#FFFF00>10</color> rewards for Facility visits each day"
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
    level_desc = "Allows the deployment of <color=#FFFF00>3</color> for the duty \n <color=#FFFF00>40</color> Contributions can be retained for each character. \nFrom Facility visits you get <color=#FFFF00>11</color> reward chances each day."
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
    level_desc = "Allows the deployment of <color=#FFFF00>4</color> for the duty \n <color=#FFFF00>50</color> Contributions can be retained for each character. \nFrom Facility visits you get <color=#FFFF00>12</color> reward chances each day."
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
    level_desc = "Allows the deployment of <color=#FFFF00>5</color> for the duty \n <color=#FFFF00>60</color> Contributions can be retained for each character. \nFrom Facility visits you get <color=#FFFF00>13</color> reward chances each day."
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
    level_desc = "Allows the deployment of <color=#FFFF00>6</color> for the duty \n <color=#FFFF00>70</color> Contributions can be retained for each character. \nFrom Facility visits you get <color=#FFFF00>14</color> reward chances each day."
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
    level_desc = "Allows the deployment of <color=#FFFF00>7</color> for the duty \n <color=#FFFF00>80</color> Contributions can be retained for each character. \nFrom Facility visits you get <color=#FFFF00>15</color> reward chances each day."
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
    level_desc = "Allows the deployment of <color=#FFFF00>8</color> for the duty \n <color=#FFFF00>90</color> Contributions can be retained for each character. \nFrom Facility visits you get <color=#FFFF00>16</color> reward chances each day."
  }
}
  },
  {
    id = 102,
    name = "Database",
    desc = "Allows you to search characters, enemies, stages and stories.",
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
    name = "Dorm",
    desc = "Allows you to improve character Intimacy level, and improve character stats to unlock Special Gear",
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
    name = "Bath",
    desc = "By dispatching characters to the Bathrooms, each character gains Intimacy, EXP and Credits every 6 mins.",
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
    level_desc = "Allows having <color=#FFFF00>1#</color> Bathroom(s) active.\nYou can assign <color=#FFFF00>2</color> to a Bathroom at a time."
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
    level_desc = "Allows having <color=#FFFF00>1#</color> Bathroom(s) active.\nYou can assign <color=#FFFF00>3</color> to a Bathroom at a time, the benefit cap is increased."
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
    level_desc = "Allows having <color=#FFFF00>2#</color> Bathroom(s) active.\nYou can assign <color=#FFFF00>3</color> to a Bathroom at a time, the benefit cap is increased."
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
    level_desc = "Allows having <color=#FFFF00>2#</color> Bathroom(s) active.\nYou can assign <color=#FFFF00>4</color> to a Bathroom at a time, the benefit cap is increased."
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
    level_desc = "Allows having <color=#FFFF00>3#</color> Bathroom(s) active.\nYou can assign <color=#FFFF00>4</color> to a Bathroom at a time, the benefit cap is increased."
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
    level_desc = "Allows having <color=#FFFF00>3#</color> Bathroom(s) active.\nYou can assign <color=#FFFF00>5</color> to a Bathroom at a time, the benefit cap is increased."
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
    level_desc = "Allows having <color=#FFFF00>3#</color> Bathroom(s) active \nYou can assign <color=#FFFF00>6</color> to a Bathroom at a time, the benefit cap is increased."
  }
}
  },
  {
    id = 105,
    name = "Diner",
    desc = "Dispatch character as chef to make bentos for the Commission Quests Increases the AP claimed from AP Supply.",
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
    level_desc = "<color=#FFFF00>2</color> Chef POS \n <color=#FFFF00>1</color> Bento ( <color=#FFFF00>60</color> servings)"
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
    level_desc = "<color=#FFFF00>2</color> Chef POS \n <color=#FFFF00>2</color> Bentos ( <color=#FFFF00>80</color> servings) \nThe AP Supply provides <color=#FFFF00>10</color> additional AP."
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
    level_desc = "<color=#FFFF00>3</color> Chef POS \n <color=#FFFF00>2</color> Bentos ( <color=#FFFF00>150</color> servings) \nThe AP Supply provides <color=#FFFF00>20</color> additional AP."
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
    level_desc = "<color=#FFFF00>3</color> Chef POS \n <color=#FFFF00>3</color> Bentos ( <color=#FFFF00>180</color> servings) \nThe AP Supply provides <color=#FFFF00>30</color> additional AP."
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
    level_desc = "<color=#FFFF00>4</color> Chef POS \n <color=#FFFF00>3</color> Bentos ( <color=#FFFF00>280</color> servings) \nThe AP Supply provides <color=#FFFF00>40</color> additional AP."
  }
}
  },
  {
    id = 106,
    name = "Commission Center",
    desc = "Allows you to dispatch characters and mercenaries for Commission Quests",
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
    level_desc = "Allows the commission of <color=#FFFF00>green</color> quests."
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "Allows the commission of <color=#FFFF00>green</color> quests. \nThere is a chance to provide <color=#FFFF00>blue</color> quests."
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "Allows the commission of <color=#FFFF00>green</color> quests. \nThere is a higher chance to provide <color=#FFFF00>blue</color> quests."
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "Allows the commission of <color=#FFFF00>green</color> quests. \nThere is a higher chance to provide <color=#FFFF00>blue</color> quests. \nThere is a chance to provide <color=#FFFF00>purple</color> quests."
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10601,
    heroes = 0,
    hero_capacity = 0,
    level_desc = "Allows the commission of <color=#FFFF00>green</color> quests. \nThere is a higher chance to provide <color=#FFFF00>blue</color> quests. \nThere is a higher chance to provide <color=#FFFF00>purple</color> quests."
  }
}
  },
  {
    id = 107,
    name = "Corner Store",
    desc = "Allows you to purchase items for training",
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
    name = "Module Lab",
    desc = "Allows you to perform general module lab and editing",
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
    level_desc = "Allows the insertion of <color=#FFFF00>2</color> modules"
  },
  {
    level = 2,
    build_cost = "{302|200}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 3,
    level_desc = "Allows the insertion of <color=#FFFF00>3</color> modules"
  },
  {
    level = 3,
    build_cost = "{302|500}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 4,
    level_desc = "Allows the insertion of <color=#FFFF00>4</color> modules"
  },
  {
    level = 4,
    build_cost = "{302|1200}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 5,
    level_desc = "Allows the insertion of <color=#FFFF00>5</color> modules"
  },
  {
    level = 5,
    build_cost = "{302|2000}",
    rooms = 1,
    rooms_id = 10801,
    heroes = 0,
    hero_capacity = 0,
    ex_fun = 6,
    level_desc = "Allows the insertion of <color=#FFFF00>6</color> modules"
  }
}
  }
}

return BaseBuilding2
