local PVPRank = {
  {
    id = 1,
    name = "Overlord",
    icon = "",
    ELO_K = 16,
    max_star = 0,
    win_star = 0,
    lose_star = 0,
    degradation = 0,
    reward = "{2|300}",
    reward2 = "{211|400}",
    lose_forai = 5,
    AI_star = 6,
    AI_elo = 1400,
    ban_hero = "10010|10022"
  },
  {
    id = 2,
    name = "Agent",
    icon = "",
    ELO_K = 32,
    max_star = 5,
    win_star = 1,
    lose_star = -1,
    degradation = 1,
    reward = "{2|120}",
    reward2 = "{211|300}",
    lose_forai = 4,
    AI_star = 5,
    AI_elo = 1400,
    ban_hero = "10010|10022"
  },
  {
    id = 3,
    name = "Cowboy",
    icon = "",
    ELO_K = 32,
    max_star = 5,
    win_star = 1,
    lose_star = -1,
    degradation = 0,
    reward = "{2|60}",
    reward2 = "{211|250}",
    lose_forai = 3,
    AI_star = 4,
    AI_elo = 1300,
    ban_hero = "10010|10022"
  },
  {
    id = 4,
    name = "Newcomer",
    icon = "",
    ELO_K = 32,
    max_star = 5,
    win_star = 1,
    lose_star = 0,
    degradation = 0,
    reward = "",
    reward2 = "{211|200}",
    lose_forai = 2,
    AI_star = 3,
    AI_elo = 1200,
    ban_hero = "10010|10022"
  }
}

return PVPRank
