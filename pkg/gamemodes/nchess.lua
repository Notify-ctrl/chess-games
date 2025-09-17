local desc = [[
# 国际象棋

]]

local mode = fk.CreateGameMode {
  name = "nchess",
  minPlayer = 2,
  maxPlayer = 2,

  surrender_func = function (self, playedTime)
    return {{ text = "投子认负（十回合后可用）" , passed = Fk:currentRoom():getBanner("RoundCount") > 10}}
  end,
  winner_getter = function(self, victim)
    if not victim.surrendered then
      return ""
    end

    return victim.next.role .. "+s"
  end,
}
mode.game_name = "nchess"

Fk:loadTranslationTable {
  ["nchess"] = "国际象棋",
  [":nchess"] = desc,
}

return mode
