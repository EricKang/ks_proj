local Shop2 = {
  {
    id = 13,
    name = "Corner Store",
    en_name = "ShopInBase",
    show = 1,
    open = "2018/1/1",
    close = "2030/12/31",
    reset_times = 8,
    reset_cost = "{1|0}{1|500}{1|1000}{1|2000}{1|3000}{1|4000}{1|4000}{1|8000}",
    auto_reset = "",
    max_purchase = 8,
    hurdles_condtype = 1,
    hurdles_cond = "101|101|101|115|215|315|415|515",
    reset_condtype = 1,
    reset_cond = "101|101|101|115|215|315|415|515",
    item_type = 1,
    ui_type = 1,
    show_token = "1|2"
  },
  {
    id = 14,
    name = "UGD Trade Post",
    en_name = "Shop U.G.",
    show = 0,
    open = "2018/1/1",
    close = "2030/12/31",
    reset_times = 3,
    reset_cost = "",
    auto_reset = "",
    max_purchase = 4,
    hurdles_cond = "",
    reset_cond = "",
    item_type = 1,
    ui_type = 1,
    show_token = "1|3"
  }
}

return Shop2
