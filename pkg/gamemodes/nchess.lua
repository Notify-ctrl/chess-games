local desc = [[
# 国际象棋

]]

local mode = fk.CreateGameMode {
  name = "nchess",
  minPlayer = 2,
  maxPlayer = 2,
}
mode.game_name = "nchess"

Fk:loadTranslationTable {
  ["nchess"] = "国际象棋",
  [":nchess"] = desc,
}

return mode
