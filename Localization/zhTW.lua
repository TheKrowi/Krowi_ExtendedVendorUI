local _, addon = ...
local L = addon.Localization.NewLocale("zhTW")
if not L then return end

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge and is not meant for manual edit - SOURCETOKEN - AUTOGENTOKEN ]] --

L["Are you sure you want to hide the options button?"] = [=[確定要隱藏選項按鈕嗎？
要重新顯示，請輸入 /kevu，然後在「{section}」中啟用「{option}」。]=]
L["Arsenals"] = "武器庫"
L["Both"] = "兩者"
L["Bulk Purchase"] = "大量購買"
L["Bulk purchase confirmation"] = "購買 %d × %s？"
L["Buy"] = "購買"
L["Collected items"] = "已收集的物品"
L["Columns"] = "欄數"
L["Columns first"] = "先排直欄"
L["Custom"] = "自訂"
L["Custom color Desc"] = "設定外觀為自訂顏色時，已收集物品的標記顏色。"
L["Default filters"] = "預設過濾器"
L["Deselect All"] = "取消全選"
L["Direction"] = "方向"
L["Enable bulk purchase"] = "啟用大量購買"
L["Enable bulk purchase Desc"] = "按住 Shift 點擊商人的物品，即可開啟大量購買視窗。"
L["Ensembles"] = "套裝"
L["Enter housing quantity"] = "輸入住宅裝飾數量 (1-999)："
L["Enter number of columns"] = "輸入欄數 (2-99)："
L["Enter number of rows"] = "輸入列數 (1-99)："
L["Enter the maximum item level"] = "輸入最高物品等級 (0 為關閉)："
L["Enter the minimum item level"] = "輸入最低物品等級 (0 為關閉)："
L["Filters"] = "過濾器"
L["ForeverGamepadNotLoaded"] = "Extended Vendor UI 無法與 WoW Forever 的手把介面一起使用，因此沒有載入。若要使用，請在遊戲選項的手把頁面關閉手把介面，然後輸入 /reload。"
L["ForeverGamepadReload"] = "WoW Forever 的手把介面已開啟，Extended Vendor UI 無法與它一起使用。輸入 /reload 即可使用暴雪的商人視窗。"
L["Gear"] = "裝備"
L["Gold total"] = "金幣總計"
L["Have"] = "擁有"
L["Hide collected"] = "隱藏已收集"
L["Hide currencies you have none of"] = "隱藏未擁有的貨幣"
L["Hide sub-optimal armor"] = "隱藏非最佳護甲"
L["Housing"] = "住宅"
L["Housing Quantity"] = "住宅裝飾數量"
L["Icon Left click"] = "開啟商人視窗選項"
L["Icon Right click"] = "開啟選項"
L["Illusions"] = "幻象（實驗性）"
L["Make Window Movable"] = "可移動視窗"
L["Make Window Movable Desc"] = "讓你按住商人視窗的背景，把它拖到你想要的位置。暴雪的其他視窗仍會在它原本的位置旁開啟。"
L["Mark collected items"] = "標記已收集的物品"
L["Mark collected items Desc"] = "標記「隱藏已收集」選項留在商人清單中的已收集物品。載入 Already Known 時預設開啟。"
L["Mark color"] = "顏色"
L["Mark look"] = "外觀"
L["Mark look Desc"] = "設定已收集物品的標記方式：彩色（綠色，或在載入 Already Known 時使用它的顏色和灰色設定）、像已知的傳家寶一樣顯示為灰色，或使用你選擇的顏色。"
L["MarkLook_Color"] = "彩色"
L["MarkLook_Custom"] = "自訂顏色"
L["MarkLook_Gray"] = "灰色"
L["Max"] = "最大"
L["Maximum item level"] = "最高物品等級"
L["Maximum purchase"] = "最大購買數量"
L["Minimum item level"] = "最低物品等級"
L["Minimum quality"] = "最低品質"
L["Mounts"] = "坐騎"
L["Movable"] = "可移動"
L["Moved by other addon"] = "{addon} 會移動商人視窗。能否拖曳由它自己的設定決定。"
L["Need"] = "需要"
L["Nothing to repair"] = "沒有需要修理的物品"
L["Only show"] = "只顯示"
L["Only usable items"] = "只顯示可用的物品"
L["Options button"] = "選項按鈕"
L["Other"] = "其他"
L["Partial stack"] = "不足一疊"
L["Pets"] = "寵物"
L["Plugin_CanIMogIt_Desc"] = [=[此插件修正套用不同過濾器時，商人物品上的疊加圖示。

沒有選項。]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Plugin_EllesmereUI_Desc"] = [=[此插件為商人物品套用 EllesmereUI 的商人外觀並顯示物品等級。

沒有選項。]=]
L["Plugin_EllesmereUI_ListModeNotLoaded"] = [=[Extended Vendor UI 無法與 EllesmereUI 的商人清單模式一起使用，因此沒有載入。

若要使用 Extended Vendor UI，請在 EllesmereUI 的商人選項中關閉 Show As List。]=]
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"
L["Plugin_ElvUI_Desc"] = [=[下列所有選項均由 ElvUI 控制，僅供參考。

若要變更，請前往遊戲選單 -> ElvUI -> 外觀，並勾選想要的選項。需要勾選哪些項目，請參閱下方各選項。
]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "美化商人視窗"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[將 ElvUI 外觀套用於商人視窗。
-> Blizzard + Merchant Frame]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "美化雜項框架"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[將 ElvUI 外觀套用於過濾器選單和選項選單。
-> Blizzard + Misc Frames]=]
L["Plugin_ElvUI_SkinTooltip"] = "美化滑鼠提示"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[將 ElvUI 外觀套用於滑鼠提示。
-> Blizzard + Tooltip]=]
L["Plugin_GW2UI_Desc"] = [=[此插件為商人物品套用 GW2 UI 的商人外觀。

沒有選項。]=]
L["Plugin_GW2UI_Name"] = "GW2 UI"
L["Plugin_Scrap_Desc"] = [=[在經典版用戶端中，此插件讓 Scrap 的按鈕留在商人視窗內，位於修理按鈕旁。

沒有選項。]=]
L["Plugin_Scrap_Name"] = "Scrap"
L["Plugin_TransmogLootHelper_Desc"] = [=[此插件在頁面、過濾器或搜尋變更時，更新 Transmog Loot Helper 在商人物品上的疊加圖示。需要 Transmog Loot Helper 12.1.5-02 或更新版本。

沒有選項。]=]
L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"
L["Recipes"] = "配方"
L["Recipes my other characters know"] = "我的其他角色已學會的配方"
L["Remember Window Position"] = "記住視窗位置"
L["Remember Window Position Desc"] = "在你上次移動到的位置開啟商人視窗，重新載入或登出後也一樣，適用於你的所有角色。未啟用時，移動過的視窗只會停留到下次重新載入。關閉此選項會把視窗放回暴雪放置的位置。"
L["RememberFilter"] = "記住過濾器"
L["RememberSearch"] = "記住搜尋"
L["RememberSearchBetweenVendors"] = "在不同商人之間記住搜尋"
L["Repair all items with guild money"] = "使用公會資金修理所有物品"
L["Reset Position"] = "重設位置"
L["Reset Position Desc"] = "將商人視窗放回暴雪放置的位置。"
L["Reset Position other addon"] = "{addon} 會讓本次連線中移動過的視窗留在原處，直到你重新載入。"
L["Resize grip"] = "調整大小"
L["Resize grip Desc"] = "拖曳以增加或減少欄和列。"
L["Reverse order"] = "反轉順序"
L["Rows"] = "列數"
L["Rows first"] = "先排橫列"
L["Select All"] = "全選"
L["Set custom"] = "設定自訂值"
L["Show Hide option"] = "顯示「{hide}」選項"
L["Show Hide option Desc"] = "在{optionsButton}的下拉選單中顯示「{hide}」選項。"
L["Show options button"] = "顯示選項按鈕"
L["Show options button Desc"] = "顯示/隱藏商人視窗中的選項按鈕。"
L["Show purchase confirmation"] = "顯示購買確認"
L["Show purchase confirmation Desc"] = "購買超過一疊時顯示確認對話框。"
L["Sort by"] = "排序依據"
L["Sort_GoldPrice"] = "金幣價格"
L["Sort_Quality"] = "品質"
L["Sort_TokenPrice"] = "貨幣價格"
L["Sort_Vendor"] = "商人順序"
L["Stack"] = "一疊"
L["Stack purchase"] = "整疊購買"
L["Stack size"] = "每疊數量"
L["Token Banner"] = "貨幣列"
L["Token Format"] = "貨幣顯示格式"
L["Toys"] = "玩具"
L["Vendor has"] = "商人庫存"
L["Window"] = "視窗"
L["You can afford"] = "你買得起"
L["You can fit"] = "背包可容納"
L["Buttons"] = "按鈕"
L["Columns Desc"] = "設定商人視窗顯示幾欄物品。"
L["Currency Abbreviate Desc"] = "將較大的貨幣數量縮寫為千或百萬。"
L["Direction Desc"] = "設定商人的物品是逐列還是逐欄填滿網格。"
L["Filter and search"] = "過濾與搜尋"
L["Gold total Desc"] = "在你擁有的金幣旁顯示清單中所有物品的總價。未啟用時，只顯示你自己的金幣。"
L["Grid"] = "網格"
L["Hide currencies you have none of Desc"] = "不顯示你完全沒有的貨幣。用來付款的物品一律顯示。"
L["Housing Quantity Desc"] = "設定一種裝飾需要擁有多少個才算已收集（1 到 999）。"
L["Money Abbreviate Desc"] = "將較大的金幣數量縮寫為千或百萬。"
L["Money Colored Desc"] = "為金幣、銀幣和銅幣的數量加上顏色。"
L["Money Gold Only Desc"] = "不顯示銀幣和銅幣。"
L["Money Label Desc"] = "設定金幣、銀幣和銅幣數量後方顯示的內容：無、文字或硬幣圖示。"
L["Open options"] = "開啟選項"
L["RememberFilter Desc"] = "開啟每個商人時使用你上次的過濾器。未啟用時，開啟商人會顯示所有物品。"
L["RememberSearch Desc"] = "再次開啟同一個商人時保留你的搜尋文字。"
L["RememberSearchBetweenVendors Desc"] = "在其他所有商人處也保留你的搜尋文字。"
L["Rows Desc"] = "設定商人視窗顯示幾列物品。"
L["Section Bulk"] = "一次購買超過一疊。"
L["Section Buttons"] = "商人視窗中的齒輪和小地圖旁的圖示。"
L["Section Collected"] = "在商人清單中標記你已擁有的物品。"
L["Section Credits"] = "協助製作此插件的人。"
L["Section Filter"] = "商人視窗會記住什麼，以及裝飾何時算已收集。"
L["Section Grid"] = "商人視窗顯示多少物品，以及以什麼順序顯示。"
L["Section Plugins"] = "Extended Vendor UI 如何與你的其他插件搭配。"
L["Section Profiles"] = "保存多組設定和過濾器，並在它們之間切換。"
L["Section Tokens"] = "底部顯示金幣和商人所需貨幣的資訊列。"
L["Section Window"] = "移動商人視窗並讓它留在原位。"
L["Settings page text"] = "所有選項及其說明都在插件自己的視窗中。"
L["Settings page ways"] = "也可以輸入 /kevu 或右鍵點擊小地圖圖示開啟。"
L["Thousands Separator Desc"] = "設定金幣和貨幣數量中千位的分隔符。"
L["Token Format Desc"] = "設定貨幣列對每種貨幣顯示的內容：清單中物品的總價、你擁有的數量，或兩者都顯示。"
L["Vendor window"] = "商人視窗"