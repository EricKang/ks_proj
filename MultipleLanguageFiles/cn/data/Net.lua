local Net = {
  {
    DB_Local = "172.12.12.2:3306",
    DB_Dev = "172.12.12.2:3306",
    DB_Biz = "rm-uf6zqj26psh3q5w32.mysql.rds.aliyuncs.com:3306",
    DB_Prod = "rm-uf6zqj26psh3q5w32.mysql.rds.aliyuncs.com:3306",
    DB_Bans = "rm-uf6zqj26psh3q5w32.mysql.rds.aliyuncs.com:3306",
    HTTP = ":22333",
    WS = ":22444",
    RWTimeout = 20,
    OfflineTimeout = 180
  }
}

return Net
