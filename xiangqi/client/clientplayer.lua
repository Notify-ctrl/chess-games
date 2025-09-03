local Player = require 'packages.chess-games.xiangqi.core.player'

---@class Xiangqi.ClientPlayer : Xiangqi.Player
local ClientPlayer = Player:subclass("Xiangqi.ClientPlayer")

function ClientPlayer:initialize(cp)
  Player.initialize(self)
  self.id = cp:getId()
  self.player = cp
end

function ClientPlayer:toJsonObject()
  local o = Player.toJsonObject(self)
  local sp = self.player
  o.setup_data = {
    self.id,
    sp:getScreenName(),
    sp:getAvatar(),
    false,
    sp:getTotalGameTime(),
  }
  return o
end

function ClientPlayer:sendDataToUI()
  local c = ClientInstance --[[@as Xiangqi.Client]]
  c:notifyUI("PropertyUpdate", { self.id, "role", self.role })
end

return ClientPlayer
