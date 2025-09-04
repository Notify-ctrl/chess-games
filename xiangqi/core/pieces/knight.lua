local Piece = require "packages.chess-games.xiangqi.core.piece"

local Knight = Piece:subclass("Xiangqi.Knight")

function Knight:initialize(id)
  Piece.initialize(self, id)

  self.name = 'knight'
  self.redStr = '马'
  self.blackStr = '马'
end

---@param board integer[][]
---@param fromX integer
---@param fromY integer
---@param x integer
---@param y integer
function Knight:canMoveTo(board, fromX, fromY, x, y)
  local dx = x - fromX
  local dy = y - fromY

  -- 马必须走“日”字：(|dx|, |dy|) = (2,1) 或 (1,2)
  if not ((math.abs(dx) == 2 and math.abs(dy) == 1) or
          (math.abs(dx) == 1 and math.abs(dy) == 2)) then
    return false
  end

  -- 检查蹩马腿
  if math.abs(dx) == 2 then
    -- 横向走2，检查横向相邻格是否有子
    local legX = fromX + dx // 2  -- 中间那一格
    local legY = fromY
    if board[legY][legX] ~= 0 then
      return false
    end
  else
    -- 纵向走2，检查纵向相邻格是否有子
    local legX = fromX
    local legY = fromY + dy // 2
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

