import QtQuick
import Qt5Compat.GraphicalEffects
import Fk
import Fk.Components.GameCommon as Game

Game.BasicItem {
  id: root

  property int pieceId
  property string name
  property int xPos
  property int yPos

  selectable: true

  width: 62
  height: 62

  Rectangle {
    id: pieceBack
    anchors.fill: parent
    color: `${((xPos + yPos) % 2 === 0) ? '#a6c2aa76' : '#a6ddddba'}`
    opacity: 0.8
    visible: root.selected
  }


  Image {
    id: img
    source: `${Cpp.path}/packages/chess-games/image/nchess/${pieceId < 0 ? "black" : "white"}_${name}.svg`
    sourceSize: Qt.size(200, 200)
    width: 67; height: 67
    anchors.centerIn: parent
    // visible: false
  }

  /*
  ColorOverlay {
    anchors.fill: img
    source: img
    color: root.selectable ? "transparent" : "#5A000000"
  }
  */

  Image {
    source: Cpp.path + "/packages/chess-games/image/nchess/marker.svg"
    visible: root.selected
    anchors.fill: parent
  }
}
