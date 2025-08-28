import QtQuick
import Qt5Compat.GraphicalEffects
import Fk
import Fk.Components.GameCommon as Game

Game.BasicItem {
  property int id // TODO: ?
  property string name
  property int boardX
  property int boardY
  property bool selectable: true

  width: 50
  height: 50

  Image {
    source: Cpp.path + "/packages/chess-games/image/xiangqi/" + name +".svg"
    anchors.fill: parent
    sourceSize: Qt.size(50, 50)
  }

}
