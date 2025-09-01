--- 一颗象棋棋子
---@class Xiangqi.Piece : Object
---@field public id integer
---@field public xPos integer
---@field public yPos integer
local Piece = class("Xiangqi.Piece")

function Piece:initialize(id)
  self.id = id
  self.xPos = 0
  self.yPos = 0
end

function Piece:getColor()
  if self.id > 0 then
    return "red"
  else
    return "black"
  end
end

---@param board integer[][] 表示棋盘的二维数组，内有棋子id或者0
---@param x integer
---@param y integer
function Piece:canMoveTo(board, x, y)
  return false
end

return Piece
