local RoomScene = require 'packages.chess-games.nchess.core.handler.roomscene'
local control = (require 'packages.chess-games.nchess.core.handler.ui_emu')
local PointItem = control.Point
local Ch = require "packages.chess-games.nchess"

---@class NChess.ReqPlayChess: RequestHandler
---@field public selected_piece integer? 已选棋子的id
---@field public movable_points integer[] 可行的坐标，为pointId[]，pointId就是y*10+x
local ReqPlayChess = RequestHandler:subclass("NChess.ReqPlayChess")

---@class NChess.ReqPlayChess
---@field public room NChess.RoomBase

function ReqPlayChess:initialize(player, data)
  RequestHandler.initialize(self, player)
  self.scene = RoomScene:new(self)
  
  self.movable_points = {}
end

function ReqPlayChess:setup()
  self:updateUnselectedPieces()
end

function ReqPlayChess:finish()
  self:clearMovablePoints()
end

function ReqPlayChess:updateUnselectedPieces()
  local scene = self.scene

  for cid, item in pairs(scene:getAllItems("NChess.PieceItem")) do
    if not item.selected then
      local enabled
      if self.player.role == "white" then
        enabled = cid > 0
      else
        enabled = cid < 0
      end

      scene:update("NChess.PieceItem", cid, { enabled = enabled })
    end
  end
end

function ReqPlayChess:selectPiece(id, data)
  local scene = self.scene
  local selected = data.selected
  scene:update("NChess.PieceItem", id, data)

  -- 清除已选，然后若选中，将已选棋子设为这个
  if self.selected_piece then
    scene:update("NChess.PieceItem", self.selected_piece, { selected = false })
    self.selected_piece = nil
  end
  if selected then
    self.selected_piece = id
  end

  if self.selected_piece then
    self:updateMovablePoints()
  else
    self:clearMovablePoints()
    self:updateUnselectedPieces()
  end
end

function ReqPlayChess:clearMovablePoints()
  local scene = self.scene
  for _, id in ipairs(self.movable_points) do
    scene:removeItem("NChess.PointItem", id)
  end
  self.movable_points = {}
end

function ReqPlayChess:updateMovablePoints()
  self:clearMovablePoints()

  if not self.selected_piece then return end

  local scene = self.scene
  local piece = Ch:getPieceById(self.selected_piece)
  local pieceItem = scene:getAllItems("NChess.PieceItem")[self.selected_piece]
  local fromX, fromY = pieceItem.xPos, pieceItem.yPos
  local board = self.room.board

  for y = 1, 8 do
    for x = 1, 8 do
      local id = y * 10 + x
      local can_move, special_move = piece:canMoveTo(board, fromX, fromY, x, y)
      if can_move and not piece:willBeChecked(board, fromX, fromY, x, y) and
        (not special_move or -- 不是王车易位
          (not piece:willBeChecked(board, fromX, fromY, fromX, fromY) and -- 检查1.没有被将军; 2.王的易位路上没有被攻击
          not piece:willBeChecked(board, fromX, fromY, (5 + x) / 2, fromY))
        ) then
        table.insert(self.movable_points, id)
        local point = PointItem:new(scene, id)
        scene:addItem(point)
      end
    end
  end
end

function ReqPlayChess:moveTo(x, y)
  if not self.selected_piece then return end

  local scene = self.scene
  local pieceItem = scene:getAllItems("NChess.PieceItem")[self.selected_piece]
  local fromX, fromY = pieceItem.xPos, pieceItem.yPos

  local reply = {
    pieceId = self.selected_piece,
    fromX = fromX,
    fromY = fromY,
    x = x,
    y = y,
  }

  if ClientInstance then
    ClientInstance:notifyUI("ReplyToServer", reply)
  else
    return reply
  end
end

function ReqPlayChess:update(elemType, id, action, data)
  if elemType == "NChess.PieceItem" then
    self:selectPiece(id, data)
  elseif elemType == "NChess.PointItem" then
    local x = id % 10
    local y = id // 10
    self:moveTo(x, y)
    return true
  end
end

return ReqPlayChess
