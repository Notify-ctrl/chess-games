local Player = require 'packages.chess-games.xiangqi.core.player'

---@class Xiangqi.ServerPlayer : Xiangqi.Player, ServerPlayerMixin
---@field public ai Xiangqi.AI
local ServerPlayer = Player:subclass("Xiangqi.ServerPlayer")
ServerPlayer:include(Fk.Base.ServerPlayerMixin)

local AI = require "packages.chess-games.xiangqi.server.ai"

function ServerPlayer:initialize(_self)
  Player.initialize(self)
  self:initializeServerPlayerMixin(_self)

  self.ai = AI:new(self)
end

function ServerPlayer:toJsonObject()
  local o = Player.toJsonObject(self)
  local sp = self._splayer
  o.setup_data = {
    self.id,
    sp:getScreenName(),
    sp:getAvatar(),
    false,
    sp:getTotalGameTime(),
  }
  return o
end

return ServerPlayer
