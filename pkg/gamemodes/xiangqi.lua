local function game()
end

local logic = function()
  local xiangqi = GameLogic:subclass("XiangqiLogic")

  function xiangqi:run()
    local room = self.room
    room.timeout = 120
    self.room.game_started = true
    room:doBroadcastNotify("StartGame", "")
  end

  return xiangqi
end

local mode = fk.CreateGameMode {
  name = "xiangqi",
  minPlayer = 2,
  maxPlayer = 2,
  logic = logic,
}

mode:setRoomPage {
  url = "packages/chess-games/Fk/Pages/Chess/Xiangqi.qml",
}

Fk:loadTranslationTable {
  ["xiangqi"] = "象棋",
  [":xiangqi"] = "就是象棋",
}

return mode
