local RoomBase = require 'packages.chess-games.xiangqi.core.roombase'

---@class Xiangqi.Room : Xiangqi.RoomBase, ServerRoomBase
local Room = RoomBase:subclass("Xiangqi.Room")

Room:include(Fk.Base.ServerRoomBase)

local GameLogic = require "packages.chess-games.xiangqi.server.gamelogic"
local ServerPlayer = require "packages.chess-games.xiangqi.server.serverplayer"

function Room:initialize(_room)
  RoomBase.initialize(self)
  Fk.Base.ServerRoomBase.initialize(self, _room)

  self.serverplayer_klass = ServerPlayer
  self.logic_klass = GameLogic
  self:addCallback("armistice", self.handleArmistice)
end

function Room:handleArmistice(id, data)
  self:setTag("RequestArmistice", id)
end

function Room:askToArmistice(current)
  if self:getTag("RequestArmistice") then
    local id = self:getTag("RequestArmistice")
    local player = self:getPlayerById(id)
    self:sendLog{
      type = "NChessRequestArmistice",
      arg = player._splayer:getScreenName(),
      arg2 = player.role == "white" and "nchess_white" or "nchess_black",
    }
    local armisticeReq = Request:new(current, "Xiangqi.AskToArmistice")
    armisticeReq:setData(current)
    armisticeReq:setDefaultReply(current, "")
    local result = armisticeReq:getResult(current)
    if result == "ok" then
      self:sendLog{
        type = "NChessAgreeArmistice",
        arg = current._splayer:getScreenName(),
        arg2 = current.role == "white" and "nchess_white" or "nchess_black",
        toast = true
      }
      self:gameOver("")
    else
      self:sendLog{
        type = "NChessRefuseArmistice",
        arg = current._splayer:getScreenName(),
        arg2 = current.role == "white" and "nchess_white" or "nchess_black",
        toast = true
      }
      self:setTag("RequestArmistice", nil)
    end
  end
end

function Room:movePieceTo(pieceId, fromX, fromY, x, y)
  RoomBase.movePieceTo(self, pieceId, fromX, fromY, x, y)
  self:doBroadcastNotify("Xiangqi.MovePieceTo", { pieceId, fromX, fromY, x, y })
end

function Room:syncBoard()
  self:doBroadcastNotify("Xiangqi.SyncBoard", self.board)
end

return Room

