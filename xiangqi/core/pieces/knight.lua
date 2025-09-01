local Piece = require "packages.chess-games.xiangqi.core.piece"

local Knight = Piece:subclass("Xiangqi.Knight")

---@param board integer[][]
---@param x integer
---@param y integer
function Knight:canMoveTo(board, x, y)
  local dx = x - self.xPos
  local dy = y - self.yPos

  -- 马必须走“日”字：(|dx|, |dy|) = (2,1) 或 (1,2)
  if not ((math.abs(dx) == 2 and math.abs(dy) == 1) or
          (math.abs(dx) == 1 and math.abs(dy) == 2)) then
    return false
  end

  -- 检查蹩马腿
  if math.abs(dx) == 2 then
    -- 横向走2，检查横向相邻格是否有子
    local legX = self.xPos + dx // 2  -- 中间那一格
    local legY = self.yPos
    if board[legY][legX] ~= 0 then
      return false
    end
  else
    -- 纵向走2，检查纵向相邻格是否有子
    local legX = self.xPos
    local legY = self.yPos + dy // 2
    if board[legY][legX] ~= 0 then
      return false
    end
  end

  -- 目标位置若有己方棋子，不可走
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

return Knight

