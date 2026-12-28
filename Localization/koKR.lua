local _, addon = ...
local L = addon.Localization.NewLocale("koKR")
if not L then return end

KrowiEVU.PluginsApi:LoadPluginLocalization(L)

-- [[ Everything after this line is automatically generated from CurseForge and is not meant for manual edit - SOURCETOKEN - AUTOGENTOKEN ]] --

L["Are you sure you want to hide the options button?"] = [=[옵션 버튼을 정말 숨기시겠습니까?
다시 표시하려면 /kevu를 입력하고 {section}에서 {option} 옵션을 켜세요.]=]
L["Arsenals"] = "무기고"
L["Both"] = "둘 다"
L["Bulk Purchase"] = "대량 구매"
L["Bulk purchase confirmation"] = "%d × %s을(를) 구매하시겠습니까?"
L["Buy"] = "구매"
L["Collected items"] = "수집한 아이템"
L["Columns"] = "열"
L["Columns first"] = "열 먼저"
L["Custom"] = "사용자 지정"
L["Custom color Desc"] = "표시 방식이 사용자 지정 색상일 때 수집한 아이템을 표시할 색상을 정합니다."
L["Default filters"] = "기본 필터"
L["Deselect All"] = "모두 선택 해제"
L["Direction"] = "방향"
L["Enable bulk purchase"] = "대량 구매 사용"
L["Enable bulk purchase Desc"] = "상인 아이템을 Shift+클릭하면 대량 구매 창이 열립니다."
L["Ensembles"] = "의상 세트"
L["Enter housing quantity"] = "하우징 장식 수량 입력 (1-999):"
L["Enter number of columns"] = "열 개수 입력 (2-99):"
L["Enter number of rows"] = "행 개수 입력 (1-99):"
L["Enter the maximum item level"] = "최대 아이템 레벨 입력 (0은 사용 안 함):"
L["Enter the minimum item level"] = "최소 아이템 레벨 입력 (0은 사용 안 함):"
L["Filters"] = "필터"
L["ForeverGamepadNotLoaded"] = "Extended Vendor UI는 WoW Forever의 게임패드 인터페이스와 함께 작동하지 않아 불러오지 않았습니다. 사용하려면 게임 설정의 게임패드 페이지에서 게임패드 인터페이스를 끄고 /reload를 입력하세요."
L["ForeverGamepadReload"] = "WoW Forever의 게임패드 인터페이스가 켜져 있으며, Extended Vendor UI는 이와 함께 작동하지 않습니다. /reload를 입력하면 블리자드의 상인 창을 사용할 수 있습니다."
L["Gear"] = "장비"
L["Gold total"] = "골드 합계"
L["Have"] = "보유"
L["Hide collected"] = "수집한 항목 숨기기"
L["Hide currencies you have none of"] = "보유하지 않은 화폐 숨기기"
L["Hide sub-optimal armor"] = "최적이 아닌 방어구 숨기기"
L["Housing"] = "하우징"
L["Housing Quantity"] = "하우징 장식 수량"
L["Icon Left click"] = "상인 창 옵션 열기"
L["Icon Right click"] = "옵션 열기"
L["Illusions"] = "환영 (실험적)"
L["Make Window Movable"] = "창 이동 가능"
L["Make Window Movable Desc"] = "상인 창의 배경을 끌어 원하는 위치로 옮길 수 있습니다. 블리자드의 다른 창은 여전히 원래 위치 옆에 열립니다."
L["Mark collected items"] = "수집한 아이템 표시"
L["Mark collected items Desc"] = "수집한 항목 숨기기 옵션을 적용한 뒤에도 상인 목록에 남아 있는 수집한 아이템을 표시합니다. Already Known을 불러온 동안에는 기본적으로 켜져 있습니다."
L["Mark color"] = "색상"
L["Mark look"] = "표시 방식"
L["Mark look Desc"] = "수집한 아이템을 표시하는 방식을 정합니다: 색상(녹색, 또는 Already Known을 불러온 동안에는 그 애드온의 색상과 회색 설정), 이미 배운 계승품처럼 회색, 또는 직접 고른 색상."
L["MarkLook_Color"] = "색상"
L["MarkLook_Custom"] = "사용자 지정 색상"
L["MarkLook_Gray"] = "회색"
L["Max"] = "최대"
L["Maximum item level"] = "최대 아이템 레벨"
L["Maximum purchase"] = "최대 구매 수량"
L["Minimum item level"] = "최소 아이템 레벨"
L["Minimum quality"] = "최소 품질"
L["Mounts"] = "탈것"
L["Movable"] = "이동 가능"
L["Moved by other addon"] = "{addon} 애드온이 상인 창을 옮깁니다. 창을 끌 수 있는지는 그 애드온의 설정에 따라 정해집니다."
L["Need"] = "필요"
L["Nothing to repair"] = "수리할 것이 없습니다"
L["Only show"] = "다음만 표시"
L["Only usable items"] = "사용 가능한 아이템만"
L["Options button"] = "옵션 버튼"
L["Other"] = "기타"
L["Partial stack"] = "부분 묶음"
L["Pets"] = "애완동물"
L["Plugin_CanIMogIt_Desc"] = [=[이 플러그인은 여러 필터를 적용할 때 상인 아이템 위에 겹쳐 표시되는 아이콘을 바로잡습니다.

옵션이 없습니다.]=]
L["Plugin_CanIMogIt_Name"] = "Can I Mog It"
L["Plugin_EllesmereUI_Desc"] = [=[이 플러그인은 상인 아이템에 EllesmereUI의 상인 스킨을 적용하고 아이템 레벨을 표시합니다.

옵션이 없습니다.]=]
L["Plugin_EllesmereUI_ListModeNotLoaded"] = [=[Extended Vendor UI는 EllesmereUI의 상인 목록 모드와 함께 작동하지 않아 불러오지 않았습니다.

Extended Vendor UI를 사용하려면 EllesmereUI의 상인 옵션에서 Show As List를 끄세요.]=]
L["Plugin_EllesmereUI_Name"] = "EllesmereUI"
L["Plugin_ElvUI_Desc"] = [=[아래의 모든 옵션은 ElvUI가 제어하며 정보 표시용입니다.

변경하려면 게임 메뉴 -> ElvUI -> 스킨으로 가서 원하는 옵션을 선택하세요. 무엇을 선택해야 하는지는 아래 각 옵션을 참고하세요.
]=]
L["Plugin_ElvUI_Name"] = "ElvUI"
L["Plugin_ElvUI_SkinMerchant"] = "상인 스킨"
L["Plugin_ElvUI_SkinMerchant_Desc"] = [=[ElvUI 스킨을 상인 창에 적용합니다.
-> Blizzard + Merchant Frame]=]
L["Plugin_ElvUI_SkinMiscFrames"] = "기타 프레임 스킨"
L["Plugin_ElvUI_SkinMiscFrames_Desc"] = [=[ElvUI 스킨을 필터 메뉴와 옵션 메뉴에 적용합니다.
-> Blizzard + Misc Frames]=]
L["Plugin_ElvUI_SkinTooltip"] = "툴팁 스킨"
L["Plugin_ElvUI_SkinTooltip_Desc"] = [=[ElvUI 스킨을 툴팁에 적용합니다.
-> Blizzard + Tooltip]=]
L["Plugin_GW2UI_Desc"] = [=[이 플러그인은 상인 아이템에 GW2 UI의 상인 스킨을 적용합니다.

옵션이 없습니다.]=]
L["Plugin_GW2UI_Name"] = "GW2 UI"
L["Plugin_Scrap_Desc"] = [=[이 플러그인은 클래식 클라이언트에서 Scrap의 버튼을 상인 창 안, 수리 버튼 옆에 둡니다.

옵션이 없습니다.]=]
L["Plugin_Scrap_Name"] = "Scrap"
L["Plugin_TransmogLootHelper_Desc"] = [=[이 플러그인은 페이지, 필터 또는 검색이 바뀔 때 상인 아이템 위에 겹쳐 표시되는 Transmog Loot Helper의 아이콘을 최신 상태로 유지합니다. Transmog Loot Helper 12.1.5-02 이상이 필요합니다.

옵션이 없습니다.]=]
L["Plugin_TransmogLootHelper_Name"] = "Transmog Loot Helper"
L["Recipes"] = "제조법"
L["Recipes my other characters know"] = "내 다른 캐릭터가 아는 제조법"
L["Remember Window Position"] = "창 위치 기억"
L["Remember Window Position Desc"] = "UI를 재시작하거나 접속을 종료한 뒤에도 모든 캐릭터에서 마지막으로 옮긴 위치에 상인 창을 엽니다. 이 옵션을 끄면 옮긴 창은 다음 UI 재시작까지만 그 자리에 있습니다. 끄는 즉시 창은 블리자드가 두는 위치로 돌아갑니다."
L["RememberFilter"] = "필터 기억"
L["RememberSearch"] = "검색 기억"
L["RememberSearchBetweenVendors"] = "다른 상인에게도 검색 기억"
L["Repair all items with guild money"] = "길드 자금으로 모든 아이템 수리"
L["Reset Position"] = "위치 초기화"
L["Reset Position Desc"] = "상인 창을 블리자드가 두는 위치로 되돌립니다."
L["Reset Position other addon"] = "{addon} 애드온은 이번 접속 중에 옮긴 창을 UI를 재시작할 때까지 그 자리에 둡니다."
L["Resize grip"] = "크기 조절"
L["Resize grip Desc"] = "끌어서 열과 행을 추가하거나 제거합니다."
L["Reverse order"] = "역순"
L["Rows"] = "행"
L["Rows first"] = "행 먼저"
L["Select All"] = "모두 선택"
L["Set custom"] = "직접 설정"
L["Show Hide option"] = "'{hide}' 옵션 표시"
L["Show Hide option Desc"] = "{optionsButton}의 드롭다운 메뉴에 '{hide}' 옵션을 표시합니다."
L["Show options button"] = "옵션 버튼 표시"
L["Show options button Desc"] = "상인 창의 옵션 버튼을 표시하거나 숨깁니다."
L["Show purchase confirmation"] = "구매 확인 표시"
L["Show purchase confirmation Desc"] = "한 묶음보다 많이 구매할 때 확인 창을 표시합니다."
L["Sort by"] = "정렬 기준"
L["Sort_GoldPrice"] = "골드 가격"
L["Sort_Quality"] = "품질"
L["Sort_TokenPrice"] = "화폐 가격"
L["Sort_Vendor"] = "상인 순서"
L["Stack"] = "묶음"
L["Stack purchase"] = "묶음 구매"
L["Stack size"] = "묶음 크기"
L["Token Banner"] = "화폐 표시줄"
L["Token Format"] = "화폐 표시 형식"
L["Toys"] = "장난감"
L["Vendor has"] = "상인 보유량"
L["Window"] = "창"
L["You can afford"] = "구매 가능 수량"
L["You can fit"] = "가방에 들어가는 수량"
L["Buttons"] = "버튼"
L["Columns Desc"] = "상인 창에 아이템을 몇 열로 표시할지 정합니다."
L["Currency Abbreviate Desc"] = "큰 화폐 수량을 천 또는 백만 단위로 줄입니다."
L["Direction Desc"] = "상인의 아이템을 격자에 행 단위로 채울지 열 단위로 채울지 정합니다."
L["Filter and search"] = "필터 및 검색"
L["Gold total Desc"] = "보유한 골드 옆에 목록의 모든 아이템 가격을 합쳐 표시합니다. 이 옵션을 끄면 보유한 골드만 표시됩니다."
L["Grid"] = "격자"
L["Hide currencies you have none of Desc"] = "하나도 없는 화폐를 표시하지 않습니다. 지불에 쓰이는 아이템은 항상 표시됩니다."
L["Housing Quantity Desc"] = "장식을 몇 개 보유해야 수집한 것으로 볼지 정합니다 (1~999)."
L["Money Abbreviate Desc"] = "큰 골드 금액을 천 또는 백만 단위로 줄입니다."
L["Money Colored Desc"] = "골드, 실버, 코퍼 금액에 색상을 입힙니다."
L["Money Gold Only Desc"] = "실버와 코퍼를 표시하지 않습니다."
L["Money Label Desc"] = "골드, 실버, 코퍼 금액 뒤에 무엇을 표시할지 정합니다: 없음, 글자 또는 동전 아이콘."
L["Open options"] = "옵션 열기"
L["RememberFilter Desc"] = "상인을 열 때마다 마지막으로 사용한 필터를 적용합니다. 이 옵션을 끄면 상인을 열 때 모든 아이템이 표시됩니다."
L["RememberSearch Desc"] = "같은 상인을 다시 열 때 검색어를 유지합니다."
L["RememberSearchBetweenVendors Desc"] = "다른 모든 상인에게도 검색어를 유지합니다."
L["Rows Desc"] = "상인 창에 아이템을 몇 행으로 표시할지 정합니다."
L["Section Bulk"] = "한 번에 여러 묶음을 구매합니다."
L["Section Buttons"] = "상인 창의 톱니바퀴와 미니맵의 아이콘입니다."
L["Section Collected"] = "상인 목록에서 이미 가지고 있는 것을 표시합니다."
L["Section Credits"] = "이 애드온을 만드는 데 도움을 준 분들입니다."
L["Section Filter"] = "상인 창이 기억하는 것과 장식을 수집한 것으로 보는 기준입니다."
L["Section Grid"] = "상인 창에 아이템을 몇 개, 어떤 순서로 표시할지 정합니다."
L["Section Plugins"] = "Extended Vendor UI가 다른 애드온과 함께 작동하는 방식입니다."
L["Section Profiles"] = "여러 설정과 필터 모음을 저장하고 바꿔 가며 사용합니다."
L["Section Tokens"] = "골드와 상인이 요구하는 화폐를 보여 주는 하단 표시줄입니다."
L["Section Window"] = "상인 창을 옮기고 그 자리에 유지합니다."
L["Settings page text"] = "옵션과 각 옵션의 설명은 애드온 자체 창에 있습니다."
L["Settings page ways"] = "/kevu를 입력하거나 미니맵 아이콘을 오른쪽 클릭해도 열립니다."
L["Thousands Separator Desc"] = "골드와 화폐 수량에서 천 단위를 무엇으로 구분할지 정합니다."
L["Token Format Desc"] = "표시줄에 화폐마다 무엇을 표시할지 정합니다: 목록의 아이템 가격 합계, 보유량 또는 둘 다."
L["Vendor window"] = "상인 창"