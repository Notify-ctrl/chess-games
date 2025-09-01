---@class Xiangqi.RoomBase : Base.RoomBase
---@field public board integer[][]
local RoomBase = Fk.Base.RoomBase:subclass("Xiangqi.RoomBase")

local Xq = require "packages.chess-games.xiangqi"

function RoomBase:initialize()
  Fk.Base.RoomBase.initialize(self)

  self.board = Xq:createBoard()
end

function RoomBase:toJsonObject()
  local o = Fk.Base.RoomBase.toJsonObject(self)
  o.board = self.board
  return o
end

function RoomBase:loadJsonObject(o)
  Fk.Base.RoomBase.loadJsonObject(self, o)
  self.board = o.board
  Xq:updatePieceXY(o.board)
end

return RoomBase
