local RoomBase = require 'packages.chess-games.xiangqi.core.roombase'

---@class Xiangqi.Client: Xiangqi.RoomBase, ClientMixin
local Client = RoomBase:subclass("Xiangqi.Client")

Client:include(Fk.Base.ClientMixin)

function Client:initialize(_client)
  RoomBase.initialize(self)
  self:initClientMixin(_client)
end

function Client:toJsonObject()
  local o = RoomBase.toJsonObject(self)
  o.you = Self.id
  return o
end

return Client
