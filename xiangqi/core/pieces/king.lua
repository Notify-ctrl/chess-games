local Piece = require "packages.chess-games.xiangqi.core.piece"

local King = Piece:subclass("Xiangqi.King")

---@param board integer[][]
---@param x integer
---@param y integer
function King:canMoveTo(board, x, y)
  local dx = x - self.xPos
  local dy = y - self.yPos

  -- 必须上下左右走一步
  if not ((math.abs(dx) == 1 and dy == 0) or (math.abs(dy) == 1 and dx == 0)) then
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

  -- 检查“将帅对面”
  -- 从当前位置往对方方向扫描，看是否能直接看到对方的将/帅
  local step = (myColor == "red") and -1 or 1
  local scanY = y + step
  while scanY >= 1 and scanY <= 10 do
    local pieceId = board[scanY][x]
    if pieceId ~= 0 then
      -- 碰到棋子，检查是不是对方的 King
      local pieceColor = (pieceId > 0) and "red" or "black"
      if pieceColor ~= myColor and math.abs(pieceId) == math.abs(self.id) then
        -- 找到了对方 King，且中间没有其他棋子
        return false
      else
        break
      end
    end
    scanY = scanY + step
  end

  return true
end

return King

