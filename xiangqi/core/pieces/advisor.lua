local Piece = require "packages.chess-games.xiangqi.core.piece"

local Advisor = Piece:subclass("Xiangqi.Advisor")

---@param board integer[][]
---@param x integer
---@param y integer
function Advisor:canMoveTo(board, x, y)
  local dx = x - self.xPos
  local dy = y - self.yPos

  -- 必须斜走一步
  if math.abs(dx) ~= 1 or math.abs(dy) ~= 1 then
    return false
  end

  -- 必须在九宫格内
  local myColor = self:getColor()
  if myColor == "red" then
    if x < 4 or x > 6 or y < 8 or y > 10 then
      return false
    end
  else
    if x < 4 or x > 6 or y < 1 or y > 3 then
      return false
    end
  end

  -- 目标位置若有己方棋子，不可走
  local targetId = board[y][x]
  if targetId ~= 0 then
    local targetColor = (targetId > 0) and "red" or "black"
    if myColor == targetColor then
      return false
    end
  end

  return true
end

return Advisor

