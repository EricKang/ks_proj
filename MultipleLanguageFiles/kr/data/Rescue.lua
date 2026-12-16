local Rescue = {
      floor_height = 55,
      day_refresh = 1,
      back_floor = 7,
      begin = "2019.04.29-11:00",
      length = 4320,
      store_length = 4320,
      min_desc = "집합! 로가를 구출하세요.",
      min_png = "yingjiuxingdong_min",
      tab_name = "구호 작전",
      max_desc = "여, 여러분이 이전에 획득한 운석원핵을 더 조사하기 위, 위해 지금은 특별한 기술이 필요해요..이 기술을 알고 있는 자가 지금 바로 PTH 재단의 모 시설 최고층에 있어요. 여러분이 그녀를 시설 밖으로 데, 데려와 줄 수 있나요? ",
      max_png = "yingjiuxingdong_max",
      max_title = "한정상점 동시 개방",
      rule_desc = "1. 이벤트 시작 시 감응자 <color=#FFFF00>8명</color>을 설정할 수 있습니다. 이중 <color=#FFFF00>4명</color>을 선택해 팀을 만들어 전투에 참여하세요.\n2. 전투 중 감소한 <color=#FFFF00>HP</color>와 <color=#FFFF00>군림 에너지</color>는 후속 스테이지로 <color=#FFFF00>계승</color>됩니다.\n3. 스테이지에서 언제든 8명의 감응자 중에서 다시 팀을 만들 수 있습니다.\n4. 전투 스테이지마다 도전 기회가 <color=#FFFF00>2회</color> 제공됩니다. 패하거나 투항해도 도전 기회가 소모됩니다.\n5. 구호 작전 스테이지는 <color=#FFFF00>행동력</color>을 소모하지 않고 지휘관 EXP가 증가하지 않습니다.\n6. 구호 작전은 매주 <color=#FFFF00>8회</color> 도전을 갱신할 수 있습니다. 갱신 후 모든 유닛은 <color=#FFFF00>초기 상태</color>가 됩니다.\n7. 구호 작전 스테이지는 조사층, 보급층, BUFF층으로 나뉩니다. 수동으로 초기화하면 조사층과 BUFF층만 초기화되고 보급층은 초기화되지 않습니다.\n8. 구호 작전은 매주 시스템이 초기화합니다. 시스템 초기화 후 조사층, 보급층, BUFF층 모두 초기화됩니다. 수동 갱신 횟수가 8회로 복구됩니다.\n9.구호 작전의 구호 보급은  <color=#FFFF00>보급 상점</color>에서 각종 아이템으로 교환할 수 있습니다.보급 상점은  <color=#FFFF00>매월</color> 초기화되며 보유한  <color=#FFFF00>구호 보급</color>은 리셋됩니다.  ",
      rank_desc = "매일 0시 랭킹 갱신",
      reset_rule = "2|8",
      reset_cost = "{2|0}{2|0}{2|0}{2|40}{2|60}{2|80}{2|100}{2|120}",
      rescue_stage = {
{
      id = 1,
      type = 1,
      stageid = 9001,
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
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 3,
      type = 3,
      unlock = 2,
      rewards = "{10|27}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 4,
      type = 1,
      unlock = 3,
      stageid = 9002,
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
      rewards = "{10|27}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 6,
      type = 1,
      unlock = 5,
      stageid = 9003,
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
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 8,
      type = 1,
      unlock = 7,
      stageid = 9004,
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
      stageid = 9005,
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
      rewards = "{10|36}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 11,
      type = 1,
      unlock = 10,
      stageid = 9006,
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
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 13,
      type = 1,
      unlock = 12,
      stageid = 9007,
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
      stageid = 9008,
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
      rewards = "{10|36}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 16,
      type = 1,
      unlock = 15,
      stageid = 9009,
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
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 18,
      type = 1,
      unlock = 17,
      stageid = 9010,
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
      stageid = 9011,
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
      rewards = "{10|45}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 21,
      type = 1,
      unlock = 20,
      stageid = 9012,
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
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 23,
      type = 1,
      unlock = 22,
      stageid = 9013,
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
      stageid = 9014,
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
      rewards = "{10|45}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 26,
      type = 1,
      unlock = 25,
      stageid = 9015,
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
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 28,
      type = 1,
      unlock = 27,
      stageid = 9016,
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
      stageid = 9017,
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
      rewards = "{10|54}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 31,
      type = 1,
      unlock = 30,
      stageid = 9018,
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
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 33,
      type = 1,
      unlock = 32,
      stageid = 9019,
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
      stageid = 9020,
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
      rewards = "{10|54}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 36,
      type = 1,
      unlock = 35,
      stageid = 9021,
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
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 38,
      type = 1,
      unlock = 37,
      stageid = 9022,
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
      stageid = 9023,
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
      rewards = "{10|63}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 41,
      type = 1,
      unlock = 40,
      stageid = 9024,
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
      rewards = "",
      buff = "9001|9002|9003",
      win_cond = "",
      cond1 = ""
},
{
      id = 43,
      type = 1,
      unlock = 42,
      stageid = 9025,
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
      stageid = 9026,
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
      rewards = "{10|63}",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 46,
      type = 1,
      unlock = 45,
      stageid = 9027,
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
      rewards = "",
      buff = "9004|9005|9006",
      win_cond = "",
      cond1 = ""
},
{
      id = 48,
      type = 1,
      unlock = 47,
      stageid = 9028,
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
      stageid = 9029,
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 50,
      type = 1,
      unlock = 49,
      stageid = 9030,
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 51,
      type = 1,
      unlock = 49,
      stageid = 9036,
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 52,
      type = 1,
      unlock = 49,
      stageid = 9037,
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 53,
      type = 1,
      unlock = 49,
      stageid = 9038,
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 54,
      type = 1,
      unlock = 49,
      stageid = 9039,
      challenges = 2,
      rewards = "",
      buff = "",
      win_cond = "",
      cond1 = ""
},
{
      id = 55,
      type = 1,
      unlock = 49,
      stageid = 9040,
      challenges = 2,
      rewards = "",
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
