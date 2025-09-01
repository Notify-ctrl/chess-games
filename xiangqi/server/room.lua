local RoomBase = require 'packages.chess-games.xiangqi.core.roombase'

---@class Xiangqi.Room : Xiangqi.RoomBase, RoomMixin
local Room = RoomBase:subclass("Xiangqi.Room")

Room:include(Fk.Base.RoomMixin)

local GameLogic = require "packages.chess-games.xiangqi.server.gamelogic"

function Room:initialize(_room)
  RoomBase.initialize(self)
  self:initRoomMixin(_room)

  self.logic_klass = GameLogic
end

function Room:toJsonObject(player)
  local o = RoomBase.toJsonObject(self)
  if player then
    o.you = player.id
  end
  return o
end

return Room

