import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import Fk
import Fk.Components.Common
import Fk.Widgets as W
import Fk.Components.GameCommon as Game
import "XiangqiLogic.js" as Logic

// TODO 现在还用不了这个
// import Fk.Components.Chess.Xiangqi
import "../../Components/Chess/Xiangqi"

W.PageBase {
  id: roomScene

  property bool inMyTurn: false
  property var selectedPiece: null
  property var pieces: ({})

  function convertPos(bX, bY) {
    return [50 * bX, 50 * bY];
  }

  function moveTo(piece, bX, bY) {
    const [x, y] = convertPos(bX, bY);
    piece.x = x;
    piece.y = y;
    piece.boardX = bX;
    piece.boardY = bY;
  }

  Image {
    id: board
    source: Cpp.path + "/packages/chess-games/image/xiangqi/board.svg"
    width: 451
    height: 501
    anchors.centerIn: parent
    fillMode: Image.PreserveAspectFit

    // 定义棋盘上的90个交叉点
    Repeater {
      id: gridPoints
      model: 90
      Rectangle {
        color: "transparent"
        width: 50; height: 50; //radius: 100; // 20, 15; 10, 20
        x: (index % 9) * 50
        y: Math.floor(index / 9) * 50
        z: 5
        property int xPos: index % 9
        property int yPos: Math.floor(index / 9)
        property bool enabled: false

        Rectangle {
          width: 16
          height: 16
          radius: 8
          color: "red"
          anchors.centerIn: parent
          visible: parent.enabled
        }

        W.TapHandler {
          enabled: parent.enabled
          onTapped: {
            const luaPosId = (yPos + 1) * 10 + (xPos + 1)
            Lua.call("UpdateRequestUI", "Xiangqi.PointItem", luaPosId, "click", {
              selected: true,
            } );
          }
        }
      }
    }
  }

  Item {
    id: dashboardBtn
    width: childrenRect.width
    height: childrenRect.height
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 8
    anchors.left: parent.left
    anchors.leftMargin: 8
    ColumnLayout {
      MetroButton {
        text: Lua.tr("Chat")
        textFont.pixelSize: 28
        onClicked: roomDrawer.open();
      }
    }
  }

  Button {
    id: menuButton
    anchors.top: parent.top
    anchors.topMargin: 12
    anchors.right: parent.right
    anchors.rightMargin: 12
    text: Lua.tr("Menu")
    onClicked: {
      if (menuContainer.visible){
        menuContainer.close();
      } else {
        menuContainer.open();
      }
    }

    Menu {
      id: menuContainer
      y: menuButton.height - 12
      width: parent.width * 1.8

      MenuItem {
        id: quitButton
        text: Lua.tr("Quit")
        icon.source: Cpp.path + "/image/modmaker/back"
        onClicked: {
          if (Config.replaying) {
            Backend.controlReplayer("shutdown");
            App.quitPage();
          } else if (Config.observing) {
            Cpp.notifyServer("QuitRoom", "");
          } else {
            quitDialog.open();
          }
        }
      }

      MenuItem {
        id: volumeButton
        text: Lua.tr("Settings")
        icon.source: Cpp.path + "/image/button/tileicon/configure"
        onClicked: {
          settingsDialog.open();
        }
      }
    }
  }

  W.PopupLoader {
    id: roomDrawer
    width: Config.winWidth * 0.4
    height: Config.winHeight * 0.95
    x: Config.winHeight * 0.025
    y: Config.winHeight * 0.025

    property int rememberedIdx: 0

    background: Rectangle {
      radius: 12 * Config.winScale
      color: "#FAFAFB"
      opacity: 0.9
    }

    ColumnLayout {
      // anchors.fill: parent
      width: parent.width / Config.winScale
      height: parent.height / Config.winScale
      scale: Config.winScale
      transformOrigin: Item.TopLeft

      W.ViewSwitcher {
        id: drawerBar
        Layout.alignment: Qt.AlignHCenter
        model: [
          Lua.tr("Chat"),
          Lua.tr("PlayerList"),
        ]
      }

      SwipeView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        interactive: false
        currentIndex: drawerBar.currentIndex
        clip: true
        Item {
          visible: !Config.replaying
          AvatarChatBox {
            id: chat
            anchors.fill: parent
          }
        }

        ListView {
          id: playerList

          clip: true
          ScrollBar.vertical: ScrollBar {}
          model: ListModel {
            id: playerListModel
          }

          delegate: ItemDelegate {
            width: playerList.width
            height: 30
            text: screenName
          }
        }
      }
    }

    onAboutToHide: {
      // 安卓下在聊天时关掉Popup会在下一次点开时完全卡死
      // 可能是Qt的bug 总之为了伺候安卓需要把聊天框赶走
      rememberedIdx = drawerBar.currentIndex;
      drawerBar.currentIndex = 0;
    }

    onAboutToShow: {
      drawerBar.currentIndex = rememberedIdx;
    }
  }

  MessageDialog {
    id: quitDialog
    title: Lua.tr("Quit")
    informativeText: Lua.tr("Are you sure to quit?")
    buttons: MessageDialog.Ok | MessageDialog.Cancel
    onButtonClicked: function (button) {
      switch (button) {
        case MessageDialog.Ok: {
          Cpp.notifyServer("QuitRoom", "[]");
          break;
        }
        case MessageDialog.Cancel: {
          quitDialog.close();
        }
      }
    }
  }

  Shortcut {
    sequence: "T"
    onActivated: {
      roomDrawer.open();
    }
  }

  function specialChat(pid, data, msg) {
    // skill audio: %s%d[%s]
    // death audio: ~%s
    // something special: !%s:...

    const time = data.time;
    const userName = data.userName;
    const general = Lua.tr(data.general);

    if (msg.startsWith("!") || msg.startsWith("~")) { // 胜利、阵亡
      const g = msg.slice(1);
      const extension = Lua.call("GetGeneralData", g).extension;
      if (!Config.disableMsgAudio) {
        const path = SkinBank.getAudio(g, extension, msg.startsWith("!") ? "win" : "death");
        Backend.playSound(path);
      }

      const m = Lua.tr(msg);
      data.msg = m;
      if (general === "")
        chat.append(`[${time}] ${userName}: ${m}`, data);
      else
        chat.append(`[${time}] ${userName}(${general}): ${m}`, data);

      const photo = getPhoto(pid);
      if (photo === undefined) {
        danmu.sendLog(`${userName}: ${m}`);
        return true;
      }
      photo.chat(m);

      return true;
    } else { // 技能
      const split = msg.split(":");
      if (split.length < 2) return false;
      const skill = split[0];
      const idx = parseInt(split[1]);
      const gene = split[2];
      if (!Config.disableMsgAudio)
        try {
          callbacks["LogEvent"]({
            type: "PlaySkillSound",
            name: skill,
            general: gene,
            i: idx,
          });
        } catch (e) {}
      const m = Lua.tr("$" + skill + (gene ? "_" + gene : "")
                          + (idx ? idx.toString() : ""));
      data.msg = m;
      if (general === "")
        chat.append(`[${time}] ${userName}: ${m}`, data);
      else
        chat.append(`[${time}] ${userName}(${general}): ${m}`, data)

      const photo = getPhoto(pid);
      if (photo === undefined) {
        danmu.sendLog(`${userName}: ${m}`);
        return true;
      }
      photo.chat(m);

      return true;
    }

    return false;
  }

  function addToChat(pid, raw, msg) {
    if (raw.type === 1) return;
    const photo = getPhoto(pid);
    if (photo === undefined && Config.hideObserverChatter)
      return;

    msg = msg.replace(/\{emoji([0-9]+)\}/g,
      `<img src="${Cpp.path}/image/emoji/$1.png" height="24" width="24" />`);
    raw.msg = raw.msg.replace(/\{emoji([0-9]+)\}/g,
      `<img src="${Cpp.path}/image/emoji/$1.png" height="24" width="24" />`);

    if (raw.msg.startsWith("$")) {
      if (specialChat(pid, raw, raw.msg.slice(1))) return; // 蛋花、语音
    }
    chat.append(msg, raw);

    if (photo === undefined) {
      const user = raw.userName;
      const m = raw.msg;
      danmu.sendLog(`${user}: ${m}`);
      return;
    }
    photo.chat(raw.msg);
  }

  function enterLobby(sender, data) {
    App.quitPage(); // 退到等待页了，再退
    App.quitPage();

    App.setBusy(false);
    Cpp.notifyServer("RefreshRoomList", "");
    Config.saveConf();
  }
  
  function getPhoto(id) {
    return Logic.getPhoto(id);
  }

  function selectPiece(piece) {
    Lua.call("UpdateRequestUI", "Xiangqi.PieceItem", piece.pieceId, "click", {
      selected: piece.selected,
    } );
  }
  
  // 根据玩家座位转换棋盘坐标
  function convertOrientation(position) {
    if (Self.seatNumber === 2) return position;
    return [10 - position[0], 9 - position[1]];
  }

  function applyChange(sender, uiUpdate) {
    uiUpdate["Xiangqi.PieceItem"]?.forEach(pdata => {
      const piece = pieces[pdata.id];
      piece.selectable = pdata.enabled;
      piece.selected = pdata.selected;
    });

    uiUpdate["_delete"]?.forEach(dat => {
      if (dat.type == "Xiangqi.PointItem") {
        const id = dat.id;
        const x = id % 10;
        const y = Math.floor(id / 10);
        const gridIdx = (y - 1) * 9 + (x - 1);
        const item = gridPoints.itemAt(gridIdx);
        item.enabled = false;
      }
    });
    uiUpdate["_new"]?.forEach(dat => {
      if (dat.type === "Xiangqi.PointItem") {
        const id = dat.data.id;
        const x = id % 10;
        const y = Math.floor(id / 10);
        const gridIdx = (y - 1) * 9 + (x - 1);
        const item = gridPoints.itemAt(gridIdx);
        item.enabled = true;
      }
    });
  }

  function syncBoard(sender, data) {
    const component = Qt.createComponent("../../Components/Chess/Xiangqi/Piece.qml");
    for (const id in pieces) {
      pieces[id].destroy();
      delete pieces[id];
    }
    pieces = {};

    for (let y = 0; y < 10; y++) {
      const xArr = data[y];
      for (let x = 0; x < 9; x++) {
        const id = data[y][x];
        if (id === 0) continue;

        const [xAxis, yAxis] = [x * 50, y * 50];
        const piece = component.createObject(board, {
          name: Lua.evaluate(`(function()
            local Xq = require "packages.chess-games.xiangqi"
            return Xq:getPieceById(${id}).name
          end)()`),
          pieceId: id,
          xPos: x,
          yPos: y,
          x: xAxis,
          y: yAxis,
        });
        piece.selectable = false;
        piece.clicked.connect(selectPiece);
        pieces[id] = piece;
      }
    }
  }

  function playChess(sender, data) {
    // TODO
  }

  function replyToServer(sender, data) {
    ClientInstance.replyToServer("", data);
    roomScene.state = "notactive";
  }

  function movePieceTo(sender, data) {
    const [ pieceId, fromX, fromY, x, y ] = data;
    const piece = pieces[pieceId];
    const [xAxis, yAxis] = convertPos(x - 1, y - 1);
    for (const id in pieces) {
      if (id === pieceId) continue;
      const p = pieces[id];
      if (p.xPos === x - 1 && p.yPos === y - 1) {
        p.origOpacity = 0;
        p.origX = -50;
        p.origY = -50;
        p.destroyOnStop();
        p.goBack(true);
      }
    }

    piece.xPos = x - 1;
    piece.yPos = y - 1;
    piece.origX = xAxis;
    piece.origY = yAxis;
    piece.goBack(true);
  }

  Component.onCompleted: {
    addCallback(Command.EnterLobby, enterLobby);

    addCallback("Xiangqi.SyncBoard", syncBoard);
    addCallback("Xiangqi.PlayChess", playChess);
    addCallback("Xiangqi.MovePieceTo", movePieceTo);
    addCallback(Command.UpdateRequestUI, applyChange);
    addCallback(Command.ReplyToServer, replyToServer);
    // addCallback(Command.SetBanner, setBanner);
  }
}
