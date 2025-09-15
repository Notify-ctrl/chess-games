---@class NChess.AI: Base.AI
---@field room NChess.Room
---@field player NChess.ServerPlayer
---@field handler NChess.ReqPlayChess
local AI = Fk.Base.AI:subclass("NChess.AI")

-- AI方法命名智慧，这下尴尬了

---@param self NChess.AI
AI["handleNChess.PlayChess"] = function(self, data)
  return ""
end

return AI
