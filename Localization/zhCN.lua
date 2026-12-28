local _, addon = ...
local L = addon.Localization.NewLocale("zhCN")
if not L then return end

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ 此行之后的所有内容均由 CurseForge 自动生成，请勿手动编辑 - SOURCETOKEN - AUTOGENTOKEN ]] --

-- [[ Exported at 2026-12-04 08-10-13 ]] --
L["Are you sure you want to hide the options button?"] = [=[是否隐藏设置按钮？
要重新显示它，请输入 /kevu，然后在“{section}”中启用“{option}”。]=]
L["Arsenals"] = "军械库"
L["Both"] = "全显示"
L["Bulk Purchase"] = "批量购买"
L["Bulk purchase confirmation"] = "购买 %d × %s？"
L["Buy"] = "购买"
L["Collected items"] = "已收集物品"
L["Columns"] = "列数"
L["Columns first"] = "优先按列排列"
L["Custom"] = "自定义"
L["Custom color Desc"] = "设置外观为自定义颜色时已收集物品的标记颜色。"
L["Default filters"] = "默认筛选器"
L["Deselect All"] = "取消全选"
L["Direction"] = "排列方向"
L["Enable bulk purchase"] = "启用批量购买"
L["Enable bulk purchase Desc"] = "Shift+点击商人物品以打开批量购买窗口。"
L["Ensembles"] = "套装"
L["Enter housing quantity"] = "输入住宅装饰数量 (1-999):"
L["Enter number of columns"] = "输入列数 (2-99):"
L["Enter number of rows"] = "输入行数 (1-99):"
L["Enter the maximum item level"] = "输入最高物品等级（0为关闭）:"
L["Enter the minimum item level"] = "输入最低物品等级（0为关闭）:"
L["Filters"] = "筛选器"
L["ForeverGamepadNotLoaded"] = "Extended Vendor UI 无法与 WoW Forever 的手柄界面同时使用，因此未加载。如需使用，请在游戏选项的手柄页面关闭手柄界面，然后输入 /reload。"
L["ForeverGamepadReload"] = "WoW Forever 的手柄界面已开启，Extended Vendor UI 无法与其同时使用。输入 /reload 以使用暴雪的商人窗口。"
L["Gear"] = "装备"
L["Gold total"] = "金币总计"
L["Have"] = "已拥有"
L["Hide collected"] = "隐藏已收集物品"
L["Hide currencies you have none of"] = "隐藏未拥有的货币"
L["Hide sub-optimal armor"] = "隐藏非最佳护甲类型"
L["Housing"] = "住宅装饰"
L["Housing Quantity"] = "住宅装饰数量"
L["Icon Left click"] = "打开商人窗口选项"
L["Icon Right click"] = "打开设置选项"
L["Illusions"] = "幻象（实验性）"
L["Make Window Movable"] = "可移动窗口"
L["Make Window Movable Desc"] = "允许拖动商人窗口的背景，将其放到你想要的位置。暴雪的其他窗口仍会在其原位置旁边打开。"
L["Mark collected items"] = "标记已收集物品"
L["Mark collected items Desc"] = "标记“隐藏已收集物品”选项保留在商人列表中的已收集物品。加载 Already Known 时默认开启。"
L["Mark color"] = "颜色"
L["Mark look"] = "外观"
L["Mark look Desc"] = "设置已收集物品的标记方式：彩色（绿色，或在加载 Already Known 时使用其颜色和灰色设置）、像已拥有的传家宝一样显示为灰色，或使用你选择的颜色。"
L["MarkLook_Color"] = "彩色"
L["MarkLook_Custom"] = "自定义颜色"
L["MarkLook_Gray"] = "灰色"
L["Max"] = "最大"
L["Maximum item level"] = "最高物品等级"
L["Maximum purchase"] = "最大购买数量"
L["Minimum item level"] = "最低物品等级"
L["Minimum quality"] = "最低品质"
L["Mounts"] = "坐骑"
L["Movable"] = "移动"
L["Moved by other addon"] = "{addon}正在移动商人窗口。能否拖动由它自己的设置决定。"
L["Need"] = "需要"
L["Only show"] = "仅显示"
L["Only usable items"] = "仅显示可用物品"
L["Options button"] = "设置按钮"
L["Other"] = "其他"
L["Partial stack"] = "不满一组"
L["Pets"] = "宠物"
L["Plugin_CanIMogIt_Desc"] = [=[此插件修复了应用不同筛选条件时，物品图标叠加显示问题。

此插件无设置项。]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Plugin_EllesmereUI_Desc"] = [=[此插件为商人物品应用 EllesmereUI 的商人皮肤并显示物品等级。

此插件无设置项。]=]
L["Plugin_EllesmereUI_ListModeNotLoaded"] = [=[Extended Vendor UI 无法与 EllesmereUI 的商人列表模式同时使用，因此未加载。

如需使用 Extended Vendor UI，请在 EllesmereUI 的商人选项中关闭 Show As List（列表显示）。]=]
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"
L["Plugin_ElvUI_Desc"] = [=[以下各项设置均由 ElvUI 控制，仅作信息展示。

如需修改这些设置，请前往游戏菜单 -> ElvUI -> 皮肤，并勾选所需选项。可参考下方各选项说明确认需勾选的内容。]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "商人界面皮肤"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[为商人窗口应用 ElvUI 皮肤。
-> 暴雪界面 + 商人窗口]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "杂项窗口皮肤"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[为筛选菜单和设置菜单应用 ElvUI 皮肤。
-> 暴雪界面 + 杂项窗口]=]
L["Plugin_ElvUI_SkinTooltip"] = "提示框皮肤"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[为提示框应用 ElvUI 皮肤。
-> 暴雪界面 + 提示框]=]
L["Plugin_GW2UI_Desc"] = [=[此插件为商人物品应用 GW2 UI 的商人皮肤。

此插件无设置项。]=]
L["Plugin_GW2UI_Name"] = "GW2 UI"
L["Plugin_TransmogLootHelper_Desc"] = [=[此插件在翻页、更改筛选或搜索时，更新 Transmog Loot Helper 在商人物品上的图标叠加。需要 Transmog Loot Helper 12.1.5-02 或更高版本。

此插件无设置项。]=]
L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"
L["Recipes"] = "配方"
L["Recipes my other characters know"] = "我的其他角色已学会的配方"
L["Remember Window Position"] = "记住窗口位置"
L["Remember Window Position Desc"] = "在你上次移动到的位置打开商人窗口，重载界面或登出后也一样，适用于你的所有角色。未启用时，移动过的窗口只会保留到下次重载界面。关闭此选项会将窗口放回暴雪的默认位置。"
L["RememberFilter"] = "记住筛选条件"
L["RememberSearch"] = "记住搜索内容"
L["RememberSearchBetweenVendors"] = "在不同商人之间记住搜索内容"
L["Reset Position"] = "重置位置"
L["Reset Position Desc"] = "将商人窗口放回暴雪的默认位置。"
L["Reset Position other addon"] = "{addon}会将本次会话中移动过的窗口保持在原处，直到重载界面。"
L["Resize grip"] = "调整大小"
L["Resize grip Desc"] = "拖动以增加或减少列和行。"
L["Rows"] = "行数"
L["Rows first"] = "优先按行排列"
L["Select All"] = "全选"
L["Set custom"] = "自定义设置"
L["Show Hide option"] = "菜单添加'{hide}'选项"
L["Show Hide option Desc"] = "在[{optionsButton}]菜单中添加[{hide}]选项。"
L["Show options button"] = "显示设置按钮"
L["Show options button Desc"] = "显示/隐藏商人窗口中的设置按钮。"
L["Show purchase confirmation"] = "显示购买确认"
L["Show purchase confirmation Desc"] = "购买超过一组时显示确认对话框。"
L["Stack"] = "一组"
L["Stack purchase"] = "按组购买"
L["Stack size"] = "每组数量"
L["Token Banner"] = "代币窗口"
L["Token Format"] = "代币格式"
L["Toys"] = "玩具"
L["Vendor has"] = "商人库存"
L["Window"] = "窗口"
L["You can afford"] = "可负担"
L["You can fit"] = "背包可容纳"
L["Buttons"] = "按钮"
L["Columns Desc"] = "设置商人窗口显示多少列物品。"
L["Currency Abbreviate Desc"] = "将较大的货币数量缩写为千（k）或百万（m）。"
L["Direction Desc"] = "设置商人的物品按行还是按列填充网格。"
L["Filter and search"] = "筛选与搜索"
L["Gold total Desc"] = "在你拥有的金币旁显示列表中所有物品的总价。未启用时，只显示你自己的金币。"
L["Grid"] = "网格"
L["Hide currencies you have none of Desc"] = "不显示你没有的货币。用于支付的物品始终显示。"
L["Housing Quantity Desc"] = "设置一件装饰需要拥有多少个才算已收集（1 到 999）。"
L["Money Abbreviate Desc"] = "将较大的金币数量缩写为千（k）或百万（m）。"
L["Money Colored Desc"] = "为金币、银币和铜币的数量着色。"
L["Money Gold Only Desc"] = "不显示银币和铜币。"
L["Money Label Desc"] = "设置金币、银币和铜币数量后面显示的内容：无、字母或硬币图标。"
L["Open options"] = "打开设置"
L["RememberFilter Desc"] = "打开每个商人时使用你上次的筛选条件。未启用时，打开商人会显示所有物品。"
L["RememberSearch Desc"] = "再次打开同一个商人时保留你的搜索内容。"
L["RememberSearchBetweenVendors Desc"] = "在其他所有商人处也保留你的搜索内容。"
L["Rows Desc"] = "设置商人窗口显示多少行物品。"
L["Section Bulk"] = "一次购买多组物品。"
L["Section Buttons"] = "商人窗口中的齿轮和小地图旁的图标。"
L["Section Collected"] = "在商人列表中标记你已拥有的物品。"
L["Section Credits"] = "帮助制作此插件的人。"
L["Section Filter"] = "商人窗口会记住什么，以及装饰何时算已收集。"
L["Section Grid"] = "商人窗口显示多少物品，以及按什么顺序显示。"
L["Section Plugins"] = "Extended Vendor UI 如何与你的其他插件配合。"
L["Section Profiles"] = "保存多套设置和筛选条件，并在它们之间切换。"
L["Section Tokens"] = "底部显示商人所需金币和货币的栏。"
L["Section Window"] = "移动商人窗口并让它保持在原位。"
L["Settings page text"] = "所有设置及其说明都在插件自己的窗口中。"
L["Settings page ways"] = "也可以输入 /kevu 或右键点击小地图图标打开。"
L["Thousands Separator Desc"] = "设置金币和货币数量中千位的分隔符。"
L["Token Format Desc"] = "设置该栏对每种货币显示的内容：列表中物品的总价、你拥有的数量，或两者都显示。"
L["Vendor window"] = "商人窗口"
L["Nothing to repair"] = "没有需要修理的物品"
L["Plugin_Scrap_Desc"] = [=[在经典版客户端中，此插件让 Scrap 的按钮留在商人窗口内，位于修理按钮旁。

此插件无设置项。]=]
L["Plugin_Scrap_Name"] = "Scrap"
L["Repair all items with guild money"] = "使用公会资金修理所有物品"
L["Reverse order"] = "反向排序"
L["Sort by"] = "排序方式"
L["Sort_GoldPrice"] = "金币价格"
L["Sort_Quality"] = "品质"
L["Sort_TokenPrice"] = "货币价格"
L["Sort_Vendor"] = "商人默认顺序"