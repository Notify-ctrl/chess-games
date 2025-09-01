local Piece = require "packages.chess-games.xiangqi.core.piece"

local Rook = Piece:subclass("Xiangqi.Rook")

---@param board integer[][]
---@param x integer
---@param y integer
function Rook:canMoveTo(board, x, y)
  -- 不能移动到自己所在的位置
  if self.xPos == x and self.yPos == y then
    return false
  end

  -- 必须同行或同列
  if self.xPos ~= x and self.yPos ~= y then
    return false
  end

  -- 判断路径上是否有棋子
  if self.xPos == x then
    -- 同列，检查纵向路径
    local step = (y > self.yPos) and 1 or -1
    for j = self.yPos + step, y - step, step do
      if board[j][x] ~= 0 then
        return false
      end
    end
  else
    -- 同行，检查横向路径
    local step = (x > self.xPos) and 1 or -1
    for i = self.xPos + step, x - step, step do
      if board[self.yPos][i] ~= 0 then
        return false
      end
    end
  end

  -- 如果目标位置有己方棋子，也不能走
  local targetId = board[y][x]
  if targetId ~= 0 then
    local myColor = self:getColor()
    local targetColor = (targetId > 0) and "red" or "black"
    if myColor == targetColor then
      return false
    end
  end

  return true
end

return Rook
