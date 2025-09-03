---@class Xiangqi.AI: Base.AI
---@field room Xiangqi.Room
---@field player Xiangqi.ServerPlayer
---@field handler Xiangqi.ReqPlayChess
local AI = Fk.Base.AI:subclass("Xiangqi.AI")

-- AI方法命名智慧，这下尴尬了

---@param self Xiangqi.AI
AI["handleXiangqi.PlayChess"] = function(self, data)
  return ""
end

return AI
