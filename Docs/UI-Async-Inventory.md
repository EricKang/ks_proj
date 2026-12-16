# UI 异步迁移清单

盘点原有 928 个运行时 Lua 文件，ControllerLayer 共 454 个模块。132 个独立资源加载构造入口已采用 New / preload / afterpreload / onloadcomplete；预加载逐项验证通过。其余纯控件使用父页面已经加载的对象，不增加独立 I/O。完整交互覆盖与限制见 [测试矩阵](UI-Async-Test-Matrix.md)。

| 模块 | 类 | 资源来源 | 迁移和验证状态 |
|---|---|---|---|
| Common.functions |  | 公共资源 | 边框资源经异步入口；newObject 记录页面归属 |
| Common.LoadingViewLayer | LoadingViewLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Controller.PromptCtrl | PromptCtrl | 父页面 / 共享组件 | LuaFramework 协议演示；不属于 hotupdate 界面 |
| ControllerLayer.Bag.BagItem | BagItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bag.CostItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bag.SimpleItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BagControllerLayer | BagControllerLayer | 3 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.BaseControllerLayer | BaseControllerLayer | 2 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.BaseShop.GoldItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BaseShopControllerLayer | BaseShopControllerLayer | 4 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Bathroom.BathGirlItem | BathGirlItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bathroom.BathSkinItem | BathSkinItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bathroom.BathSkinManager | BathSkinManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bathroom.BuildItem | BuildItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bathroom.InBathItem | InBathItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bathroom.InBathManager | InBathManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Bathroom.SelectBathHero | SelectBathHero | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BathroomControllerLayer | BathroomControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.BindAccount.BindActionControllerLayer | BindActionControllerLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.BindAccount.BindControllerLayer | BindControllerLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.BindAccount.BindSelectControllerLayer | BindSelectControllerLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.BossBattle.BossAchieveItem | BossAchieveItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossAttackList | BossAttackList | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossAttackListItem | BossAttackListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossBattle | BossBattle | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossBuyBox | BossBuyBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.BossBattle.BossConfirmBox | BossConfirmBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossInviteController | BossInviteController | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.BossBattle.BossInviteItem | BossInviteItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossItem | BossItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRank | BossRank | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRankItem | BossRankItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossReady | BossReady | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRecord | BossRecord | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRecordItem | BossRecordItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossReward | BossReward | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRewardItem | BossRewardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRewardPage | BossRewardPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossRewardPageItem | BossRewardPageItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossShopItem | BossShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattle.BossShopPage | BossShopPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.BossBattleControllerLayer | BossBattleControllerLayer | 4 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Bulletin.BulletinTag | BulletinTag | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.BigGiftItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.ChengzhangItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.FundItem | FundItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.GrowUpPanel | GrowUpPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.JunlingPacket | JunlingPacket | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.JunlingPanel | JunlingPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.JunlingTag | JunlingTag | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.LvUpFundItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.LvupFundPanel | LvupFundPanel | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Cash.MoonCardItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.MoonCardPanel | MoonCardPanel | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Cash.NewLvUpFundItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.QiChengItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cash.StartOffPanel | StartOffPanel | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.CashControllerLayer | CashControllerLayer | 5 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.ChangeDress.SelectDressInfo |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.ChangeDress.TeamDressItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.ChangeDressControllerLayer | ChangeDressControllerLayer | 3 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Char.AttrItemRefresh | AttrItemRefresh | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.AttrItemSimple | AttrItemSimple | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.AttrUpItem | AttrUpItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.CharFetterListItem | CharFetterListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.CharFgUI | CharFgUI | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.CharPowerFetterListItem | CharPowerFetterListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.LvUpItem | LvUpItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.NewStarUpItem | NewStarUpItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.SkinItem | SkinItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.SkinUI | SkinUI | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.StarUpPanel | StarUpPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Char.TeamSelectSkill | TeamSelectSkill | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharControllerLayerNew | CharControllerLayerNew | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.CharNew.CharBase | CharBase | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.CharFetter | CharFetter | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.CharLvUp | CharLvUp | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.CharSkillUp | CharSkillUp | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.CharSkillUpItem | CharSkillUpItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.SkillGetPopBox | SkillGetPopBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.SkillUpChooseItem | SkillUpChooseItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.SkillUpLvItem | SkillUpLvItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.SkillUpStaticItem | SkillUpStaticItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CharNew.UltSkillItem | UltSkillItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Common.IndicatorItem | IndicatorItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Common.ItemPress | ItemPress | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Common.PageIndicator | PageIndicator | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Common.PageView | PageView | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cur.CurItem | CurItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cur.GoldExchangePanel | GoldExchangePanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Cur.PhysicItem | PhysicItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.CurControllerLayer | CurControllerLayer | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Dorm.DormDressItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Dorm.DormSkillItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Dorm.HeroCardItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DormControllerLayer | DormControllerLayer | 4 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Dress.BdItemSimple | BdItemSimple | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Dress.StarUpDress | StarUpDress | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Dress.StarUpItem | StarUpItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DressControllerLayer | DressControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.DressSelect.DressItem | DressItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DressSelectControllerLayer | DressSelectControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.DropShop.DropShopBuyItem | DropShopBuyItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DropShop.DropShopCostItem | DropShopCostItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DropShop.DropShopItem | DropShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DropShop.DropShopPopBox | DropShopPopBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.DropShopControllerLayer | DropShopControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Email.EmailItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.EmailControllerLayer | EmailControllerLayer | 3 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.Entrust.RWItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Entrust.RWSelectItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Entrust.YBItem | YBItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.EntrustControllerLayer | EntrustControllerLayer | 3 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Event.ConsumeEvent | ConsumeEvent | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.consumeEventItem | consumeEventItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.DailyItemGetEvent | DailyItemGetEvent | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.EventSignItemPanel | EventSignItemPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.InnerJumpEvent | InnerJumpEvent | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.LvUpQuestBox | LvUpQuestBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.PhysicGetEvent | PhysicGetEvent | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.PhysicGetEventItem | PhysicGetEventItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Event.SignEvent | SignEvent | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.EventControllerLayer | EventControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Fetter.FetterItem | FetterItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Fetter.FetterLineItem | FetterLineItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Fetter.FetterLvupItem | FetterLvupItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Fetter.FetterRewardItem | FetterRewardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Fetter.PowerFetterItem | PowerFetterItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Fetter.RelationHeroItem | RelationHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.FetterControllerLayer | FetterControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.FetterModule.FetterListItem | FetterListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.FetterModule.ModuleLineItem | ModuleLineItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.FetterModule.ModuleSkillItem | ModuleSkillItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Friend.FriendInfo | FriendInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Friend.FriendItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.FriendControllerLayer | FriendControllerLayer | 3 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Gacha.GachaCardItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Gacha.GachaCharInfo | GachaCharInfo | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Gacha.GachaEffectController | GachaEffectController | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Gacha.GachaListController | GachaListController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Gacha.GachaProb | GachaProb | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Gacha.GachaProbItem | GachaProbItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Gacha.GachaResultController | GachaResultController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Gacha.GachaSearchAnim | GachaSearchAnim | 5 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Gacha.GachaSearchInfo |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Gacha.GachaSearchItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Gacha.MapCir |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.GachaController2Layer | GachaController2Layer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.GachaControllerLayer | GachaControllerLayer | 5 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Guide.GuideActItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideCvItemItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideDressItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideFetterItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideHeroItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideMonsterItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuidePowerItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuidePreviewItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideStageItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.GuideStageTypeItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guide.RelationHeroItem | RelationHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.GuideControllerLayer | GuideControllerLayer | 5 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Guild.GuildCreateBox | GuildCreateBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Guild.GuildIcon | GuildIcon | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildInfoItem | GuildInfoItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildLevelInfoItem | GuildLevelInfoItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildLogItem | GuildLogItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildLogPanel | GuildLogPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildMemberPage | GuildMemberPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildMissionItem | GuildMissionItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildMissionPage | GuildMissionPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildRankItem | GuildRankItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildRankPage | GuildRankPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildRewardItem | GuildRewardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildSearchPage | GuildSearchPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildShopItem | GuildShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildShopPage | GuildShopPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.GuildUpdateIconBox | GuildUpdateIconBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Guild.LevelInfoPanel | LevelInfoPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.MemberInfoItem | MemberInfoItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.MemberSearchPage | MemberSearchPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Guild.PlayerInfoItem | PlayerInfoItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.GuildControllerLayer | GuildControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Infinity.InfinityChooseLevelItem | InfinityChooseLevelItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.InfinityLevelItem | InfinityLevelItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.InfinityLogPanel | InfinityLogPanel | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Infinity.InfinityRankItem | InfinityRankItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.InfinityRankPanel | InfinityRankPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.InfinityRecordItem | InfinityRecordItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.InfinityRecordPanel | InfinityRecordPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.InfinityRole | InfinityRole | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.LevelChooseItem | LevelChooseItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.PRRecordItem | PRRecordItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Infinity.ServerRecordItem | ServerRecordItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.InfinityControllerLayer | InfinityControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.InfoControllerLayer | InfoControllerLayer | 5 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Inquiry.EventShopItem | EventShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.InfoBox | InfoBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.InquiryCheckBox | InquiryCheckBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.InquiryItem | InquiryItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.InquirySubItem | InquirySubItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.QuestItem | QuestItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.SecretItem | SecretItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Inquiry.TeamHeroItem | TeamHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.InquiryControllerLayer | InquiryControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.LanSelectControllerLayer | LanSelectControllerLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.LvUpTaskControllerLayer | LvUpTaskControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.MenuTag.MenuTagItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BaseFriendItem | BaseFriendItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BaseFriendManager | BaseFriendManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BaseLvInfoItem | BaseLvInfoItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BaseManager | BaseManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BaseVisitItem | BaseVisitItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BaseVisitLogItem | BaseVisitLogItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.bathDecorateItem | bathDecorateItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BathGirl | BathGirl | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BathRoomManager | BathRoomManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.BuildingUpPanel | BuildingUpPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.ClueItem | ClueItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.CommandCenter | CommandCenter | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewBase.DairyChapterTag | DairyChapterTag | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.DiaryControllerLayer | DiaryControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewBase.GuideChapterItem | GuideChapterItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.GuideHeroItem | GuideHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.HeroManage | HeroManage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.HeroManageCell | HeroManageCell | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.HeroManageItem | HeroManageItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.NewBathroomControllerLayer | BathroomControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewBase.NewGuideControllerLayer | NewGuideControllerLayer | 6 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewBase.ResearchControllerLayer | ResearchControllerLayer | 3 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewBase.RoomItem | RoomItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.skillSimpleInfo | skillSimpleInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.StoryListItem | StoryListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewBase.UnlockRoomBox | UnlockRoomBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewShop.AllSkinShop | AllSkinShop | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.AllSkinShopItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.BestSkinShop | BestSkinShop | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.BestSkinShopItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.CashRewardItem | CashRewardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.CashShop | CashShop | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.CashShopItem | CashShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.CommonShop | CommonShop | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.CommonShopItem | CommonShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.MoonCardItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.MoonCardShop | MoonCardShop | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewShop.PackageShop | PackageShop | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.PackageShopItem | PackageShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.RecommendShop | RecommendShop | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShop.RecommendShopItem | RecommendShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NewShopControllerLayer | NewShopControllerLayer | 5 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.NewSignControllerLayer | NewSignControllerLayer | 1 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.NoviceEvent.EventQuestItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NoviceEvent.MoudleLineItem | MoudleLineItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NoviceEvent.NoviceGiftItem | NoviceGiftItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NoviceEvent.UImenuBtn | UImenuBtn | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NoviceEvent.UIMenuCon | UIMenuCon | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.NoviceEventControllerLayer | NoviceEventControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Parlor.InParlorItem | InParlorItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Parlor.ParlorGiftInfo | ParlorGiftInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Parlor.ParlorGiftInfoItem | ParlorGiftInfoItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Parlor.ParlorManager | ParlorManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Parlor.ParlorProgress | ParlorProgress | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Parlor.ParlorProgressItem | ParlorProgressItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Parlor.ParlorRole | ParlorRole | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.ParlorControllerLayer | ParlorControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.PopItem.PopDress | PopDress | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PopItem.PopHero | PopHero | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PopItem.PopItem | PopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PopItem.PopStone | PopStone | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PraDailyBox | PraDailyBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PraticePvpRankList | PraticePvpRankList | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PraticePvpReady | PraticePvpReady | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PraticePvpRecord | PraticePvpRecord | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PraticePvpRewardList | PraticePvpRewardList | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PraticePvpTeamItem | PraticePvpTeamItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PvpEnemyItem | PvpEnemyItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PvpPraticeRankItem | PvpPraticeRankItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PvpPraticeRewardItem | PvpPraticeRewardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PvpPraticeShopItem | PvpPraticeShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PvpReplayItem | PvpReplayItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvp.PvpVsInfo | PvpVsInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PraticePvpController | PraticePvpController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.PuppetPvp.HeroAndDressItem | HeroAndDressItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetEnemy | PuppetEnemy | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetRankItem | PuppetRankItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetRankPage | PuppetRankPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetReadyPage | PuppetReadyPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetRecordItem | PuppetRecordItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetRecordPage | PuppetRecordPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetRewardPage | PuppetRewardPage | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetTeamItem | PuppetTeamItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.PuppetVSInfo | PuppetVSInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.SmallHeroItem | SmallHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvp.SmallItem | SmallItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PuppetPvpControllerLayer | PuppetPvpControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Pve.ChaptReward | ChaptReward | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.ChaptRewardBox | ChaptRewardBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.DailyChaptItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.DailyStageInfo | DailyStageInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.PveChaptItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.PveHeroItem | PveHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.PveHeroItem2 | PveHeroItem2 | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.PveMenu | PveMenu | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.StageCondItem | StageCondItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.StageItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.StageItemNew |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.StoryStageInfo | StoryStageInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Pve.SubStageItem | SubStageItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.PveControllerLayer | PveControllerLayer | 4 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.PvpShopController | PvpShopController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Quest.QuestItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.QuestControllerLayer | QuestControllerLayer | 4 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.RealPVPController | RealPVPController | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.NextPvpBox | NextPvpBox | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.RealtimePvp.PvpCreateRoomBox | PvpCreateRoomBox | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.RealtimePvp.PvpPlayerItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.PvpRealtimeRankItem | PvpRealtimeRankItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.PvpRealtimeRewardItem | PvpRealtimeRewardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.PvpWaitRoom | PvpWaitRoom | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.RealtimePvp.RealPvpSmallHeroItem | RealPvpSmallHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.RealtimePvpRankList | RealtimePvpRankList | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.RealtimePvpRewardList | RealtimePvpRewardList | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvp.RecordItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.RealtimePvpController | RealtimePvpController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.RealtimePvpController_back | RealtimePvpController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Reformation.ReformationTile | ReformationTile | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.ReformationControlleLayer | ReformationControlleLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Resaurent.ResaurentInBuild | ResaurentInBuild | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Resaurent.ResaurentLvUpBox | ResaurentLvUpBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Resaurent.ResaurentRole | ResaurentRole | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Resaurent.ResaurentSelectHero | ResaurentSelectHero | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Resaurent.ResaurentSelectManager | ResaurentSelectManager | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.ResaurentControllerLayer | ResaurentControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.ResetControllerLayer | ResetControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.ServerListLayer | ServerListLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Shop.NewShopItem | NewShopItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Shop.ShopItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Shop.SkinShopItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Shop.SkinShopPanel | SkinShopPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.ShopControllerLayer | ShopControllerLayer | 3 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.Sign.EventSignItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Sign.NewSignItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Sign.SignItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Sign.TotalSignItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.SignBox | SignBox | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.SignControllerLayer | SignControllerLayer | 3 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.SpecialCommand.SpecialCmdItem | SpecialCmdItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.SpecialCommand.SpecialCommandQuest | SpecialCommandQuest | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.SpecialCommand.SpecialItem | SpecialItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.SpecialCommandLayer | SpecialCommandLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Stone.StoneControllerLayer_Play | StoneControllerLayer_Play | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Stone.StoneGetItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Stone.StoneItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Stone.StoneItemModule |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Stone.XXL |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.StoneControllerLayer | StoneControllerLayer | 4 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Story.TalkItem | TalkItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.StoryControllerLayer | StoryControllerLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Team.AIManual.SkillItem | SkillItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.AIManual.SkillSlotItem | SkillSlotItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.AIManual.SkillSortLayer | SkillSortLayer | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.AIManual.TeamAIRoleItem | TeamAIRoleItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.CommonSkillEditPage | CommonSkillEditPage | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Team.DressInfoBox | DressInfoBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.LeaderInfo | LeaderInfo | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.ModuleSkill | ModuleSkill | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.SelectHeroInfo |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.SkillItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.TeamAIManual | TeamAIManual | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Team.TeamCardItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.TeamFetterListItem | TeamFetterListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.TeamHeroItem | TeamHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Team.TeamPowerListItem | TeamPowerListItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TeamControllerLayer | TeamControllerLayer | 3 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.TeamLvupAnimLayer | TeamLvupAnimLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Tower.FloorPos | FloorPos | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerDetailPanel | TowerDetailPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerElementItem | TowerElementItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerElementSelectPanel | TowerElementSelectPanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerHeroItem | TowerHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerItem | TowerItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerTeamCardItem | TowerTeamCardItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerTeamChangePanel | TowerTeamChangePanel | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Tower.TowerTeamHeroItem | TowerTeamHeroItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TowerControllerLayer | TowerControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TutoLayer.TutoMgr | TutoMgr | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TutoLayer | TutoLayer | 3 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.ActiveCodeBox | ActiveCodeBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.AppointmentBox | AppointmentBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.BulletinBoxLayer | BulletinBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.ConditionGiftBox | ConditionGiftBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.CoreExchangeBox | CoreExchangeBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.DressInfoBox | DressInfoBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.EventBuffItem | EventBuffItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.FinishBoxLayer | FinishBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.FriendPvpPopBoxLayer | FriendPvpPopBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.InfoBoxLayer | InfoBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.InquiryEventDropDress | InquiryEventDropDress | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.InquiryEventDropDressItem | InquiryEventDropDressItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.InquiryEventDropInfo | InquiryEventDropInfo | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.ItemGet.ItemGet |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.ItemGetBoxLayer | ItemGetBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.JPAccountControllerLayer | JPAccountControllerLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.LawKrBox | LawKrBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.LetterBox | LetterBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.LvFundBuyBox | LvFundBuyBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.MaintenanceBox | MaintenanceBox | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.MultipleChoiceBox | MultipleChoiceBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.MultShopBoxLayer | MultShopBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.NewCharController | NewCharController | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.NewTipsBox | NewTipsBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.NicknameBox | NicknameBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.PopBoxLayer | PopBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.PopRewardBoxLayer | PopRewardBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.PopTalkBoxLayer | PopTalkBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.PuppetNewRecordBox | PuppetNewRecordBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.RealPvpBoxLayer | RealPvpBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.RepeatBattleBox | RepeatBattleBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.researchLvupBox | researchLvupBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.researchUnlockBox | researchUnlockBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.RuleBoxLayer | RuleBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.SelectItem.OptionalDress | OptionalDress | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SelectItem.OptionalItem | OptionalItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.ShareBoxLayer | ShareBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.ShopBoxLayer | ShopBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.ShowRewardBox | ShowRewardBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.SkillInfoLayer | SkillInfoLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.SkinPreview.SkinPreviewItem | SkinPreviewItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SkinPreviewLayer | SkinPreviewLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.SortScreen.ScreenDownItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.ScreenDownItem2 | ScreenDownItem2 | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.ScreenListCon | ScreenListCon | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.ScreenListLayer |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.UIDropDown | UIDropDown | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.UIDropDown2 | UIDropDown2 | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.UIDropDownItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.UIDropDownLayer |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.UISort | UISort | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen.UISortItem | UISortItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.SortScreen | SortScreen | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.SortScreenBoxLayer | SortScreenBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.SystemInfoBoardLayer | SystemInfoBoardLayer | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.TwoStageBox.TutoInfoBoxLayer | TutoInfoBoxLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.TutoInfoBoxLayerNew | TutoInfoBoxLayerNew | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.TwoStageBox.UnlockFunctionBox | UnlockFunctionBox | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Upgrade.FenJieItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Upgrade.UpDressItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Upgrade.UpHeroItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.UpgradeControllerLayer | UpgradeControllerLayer | 4 个预加载地址 | 已异步；预加载通过；两轮打开/返回通过 |
| ControllerLayer.UserInfo.BoardHeroItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.UserInfo.DesignListItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.UserInfo.HandItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.UserInfo.UIDorp | UIDorp | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.UserInfo.UIDropItem |  | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.VivoLawLayer | VivoLawLayer | 4 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| ControllerLayer.Weekly.WeeklyDayItem | WeeklyDayItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.Weekly.WeeklyQuestItem | WeeklyQuestItem | 父页面 / 共享组件 | 使用父页面对象或已加载模板；不重复加载 |
| ControllerLayer.WeeklyTaskControllerLayer | WeeklyTaskControllerLayer | 2 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| RetimeEngine.StoryScene | StoryScene | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.BattleScene.BattleSceneView.AITuto | AITuto | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.BattleScene.BattleSceneView.NewEnemyWarning | NewEnemyWarning | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.BattleScene.test.TestCharSelectLayer | TestCharSelectLayer | 1 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.BattleScene | BattleScene | 38 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.DontDestroy | DontDestroy | 20 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.LoginScene | LoginScene | 21 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.MainScene | MainScene | 28 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |
| Scenes.PVPTestScene | PVPTestScene | 35 个预加载地址 | 已异步；预加载通过；交互见测试矩阵 |

## 独立界面声明

每个模块的 preload 函数列出资源。地址目录为 Assets/LuaFramework/Resources/AsyncUICatalog.json；编辑器请求表为 Assets/LuaFramework/Editor/UIResourceRequests.json。

LuaFramework Controller/PromptCtrl 和 Common.createPanel 是框架示例入口，hotupdate 的游戏页面不使用它们；本轮运行覆盖不包含协议演示。
