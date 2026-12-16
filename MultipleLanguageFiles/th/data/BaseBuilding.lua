local BaseBuilding = {
  {
    id = 101,
    name = "โรงอาบน้ำ# 1",
    type = 1,
    BuildingFun = {
  {
    level = 1,
    fun_par1 = 2,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 2,
    cost = "{2|60}"
  },
  {
    level = 2,
    build_cond = "101|1",
    build_time = 3600,
    build_cost1 = "{1|10000}",
    build_cost2 = "{2|300}",
    fun_par1 = 3,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 3,
    cost = "{2|90}"
  },
  {
    level = 3,
    build_cond = "101|2",
    build_time = 7200,
    build_cost1 = "{1|20000}",
    build_cost2 = "{2|600}",
    fun_par1 = 3,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 5,
    cost = "{2|150}"
  },
  {
    level = 4,
    build_cond = "101|3",
    build_time = 14400,
    build_cost1 = "{1|40000}",
    build_cost2 = "{2|1200}",
    fun_par1 = 4,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 6,
    cost = "{2|180}"
  },
  {
    level = 5,
    build_cond = "101|4",
    build_time = 28800,
    build_cost1 = "{1|80000}",
    build_cost2 = "{2|2400}",
    fun_par1 = 4,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 8,
    cost = "{2|240}"
  }
}
  },
  {
    id = 102,
    name = "โรงอาบน้ำ# 2",
    type = 1,
    BuildingFun = {
  {
    level = 1,
    build_cond = "101|2",
    build_time = 7200,
    build_cost1 = "{2|1500}",
    build_cost2 = "{2|600}",
    fun_par1 = 2,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 2,
    cost = "{2|60}"
  },
  {
    level = 2,
    build_cond = "102|1",
    build_time = 3600,
    build_cost1 = "{1|20000}",
    build_cost2 = "{2|300}",
    fun_par1 = 3,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 3,
    cost = "{2|90}"
  },
  {
    level = 3,
    build_cond = "102|2",
    build_time = 7200,
    build_cost1 = "{1|40000}",
    build_cost2 = "{2|600}",
    fun_par1 = 3,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 5,
    cost = "{2|150}"
  },
  {
    level = 4,
    build_cond = "102|3",
    build_time = 14400,
    build_cost1 = "{1|80000}",
    build_cost2 = "{2|1200}",
    fun_par1 = 4,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 6,
    cost = "{2|180}"
  },
  {
    level = 5,
    build_cond = "102|4",
    build_time = 28800,
    build_cost1 = "{1|160000}",
    build_cost2 = "{2|2400}",
    fun_par1 = 4,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 8,
    cost = "{2|240}"
  }
}
  },
  {
    id = 103,
    name = "โรงอาบน้ำ#3",
    type = 1,
    BuildingFun = {
  {
    level = 1,
    build_cond = "102|1",
    build_time = 7200,
    build_cost1 = "{2|3000}",
    build_cost2 = "{2|600}",
    fun_par1 = 2,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 2,
    cost = "{2|20}"
  },
  {
    level = 2,
    build_cond = "103|1",
    build_time = 3600,
    build_cost1 = "{1|25000}",
    build_cost2 = "{2|300}",
    fun_par1 = 3,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 3,
    cost = "{2|90}"
  },
  {
    level = 3,
    build_cond = "103|2",
    build_time = 7200,
    build_cost1 = "{1|30000}",
    build_cost2 = "{2|600}",
    fun_par1 = 3,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 5,
    cost = "{2|150}"
  },
  {
    level = 4,
    build_cond = "103|3",
    build_time = 14400,
    build_cost1 = "{1|35000}",
    build_cost2 = "{2|1200}",
    fun_par1 = 4,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 6,
    cost = "{2|180}"
  },
  {
    level = 5,
    build_cond = "103|4",
    build_time = 28800,
    build_cost1 = "{1|40000}",
    build_cost2 = "{2|2400}",
    fun_par1 = 4,
    output_type = 1,
    output_interval = 60,
    max_time = 36000,
    output = 8,
    cost = "{2|240}"
  }
}
  },
  {
    id = 201,
    name = "ร้านอาหาร",
    type = 2,
    BuildingFun = {
  {
    level = 1,
    fun_par1 = 2,
    fun_par2 = 1,
    output_type = 2,
    output_interval = 1200,
    max_time = 36000000,
    output = 1
  },
  {
    level = 2,
    build_cond = "201|1",
    build_time = 3600,
    build_cost1 = "{1|20000}",
    build_cost2 = "{2|300}",
    fun_par1 = 2,
    fun_par2 = 2,
    output_type = 2,
    output_interval = 1200,
    max_time = 36000000,
    output = 1
  },
  {
    level = 3,
    build_cond = "201|2",
    build_time = 7200,
    build_cost1 = "{1|40000}",
    build_cost2 = "{2|600}",
    fun_par1 = 3,
    fun_par2 = 2,
    output_type = 2,
    output_interval = 1200,
    max_time = 36000000,
    output = 1
  },
  {
    level = 4,
    build_cond = "201|3",
    build_time = 14400,
    build_cost1 = "{1|80000}",
    build_cost2 = "{2|1200}",
    fun_par1 = 3,
    fun_par2 = 3,
    output_type = 2,
    output_interval = 1200,
    max_time = 36000000,
    output = 1
  },
  {
    level = 5,
    build_cond = "201|4",
    build_time = 28800,
    build_cost1 = "{1|160000}",
    build_cost2 = "{2|2400}",
    fun_par1 = 4,
    fun_par2 = 3,
    output_type = 2,
    output_interval = 1200,
    max_time = 36000000,
    output = 1
  }
}
  }
}

return BaseBuilding
