---@class Xiangqi.GameLogic : Base.GameLogic
local GameLogic = Fk.Base.GameLogic:subclass("Xiangqi.GameLogic")

function GameLogic:run()
  print 'Room is running!'
  print 'OK'
end

function GameLogic:action()
  -- TODO
end

return GameLogic
