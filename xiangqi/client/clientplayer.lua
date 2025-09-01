local Player = require 'packages.chess-games.xiangqi.core.player'

---@class Xiangqi.ClientPlayer : Xiangqi.Player
local ClientPlayer = Player:subclass("Xiangqi.ClientPlayer")

return ClientPlayer
