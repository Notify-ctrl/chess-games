local base = require 'ui_emu.base'
local SelectableItem = base.SelectableItem

---@class Xiangqi.PieceItem: SelectableItem
---@field public xPos integer
---@field public yPos integer
local PieceItem = SelectableItem:subclass("Xiangqi.PieceItem")

-- id为y*10+x
---@class Xiangqi.PointItem: SelectableItem
---@field public xPos integer
---@field public yPos integer
local PointItem = SelectableItem:subclass("Xiangqi.PointItem")

function PointItem:initialize(scene, id)
  SelectableItem.initialize(self, scene, id)
  self.enabled = true
end

return {
  Piece = PieceItem,
  Point = PointItem,
}

