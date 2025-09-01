local extension = Package:new("chess-games", Package.SpecialPack)
local prefix = "packages.chess-games.pkg."

extension:addGameMode(require(prefix .. "gamemodes.xiangqi"))

Fk:addBoardGame {
  name = "xiangqi",
  engine = require "packages.chess-games.xiangqi",
  client_klass = require "packages.chess-games.xiangqi.client.client",
  room_klass = require "packages.chess-games.xiangqi.server.room",
  page = {
    url = "packages/chess-games/Fk/Pages/Chess/Xiangqi.qml",
  },
}

return {
  extension,
}
