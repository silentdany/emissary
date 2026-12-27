std = "lua51"
max_line_length = 130
self = false -- methods may ignore self
exclude_files = { ".release", "spec/data", "Emissary/Data/Factions" }

globals = {
  "Emissary", "EmissaryDB", "EmissaryCharDB",
  "SlashCmdList", "SLASH_EMISSARY1", "SLASH_EMISSARY2", "UISpecialFrames",
}

read_globals = {
  "geterrorhandler", "canaccessvalue", "hooksecurefunc",
  -- frames
  "CreateFrame", "UIParent", "Minimap", "GameTooltip", "WorldMapFrame", "GetCursorPosition", "PlaySound", "SOUNDKIT", "UiMapPoint",
  -- the character
  "GetLocale", "UnitLevel", "UnitClass", "UnitRace", "UnitFactionGroup", "GetPlayerFacing", "GetMoney", "InCombatLockdown",
  -- namespaces
  "C_Timer", "C_CVar", "C_Item", "C_Map", "C_Minimap", "C_QuestLog", "C_Reputation", "C_SpellBook", "C_SuperTrack", "C_Traits",
  "C_TradeSkillUI", "GetProfessions", "GetProfessionInfo", "GetQuestID", "UnitGUID", "UnitName",
}

files["Emissary/Locales"] = { max_line_length = false }
files["Emissary/UI"] = { max_line_length = 150 }

files["spec"] = {
  max_line_length = 160,
  std = "+busted",
  globals = { "print" },
}

files["tools"] = { max_line_length = 160 }

files["tests"] = {
  max_line_length = 160,
  globals = { "EmissaryProbeDB", "seterrorhandler" },
  read_globals = {
    "GetServerTime", "GetTime", "GetBuildInfo", "debugstack", "debugprofilestop", "IsInInstance", "IsInGroup", "UnitIsDead", "UnitIsDeadOrGhost",
    "C_GossipInfo", "C_MerchantFrame", "C_Spell", "GetNumTrainerServices", "GetTrainerServiceInfo", "GetTrainerServiceCost",
    "GetMerchantNumItems", "GetMerchantItemID", "GetMerchantItemCostInfo", "GetMerchantItemCostItem", "C_TooltipInfo",
  },
}
