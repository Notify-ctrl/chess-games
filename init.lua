local extension = Package:new("chess-games", Package.SpecialPack)
local prefix = "packages.chess-games.pkg."

extension:addGameMode(require(prefix .. "gamemodes.xiangqi"))

return {
  extension,
}
