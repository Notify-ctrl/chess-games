local Piece = require "packages.chess-games.xiangqi.core.piece"

---@class Xiangqi.Engine : Base.Engine
---@field public pieces table<integer, Xiangqi.Piece>
local Engine = Fk.Base.Engine:subclass("Xiangqi.Engine")

-- 全是写死棋子坐标和id的，过于繁冗，折叠起来
do -- Please give me a piece of pie.
  -- 红方
  Engine.rR1 =  1
  Engine.rN1 =  2
  Engine.rB1 =  3
  Engine.rA1 =  4
  Engine.rK  =  5
  Engine.rA2 =  6
  Engine.rB2 =  7
  Engine.rN2 =  8
  Engine.rR2 =  9
  Engine.rC1 = 10
  Engine.rC2 = 11
  Engine.rP1 = 12
  Engine.rP2 = 13
  Engine.rP3 = 14
  Engine.rP4 = 15
  Engine.rP5 = 16

  -- 黑方
  Engine.bR1 = -1
  Engine.bN1 = -2
  Engine.bB1 = -3
  Engine.bA1 = -4
  Engine.bK  = -5
  Engine.bA2 = -6
  Engine.bB2 = -7
  Engine.bN2 = -8
  Engine.bR2 = -9
  Engine.bC1 = -10
  Engine.bC2 = -11
  Engine.bP1 = -12
  Engine.bP2 = -13
  Engine.bP3 = -14
  Engine.bP4 = -15
  Engine.bP5 = -16

  -- Engine 内部记录每颗棋子的初始坐标
  Engine.initialPositions = {
    -- 红方
    [Engine.rR1] = {x=1, y=10},
    [Engine.rN1] = {x=2, y=10},
    [Engine.rB1] = {x=3, y=10},
    [Engine.rA1] = {x=4, y=10},
    [Engine.rK ] = {x=5, y=10},
    [Engine.rA2] = {x=6, y=10},
    [Engine.rB2] = {x=7, y=10},
    [Engine.rN2] = {x=8, y=10},
    [Engine.rR2] = {x=9, y=10},
    [Engine.rC1] = {x=2, y=8},
    [Engine.rC2] = {x=8, y=8},
    [Engine.rP1] = {x=1, y=7},
    [Engine.rP2] = {x=3, y=7},
    [Engine.rP3] = {x=5, y=7},
    [Engine.rP4] = {x=7, y=7},
    [Engine.rP5] = {x=9, y=7},

    -- 黑方
    [Engine.bR1] = {x=1, y=1},
    [Engine.bN1] = {x=2, y=1},
    [Engine.bB1] = {x=3, y=1},
    [Engine.bA1] = {x=4, y=1},
    [Engine.bK ] = {x=5, y=1},
    [Engine.bA2] = {x=6, y=1},
    [Engine.bB2] = {x=7, y=1},
    [Engine.bN2] = {x=8, y=1},
    [Engine.bR2] = {x=9, y=1},
    [Engine.bC1] = {x=2, y=3},
    [Engine.bC2] = {x=8, y=3},
    [Engine.bP1] = {x=1, y=4},
    [Engine.bP2] = {x=3, y=4},
    [Engine.bP3] = {x=5, y=4},
    [Engine.bP4] = {x=7, y=4},
    [Engine.bP5] = {x=9, y=4},
  }
end

function Engine:initialize()
  Fk.Base.Engine.initialize(self)

  self.pieces = {}
end

function Engine:addPiece(piece)
  self.pieces[piece.id] = piece
end

---@param id integer
---@return Xiangqi.Piece
function Engine:getPieceById(id)
  return self.pieces[id]
end

---@return integer[][]
function Engine:createBoard()
  -- 创建空棋盘
  local board = {
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    -- ↑黑方 楚河汉界 红方↓
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
    {0, 0, 0, 0, 0, 0, 0, 0, 0},
  }

  -- 遍历32颗棋子，根据 initialPositions 写回初始坐标
  for id, pos in pairs(self.initialPositions) do
    board[pos.y][pos.x] = id
  end

  return board
end

-- 判断棋子走到x y后会不会导致自己被将军
---@param board integer[][]
---@param id integer  -- 要移动的棋子ID
---@param fromX integer
---@param fromY integer
---@param x integer
---@param y integer
---@return boolean
function Engine:willBeChecked(board, id, fromX, fromY, x, y)
  local piece = self:getPieceById(id)
  if not piece then return true end

  -- 拷贝棋盘
  local tmp = table.clone(board)

  -- 模拟走子（可能吃子）
  tmp[fromY][fromX] = 0
  tmp[y][x] = id

  -- 找到己方帅的位置
  local kingId = (id > 0) and self.rK or self.bK
  local kingX, kingY
  for _y, xArr in ipairs(tmp) do
    for _x, _id in ipairs(xArr) do
      if _id == kingId then
        kingX = _x
        kingY = _y
        break
      end
    end
    if kingX then break end
  end

  -- 遍历敌方所有棋子，看能否攻击到帅
  for _y, xArr in ipairs(tmp) do
    for _x, _id in ipairs(xArr) do
      if _id * id < 0 then
        local p = self:getPieceById(_id)
        if p:canMoveTo(tmp, _x, _y, kingX, kingY) then
          return true -- 被将军
        end
      end
    end
  end

  return false
end

return Engine
