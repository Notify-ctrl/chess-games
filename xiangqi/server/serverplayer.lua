local Player = require 'packages.chess-games.xiangqi.core.player'

---@class Xiangqi.ServerPlayer : Xiangqi.Player, ServerPlayerMixin
local ServerPlayer = Player:subclass("Xiangqi.ServerPlayer")
ServerPlayer:include(Fk.Base.ServerPlayerMixin)

function ServerPlayer:initialize(_self)
  Player.initialize(self)
  self:initializeServerPlayerMixin(_self)
end

return ServerPlayer
