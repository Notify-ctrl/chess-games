local Player = require 'packages.chess-games.nchess.core.player'

---@class NChess.ClientPlayer : NChess.Player, ClientPlayerBase
local ClientPlayer = Player:subclass("NChess.ClientPlayer")
ClientPlayer:include(Fk.Base.ClientPlayerBase)

function ClientPlayer:initialize(cp)
  Player.initialize(self)
  Fk.Base.ClientPlayerBase.initialize(self, cp)
end

function ClientPlayer:sendDataToUI()
  local c = ClientInstance --[[@as NChess.Client]]
  c:notifyUI("PropertyUpdate", { self.id, "role", self.role })
end

return ClientPlayer
