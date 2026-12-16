local Privilege = {
  {
    id = 101,
    name = "Stamina Purchase Privilege",
    desc = "Increased daily Stamina purchase count",
    enum = 1,
    par = 3
  },
  {
    id = 102,
    name = "Credit Purchase Privilege",
    desc = "Increased daily Credit purchase count",
    enum = 2,
    par = 3
  },
  {
    id = 103,
    name = "Retreat Privilege",
    desc = "Stamina loss reduction from defeat/surrender",
    enum = 3,
    par = -100
  },
  {
    id = 104,
    name = "Daily Bonus Privilege",
    desc = "At the first login of the day, all \"Sara's Assist\" and \"AP Supply\" (including the rewards missed or available later) for the day are mailed to you (these mails are valid for 7 days) and shown as \"claimed\".",
    enum = 4,
    par = 1
  },
  {
    id = 105,
    name = "Daily Sign-in Privilege",
    desc = "Missed daily sign-in rewards are mailed to you after 12:00 (these mails are valid for 3 days).",
    enum = 5,
    par = 1
  },
  {
    id = 106,
    name = "Daily/Weekly Quest Privilege",
    desc = "New daily/weekly quests  may appear and provide additional rewards. Complete to obtain progress rewards faster",
    enum = 6,
    par = 1
  },
  {
    id = 107,
    name = "Inscription System Privilege",
    desc = "One Reconstruction (cheat code) step modification item is granted each day.",
    enum = 7,
    par = 1
  },
  {
    id = 108,
    name = "Daily Action Privilege",
    desc = "Increased double Daily Action reward count",
    enum = 8,
    par = 1
  },
  {
    id = 110,
    name = "Base Construction Privilege",
    desc = "Elapse reduction for base construction options (Bath upgrade, expansion) taking a period of time",
    enum = 10,
    par = -30
  },
  {
    id = 111,
    name = "Base Progress Privilege",
    desc = "Elapse reduction for all base event options (character bathing, offline quest) taking a period of time",
    enum = 11,
    par = -15
  },
  {
    id = 112,
    name = "Intimacy Stage Privilege",
    desc = "Increased daily Intimacy Stage entries",
    enum = 12,
    par = 2
  },
  {
    id = 221,
    name = "Daily Core Key",
    desc = "Get 300 Core Keys upon purchase. \nClaim 100 Core Keys for 30 days.",
    enum = 221,
    par = 1
  }
}

return Privilege
