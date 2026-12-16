local ErrorCode = {
  {
    code = 1,
    desc = "System error"
  },
  {
    code = 1239,
    desc = "Reward error, failed to redeem."
  },
  {
    code = 9000,
    desc = "User doesn't exist."
  },
  {
    code = 9001,
    desc = "Request error."
  },
  {
    code = 9002,
    desc = "Verification info failed, please log in."
  },
  {
    code = 9003,
    desc = "Failed to obtain user basic info."
  },
  {
    code = 9004,
    desc = "Failed to obtain user info."
  },
  {
    code = 9005,
    desc = "User level cannot be empty, ?"
  },
  {
    code = 9006,
    desc = "Failed to obtain config."
  },
  {
    code = 9007,
    desc = "Action error."
  },
  {
    code = 9008,
    desc = "Parameter error."
  },
  {
    code = 9009,
    desc = "Parameter is empty"
  },
  {
    code = 9010,
    desc = "Obtain product config via ID. Parameter cannot be empty."
  },
  {
    code = 9011,
    desc = "Cannot delete CommonParentModel:?"
  },
  {
    code = 9012,
    desc = "Add Value to Key. Parameter is empty."
  },
  {
    code = 9013,
    desc = "Failed to add Value to Key. Key doesn't exist."
  },
  {
    code = 9014,
    desc = "Failed to add Value to Key."
  },
  {
    code = 9015,
    desc = "Failed to refresh cache."
  },
  {
    code = 9016,
    desc = "Server under maintenance. Please wait——"
  },
  {
    code = 9017,
    desc = "Disconnected from Internet."
  },
  {
    code = 9901,
    desc = "Add Diamond log parameter error."
  },
  {
    code = 9902,
    desc = "Add EXP log parameter error."
  },
  {
    code = 9903,
    desc = "Failed to create log data. Illegal call."
  },
  {
    code = 10206,
    desc = "Lacks important parameters for purchases."
  },
  {
    code = 10468,
    desc = "This Pack number has been used. Cannot use again."
  },
  {
    code = 10469,
    desc = "This Pack number doesn't exist. Failed to redeem."
  },
  {
    code = 10471,
    desc = "Failed to redeem."
  },
  {
    code = 10472,
    desc = "Frequent redemption errors. Don't spam Pack Card redemption!"
  },
  {
    code = 10473,
    desc = "Your actions are too frequent. Try again later!"
  },
  {
    code = 10474,
    desc = "Verification number incorrect. Failed to redeem."
  },
  {
    code = 10501,
    desc = "Server data error."
  },
  {
    code = 20000,
    desc = "Login verification error."
  },
  {
    code = 20001,
    desc = "Server status error."
  },
  {
    code = 20002,
    desc = "Registration error"
  },
  {
    code = 20003,
    desc = "Failed to log in."
  },
  {
    code = 20004,
    desc = "Failed to accumulate user login days."
  },
  {
    code = 20005,
    desc = "Failed to integrate data."
  },
  {
    code = 20006,
    desc = "Login error."
  },
  {
    code = 20007,
    desc = "User login info. Parameter is empty."
  },
  {
    code = 20008,
    desc = "Config password error."
  },
  {
    code = 20009,
    desc = "Account or password error."
  },
  {
    code = 20010,
    desc = "You haven't logged in. Please log in."
  },
  {
    code = 20011,
    desc = "Token error. Please re-log in."
  },
  {
    code = 20012,
    desc = "Failed to verify, please log in."
  },
  {
    code = 20013,
    desc = "Your account is suspended."
  },
  {
    code = 20014,
    desc = "Your account is banned."
  },
  {
    code = 20015,
    desc = "Failed to register, missing parameter."
  },
  {
    code = 20016,
    desc = "Failed to obtain Json data table."
  },
  {
    code = 20017,
    desc = "Config table data is empty."
  },
  {
    code = 20018,
    desc = "User ID error."
  },
  {
    code = 20019,
    desc = "Failed to save Stamina."
  },
  {
    code = 20020,
    desc = "No items. Cannot use."
  },
  {
    code = 20021,
    desc = "Failed to add items."
  },
  {
    code = 20022,
    desc = "Failed to register. User ID error."
  },
  {
    code = 20023,
    desc = "Registration resource error."
  },
  {
    code = 20024,
    desc = "Config name, missing parameter."
  },
  {
    code = 20025,
    desc = "Name already exists."
  },
  {
    code = 20026,
    desc = "Name cannot contain special chars."
  },
  {
    code = 20027,
    desc = "Name isn't edited."
  },
  {
    code = 20028,
    desc = "Reset Avatar, parameter is empty."
  },
  {
    code = 20029,
    desc = "Avatar isn't edited."
  },
  {
    code = 20030,
    desc = "Failed to save Avatar."
  },
  {
    code = 20031,
    desc = "Reset character panel, parameter is empty."
  },
  {
    code = 20032,
    desc = "Failed to save character panel."
  },
  {
    code = 20033,
    desc = "Initialize unlocked portraits, parameter is empty."
  },
  {
    code = 20034,
    desc = "Failed to initialize unlocked portraits."
  },
  {
    code = 20035,
    desc = "Obtain unlocked Avatars, parameter is empty."
  },
  {
    code = 20036,
    desc = "No unlocked Avatars."
  },
  {
    code = 20037,
    desc = "No unlocked Frames."
  },
  {
    code = 20038,
    desc = "No unlocked Titles."
  },
  {
    code = 20039,
    desc = "Reset Title, parameter is empty."
  },
  {
    code = 20040,
    desc = "Title isn't edited."
  },
  {
    code = 20041,
    desc = "Add portrait error."
  },
  {
    code = 20042,
    desc = "Obtain portrait config via ID. Parameter cannot be empty."
  },
  {
    code = 20043,
    desc = "Failed to save user info."
  },
  {
    code = 20044,
    desc = "Edit error"
  },
  {
    code = 20045,
    desc = "Failed to save Stamina."
  },
  {
    code = 20046,
    desc = "Failed to lock KEY."
  },
  {
    code = 20047,
    desc = "Please re-log in."
  },
  {
    code = 20048,
    desc = "Your account is logged in on another device. We recommend you change password."
  },
  {
    code = 20101,
    desc = "Failed to obtain user resource info."
  },
  {
    code = 20102,
    desc = "Obtain max Stamina, user ID is empty."
  },
  {
    code = 20103,
    desc = "Obtain max Stamina, user level is empty."
  },
  {
    code = 20104,
    desc = "Obtain Stamina amount, user ID is empty."
  },
  {
    code = 20105,
    desc = "Add Diamond parameter error."
  },
  {
    code = 20106,
    desc = "Failed to add Diamonds."
  },
  {
    code = 20107,
    desc = "Failed to record added Diamonds."
  },
  {
    code = 20108,
    desc = "Not enough Diamonds."
  },
  {
    code = 20109,
    desc = "Failed to reduce Diamonds."
  },
  {
    code = 20110,
    desc = "Failed to record cost Diamonds."
  },
  {
    code = 20111,
    desc = "Obtain item parameter is empty."
  },
  {
    code = 20112,
    desc = "Failed to obtain items. User ID error."
  },
  {
    code = 20113,
    desc = "Add item parameter error."
  },
  {
    code = 20114,
    desc = "Add item parameter is empty."
  },
  {
    code = 20115,
    desc = "Failed to add items."
  },
  {
    code = 20116,
    desc = "Not enough items."
  },
  {
    code = 20117,
    desc = "Failed to reduce items."
  },
  {
    code = 20118,
    desc = "Accumulate acquisition number."
  },
  {
    code = 20119,
    desc = "Accumulate cost amount."
  },
  {
    code = 20120,
    desc = "Not enough Stamina."
  },
  {
    code = 20121,
    desc = "Obtain item type config, parameter is empty."
  },
  {
    code = 20122,
    desc = "Obtain item type config, parameter error."
  },
  {
    code = 20123,
    desc = "Failed to save EXP."
  },
  {
    code = 20201,
    desc = "Failed to initialize user quest, missing parameter."
  },
  {
    code = 20202,
    desc = "Obtain all user quest ID, missing parameter."
  },
  {
    code = 20203,
    desc = "Failed to add quest."
  },
  {
    code = 20204,
    desc = "Refresh daily event, cannot obtain user ID."
  },
  {
    code = 20205,
    desc = "Delete daily quest error."
  },
  {
    code = 20206,
    desc = "Failed to save Quest status adjustment."
  },
  {
    code = 20207,
    desc = "Failed to add iteration quest."
  },
  {
    code = 20208,
    desc = "Failed to edit quest status."
  },
  {
    code = 20209,
    desc = "Quest isn't finished."
  },
  {
    code = 20210,
    desc = "Failed to add quest info."
  },
  {
    code = 20211,
    desc = "No quest claimable."
  },
  {
    code = 20301,
    desc = "StageID doesn't exist."
  },
  {
    code = 20302,
    desc = "Failed to obtain Stage config via Stage ID, parameter cannot be empty."
  },
  {
    code = 20303,
    desc = "Failed to initialize Stage info, parameter is empty."
  },
  {
    code = 20304,
    desc = "Failed to add Stage."
  },
  {
    code = 20305,
    desc = "Obtain all Stage config, parameter is empty."
  },
  {
    code = 20306,
    desc = "Failed to obtain game config info, ? String doesn't exist."
  },
  {
    code = 20307,
    desc = "Failed to load user Stage info, parameter is empty."
  },
  {
    code = 20308,
    desc = "Failed to obtain user Stage info."
  },
  {
    code = 20309,
    desc = "Daily available count exceeded."
  },
  {
    code = 20310,
    desc = "Failed to obtain battle type, parameter is empty."
  },
  {
    code = 20311,
    desc = "Battle type has no config."
  },
  {
    code = 20312,
    desc = "Unknown type name, ?"
  },
  {
    code = 20313,
    desc = "Intimacy instance exceeds daily available count."
  },
  {
    code = 20314,
    desc = "Reset user daily Stage challenge count, parameter is empty."
  },
  {
    code = 20315,
    desc = "Failed to add EXP."
  },
  {
    code = 20316,
    desc = "Failed to save battle info."
  },
  {
    code = 20317,
    desc = "Stage is locked, ?"
  },
  {
    code = 20318,
    desc = "Failed to reset user battle data."
  },
  {
    code = 20319,
    desc = "Battle result, parameter error."
  },
  {
    code = 20320,
    desc = "Battle timed out."
  },
  {
    code = 20321,
    desc = "Failed to add Stage info."
  },
  {
    code = 20322,
    desc = "Failed to save Stage info."
  },
  {
    code = 20323,
    desc = "Result error, parameter is empty."
  },
  {
    code = 20324,
    desc = "Failed to save deployed character info."
  },
  {
    code = 20325,
    desc = "Merge reward, parameter is empty."
  },
  {
    code = 20326,
    desc = "Battle hasn't started."
  },
  {
    code = 20327,
    desc = "Failed to save battle info."
  },
  {
    code = 20328,
    desc = "Obtain Stage enemy team info, missing parameter."
  },
  {
    code = 20329,
    desc = "Obtain enemy config via enemy ID. Parameter cannot be empty."
  },
  {
    code = 20330,
    desc = "Config error. NPC doesn't exist: ?"
  },
  {
    code = 20331,
    desc = "Stage not passed, ?"
  },
  {
    code = 20332,
    desc = "Obtain product config via ID. Parameter cannot be empty."
  },
  {
    code = 20333,
    desc = "Obtain chapter config via ID. Parameter cannot be empty."
  },
  {
    code = 20334,
    desc = "Refresh chapter daily reward count, config is empty."
  },
  {
    code = 20335,
    desc = "Obtain user battle array info, parameter is empty."
  },
  {
    code = 20336,
    desc = "Obtain Faction array info, parameter is empty."
  },
  {
    code = 20337,
    desc = "Save user battle info error."
  },
  {
    code = 20338,
    desc = "This video doesn't exist."
  },
  {
    code = 20401,
    desc = "Add character, missing parameter."
  },
  {
    code = 20402,
    desc = "Add character error."
  },
  {
    code = 20403,
    desc = "Obtain all characters, missing parameter."
  },
  {
    code = 20404,
    desc = "Obtain character info. Parameter is empty."
  },
  {
    code = 20405,
    desc = "Failed to obtain character info, parameter error."
  },
  {
    code = 20406,
    desc = "Add EXP parameter cannot be a negative number."
  },
  {
    code = 20407,
    desc = "Add EXP parameter error."
  },
  {
    code = 20408,
    desc = "Obtain character battle data, missing parameter."
  },
  {
    code = 20409,
    desc = "Obtain multiple character info. Parameter is empty."
  },
  {
    code = 20410,
    desc = "Skill unlocked, parameter is empty."
  },
  {
    code = 20411,
    desc = "Character doesn't exist."
  },
  {
    code = 20412,
    desc = "Skill unlocked, config table data is empty."
  },
  {
    code = 20413,
    desc = "Ultimate unlocked, config table data is empty."
  },
  {
    code = 20414,
    desc = "Obtain character Skill upgrade config via ID. Parameter cannot be empty."
  },
  {
    code = 20415,
    desc = "Skill unlocked, config is empty: ?"
  },
  {
    code = 20416,
    desc = "Skills all at max."
  },
  {
    code = 20417,
    desc = "Character level too low."
  },
  {
    code = 20418,
    desc = "Cost item config error."
  },
  {
    code = 20419,
    desc = "Failed to level up character Skill."
  },
  {
    code = 20420,
    desc = "Ultimate unlocked level no config: ?"
  },
  {
    code = 20421,
    desc = "Failed to level up, not enough items."
  },
  {
    code = 20422,
    desc = "Skill unlocked level no config: ?"
  },
  {
    code = 20423,
    desc = "Select Skill to level up, parameter is empty."
  },
  {
    code = 20424,
    desc = "Skill upgrade not available"
  },
  {
    code = 20425,
    desc = "Failed to select character Skill."
  },
  {
    code = 20426,
    desc = "Skill level cannot exceed Intimacy level."
  },
  {
    code = 20427,
    desc = "Character doesn't exist."
  },
  {
    code = 20428,
    desc = "Failed to save character."
  },
  {
    code = 20501,
    desc = "Obtain team data, missing parameter."
  },
  {
    code = 20502,
    desc = "Team subscript error, ?"
  },
  {
    code = 20503,
    desc = "Config user team data, missing parameter."
  },
  {
    code = 20504,
    desc = "User team error, cannot exceed 4 characters."
  },
  {
    code = 20505,
    desc = "Failed to set user team data."
  },
  {
    code = 20506,
    desc = "Obtain team character, missing parameter."
  },
  {
    code = 20507,
    desc = "Obtain user team data, missing parameter."
  },
  {
    code = 20508,
    desc = "Failed to obtain player team character, team subscript error."
  },
  {
    code = 20509,
    desc = "Failed to obtain team initial position, subscript error."
  },
  {
    code = 20510,
    desc = "Panel stats don't exist, level: ?, Stats: ?"
  },
  {
    code = 20511,
    desc = "Initial config doesn't exist, Key: ?"
  },
  {
    code = 20512,
    desc = "Calculate unit stats, missing parameter."
  },
  {
    code = 20513,
    desc = "Team info error."
  },
  {
    code = 20514,
    desc = "Failed to save team."
  },
  {
    code = 20515,
    desc = "Obtain all team data, missing parameter."
  },
  {
    code = 20516,
    desc = "Team cannot be empty."
  },
  {
    code = 20517,
    desc = "Data inaccurate."
  },
  {
    code = 20518,
    desc = "Passive number incorrect."
  },
  {
    code = 20519,
    desc = "Passive Skill parameter error."
  },
  {
    code = 20520,
    desc = "Gear edit error."
  },
  {
    code = 20521,
    desc = "Failed to save passive."
  },
  {
    code = 20601,
    desc = "Failed to obtain prize pool config, ?"
  },
  {
    code = 20602,
    desc = "Obtain prize pool config via Gacha ID. Parameter cannot be empty."
  },
  {
    code = 20603,
    desc = "Obtain Gacha config via Gacha ID. Parameter cannot be empty."
  },
  {
    code = 20604,
    desc = "Not enough items"
  },
  {
    code = 20605,
    desc = "Hack type error, ?"
  },
  {
    code = 20606,
    desc = "Failed to obtain prize pool config, ?"
  },
  {
    code = 20607,
    desc = "Registration Hack error."
  },
  {
    code = 20608,
    desc = "Failed to obtain Hack info, ?"
  },
  {
    code = 20609,
    desc = "Obtain user Hack info, parameter is empty."
  },
  {
    code = 20610,
    desc = "Registration Hack error. Use ID doesn't exist: ?"
  },
  {
    code = 20611,
    desc = "Failed to save user Hack info."
  },
  {
    code = 20701,
    desc = "Not your mail."
  },
  {
    code = 20702,
    desc = "Failed to edit mail status."
  },
  {
    code = 20703,
    desc = "Obtain all user mails, parameter is empty."
  },
  {
    code = 20704,
    desc = "Mail ID is empty."
  },
  {
    code = 20705,
    desc = "Failed to obtain mail, parameter error."
  },
  {
    code = 20706,
    desc = "Failed to add mail."
  },
  {
    code = 20707,
    desc = "Send mail, path is empty."
  },
  {
    code = 20708,
    desc = "Send mail, user ID is empty."
  },
  {
    code = 20709,
    desc = "Send mail, parameter is empty."
  },
  {
    code = 20710,
    desc = "Mail already claimed."
  },
  {
    code = 20711,
    desc = "This mail is banned."
  },
  {
    code = 20712,
    desc = "Mail reward error."
  },
  {
    code = 20713,
    desc = "Clear expired mails, mail_expire config error."
  },
  {
    code = 20714,
    desc = "Clear expired mail, failed."
  },
  {
    code = 20715,
    desc = "Failed to batch edit mails."
  },
  {
    code = 20716,
    desc = "No mails claimable."
  },
  {
    code = 20717,
    desc = "Add mail reward, parameter is empty."
  },
  {
    code = 20718,
    desc = "No mails to be deleted."
  },
  {
    code = 20801,
    desc = "Add Gear error."
  },
  {
    code = 20802,
    desc = "Config error, DressID doesn't exist: ?"
  },
  {
    code = 20803,
    desc = "Obtain Gear config via ID. Parameter cannot be empty."
  },
  {
    code = 20804,
    desc = "Add Gear, missing parameter."
  },
  {
    code = 20805,
    desc = "Obtain all user Gear, missing parameter."
  },
  {
    code = 20806,
    desc = "Failed to level up Gear, parameter is empty."
  },
  {
    code = 20807,
    desc = "Obtain Gear info. Parameter is empty."
  },
  {
    code = 20808,
    desc = "Failed to level up Gear, parameter error."
  },
  {
    code = 20809,
    desc = "Obtain Gear level upgrade config via ID. Parameter cannot be empty."
  },
  {
    code = 20810,
    desc = "Failed to level up Gear, config error: ?"
  },
  {
    code = 20811,
    desc = "Failed to level up, not enough items."
  },
  {
    code = 20812,
    desc = "Failed to level up Gear."
  },
  {
    code = 20813,
    desc = "Load user Gear info. Parameter is empty."
  },
  {
    code = 20814,
    desc = "Gear Ascension, parameter is empty."
  },
  {
    code = 20815,
    desc = "Gear Ascension, parameter error."
  },
  {
    code = 20816,
    desc = "Ascension failed, tier at max."
  },
  {
    code = 20817,
    desc = "Ascension failed, Ascension config is empty."
  },
  {
    code = 20818,
    desc = "Obtain Gear Ascension config via ID. Parameter cannot be empty."
  },
  {
    code = 20819,
    desc = "Ascension failed."
  },
  {
    code = 20820,
    desc = "Ascension failed. Not enough duplicate Gears."
  },
  {
    code = 20821,
    desc = "Ascension failed. Failed to obtain Gear config."
  },
  {
    code = 20822,
    desc = "Delete user Gear info. Parameter is empty."
  },
  {
    code = 20823,
    desc = "Delete user Gear info. Parameter error."
  },
  {
    code = 20824,
    desc = "Failed to remove gear character's Gear, heroid: ?"
  },
  {
    code = 20825,
    desc = "Failed to refresh Gear, parameter is empty."
  },
  {
    code = 20826,
    desc = "Failed to refresh Gear, parameter error."
  },
  {
    code = 20827,
    desc = "Failed to level up Gear, uploaded parameter error."
  },
  {
    code = 20828,
    desc = "Failed to Ascend, cannot use self."
  },
  {
    code = 20829,
    desc = "Obtain Gear Identifier cost config. Parameter cannot be empty."
  },
  {
    code = 20830,
    desc = "Obtain Gear refresh stats cost config. Parameter cannot be empty."
  },
  {
    code = 20831,
    desc = "Failed to refresh Gear, config error."
  },
  {
    code = 20832,
    desc = "Failed to refresh Gear, not enough items."
  },
  {
    code = 20833,
    desc = "Failed to refresh Gear."
  },
  {
    code = 20834,
    desc = "Failed to refresh Gear, exceeds max locked number."
  },
  {
    code = 20835,
    desc = "Failed to lock Gear, parameter is empty."
  },
  {
    code = 20836,
    desc = "Failed to lock Gear, parameter error."
  },
  {
    code = 20837,
    desc = "Failed to lock Gear, illegal action."
  },
  {
    code = 20838,
    desc = "Failed to lock Gear."
  },
  {
    code = 20839,
    desc = "Failed to dismantle Gear, parameter is empty."
  },
  {
    code = 20840,
    desc = "Failed to delete user Gear."
  },
  {
    code = 20841,
    desc = "Failed to dismantle Gear, illegal action: ?"
  },
  {
    code = 20842,
    desc = "Failed to dismantle Gear, parameter error."
  },
  {
    code = 20843,
    desc = "Failed to equip Gear, parameter is empty."
  },
  {
    code = 20844,
    desc = "Increase Intimacy."
  },
  {
    code = 20845,
    desc = "No Special Gear config."
  },
  {
    code = 20901,
    desc = "Failed to save Faction info."
  },
  {
    code = 20902,
    desc = "Faction doesn't exist."
  },
  {
    code = 20903,
    desc = "No need to unlock."
  },
  {
    code = 20904,
    desc = "Not enough unlock items."
  },
  {
    code = 20905,
    desc = "Faction error."
  },
  {
    code = 20906,
    desc = "In Progress"
  },
  {
    code = 20907,
    desc = "Reward already claimed."
  },
  {
    code = 20908,
    desc = "No rewards to claim."
  },
  {
    code = 21001,
    desc = "Load Tower data, parameter is empty."
  },
  {
    code = 21002,
    desc = "Load Tower data, failed to add Tower data."
  },
  {
    code = 21003,
    desc = "Obtain Tower config via stage. Parameter cannot be empty."
  },
  {
    code = 21004,
    desc = "Failed to obtain Tower config, ?"
  },
  {
    code = 21005,
    desc = "Failed to save Tower info."
  },
  {
    code = 21006,
    desc = "Missing Tower parameter."
  },
  {
    code = 21007,
    desc = "Obtain Tower team data, missing parameter."
  },
  {
    code = 21008,
    desc = "Failed to initialize Tower character."
  },
  {
    code = 21009,
    desc = "Config Tower team, parameter error."
  },
  {
    code = 21010,
    desc = "Cannot re-edit Tower team."
  },
  {
    code = 21011,
    desc = "Select Tower buff bonus, parameter is empty."
  },
  {
    code = 21012,
    desc = "Failed to obtain config, buff_id doesn't exist: ?"
  },
  {
    code = 21013,
    desc = "Obtain buff config via buffid, parameter cannot be empty."
  },
  {
    code = 21014,
    desc = "Add Tower character HP, character info doesn't exist: ?"
  },
  {
    code = 21015,
    desc = "Failed to add Tower character HP."
  },
  {
    code = 21016,
    desc = "Add Tower character Energy, character info doesn't exist: ?"
  },
  {
    code = 21017,
    desc = "Failed to add Tower character Energy."
  },
  {
    code = 21018,
    desc = "Add Tower buff, parameter is empty."
  },
  {
    code = 21019,
    desc = "Select Tower buff bonus, failed to save Tower info."
  },
  {
    code = 21020,
    desc = "Select Tower buff bonus, parameter error."
  },
  {
    code = 21021,
    desc = "This stage has no rewards."
  },
  {
    code = 21022,
    desc = "Obtain Tower stage reward, failed to save Tower info."
  },
  {
    code = 21023,
    desc = "Failed to purchase Tower shop item, parameter is empty."
  },
  {
    code = 21024,
    desc = "Failed to purchase Tower shop item, parameter error."
  },
  {
    code = 21025,
    desc = "Failed to purchase Tower shop item, stage not yet to unlock."
  },
  {
    code = 21026,
    desc = "Failed to purchase Tower shop item, not enough purchases."
  },
  {
    code = 21027,
    desc = "Obtain Tower shop purchases, parameter is empty."
  },
  {
    code = 21028,
    desc = "Add Tower shop purchases, parameter is empty."
  },
  {
    code = 21029,
    desc = "Failed to purchase Tower shop item, failed to save Tower info."
  },
  {
    code = 21030,
    desc = "Failed to obtain deployed team, teamidx: ?"
  },
  {
    code = 21031,
    desc = "Didn't edit Tower team."
  },
  {
    code = 21032,
    desc = "Parameter error, Tower team's character doesn't exist: ?"
  },
  {
    code = 21033,
    desc = "Tower instance exceeds available count."
  },
  {
    code = 21034,
    desc = "All characters deployed in the Tower instance are dead."
  },
  {
    code = 21035,
    desc = "Tower daily reset count config is empty."
  },
  {
    code = 21036,
    desc = "Save user Tower info error."
  },
  {
    code = 21037,
    desc = "Obtain current ranking, parameter is empty."
  },
  {
    code = 21038,
    desc = "Failed to save ranking."
  },
  {
    code = 21039,
    desc = "Add ranking parameter is empty."
  },
  {
    code = 21040,
    desc = "Obtain user Tower ranking info, parameter is empty."
  },
  {
    code = 21041,
    desc = "Clear user Tower ranking info, parameter is empty."
  },
  {
    code = 21101,
    desc = "Obtain tutorial status, parameter is empty."
  },
  {
    code = 21102,
    desc = "Obtain tutorial status, parameter error."
  },
  {
    code = 21103,
    desc = "Failed to set tutorial status."
  },
  {
    code = 21201,
    desc = "Failed to purchase shop item, parameter error: ?"
  },
  {
    code = 21202,
    desc = "Failed to purchase item, not enough purchases."
  },
  {
    code = 21203,
    desc = "Failed to purchase shop items, ShopID error."
  },
  {
    code = 21204,
    desc = "Failed to purchase shop items, not enough items."
  },
  {
    code = 21205,
    desc = "Failed to purchase shop items."
  },
  {
    code = 21206,
    desc = "Initialize shop, parameter is empty."
  },
  {
    code = 21207,
    desc = "Obtain mysterious shop item config, parameter cannot be empty."
  },
  {
    code = 21208,
    desc = "Obtain shop item config via shopid. Parameter cannot be empty."
  },
  {
    code = 21209,
    desc = "Failed to refresh shop, black market shop config is empty."
  },
  {
    code = 21210,
    desc = "Shop is already initialized."
  },
  {
    code = 21211,
    desc = "Delete user shop. Parameter is empty."
  },
  {
    code = 21212,
    desc = "Failed to delete user shop."
  },
  {
    code = 21213,
    desc = "Failed to refresh shop."
  },
  {
    code = 21214,
    desc = "Failed to obtain config, shop ID error: ?"
  },
  {
    code = 21215,
    desc = "Reset shop, parameter is empty."
  },
  {
    code = 21216,
    desc = "Failed to reset, cannot reset shop."
  },
  {
    code = 21217,
    desc = "Failed to reset, not enough count."
  },
  {
    code = 21218,
    desc = "Failed to reset, reset cost config exceeded."
  },
  {
    code = 21219,
    desc = "Failed to reset, not enough items."
  },
  {
    code = 21220,
    desc = "Failed to add shop reset count."
  },
  {
    code = 21221,
    desc = "Load user shop info. Parameter is empty."
  },
  {
    code = 21222,
    desc = "Failed to add shop info."
  },
  {
    code = 21223,
    desc = "Obtain shop array info, parameter is empty."
  },
  {
    code = 21224,
    desc = "Recharge shop parameter is empty."
  },
  {
    code = 21225,
    desc = "Recharge info error."
  },
  {
    code = 21226,
    desc = "Recharge product logic, parameter is empty."
  },
  {
    code = 21227,
    desc = "Recharge product logic, user ID is empty."
  },
  {
    code = 21228,
    desc = "Load user recharge info. Parameter is empty."
  },
  {
    code = 21229,
    desc = "Failed to add user recharge info."
  },
  {
    code = 21230,
    desc = "Failed to recharge."
  },
  {
    code = 21231,
    desc = "Failed to add order."
  },
  {
    code = 21232,
    desc = "Recharge shop amount error."
  },
  {
    code = 21233,
    desc = "Failed to save user's monthly card privilege."
  },
  {
    code = 21234,
    desc = "Failed to purchase monthly cards."
  },
  {
    code = 21235,
    desc = "Obtain monthly card reward config, parameter is empty."
  },
  {
    code = 21236,
    desc = "Failed to recharge, parameter error."
  },
  {
    code = 21237,
    desc = "Failed to recharge, product ID error."
  },
  {
    code = 21238,
    desc = "Failed to purchase shop item, config error."
  },
  {
    code = 21239,
    desc = "Failed to refresh shop."
  },
  {
    code = 21240,
    desc = "Obtain recharge array info, parameter is empty."
  },
  {
    code = 21241,
    desc = "Obtain billing config via amount. Parameter cannot be empty."
  },
  {
    code = 21242,
    desc = "Recharge product logic, failed to obtain payment amount."
  },
  {
    code = 21243,
    desc = "Obtain recharge purchases, parameter is empty."
  },
  {
    code = 21244,
    desc = "Save user recharge info error."
  },
  {
    code = 21301,
    desc = "Failed to consecutively sign in."
  },
  {
    code = 21302,
    desc = "Sign-in days exceed config reward."
  },
  {
    code = 21303,
    desc = "You've signed in today."
  },
  {
    code = 21304,
    desc = "Failed to initialize event data."
  },
  {
    code = 21305,
    desc = "Obtain user event info, parameter is empty."
  },
  {
    code = 21306,
    desc = "Daily consecutive sign-in event reward, parameter is empty."
  },
  {
    code = 21307,
    desc = "Obtain event config via KEY. Parameter cannot be empty."
  },
  {
    code = 21308,
    desc = "Failed to claim rewards. First recharge conditions not met."
  },
  {
    code = 21309,
    desc = "Failed to claim rewards. You've claimed them."
  },
  {
    code = 21310,
    desc = "Failed to claim first recharge reward."
  },
  {
    code = 21311,
    desc = "Failed to claim rewards. Failed to obtain first recharge reward config."
  },
  {
    code = 21312,
    desc = "Obtain monthly card, whether expired, parameter is empty."
  },
  {
    code = 21313,
    desc = "Failed to claim rewards, monthly card expired."
  },
  {
    code = 21314,
    desc = "Failed to claim rewards. You've claimed them."
  },
  {
    code = 21315,
    desc = "Failed to claim rewards. Failed to claim monthly card rewards."
  },
  {
    code = 21316,
    desc = "Failed to claim rewards. Fund ID parameter is empty."
  },
  {
    code = 21317,
    desc = "Failed to claim Fund reward, parameter error."
  },
  {
    code = 21318,
    desc = "Failed to claim rewards. Didn't buy Fund."
  },
  {
    code = 21319,
    desc = "Failed to claim rewards. You've claimed them."
  },
  {
    code = 21320,
    desc = "Failed to claim Fund reward, level too low."
  },
  {
    code = 21321,
    desc = "Not time to claim yet."
  },
  {
    code = 21322,
    desc = "Claimed"
  },
  {
    code = 21323,
    desc = "Event is over."
  },
  {
    code = 21324,
    desc = "In Progress"
  },
  {
    code = 21325,
    desc = "Event not yet available."
  },
  {
    code = 21326,
    desc = "Failed to save event config."
  },
  {
    code = 21327,
    desc = "Refresh monthly card reward data."
  },
  {
    code = 21328,
    desc = "Failed to refresh dynamic monthly sign-in event data."
  },
  {
    code = 21329,
    desc = "AP supply format error."
  },
  {
    code = 21330,
    desc = "AP supply has no config."
  },
  {
    code = 21331,
    desc = "Sara support format error."
  },
  {
    code = 21332,
    desc = "Sara support reward has no config."
  },
  {
    code = 21401,
    desc = "Obtain Stage ID via ranking ID, parameter is empty."
  },
  {
    code = 21402,
    desc = "Start PvP, parameter error."
  },
  {
    code = 21403,
    desc = "Obtain ranking ID via Stage ID, parameter is empty."
  },
  {
    code = 21404,
    desc = "Load PvP data, failed to initialize data."
  },
  {
    code = 21405,
    desc = "Set PvP matchmaking queue, parameter is empty."
  },
  {
    code = 21406,
    desc = "Obtain PvP ranking config info, parameter is empty."
  },
  {
    code = 21407,
    desc = "Add PvP score, parameter is empty."
  },
  {
    code = 21408,
    desc = "Failed to obtain ranking config, rank: ?"
  },
  {
    code = 21409,
    desc = "Failed to save victory info."
  },
  {
    code = 21410,
    desc = "Failed to save defeat info."
  },
  {
    code = 21411,
    desc = "Obtain PvP array info, parameter is empty."
  },
  {
    code = 21501,
    desc = "Failed to refresh questline, parameter is empty."
  },
  {
    code = 21502,
    desc = "Failed to refresh questline, failed to clear old quest."
  },
  {
    code = 21503,
    desc = "Failed to refresh questline."
  },
  {
    code = 21504,
    desc = "Failed to obtain refresh offline quest count, didn't config count."
  },
  {
    code = 21505,
    desc = "Failed to refresh offline quest, not enough count."
  },
  {
    code = 21506,
    desc = "Obtain user offline quest array, parameter is empty."
  },
  {
    code = 21507,
    desc = "Failed to start offline quest, parameter is empty."
  },
  {
    code = 21508,
    desc = "Failed to start offline quest, parameter error."
  },
  {
    code = 21509,
    desc = "Failed to start offline quest, quest already started."
  },
  {
    code = 21510,
    desc = "Failed to start offline quest, cannot dispatch duplicate characters."
  },
  {
    code = 21511,
    desc = "Failed to start offline quest, didn't recruit mercenaries."
  },
  {
    code = 21512,
    desc = "Failed to obtain user mercenary, parameter is empty."
  },
  {
    code = 21513,
    desc = "Failed to start offline quest, must deploy a character."
  },
  {
    code = 21514,
    desc = "Obtain offline quest config info via ID, parameter is empty."
  },
  {
    code = 21515,
    desc = "Failed to start offline quest, obtain config is empty."
  },
  {
    code = 21516,
    desc = "Failed to start offline quest, parameter error."
  },
  {
    code = 21517,
    desc = "Obtain mercenary config info via ID, parameter is empty."
  },
  {
    code = 21518,
    desc = "Failed to start offline quest, failed to obtain mercenary config."
  },
  {
    code = 21519,
    desc = "Failed to start offline quest, not enough items."
  },
  {
    code = 21520,
    desc = "Failed to start offline quest."
  },
  {
    code = 21521,
    desc = "Failed to start offline quest, character doesn't exist."
  },
  {
    code = 21522,
    desc = "Failed to start offline quest, character on a commission."
  },
  {
    code = 21523,
    desc = "Failed to start offline quest, failed to commission mercenary."
  },
  {
    code = 21524,
    desc = "Failed to recruit mercenaries, parameter is empty."
  },
  {
    code = 21525,
    desc = "Failed to recruit mercenaries, parameter error."
  },
  {
    code = 21526,
    desc = "Failed to recruit mercenaries, recruit limit reached."
  },
  {
    code = 21527,
    desc = "Failed to obtain all user mercenaries, parameter is empty."
  },
  {
    code = 21528,
    desc = "Failed to initialize user mercenary, parameter is empty."
  },
  {
    code = 21529,
    desc = "Failed to initialize user mercenary."
  },
  {
    code = 21530,
    desc = "Failed to add user mercenary, parameter is empty."
  },
  {
    code = 21531,
    desc = "Failed to add user mercenary, parameter error."
  },
  {
    code = 21532,
    desc = "Failed to add user mercenary."
  },
  {
    code = 21533,
    desc = "Failed to recruit mercenary, mercenary not yet unlocked."
  },
  {
    code = 21534,
    desc = "Failed to recruit mercenary. Failed to obtain config."
  },
  {
    code = 21535,
    desc = "Failed to recruit mercenaries, not enough items."
  },
  {
    code = 21536,
    desc = "Failed to recruit mercenaries."
  },
  {
    code = 21537,
    desc = "Failed to recruit mercenaries, cannot recruit."
  },
  {
    code = 21538,
    desc = "Failed to level up mercenaries, parameter is empty."
  },
  {
    code = 21539,
    desc = "Failed to level up mercenaries, illegal action."
  },
  {
    code = 21540,
    desc = "Failed to level up mercenaries, didn't recruit mercenary."
  },
  {
    code = 21541,
    desc = "Failed to level up mercenaries, parameter error."
  },
  {
    code = 21542,
    desc = "Failed to level up mercenary. Failed to obtain config."
  },
  {
    code = 21543,
    desc = "Failed to level up mercenary, not enough items."
  },
  {
    code = 21544,
    desc = "Failed to level up mercenary, level at max."
  },
  {
    code = 21545,
    desc = "Failed to complete offline quest, parameter is empty"
  },
  {
    code = 21546,
    desc = "Failed to complete offline quest, parameter error."
  },
  {
    code = 21547,
    desc = "Failed to complete offline quest, quest haven't started."
  },
  {
    code = 21548,
    desc = "Failed to complete offline quest, quest already completed."
  },
  {
    code = 21549,
    desc = "Failed to complete offline quest, obtain config is empty."
  },
  {
    code = 21550,
    desc = "Failed to complete offline quest, deployed character is empty."
  },
  {
    code = 21551,
    desc = "Obtain character level. Parameter is empty."
  },
  {
    code = 21552,
    desc = "Obtain character level. Parameter error."
  },
  {
    code = 21553,
    desc = "Obtain mercenary level. Parameter is empty."
  },
  {
    code = 21554,
    desc = "Obtain mercenary level. Parameter error."
  },
  {
    code = 21555,
    desc = "Failed to complete offline quest, not enough items."
  },
  {
    code = 21556,
    desc = "Failed to complete offline quest, illegal action."
  },
  {
    code = 21557,
    desc = "Failed to complete offline quest."
  },
  {
    code = 21558,
    desc = "Failed to obtain offline quest rewards, parameter is empty"
  },
  {
    code = 21559,
    desc = "Failed to obtain offline quest rewards, parameter error."
  },
  {
    code = 21560,
    desc = "Failed to obtain offline quest rewards, quest not completed."
  },
  {
    code = 21561,
    desc = "Failed to obtain offline quest rewards, obtain config is empty."
  },
  {
    code = 21562,
    desc = "Failed to obtain offline quest rewards."
  },
  {
    code = 21563,
    desc = "Failed to obtain offline quest rewards. Failed to reset commission status."
  },
  {
    code = 21564,
    desc = "Failed to create log data. Illegal call."
  },
  {
    code = 21565,
    desc = "Failed to recruit mercenary, illegal action."
  },
  {
    code = 21601,
    desc = "Failed to redeem, parameter is empty."
  },
  {
    code = 21602,
    desc = "Failed to redeem, this Pack number is incorrect."
  },
  {
    code = 21603,
    desc = "Failed to redeem, backend address config is empty."
  },
  {
    code = 21604,
    desc = "Failed to redeem, request server error."
  },
  {
    code = 21605,
    desc = "This Pack number has been used. Cannot use again."
  },
  {
    code = 21606,
    desc = "This Pack number doesn't exist. Failed to redeem."
  },
  {
    code = 21607,
    desc = "Reward error, failed to redeem."
  },
  {
    code = 21608,
    desc = "Failed to redeem."
  },
  {
    code = 21609,
    desc = "You tried too many incorrect Pack Cards in a short period of time. Cannot redeem. Do not spam attempts. We'll take action if you do. Thank you for cooperating."
  },
  {
    code = 21610,
    desc = "Your actions are too frequent. Try again later!"
  },
  {
    code = 21611,
    desc = "Verification number incorrect. Failed to redeem."
  },
  {
    code = 21612,
    desc = "Data accumulation rewards, parameter is empty."
  },
  {
    code = 21701,
    desc = "No new building."
  },
  {
    code = 21702,
    desc = "Pre-requisites not unlocked."
  },
  {
    code = 21703,
    desc = "Room not unlocked."
  },
  {
    code = 21704,
    desc = "Already completed, no need for speedup."
  },
  {
    code = 21705,
    desc = "Building in progress, cannot level up."
  },
  {
    code = 21706,
    desc = "Already at max level."
  },
  {
    code = 21707,
    desc = "Failed to save new Bathroom."
  },
  {
    code = 21708,
    desc = "Failed to save speedup Bathroom."
  },
  {
    code = 21709,
    desc = "Building in progress, cannot take a shower."
  },
  {
    code = 21710,
    desc = "Bath is full"
  },
  {
    code = 21711,
    desc = "Bathing"
  },
  {
    code = 21712,
    desc = "Failed to save bath."
  },
  {
    code = 21713,
    desc = "Count reached limit."
  },
  {
    code = 21714,
    desc = "Failed to save tap count."
  },
  {
    code = 21715,
    desc = "Failed to save character info."
  },
  {
    code = 21716,
    desc = "Failed to save room info."
  },
  {
    code = 21717,
    desc = "Not yet"
  },
  {
    code = 21718,
    desc = "Failed to end completed bath, parameter error."
  },
  {
    code = 21719,
    desc = "Failed to end completed bath, parameter is empty."
  },
  {
    code = 21720,
    desc = "Nickname contains illegal chars."
  },
  {
    code = 21721,
    desc = "Failed to log in, parameter error."
  },
  {
    code = 21722,
    desc = "Save user event info error."
  },
  {
    code = 21723,
    desc = "Add user daily Stage double reward count, parameter is empty."
  },
  {
    code = 21724,
    desc = "Add user daily Stage double reward count, parameter error."
  },
  {
    code = 21725,
    desc = "Failed to initialize room."
  },
  {
    code = 21726,
    desc = "Failed to save Faction."
  },
  {
    code = 21727,
    desc = "Failed to claim rewards."
  },
  {
    code = 21728,
    desc = "Save Faction reward status error."
  },
  {
    code = 21729,
    desc = "Failed to obtain config, parameter is empty."
  },
  {
    code = 30001,
    desc = "Patch number inconsistent, please update."
  },
  {
    code = 30002,
    desc = "Failed to verify data."
  },
  {
    code = 30003,
    desc = "Player data expired, please refresh."
  },
  {
    code = 30004,
    desc = "Cannot revenge again."
  },
  {
    code = 30005,
    desc = "Playback parameter incorrect."
  },
  {
    code = 30006,
    desc = "Battle not concluded, please re-log in."
  },
  {
    code = 30007,
    desc = "Playback not supported."
  },
  {
    code = 40000,
    desc = "Gear Inscription slot failed."
  },
  {
    code = 40001,
    desc = "GameKeyvalue, missing config: pvp_match_time"
  },
  {
    code = 40002,
    desc = "Gear Inscription failed, class doesn't exist."
  },
  {
    code = 40003,
    desc = "Failed to refresh cache, KeyValue missing necessary string: ?"
  },
  {
    code = 40004,
    desc = "Failed to refresh cache, KeyValue: ? Value type error, should be: ?"
  },
  {
    code = 40005,
    desc = "Failed to obtain config, parameter error."
  },
  {
    code = 40006,
    desc = "Gear Inscription failed, Inscription class error."
  },
  {
    code = 40007,
    desc = "Gear Inscription failed, Inscription slot class doesn't exist: ?"
  },
  {
    code = 40008,
    desc = "Tower failed, level not enough to unlock."
  },
  {
    code = 40009,
    desc = "Matchmaking failed, level not enough to unlock."
  },
  {
    code = 40010,
    desc = "Registration failed. This server is full."
  },
  {
    code = 40011,
    desc = "Failed to unequip Inscription."
  },
  {
    code = 40012,
    desc = "Obtain Bond active Skill config, parameter is empty."
  },
  {
    code = 40013,
    desc = "Failed to equip Inscription."
  },
  {
    code = 40014,
    desc = "Load user Inscription slot data, parameter is empty."
  },
  {
    code = 40015,
    desc = "Failed to create user Inscription slot data."
  },
  {
    code = 40016,
    desc = "Gear Inscription failed, not enough Inscriptions."
  },
  {
    code = 40017,
    desc = "Obtain all user Inscription slot data, parameter is empty."
  },
  {
    code = 40018,
    desc = "Failed to load user Inscription slot data, Inscription ID doesn't exist: ?"
  },
  {
    code = 40019,
    desc = "Inscription check error, Inscription ID doesn't exist: ?"
  },
  {
    code = 40020,
    desc = "Failed to equip Inscription, cannot equip duplicate Inscriptions."
  },
  {
    code = 40021,
    desc = "Gear Inscription failed, Inscription slot not yet unlocked."
  },
  {
    code = 40022,
    desc = "Failed to unequip Inscription, parameter is empty."
  },
  {
    code = 40023,
    desc = "Failed to unequip Inscription."
  },
  {
    code = 40024,
    desc = "Failed to dismantle Inscription, parameter is empty."
  },
  {
    code = 40025,
    desc = "Failed to dismantle Inscription, parameter error."
  },
  {
    code = 40026,
    desc = "Failed to dismantle Inscription, illegal action."
  },
  {
    code = 40027,
    desc = "Failed to dismantle Inscription, Inscription error."
  },
  {
    code = 40028,
    desc = "Failed to obtain Inscription level, mid: ? Lv: ?"
  },
  {
    code = 40029,
    desc = "Failed to dismantle Inscription, no available Inscription."
  },
  {
    code = 40030,
    desc = "You don't have access."
  },
  {
    code = 40031,
    desc = "Failed to dismantle Inscription."
  },
  {
    code = 40032,
    desc = "Failed to level up Inscription, parameter is empty."
  },
  {
    code = 40033,
    desc = "Failed to level up Inscription, parameter error."
  },
  {
    code = 40034,
    desc = "Failed to level up Inscription, illegal action."
  },
  {
    code = 40035,
    desc = "Failed to level up Inscription, exceeds max level."
  },
  {
    code = 40036,
    desc = "Failed to level up Inscription, not enough items."
  },
  {
    code = 40037,
    desc = "Failed to level up Inscription."
  },
  {
    code = 40038,
    desc = "Failed to delete Inscription."
  },
  {
    code = 40039,
    desc = "Failed to lock Inscription, parameter is empty."
  },
  {
    code = 40040,
    desc = "Failed to lock Inscription, parameter error."
  },
  {
    code = 40041,
    desc = "Failed to lock Inscription, no available Inscription."
  },
  {
    code = 40042,
    desc = "Failed to lock Inscription."
  },
  {
    code = 40043,
    desc = "Failed to unequip Inscription, class doesn't exist."
  },
  {
    code = 40044,
    desc = "Failed to create user retention record."
  },
  {
    code = 40045,
    desc = "Failed to save user retention record."
  },
  {
    code = 40046,
    desc = "Failed to add Tile-matching info."
  },
  {
    code = 40047,
    desc = "Failed to process Tile-matching, parameter error."
  },
  {
    code = 40048,
    desc = "Failed to process Tile-matching, parameter is empty."
  },
  {
    code = 40049,
    desc = "Failed to process Tile-matching, not yet available."
  },
  {
    code = 40050,
    desc = "Failed to process Tile-matching, max steps exceeded."
  },
  {
    code = 40051,
    desc = "Failed to process Tile-matching."
  },
  {
    code = 40052,
    desc = "Failed to process Tile-matching, missing Inscription."
  },
  {
    code = 40053,
    desc = "Failed to process Tile-matching, illegal action."
  },
  {
    code = 40054,
    desc = "Failed to process Tile-matching, Inscription ID error."
  },
  {
    code = 40055,
    desc = "Failed to add Inscription, parameter is empty."
  },
  {
    code = 40056,
    desc = "Failed to add Inscription."
  },
  {
    code = 40057,
    desc = "Failed to process Tile-matching, not enough count."
  },
  {
    code = 40058,
    desc = "Obtain multiple Inscription info via stats, parameter is empty."
  },
  {
    code = 40059,
    desc = "Failed to reset Tile-matching, parameter is empty."
  },
  {
    code = 40060,
    desc = "Failed to reset Tile-matching, parameter error."
  },
  {
    code = 40061,
    desc = "Failed to reset Tile-matching, not enough count."
  },
  {
    code = 40062,
    desc = "Failed to reset Tile-matching."
  },
  {
    code = 40063,
    desc = "Failed to edit user reset count."
  },
  {
    code = 40064,
    desc = "Failed to add steps, parameter is empty."
  },
  {
    code = 40065,
    desc = "Failed to add steps, parameter error."
  },
  {
    code = 40066,
    desc = "Failed to add steps, not enough count."
  },
  {
    code = 40067,
    desc = "Failed to add steps, not enough items."
  },
  {
    code = 40068,
    desc = "Failed to add steps, item config error."
  },
  {
    code = 40069,
    desc = "Failed to add Tile-matching steps."
  },
  {
    code = 40070,
    desc = "Failed to obtain Tile-matching info, parameter is empty."
  },
  {
    code = 40071,
    desc = "Failed to refresh Tile-matching, parameter is empty."
  },
  {
    code = 40072,
    desc = "Failed to refresh Tile-matching."
  },
  {
    code = 40073,
    desc = "Failed to obtain Tile-matching info, parameter error."
  },
  {
    code = 40074,
    desc = "Failed to clear Inscription gear info."
  },
  {
    code = 40075,
    desc = "Failed to save event config, parameter is empty."
  },
  {
    code = 40076,
    desc = "Send registration mail rewards, parameter error."
  },
  {
    code = 40077,
    desc = "Probe Quest shop purchase failed, parameter is empty."
  },
  {
    code = 40078,
    desc = "Failed to obtain config, parameter cannot be empty."
  },
  {
    code = 40079,
    desc = "Failed to obtain config, parameter error."
  },
  {
    code = 40080,
    desc = "Probe Quest shop purchase failed, parameter error."
  },
  {
    code = 40081,
    desc = "Probe Quest shop purchase failed, not enough items."
  },
  {
    code = 40082,
    desc = "Failed to obtain Probe shop purchases, parameter is empty."
  },
  {
    code = 40083,
    desc = "Save Probe shop purchases, parameter is empty."
  },
  {
    code = 40084,
    desc = "Probe Quest shop purchase failed, not enough purchases."
  },
  {
    code = 40085,
    desc = "Probe Quest shop purchase failed."
  },
  {
    code = 40086,
    desc = "Reset Probe Quest shop purchases, parameter is empty."
  },
  {
    code = 40087,
    desc = "Failed to reset Probe Quest shop purchases."
  },
  {
    code = 40088,
    desc = "Cache un-sync PvP team error."
  },
  {
    code = 40089,
    desc = "Obtain Inscription slot class gear's Inscription, parameter is empty."
  },
  {
    code = 40090,
    desc = "Obtain Inscription slot class gear's Inscription, parameter error."
  },
  {
    code = 40091,
    desc = "Obtain Inscription array info, parameter is empty."
  },
  {
    code = 40092,
    desc = "Probe Quest challenge instance, not yet available."
  },
  {
    code = 40093,
    desc = "Probe Quest challenge instance, exceeds available count."
  },
  {
    code = 40094,
    desc = "Failed to obtain un-sync PvP shop info, config is empty."
  },
  {
    code = 40095,
    desc = "Load un-sync PvP shop info. Parameter is empty."
  },
  {
    code = 40096,
    desc = "Failed to save un-sync PvP shop."
  },
  {
    code = 40097,
    desc = "Un-sync PvP shop purchases failed, illegal action."
  },
  {
    code = 40098,
    desc = "Un-sync PvP shop purchases failed, parameter is empty."
  },
  {
    code = 40099,
    desc = "Obtain shop purchase status, parameter is empty."
  },
  {
    code = 40100,
    desc = "Un-sync PvP shop purchase failed, not enough purchases."
  },
  {
    code = 40101,
    desc = "Failed to save un-sync PvP shop purchase status."
  },
  {
    code = 40102,
    desc = "Un-sync PvP shop purchase failed, not enough items."
  },
  {
    code = 40103,
    desc = "Add user's unlocked Gear ID, parameter is empty."
  },
  {
    code = 40104,
    desc = "Add user's unlocked Gear ID, parameter error."
  },
  {
    code = 40105,
    desc = "Failed to add user's unlocked Gear ID."
  },
  {
    code = 40106,
    desc = "Failed to purchase battle count, not enough purchases."
  },
  {
    code = 40107,
    desc = "Event not yet available."
  },
  {
    code = 40108,
    desc = "Failed to purchase battle count, purchase cost has no config."
  },
  {
    code = 40109,
    desc = "Failed to purchase battle count, not enough items."
  },
  {
    code = 40110,
    desc = "Failed to purchase battle count."
  },
  {
    code = 40111,
    desc = "Failed to reset weekly quest status, parameter is empty."
  },
  {
    code = 40112,
    desc = "Failed to obtain user friend list, missing parameter."
  },
  {
    code = 40113,
    desc = "Failed to obtain friend user info, missing parameter."
  },
  {
    code = 40114,
    desc = "Failed to obtain user friend ID, data error."
  },
  {
    code = 40115,
    desc = "Failed to obtain recommended friends, missing parameter."
  },
  {
    code = 40116,
    desc = "Failed to obtain number of user friends, missing parameter."
  },
  {
    code = 40117,
    desc = "Failed to obtain blacklist user ID, data error."
  },
  {
    code = 40118,
    desc = "Failed to obtain friend user ID, missing parameter."
  },
  {
    code = 40119,
    desc = "Failed to reset user nickname, not enough items."
  },
  {
    code = 40120,
    desc = "Failed to set friend request status, parameter is empty."
  },
  {
    code = 40121,
    desc = "Failed to obtain user self ID, data error."
  },
  {
    code = 40122,
    desc = "Failed to set friend request status, parameter error."
  },
  {
    code = 40123,
    desc = "Failed to set friend request status, status error."
  },
  {
    code = 40124,
    desc = "Failed to set friend request status, friend list is full."
  },
  {
    code = 40125,
    desc = "Failed to set friend request status, status error."
  },
  {
    code = 40126,
    desc = "Failed to decline friend request."
  },
  {
    code = 40127,
    desc = "Failed to accept friend request."
  },
  {
    code = 40128,
    desc = "Failed to send a friend request, parameter is empty."
  },
  {
    code = 40129,
    desc = "Failed to send a friend request, parameter error."
  },
  {
    code = 40130,
    desc = "Obtain user friend info, missing parameter."
  },
  {
    code = 40131,
    desc = "A friend request of this player is pending."
  },
  {
    code = 40132,
    desc = "Failed to send a friend request, this player's friend list is full."
  },
  {
    code = 40133,
    desc = "Failed to send a friend request."
  },
  {
    code = 40134,
    desc = "Failed to delete friend, parameter is empty."
  },
  {
    code = 40135,
    desc = "Failed to delete friend, parameter error."
  },
  {
    code = 40136,
    desc = "Failed to delete friend, status error."
  },
  {
    code = 40137,
    desc = "Failed to delete friend."
  },
  {
    code = 40138,
    desc = "Failed to set friend request status, illegal action."
  },
  {
    code = 40139,
    desc = "Failed to send a friend request, illegal action."
  },
  {
    code = 40140,
    desc = "Not enough Friendship."
  },
  {
    code = 40141,
    desc = "Failed to gift Friendship, parameter is empty."
  },
  {
    code = 40142,
    desc = "Failed to gift Friendship, parameter error."
  },
  {
    code = 40143,
    desc = "Failed to gift Friendship, status error."
  },
  {
    code = 40144,
    desc = "Failed to gift Friendship, not enough gift count."
  },
  {
    code = 40145,
    desc = "Failed to gift Friendship, illegal action."
  },
  {
    code = 40146,
    desc = "Failed to obtain user friend info, missing parameter."
  },
  {
    code = 40147,
    desc = "Failed to obtain Friendship, parameter is empty."
  },
  {
    code = 40148,
    desc = "Failed to obtain Friendship, parameter error."
  },
  {
    code = 40149,
    desc = "Failed to obtain Friendship, status error."
  },
  {
    code = 40150,
    desc = "Failed to obtain Friendship, illegal action."
  },
  {
    code = 40151,
    desc = "Failed to obtain Friendship."
  },
  {
    code = 40152,
    desc = "Failed to gift Friendship, this player's daily Friendship is at max."
  },
  {
    code = 40153,
    desc = "Failed to obtain Friendship, daily Friendship is at max."
  },
  {
    code = 40154,
    desc = "Failed to reset daily Friendship from friends, missing parameter."
  },
  {
    code = 40155,
    desc = "Failed to draw cards, unknown item type: ?"
  },
  {
    code = 40156,
    desc = "Invite friend PvP error, parameter is empty."
  },
  {
    code = 40157,
    desc = "Invite friend PvP error, parameter error."
  },
  {
    code = 40158,
    desc = "Invite friend PvP error, illegal action."
  },
  {
    code = 40159,
    desc = "Failed to invite friend to PvP, player is offline."
  },
  {
    code = 40160,
    desc = "Set friend PvP invite status error, parameter is empty."
  },
  {
    code = 40161,
    desc = "Set friend PvP invite status error, status error."
  },
  {
    code = 40162,
    desc = "Set friend PvP invite status error, parameter error."
  },
  {
    code = 40163,
    desc = "Set friend PvP invite status error, illegal action."
  },
  {
    code = 40164,
    desc = "Set friend PvP invite status error, invite timed out."
  },
  {
    code = 40165,
    desc = "Set friend PvP invite status error."
  },
  {
    code = 40166,
    desc = "Failed to send a friend request, not enough friends."
  },
  {
    code = 40167,
    desc = "Obtain friend request status, missing parameter."
  },
  {
    code = 40168,
    desc = "Weekly reset Tower data failed, parameter is empty."
  },
  {
    code = 40169,
    desc = "Save weekly reset Tower data error."
  },
  {
    code = 40170,
    desc = "Tower failed, not yet available."
  },
  {
    code = 40171,
    desc = "Invite friend PvP error, invite pending."
  },
  {
    code = 40172,
    desc = "Set friend PvP invite status error, add matchmaking data error."
  },
  {
    code = 40173,
    desc = "Cancel friend invite PvP error, parameter is empty."
  },
  {
    code = 40174,
    desc = "Cancel friend invite PvP error, parameter error."
  },
  {
    code = 40175,
    desc = "Cancel friend invite PvP error, illegal action."
  },
  {
    code = 40176,
    desc = "Cancel friend invite PvP error."
  },
  {
    code = 40177,
    desc = "Failed to reset Tower, not enough items."
  },
  {
    code = 40178,
    desc = "Failed to save Tower shop."
  },
  {
    code = 40179,
    desc = "Failed to save Tower shop purchase status."
  },
  {
    code = 40180,
    desc = "Tower shop purchase failed, parameter is empty."
  },
  {
    code = 40181,
    desc = "Tower shop purchases failed, illegal action."
  },
  {
    code = 40182,
    desc = "Tower shop purchase failed, not enough items."
  },
  {
    code = 40183,
    desc = "Tower shop purchase failed, not enough purchases."
  },
  {
    code = 40184,
    desc = "Tower shop purchase failed, not enough stages."
  },
  {
    code = 40185,
    desc = "Sweep failed, illegal action."
  },
  {
    code = 40186,
    desc = "Reset shop purchase status, parameter is empty."
  },
  {
    code = 40187,
    desc = "Sign-in failed, event is over."
  },
  {
    code = 40188,
    desc = "Failed to clear Tower shop's expired item, parameter is empty."
  },
  {
    code = 40189,
    desc = "Failed to clear Tower shop's expired item."
  },
  {
    code = 40190,
    desc = "Un-sync PvP shop purchase failed, not yet available."
  },
  {
    code = 40191,
    desc = "This Pack number is not yet valid. Failed to redeem."
  },
  {
    code = 40192,
    desc = "Failed to redeem. Cannot redeem duplicate numbers."
  },
  {
    code = 40193,
    desc = "Item doesn't exist."
  },
  {
    code = 40194,
    desc = "Obtain max Gear level. Parameter is empty."
  },
  {
    code = 40195,
    desc = "Failed to change friend invite status."
  },
  {
    code = 40196,
    desc = "Invite friend PvP error, the player has blocked invites."
  },
  {
    code = 40197,
    desc = "Failed to take action, parameter is empty."
  },
  {
    code = 40198,
    desc = "Failed to take action, parameter error."
  },
  {
    code = 40199,
    desc = "Failed to take action, config error."
  },
  {
    code = 40200,
    desc = "Failed to search. Cannot search self."
  },
  {
    code = 40201,
    desc = "Obtain friend request's user ID, missing parameter."
  },
  {
    code = 40202,
    desc = "Nickname cannot start with a number."
  },
  {
    code = 40203,
    desc = "Nickname cannot contain special chars."
  },
  {
    code = 40204,
    desc = "Matchmaking failed, not yet available."
  },
  {
    code = 40205,
    desc = "Failed to set product purchases, parameter is empty."
  },
  {
    code = 40206,
    desc = "Failed to set product purchases."
  },
  {
    code = 40207,
    desc = "Failed to obtain payment event config, parameter cannot be empty."
  },
  {
    code = 40208,
    desc = "Failed to obtain enemy info. Save error."
  },
  {
    code = 40209,
    desc = "Tower shop purchase failed, not yet available."
  },
  {
    code = 40210,
    desc = "Failed to obtain number of friend requests, missing parameter."
  },
  {
    code = 40211,
    desc = "Cannot enter, Stage not available."
  },
  {
    code = 40212,
    desc = "Failed to obtain offline quest dispatch data, parameter is empty"
  },
  {
    code = 40213,
    desc = "Failed to create bathroom. Pre-requisites not unlocked."
  },
  {
    code = 40214,
    desc = "Failed to claim daily reward event, parameter is empty."
  },
  {
    code = 40215,
    desc = "Failed to claim daily reward event, parameter error."
  },
  {
    code = 40216,
    desc = "Failed to obtain offline quest rewards, mercenary not recruited."
  },
  {
    code = 40217,
    desc = "Failed to obtain offline quest rewards, failed to obtain mercenary config."
  },
  {
    code = 40218,
    desc = "Challenge failed, level not enough to unlock."
  },
  {
    code = 40219,
    desc = "Level too low."
  },
  {
    code = 40220,
    desc = "Not enough count."
  },
  {
    code = 40221,
    desc = "Failed to save Gacha Hacks, missing parameter."
  },
  {
    code = 40222,
    desc = "Failed to save Gacha bottom prize status, missing parameter."
  },
  {
    code = 40223,
    desc = "Tower failed, cannot challenge again."
  },
  {
    code = 40224,
    desc = "Failed to set user quest progress, parameter is empty."
  },
  {
    code = 40225,
    desc = "Failed to set public quest status, parameter is empty."
  },
  {
    code = 40226,
    desc = "Failed to obtain growth quest rewards, parameter is empty."
  },
  {
    code = 40227,
    desc = "Failed to obtain growth quest rewards, parameter error."
  },
  {
    code = 40228,
    desc = "Failed to obtain user data."
  },
  {
    code = 40229,
    desc = "Already claimed"
  },
  {
    code = 40230,
    desc = "Condition not met."
  },
  {
    code = 40231,
    desc = "Failed to obtain growth quest rewards, failed to save status."
  },
  {
    code = 40232,
    desc = "Failed to obtain reset status, parameter is empty."
  },
  {
    code = 40233,
    desc = "Failed to obtain restricted resets, parameter is empty."
  },
  {
    code = 40234,
    desc = "Failed to save reset status, parameter is empty."
  },
  {
    code = 40235,
    desc = "Failed to obtain config, parameter error."
  },
  {
    code = 40236,
    desc = "Failed to create log."
  },
  {
    code = 40237,
    desc = "No data yet"
  },
  {
    code = 40238,
    desc = "No claimable items."
  },
  {
    code = 40239,
    desc = "Failed to clear expired items."
  },
  {
    code = 40240,
    desc = "Failed to set user team name."
  },
  {
    code = 40241,
    desc = "Team subscript error."
  },
  {
    code = 40242,
    desc = "Obtain user formation character, parameter is empty."
  },
  {
    code = 40243,
    desc = "Failed to redeem, cost amount is empty."
  },
  {
    code = 40244,
    desc = "Failed to redeem, not enough items."
  },
  {
    code = 40245,
    desc = "Failed to redeem, config error."
  },
  {
    code = 40246,
    desc = "Mail expired."
  },
  {
    code = 40247,
    desc = "Character is taking bath, cannot level up."
  },
  {
    code = 40248,
    desc = "Too many actions"
  },
  {
    code = 40249,
    desc = "Failed to save."
  },
  {
    code = 40250,
    desc = "Failed to take action, item error."
  },
  {
    code = 40251,
    desc = "Number of cost items exceeded."
  },
  {
    code = 40252,
    desc = "Purchase failed, status disabled."
  },
  {
    code = 40253,
    desc = "Purchase failed, product error."
  },
  {
    code = 40254,
    desc = "Sign-in failed, event not yet available."
  },
  {
    code = 40255,
    desc = "Pack code invalid, try again later."
  },
  {
    code = 40256,
    desc = "Pack code expired, try again later."
  },
  {
    code = 40257,
    desc = "Your account is suspended."
  },
  {
    code = 40258,
    desc = "Your account is banned."
  },
  {
    code = 40259,
    desc = "Failed to take action, item type error."
  },
  {
    code = 40260,
    desc = "Making bentos."
  },
  {
    code = 40261,
    desc = "Kitchen is full."
  },
  {
    code = 40262,
    desc = "Building in progress, cannot make bentos."
  },
  {
    code = 40263,
    desc = "Failed to save kitchen character placement."
  },
  {
    code = 40264,
    desc = "Bento making not yet started."
  },
  {
    code = 40265,
    desc = "Bento making cancelled."
  },
  {
    code = 40266,
    desc = "Building in progress, cannot take action."
  },
  {
    code = 40267,
    desc = "Failed to save new building."
  },
  {
    code = 40268,
    desc = "Player building not available."
  },
  {
    code = 40269,
    desc = "An error occurred."
  },
  {
    code = 40270,
    desc = "Failed to save event weekly quest completion progress."
  },
  {
    code = 40271,
    desc = "Failed to set event weekly quest completion progress, missing act_id."
  },
  {
    code = 40272,
    desc = "Failed to change themes."
  },
  {
    code = 40273,
    desc = "Failed to initialize user Stage info, Stage ID error."
  },
  {
    code = 40274,
    desc = "failed to create Trial record data, parameter is empty."
  },
  {
    code = 40275,
    desc = "failed to create Trial record data."
  },
  {
    code = 40276,
    desc = "Failed to enter Realm Trial, level not enough to unlock."
  },
  {
    code = 40277,
    desc = "Load data, parameter is empty."
  },
  {
    code = 40278,
    desc = "Load data, failed to add data."
  },
  {
    code = 40279,
    desc = "Failed to create log, parameter is empty."
  },
  {
    code = 40280,
    desc = "You already have a League."
  },
  {
    code = 40281,
    desc = "Save League info error."
  },
  {
    code = 40282,
    desc = "Failed to create League."
  },
  {
    code = 40283,
    desc = "League name must have 4 to 8 chars."
  },
  {
    code = 40284,
    desc = "Failed to obtain League, parameter error."
  },
  {
    code = 40285,
    desc = "Failed to obtain League Activity players, parameter is empty."
  },
  {
    code = 40286,
    desc = "You don't have a League."
  },
  {
    code = 40287,
    desc = "League doesn't exist."
  },
  {
    code = 40288,
    desc = "League is full."
  },
  {
    code = 40289,
    desc = "Request submitted."
  },
  {
    code = 40290,
    desc = "Failed to obtain request status, parameter is empty."
  },
  {
    code = 40291,
    desc = "Failed to set request status."
  },
  {
    code = 40292,
    desc = "Request not submitted."
  },
  {
    code = 40293,
    desc = "No access."
  },
  {
    code = 40294,
    desc = "Failed to save user League info."
  },
  {
    code = 40295,
    desc = "Failed to increase League members, parameter is empty."
  },
  {
    code = 40296,
    desc = "Failed to reduce League members, parameter is empty."
  },
  {
    code = 40297,
    desc = "Failed to obtain League user list, parameter is empty."
  },
  {
    code = 40298,
    desc = "Failed to save League info."
  },
  {
    code = 40299,
    desc = "Failed to obtain League members, parameter is empty."
  },
  {
    code = 40300,
    desc = "Failed to delete League info."
  },
  {
    code = 40301,
    desc = "Cannot join another League for 24 hours after leaving a League."
  },
  {
    code = 40302,
    desc = "You've kicked too many players today."
  },
  {
    code = 40303,
    desc = "Failed to refresh daily League info, parameter is empty."
  },
  {
    code = 40304,
    desc = "Failed to refresh daily League info."
  },
  {
    code = 40305,
    desc = "Failed to edit the new president's position."
  },
  {
    code = 40306,
    desc = "Request not submitted."
  },
  {
    code = 40307,
    desc = "Failed to set invite status."
  },
  {
    code = 40308,
    desc = "Failed to appoint positions."
  },
  {
    code = 40309,
    desc = "Failed to edit League icon."
  },
  {
    code = 40310,
    desc = "Intro must not exceed 100 chars."
  },
  {
    code = 40311,
    desc = "Intro contains illegal chars."
  },
  {
    code = 40312,
    desc = "Failed to edit League intro."
  },
  {
    code = 40313,
    desc = "Failed to edit League personal points."
  },
  {
    code = 40314,
    desc = "Failed to add points, no League."
  },
  {
    code = 40315,
    desc = "Failed to edit League total points."
  },
  {
    code = 40316,
    desc = "You've signed in today."
  },
  {
    code = 40317,
    desc = "Daily sign-in reward failed."
  },
  {
    code = 40318,
    desc = "Obtain all League quest, missing parameter."
  },
  {
    code = 40319,
    desc = "Failed to add League daily quest."
  },
  {
    code = 40320,
    desc = "Failed to send League mail rewards, parameter is empty."
  },
  {
    code = 40321,
    desc = "Failed to save player's completed quest."
  },
  {
    code = 40322,
    desc = "Failed to transfer the president position."
  },
  {
    code = 40323,
    desc = "Failed to appoint position, too many players."
  },
  {
    code = 40324,
    desc = "Obtain League bonus character stats, parameter is empty."
  },
  {
    code = 40325,
    desc = "Failed to obtain user League info, parameter is empty."
  },
  {
    code = 40326,
    desc = "Failed to purchase, League level too low."
  },
  {
    code = 40327,
    desc = "Invite sent."
  },
  {
    code = 40328,
    desc = "Failed to cancel request."
  },
  {
    code = 40329,
    desc = "Not enough BPs."
  },
  {
    code = 40330,
    desc = "Add BPs log parameter error."
  },
  {
    code = 40331,
    desc = "Add BPs parameter error."
  },
  {
    code = 40332,
    desc = "Obtain BPs parameter error."
  },
  {
    code = 40333,
    desc = "Obtain max BPs. Parameter is empty."
  },
  {
    code = 40334,
    desc = "Failed to add points, parameter is empty."
  },
  {
    code = 40335,
    desc = "Not enough purchases."
  },
  {
    code = 40336,
    desc = "Failed to purchase challenge count."
  },
  {
    code = 40337,
    desc = "Failed to add BPs."
  },
  {
    code = 40338,
    desc = "Challenge failed, missing parameter."
  },
  {
    code = 40339,
    desc = "Load data, parameter error."
  },
  {
    code = 40340,
    desc = "Failed to save points."
  },
  {
    code = 40341,
    desc = "Failed to create Beast data."
  },
  {
    code = 40342,
    desc = "Failed to initialize Beast data."
  },
  {
    code = 40343,
    desc = "Challenge failed, missing error."
  },
  {
    code = 40344,
    desc = "This Beast is slain."
  },
  {
    code = 40345,
    desc = "Challenge failed, difficulty selection error."
  },
  {
    code = 40346,
    desc = "Failed to save Beast info."
  },
  {
    code = 40347,
    desc = "Failed to save user's Beast info."
  },
  {
    code = 40348,
    desc = "Failed to obtain Stage stats coefficient, difficulty error."
  },
  {
    code = 40349,
    desc = "Failed to conclude Beast, missing parameter."
  },
  {
    code = 40350,
    desc = "Reset data. Failed to save user info."
  },
  {
    code = 40351,
    desc = "Failed to initialize Beast reward."
  },
  {
    code = 40352,
    desc = "Failed to save Beast reward."
  },
  {
    code = 40353,
    desc = "Failed to save user's Beast reward."
  },
  {
    code = 40354,
    desc = "Failed to claim Beast reward."
  },
  {
    code = 40355,
    desc = "Cannot ask for help. Must deal damage to Beast."
  },
  {
    code = 40356,
    desc = "Failed to ask for help."
  },
  {
    code = 40357,
    desc = "Commander level too low."
  },
  {
    code = 40358,
    desc = "Obtain support custom player, parameter is empty."
  },
  {
    code = 40359,
    desc = "This player already has a League."
  },
  {
    code = 40360,
    desc = "Action illegal."
  },
  {
    code = 40361,
    desc = "Daily League Honor acquisition at max."
  },
  {
    code = 40362,
    desc = "Failed to refresh League daily quest."
  },
  {
    code = 40363,
    desc = "Failed to obtain user's League ID, parameter is empty."
  },
  {
    code = 40364,
    desc = "Failed to trigger quest objective, parameter is empty"
  },
  {
    code = 40365,
    desc = "Not enough refreshes."
  },
  {
    code = 40366,
    desc = "Failed to update user League info."
  },
  {
    code = 40367,
    desc = "Beast info expired."
  },
  {
    code = 40368,
    desc = "Not enough refresh time."
  },
  {
    code = 40369,
    desc = "Failed to obtain support info."
  },
  {
    code = 40370,
    desc = "Failed to set boss battle data status, parameter is empty."
  },
  {
    code = 40371,
    desc = "Failed to set boss battle data status."
  },
  {
    code = 40372,
    desc = "Failed to reset daily user League data."
  },
  {
    code = 40373,
    desc = "Failed to add discover points."
  },
  {
    code = 40374,
    desc = "Too many challengers on this beast."
  },
  {
    code = 40375,
    desc = "Failed to add AI info."
  },
  {
    code = 40376,
    desc = "Failed to add AI info, parameter error."
  },
  {
    code = 40377,
    desc = "This player already has another League."
  },
  {
    code = 40378,
    desc = "Failed to take action, custom type error."
  },
  {
    code = 40379,
    desc = "BPs at max."
  },
  {
    code = 40380,
    desc = "Not enough Activity."
  },
  {
    code = 40381,
    desc = "Purchase failed, not enough Activity."
  },
  {
    code = 40382,
    desc = "Failed to add Beast Activity."
  },
  {
    code = 40383,
    desc = "No recycle-able items."
  },
  {
    code = 40384,
    desc = "Failed to modify Power."
  },
  {
    code = 40385,
    desc = "Player ranking changed."
  },
  {
    code = 40386,
    desc = "Player is in battle."
  },
  {
    code = 40387,
    desc = "Failed to reset new un-sync PvP daily data."
  },
  {
    code = 40388,
    desc = "Failed to save defense victory reward."
  },
  {
    code = 40389,
    desc = "Un-sync PvP, no enemy info."
  },
  {
    code = 40390,
    desc = "Failed to send new un-sync PvP streak ranking reward."
  },
  {
    code = 40391,
    desc = "Failed to edit sustained ranking."
  },
  {
    code = 40392,
    desc = "You're in battle."
  },
  {
    code = 40393,
    desc = "Revenge, parameter error."
  },
  {
    code = 40394,
    desc = "Not enough cooldown."
  },
  {
    code = 40395,
    desc = "Failed to reset challenge cooldown."
  },
  {
    code = 40396,
    desc = "Status error."
  },
  {
    code = 40397,
    desc = "Locked"
  },
  {
    code = 40398,
    desc = "Gear doesn't exist."
  },
  {
    code = 40399,
    desc = "You've deleted too many friends today."
  },
  {
    code = 40400,
    desc = "This Royal talent is unlocked."
  },
  {
    code = 40401,
    desc = "Failed to claim AP supply."
  },
  {
    code = 40402,
    desc = "Failed to level up Gear, level at max."
  },
  {
    code = 40403,
    desc = "Failed to obtain rewards."
  },
  {
    code = 40404,
    desc = "Nickname cannot be more than 8 chars."
  },
  {
    code = 40405,
    desc = "Failed to activate, code doesn't exist!"
  },
  {
    code = 40406,
    desc = "Failed to activate, cannot use code again!"
  },
  {
    code = 40407,
    desc = "Failed to activate, code expired!"
  },
  {
    code = 40408,
    desc = "Failed to edit user active status."
  },
  {
    code = 40409,
    desc = "Activation code incorrect, activation failed!"
  },
  {
    code = 40410,
    desc = "You tried too many incorrect activation codes in a short period of time. Cannot redeem. Do not spam attempts. We'll take action if you do. Thank you for cooperating."
  },
  {
    code = 40411,
    desc = "Activation code invalid, try again later."
  },
  {
    code = 40412,
    desc = "Activation code expired, try again later."
  },
  {
    code = 40413,
    desc = "You haven't activated. Activate first."
  },
  {
    code = 40414,
    desc = "MOD failed, conditions not met."
  },
  {
    code = 40415,
    desc = "This building is unlocked by default."
  },
  {
    code = 40416,
    desc = "This building is already unlocked."
  },
  {
    code = 40417,
    desc = "Failed to unlock building, pre-requisites not met."
  },
  {
    code = 40418,
    desc = "This building is not yet unlocked."
  },
  {
    code = 40419,
    desc = "Failed to level up building."
  },
  {
    code = 40420,
    desc = "Failed to obtain building room default skin, parameter error."
  },
  {
    code = 40421,
    desc = "Number of people exceeds limit."
  },
  {
    code = 40422,
    desc = "Parameter error, character doesn't exist."
  },
  {
    code = 40423,
    desc = "Failed to place characters."
  },
  {
    code = 40424,
    desc = "Failed to set building info, parameter is empty."
  },
  {
    code = 40425,
    desc = "Failed to save building info."
  },
  {
    code = 40426,
    desc = "Failed to take action, building type error."
  },
  {
    code = 40427,
    desc = "Failed to add building EXP, parameter is empty."
  },
  {
    code = 40428,
    desc = "Failed to add building EXP."
  },
  {
    code = 40429,
    desc = "Cannot tap self."
  },
  {
    code = 40430,
    desc = "This player has changed their building available to visitors."
  },
  {
    code = 40431,
    desc = "Cannot tap this character."
  },
  {
    code = 40432,
    desc = "This character is in another building."
  },
  {
    code = 40433,
    desc = "Failed to purchase building room decoration."
  },
  {
    code = 40434,
    desc = "Failed to purchase special room."
  },
  {
    code = 40435,
    desc = "Room is unlocked."
  },
  {
    code = 40436,
    desc = "Duplicate decoration type."
  },
  {
    code = 40437,
    desc = "Didn't config cumulative sign-ins."
  },
  {
    code = 40438,
    desc = "Failed to obtain cumulative sign-in rewards."
  },
  {
    code = 40439,
    desc = "Failed to save user dynamic Hack info."
  },
  {
    code = 40440,
    desc = "Failed to save number of visits."
  },
  {
    code = 40441,
    desc = "Failed to auto-claim monthly card reward."
  },
  {
    code = 40442,
    desc = "Send user level mail rewards, parameter error."
  },
  {
    code = 40443,
    desc = "Failed to change visit status."
  },
  {
    code = 40444,
    desc = "Character doesn't exist."
  },
  {
    code = 40445,
    desc = "You've claimed rewards from this friend today."
  },
  {
    code = 40446,
    desc = "Purchase failed, Corner Store not yet unlocked."
  },
  {
    code = 40447,
    desc = "Cannot use default item to overwrite."
  },
  {
    code = 40448,
    desc = "Failed to add batch mail."
  },
  {
    code = 40449,
    desc = "Module not yet unlocked."
  },
  {
    code = 40450,
    desc = "Failed to level up Module."
  },
  {
    code = 40451,
    desc = "Failed to unlock Module."
  },
  {
    code = 40452,
    desc = "Team missing {pms1} more player(s)."
  },
  {
    code = 40453,
    desc = "Exceeds max number of gear Skills."
  },
  {
    code = 40454,
    desc = "Cannot select duplicate stats."
  },
  {
    code = 40455,
    desc = "Failed to select Tower stats."
  },
  {
    code = 40456,
    desc = "Didn't select Tower stats."
  },
  {
    code = 40457,
    desc = "Failed to initialize Module."
  },
  {
    code = 40458,
    desc = "All unlocked."
  },
  {
    code = 40459,
    desc = "Delete quest error."
  },
  {
    code = 40460,
    desc = "Not yet time to purchase."
  },
  {
    code = 40461,
    desc = "Failed to initialize formation."
  },
  {
    code = 40462,
    desc = "Failed to replace Modules."
  },
  {
    code = 40463,
    desc = "Failed to convert Character Intel items."
  },
  {
    code = 40464,
    desc = "Failed to purchase monthly cards."
  },
  {
    code = 40465,
    desc = "Failed to buy monthly cards. Rewards are not configured."
  },
  {
    code = 40466,
    desc = "Sweep failed, conditions not met."
  },
  {
    code = 40467,
    desc = "Character Intimacy level is too low."
  },
  {
    code = 40468,
    desc = "Rewards not configured."
  },
  {
    code = 40469,
    desc = "No rewards claimable."
  },
  {
    code = 40470,
    desc = "Room created."
  },
  {
    code = 40471,
    desc = "Failed to create a room."
  },
  {
    code = 40472,
    desc = "Teams not configured."
  },
  {
    code = 40473,
    desc = "Didn't create a room."
  },
  {
    code = 40474,
    desc = "Battle is ongoing, cannot cancel!"
  },
  {
    code = 40475,
    desc = "This room is full."
  },
  {
    code = 40476,
    desc = "Room disbanded."
  },
  {
    code = 40477,
    desc = "The player is offline."
  },
  {
    code = 40478,
    desc = "Failed to invite to queue for PvP."
  },
  {
    code = 40479,
    desc = "Failed to acquire invite information."
  },
  {
    code = 40480,
    desc = "Inviter error."
  },
  {
    code = 40481,
    desc = "The invite has timed out."
  },
  {
    code = 40482,
    desc = "Failed to add PvP queuing data."
  },
  {
    code = 40483,
    desc = "Cannot invite yourself."
  },
  {
    code = 40484,
    desc = "好友关系已解除"
  },
  {
    code = 40485,
    desc = "不能重复选择好友"
  },
  {
    code = 40486,
    desc = "纪年数量不足"
  },
  {
    code = 40487,
    desc = "合成纪年失败，参数为空"
  },
  {
    code = 40488,
    desc = "合成纪年失败，参数错误"
  },
  {
    code = 40489,
    desc = "异质不符"
  },
  {
    code = 40490,
    desc = "该纪年不能装备"
  },
  {
    code = 40491,
    desc = "不能重复选择角色"
  },
  {
    code = 40492,
    desc = "不能重复输入邀请码"
  },
  {
    code = 40493,
    desc = "增加邀请人数失败"
  },
  {
    code = 40494,
    desc = "升级失败，经验不足"
  },
  {
    code = 40495,
    desc = "道具数量错误"
  },
  {
    code = 40496,
    desc = "角色已获得，不能合成"
  },
  {
    code = 50003,
    desc = "In queue, please wait ^-^"
  },
  {
    code = 60004,
    desc = "邀请码不存在"
  }
}

return ErrorCode
