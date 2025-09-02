---@class Xiangqi.GameLogic : Base.GameLogic
---@field public room Xiangqi.Room
local GameLogic = Fk.Base.GameLogic:subclass("Xiangqi.GameLogic")

function GameLogic:run()
  self:adjustSeats()
  self:initBoard()
  self:action()
end

---@param board integer[][]?
function GameLogic:initBoard(board)
  local room = self.room
  if board then
    room.board = board
  end

  room:syncBoard()
end

function GameLogic:action()
  local room = self.room
  local player = room.players[1]
  local color = "red"
  while true do
    -- 只做了“困毙”判定 将死也适用这个判定
    local req = Request:new(player, "Xiangqi.PlayChess")
    req:setData(player, color)
    req.timeout = 10000
    local result = req:getResult(player)
    color = color == "red" and "black" or "red"
    room:movePieceTo(result.pieceId, result.fromX, result.fromY, result.x, result.y)
  end
end

return GameLogic
