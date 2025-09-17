import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

import Fk
import Fk.Components.Common
import Fk.Widgets as W
import Fk.Pages.LunarLTK

// TODO 现在还用不了这个
// import Fk.Components.Chess.NChess
import "../../Components/Chess/NChess"

W.PageBase {
  id: roomScene

  property bool inMyTurn: false
  property var selectedPiece: null
  property var pieces: ({})

  property alias popupBox: popupBox

  // 将x和y对应到坐标
  // 若为黑方则翻转180度
  function convertPos(bX, bY) {
    let x = 62 * bX;
    let y = 62 * bY;

    if (Lua.evaluate("Self.role") === "black") {
      x = 434 - x;
      y = 434 - y;
    }

    return [x, y];
  }

  function moveTo(piece, bX, bY) {
    const [x, y] = convertPos(bX, bY);
    piece.x = x;
    piece.y = y;
    piece.boardX = bX;
    piece.boardY = bY;
  }

  states: [
    State { name: "notactive" },
    State { name: "active" }
  ]

  state: "notactive"
  transitions: [
    Transition {
      from: "*"; to: "notactive"
      ScriptAction {
        script: {
          roomScene.deActivate();
        }
      }
    }
  ]

  Rectangle {
    id: board
    color: "transparent"
    width: 496
    height: 496
    anchors.centerIn: parent

    Image {
      id: boardImage
      source: Cpp.path + "/packages/chess-games/image/nchess/board.svg"
      fillMode: Image.PreserveAspectFit
      anchors.fill: parent
      z: 0
    }

    // 定义棋盘上的90个交叉点
    Repeater {
      id: gridPoints
      model: 64
      Rectangle {
        color: "transparent"
        width: 62; height: 62;
        x: (index % 8) * 62
        y: Math.floor(index / 8) * 62
        z: 5
        property int xPos: index % 8
        property int yPos: Math.floor(index / 8)
        property bool enabled: false

        Rectangle {
          width: 16
          height: 16
          radius: 8
          color: "black"
          opacity: 0.5
          anchors.centerIn: parent
          visible: parent.enabled
        }


        W.TapHandler {
          enabled: parent.enabled
          onTapped: {
            let luaPosId = (yPos + 1) * 10 + (xPos + 1)
            if (Lua.evaluate("Self.role") === "black") {
              luaPosId = (8 - yPos) * 10 + (8 - xPos)
            }
            Lua.call("UpdateRequestUI", "NChess.PointItem", luaPosId, "click", {
              selected: true,
            } );
          }
        }
      }
    }

    //棋盘标记
    Repeater {
      id: boardGridRepeater
      model: 64
      Rectangle {
        property int xPos: index % 8
        property int yPos: Math.floor(index / 8)
        property bool lastMove: false
        property bool hover: false

        color: "transparent"
        width: 62; height: 62;
        x: (index % 8) * 62
        y: Math.floor(index / 8) * 62

        Rectangle {
          color: `${((parent.xPos + parent.yPos) % 2 === 0) ? '#fdcd48' : '#fbd38123'}`
          opacity: 1
          anchors.fill: parent
          visible: parent.lastMove
        }

        Rectangle {
          color: "transparent"
          border.width: 5
          border.color: '#8ce0df8f'
          visible: parent.hover
          anchors.fill: parent
        }

        
      }
    }

    Repeater {
      id: boardCircleRepeater
      model: 64
      
      Rectangle{
        id: circleRect
        color: "transparent"
        opacity: 0.7
        width: 62; height: 62;
        x: (index % 8) * 62
        y: Math.floor(index / 8) * 62
        z: 3
        visible: false
        
        // Shape {
        //   id: circleShape
        //   width: parent.width
        //   height: parent.height
        //   scale: 0.25
        //   anchors.centerIn: parent
        //   antialiasing: true
          
        //   ShapePath {
        //     strokeColor: "white"
        //     strokeWidth: 20
        //     fillColor: "transparent"
        //     PathAngleArc {
        //       centerX: circleShape.width / 2
        //       centerY: circleShape.height / 2
        //       radiusX: 88
        //       radiusY: 88
        //       startAngle: 0
        //       sweepAngle: 360
        //     }
        //   }
        // }

        Image {
          source: Cpp.path + "/packages/chess-games/image/nchess/ellipse.png"
          anchors.fill: parent
        }
      }     
    }
  }

  Photo {
    id: myPhoto
    anchors.left: board.right
    anchors.bottom: board.bottom
    anchors.leftMargin: 12

    onThinkingChanged: {
      if (!thinking) roomScene.deActivate();
    }
  }

  Photo {
    id: opponentPhoto
    anchors.right: board.left
    anchors.top: board.top
    anchors.rightMargin: 12
  }

  GlowText {
    visible: Config.observing && !Config.replaying
    anchors.right: board.left
    anchors.bottom: board.bottom
    anchors.rightMargin: 12
    text: Lua.tr("Observing ...")
    color: "#4B83CD"
    font.family: Config.li2Name
    font.pixelSize: 48
  }

  Rectangle {
    id: gameOverRect
    width: 200
    height: 200
    radius: 8
    color: "#AAFFFFFF"
    visible: false

    anchors.left: board.right
    anchors.top: board.top
    anchors.leftMargin: 12

    ColumnLayout {
      anchors.centerIn: parent
      width: parent.width
      spacing: 15

      Text {
        id: winnerText
        font.pixelSize: 24
        font.bold: true
        Layout.alignment: Qt.AlignHCenter
      }

      W.ButtonContent {
        Layout.alignment: Qt.AlignHCenter
        text: Lua.tr("Back To Room")
        visible: !Config.observing

        onClicked: {
          Mediator.notify(this, Command.ResetRoomPage);
        }
      }

      W.ButtonContent {
        text: Lua.tr("Back To Lobby")
        Layout.alignment: Qt.AlignHCenter

        onClicked: {
          Mediator.notify(this, Command.IWantToQuitRoom);
        }
      }

      W.ButtonContent {
        id: repBtn
        Layout.alignment: Qt.AlignHCenter
        text: Lua.tr("Save Replay")
        visible: Config.observing && !Config.replaying // 旁观

        onClicked: {
          repBtn.visible = false;
          Mediator.notify(this, Command.IWantToSaveRecord);
        }
      }

      W.ButtonContent {
        id: bkmBtn
        Layout.alignment: Qt.AlignHCenter
        text: Lua.tr("Bookmark Replay")
        visible: !Config.observing && !Config.replaying // 玩家

        onClicked: {
          bkmBtn.visible = false;
          Mediator.notify(this, Command.IWantToBookmarkRecord);
        }
      }
    }
  }

  Loader {
    id: popupBox
    z: 999
    onSourceChanged: {
      if (item === null)
        return;
      item.finished.connect(() => {
        sourceComponent = undefined;
      });
      item.widthChanged.connect(() => {
        popupBox.moveToCenter();
      });
      item.heightChanged.connect(() => {
        popupBox.moveToCenter();
      });
      moveToCenter();
    }
    onSourceComponentChanged: sourceChanged();

    function moveToCenter() {
      item.x = Math.round((roomScene.width - item.width) / 2);
      item.y = Math.round(roomScene.height * 0.2 - item.height / 2);
    }
  }

  function addToChat(pid, raw, msg) {
    const photo = getPhoto(pid);
    chat.append(msg, raw);
    photo.chat(raw.msg);
  }

  function getPhoto(id) {
    if (id == Self.id) return myPhoto;
    if (id == opponentPhoto.playerid) return opponentPhoto;
  }

  function selectPiece(piece) {
    Lua.call("UpdateRequestUI", "NChess.PieceItem", piece.pieceId, "click", {
      selected: piece.selected,
    } );
  }

  // 根据玩家座位转换棋盘坐标
  function convertOrientation(position) {
    if (Self.seatNumber === 2) return position;
    return [8 - position[0], 8 - position[1]];
  }

  function applyChange(sender, uiUpdate) {
    uiUpdate["NChess.PieceItem"]?.forEach(pdata => {
      const piece = pieces[pdata.id];
      piece.selectable = pdata.enabled;
      piece.selected = pdata.selected;
    });

    uiUpdate["_delete"]?.forEach(dat => {
      if (dat.type == "NChess.PointItem") {
        const id = dat.id
        const x = id % 10
        const y = Math.floor(id / 10)
        let gridIdx = (y - 1) * 8 + (x - 1)
        if (Lua.evaluate("Self.role") === "black") {
          gridIdx = (8 - y) * 8 + (8 - x)
        }
        const item = gridPoints.itemAt(gridIdx);
        item.enabled = false;
      }
    });
    uiUpdate["_new"]?.forEach(dat => {
      if (dat.type === "NChess.PointItem") {
        const id = dat.data.id
        const x = id % 10
        const y = Math.floor(id / 10)
        let gridIdx = (y - 1) * 8 + (x - 1)
        if (Lua.evaluate("Self.role") === "black") {
          gridIdx = (8 - y) * 8 + (8 - x)
        }
        const item = gridPoints.itemAt(gridIdx);
        item.enabled = true;
      }
    });
  }

  function initialPiece(id, x, y) {
    const component = Qt.createComponent("../../Components/Chess/NChess/Piece.qml")
    const [xAxis, yAxis] = convertPos(x, y);
    const piece = component.createObject(board, {
      name: Lua.evaluate(`(function()
        local Ch = require "packages.chess-games.nchess"
        return Ch:getPieceById(${id}).name
      end)()`),
      pieceId: id,
      xPos: x,
      yPos: y,
      x: xAxis,
      y: yAxis,
      origX: xAxis,
      origY: yAxis,
      z: 1,
    })
    piece.selectable = false;
    piece.goBackDuration = 200;
    piece.clicked.connect(selectPiece);
    pieces[id] = piece;

    piece.onStartDragPiece.connect(function(pieceId, xPos, yPos){
      clearAllHoverMark();
      let gridIdx = yPos * 8 + xPos;
      boardGridRepeater.itemAt(gridIdx).hover = true
      const piece = pieces[pieceId]
      piece.selected = true
      selectPiece(piece)
    })
    piece.onEndDragPiece.connect(function(pieceId, xPos, yPos){
      clearAllHoverMark();
      let gridIdx = yPos * 8 + xPos;
      const piece = pieces[pieceId]
      if (piece.validMove) {
        let luaPosId = (yPos + 1) * 10 + (xPos + 1)
        if (Lua.evaluate("Self.role") === "black") {
          luaPosId = (8 - yPos) * 10 + (8 - xPos)
        }
        Lua.call("UpdateRequestUI", "NChess.PointItem", luaPosId, "click", {
          selected: true,
        } );
      } else {
        boardGridRepeater.itemAt(gridIdx).hover = true
      }
    }) 
    piece.onEnteredGrid.connect(function(pieceId, gridX, gridY){
      let gridIdx = gridY * 8 + gridX;
      clearAllHoverMark();
      boardGridRepeater.itemAt(gridIdx).hover = true
      const piece = pieces[pieceId]
      piece.allowedDrop = false
      if (gridPoints.itemAt(gridIdx).enabled) {
        piece.allowedDrop = true
      } else {
        piece.allowedDrop = false
      }

      let showCircle = false
      let [trueX, trueY] = [gridX, gridY]
      if (Lua.evaluate("Self.role") === "black") {
        trueX = 7 - gridX;
        trueY = 7 - gridY;
      }
      for (const id in pieces) {
        if (id === pieceId) continue;
        const p = pieces[id];
        
        if (p.xPos === trueX && p.yPos === trueY) {
          showCircle = true;
          break
        }
      }
      if (showCircle && piece.allowedDrop) {
        boardCircleRepeater.itemAt(gridIdx).visible = true
      }
    })
    return piece
  }

  function clearAllHoverMark() {
    for (let id = 0; id < 63; id++) {
      boardGridRepeater.itemAt(id).hover = false
      boardCircleRepeater.itemAt(id).visible = false
    }
  }

  function syncBoard(sender, data) {
    const component = Qt.createComponent("../../Components/Chess/NChess/Piece.qml");
    for (const id in pieces) {
      pieces[id].destroy();
      delete pieces[id];
    }
    pieces = {};

    for (let y = 0; y < 8; y++) {
      const xArr = data[y];
      for (let x = 0; x < 8; x++) {
        const id = data[y][x];

        if (id === 0) continue;
        initialPiece(id, x, y)
      }
    }
  }

  function playChess(sender, data) {
    roomScene.state = "active";
  }

  function deActivate() {
    for (const id in pieces) {
      pieces[id].selectable = false;
    }
    myPhoto.thinking = false;
    if (popupBox.item != null) {
      popupBox.item.close();
    }

    Lua.call("FinishRequestUI");
  }

  function doGoBack(piece, noAnim) {
    piece.selected = false;
    if (noAnim === undefined) {
      piece.goBack(true);
    } else {
      piece.goBack(false);
    }
  }

  function removePiece(pieceId) {
    const piece = pieces[pieceId]
    piece.origOpacity = 0;
    piece.origX = -62;
    piece.origY = -62;
    piece.destroyOnStop();
    doGoBack(piece, true);
  }

  function movePieceOut(sender, data) {
    const [ pieceId, fromX, fromY ] = data
    removePiece(pieceId)
  }

  function movePieceTo(sender, data) {
    const [ pieceId, fromX, fromY, x, y, noAnim ] = data;
    const piece = pieces[pieceId];
    const [xAxis, yAxis] = convertPos(x - 1, y - 1);
    for (const id in pieces) {
      if (id === pieceId) continue;
      const p = pieces[id];
      if (p.xPos === x - 1 && p.yPos === y - 1) {
        removePiece(id)
      }
    }

    piece.xPos = x - 1;
    piece.yPos = y - 1;
    piece.origX = xAxis;
    piece.origY = yAxis;
    if (noAnim === undefined) {
      doGoBack(piece);
    } else {
      doGoBack(piece, true);
    }
  }

  function addPieceTo(sender, data) {
    const [ pieceId, x, y ] = data;
    const piece = pieces[pieceId];
    piece.origOpacity = 1;
    movePieceTo(sender, [ pieceId, -1, -1, x, y, true ])
  }

  function preparePiece(sender, data) {
    const component = Qt.createComponent("../../Components/Chess/NChess/Piece.qml");
    const [ pid, pname ] = data
    initialPiece(pid, -1, -1)
  }

  function askForPromotion(sender, data) {
    roomScene.popupBox.sourceComponent = Qt.createComponent("../../Components/Chess/NChess/QueeningBox.qml");
    const pieceColor = data[0];
    const box = roomScene.popupBox.item;
    box.pieceColor = pieceColor;
    box.accepted.connect(() => {
      ClientInstance.replyToServer("", box.result);
    })
    roomScene.state = "active";
  }

  function moveFocus(sender, data) {
    const focuses = data[0];
    const command = data[1];
    const timeout = data[2] ?? (Config.roomTimeout * 1000);

    myPhoto.thinking = false;
    opponentPhoto.thinking = false;

    const photo = getPhoto(focuses[0]);
    photo.duration = Math.floor(timeout / 1000);
    photo.thinking = true;
  }

  function propertyUpdate(sender, data) {
    const uid = data[0];
    const property_name = data[1];
    const value = data[2];

    if (property_name !== "role") return;
    const photo = getPhoto(uid);
    photo.role = value === "white" ? '<font color="white"><b>白方</b></font>' : "<b>黑方</b>"
  }

  function updataLastMove(sender, data) {

    for (let id = 0; id < 64; id++) {
      boardGridRepeater.itemAt(id).lastMove = false;
    }

    const [role, fromX, fromY, x, y] = data;
    let gridFromIdx = (fromY - 1) * 8 + (fromX - 1);
    let gridIdx = (y - 1) * 8 + (x - 1);
    if (role === "black") {
      gridFromIdx = 63 - gridFromIdx;
      gridIdx = 63 - gridIdx;
    }
    boardGridRepeater.itemAt(gridFromIdx).lastMove = true;
    boardGridRepeater.itemAt(gridIdx).lastMove = true;
  }

  function netStateChanged(sender, data) {
    const id = data[0];
    let state = data[1];

    const photo = getPhoto(id);
    const t = {
      "online": "在线",
      "offline": "离线",
      "run": "逃跑",
    };
    photo.netState = t[state];
  }

  function doPlaySound(sender, data) {
    Backend.playSound(`./packages/chess-games/audio/${data}`);
  }

  function resetToInit() {
    App.quitPage();
    Lua.call("ResetClientLua");

    Mediator.notify(this, Command.BackToRoom);
  }

  function gameOver(sender, data) {
    if (data === "white") {
      winnerText.text = "白方胜利"
    } else if (data === "black") {
      winnerText.text = "黑方胜利"
    } else if (data === "white+s") {
      setSurrender("black")
      winnerText.text = "白方胜利"
    } else if (data === "black+s") {
      setSurrender("white")
      winnerText.text = "黑方胜利"
    } else {
      winnerText.text = "平局"
    }
    Backend.playSound(`./packages/chess-games/audio/over`)
    gameOverRect.visible = true;
  }

  function setSurrender(role) { //这个是反着的
    if (myPhoto.role === role) {
      opponentPhoto.surrendered = true
    } else {
      myPhoto.surrendered = true
    }
  }

  Component.onCompleted: {
    addCallback("NChess.SyncBoard", syncBoard);
    addCallback("NChess.PlayChess", playChess);
    addCallback("NChess.MovePieceTo", movePieceTo);
    addCallback("NChess.MovePieceOut", movePieceOut);
    addCallback("NChess.UpdateNewPiece", preparePiece);
    addCallback("NChess.AddPieceTo", addPieceTo);
    addCallback("NChess.AskForPromotion", askForPromotion);
    addCallback("NChess.PlaySound", doPlaySound);
    addCallback("NChess.UpdateLastMove", updataLastMove);

    addCallback(Command.UpdateRequestUI, applyChange);
    addCallback(Command.MoveFocus, moveFocus);
    addCallback(Command.PropertyUpdate, propertyUpdate);
    addCallback(Command.NetStateChanged, netStateChanged);
    addCallback(Command.GameOver, gameOver);

    // 填写玩家信息，简单暴力的。。。
    const id1 = Lua.evaluate("ClientInstance.players[1].id");
    const id2 = Lua.evaluate("ClientInstance.players[2].id");
    for (const pid of [id1, id2]) {
      const item = pid === Self.id ? myPhoto : opponentPhoto;
      item.playerid = pid;
      item.screenName = Lua.evaluate(`ClientInstance:getPlayerById(${pid}).player:getScreenName()`);
      item.avatar = Lua.evaluate(`ClientInstance:getPlayerById(${pid}).player:getAvatar()`);
    }
  }
}
