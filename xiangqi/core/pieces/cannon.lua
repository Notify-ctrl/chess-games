local Piece = require "packages.chess-games.xiangqi.core.piece"

local Cannon = Piece:subclass("Xiangqi.Cannon")

---@param board integer[][]
---@param x integer
---@param y integer
function Cannon:canMoveTo(board, x, y)
  -- 不能移动到自己位置
  if self.xPos == x and self.yPos == y then
    return false
  end

  -- 必须同行或同列
  if self.xPos ~= x and self.yPos ~= y then
    return false
  end

  -- 统计路径上的棋子数
  local count = 0
  if self.xPos == x then
    -- 同列
    local step = (y > self.yPos) and 1 or -1
    for j = self.yPos + step, y - step, step do
      if board[j][x] ~= 0 then
        count = count + 1
      end
    end
  else
    -- 同行
    local step = (x > self.xPos) and 1 or -1
    for i = self.xPos + step, x - step, step do
      if board[self.yPos][i] ~= 0 then
        count = count + 1
      end
    end
  end

  local targetId = board[y][x]
  local myColor = self:getColor()

  if targetId == 0 then
    -- 目标为空格，必须无阻挡
    return count == 0
  else
    -- 目标有棋子，必须隔一个子才能打击
    if count ~= 1 then
      return false
    end
    -- 不能吃自己人
    local targetColor = (targetId > 0) and "red" or "black"
    return myColor ~= targetColor
  end
end

return Cannon

