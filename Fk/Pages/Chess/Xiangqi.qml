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

  // 将x和y对应到坐标
  // 若为黑方则翻转180度
  function convertPos(bX, bY) {
    let x = 50 * bX;
    let y = 50 * bY;

    if (Lua.evaluate("Self.role") === "black") {
      x = 400 - x;
      y = 450 - y;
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
          color: "white"
          opacity: 0.7
          anchors.centerIn: parent
          visible: parent.enabled
        }

        W.TapHandler {
          enabled: parent.enabled
          onTapped: {
            let luaPosId = (yPos + 1) * 10 + (xPos + 1)
            if (Lua.evaluate("Self.role") === "black") {
              luaPosId = (10 - yPos) * 10 + (9 - xPos);
            }
            Lua.call("UpdateRequestUI", "Xiangqi.PointItem", luaPosId, "click", {
              selected: true,
            } );
          }
        }
      }
    }
  }

  Photo {
    id: myPhoto
    anchors.left: board.right
    anchors.bottom: board.bottom
    anchors.leftMargin: 12
  }

  Photo {
    id: opponentPhoto
    anchors.right: board.left
    anchors.top: board.top
    anchors.rightMargin: 12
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
          Lua.tr("Log"),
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
          LogEdit {
            id: log
            anchors.fill: parent
          }
        }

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

  Shortcut {
    sequence: "T"
    onActivated: {
      roomDrawer.open();
    }
  }

  Danmu {
    id: danmu
    width: parent.width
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
          roomScene.resetToInit();
        }
      }

      W.ButtonContent {
        text: Lua.tr("Back To Lobby")
        Layout.alignment: Qt.AlignHCenter

        onClicked: {
          if (Config.replaying) {
            App.quitPage();
            App.quitPage();
            Backend.controlReplayer("shutdown");
          } else {
            ClientInstance.notifyServer("QuitRoom", "");
          }
        }
      }

      W.ButtonContent {
        id: repBtn
        Layout.alignment: Qt.AlignHCenter
        text: Lua.tr("Save Replay")
        visible: Config.observing && !Config.replaying // 旁观

        onClicked: {
          repBtn.visible = false;
          Lua.call("SaveRecord");
          App.showToast("OK.");
        }
      }

      W.ButtonContent {
        id: bkmBtn
        Layout.alignment: Qt.AlignHCenter
        text: Lua.tr("Bookmark Replay")
        visible: !Config.observing && !Config.replaying // 玩家

        onClicked: {
          bkmBtn.visible = false;
          Backend.saveBlobRecordToFile(ClientInstance.getMyGameData()[0].id); // 建立在自动保存录像基础上
          App.showToast("OK.");
        }
      }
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
      if (!photo) {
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
      if (!Config.disableMsgAudio) {
        let i = idx;
        let general = gene;

        // let extension = data.extension;
        let extension;
        let path;
        let dat;
        const tryPlaySound = (general) => {
          if (general) {
            const dat = Lua.call("GetGeneralData", general);
            const extension = dat.extension;
            const path = SkinBank.getAudio(skill + "_" + general, extension, "skill");
            if (path !== undefined) {
              Backend.playSound(path, i);
              return true;
            }
          }
          return false;
        };

        // Try main general first, then deputy general
        if (!tryPlaySound(general)) {
          // finally normal skill
          dat = Lua.call("GetSkillData", skill);
          extension = dat.extension;
          path = SkinBank.getAudio(skill, extension, "skill");
          Backend.playSound(path, i);
        }
      }

      const m = Lua.tr("$" + skill + (gene ? "_" + gene : "") + (idx ? idx.toString() : ""));
      data.msg = m;
      if (general === "")
        chat.append(`[${time}] ${userName}: ${m}`, data);
      else
        chat.append(`[${time}] ${userName}(${general}): ${m}`, data)

      const photo = getPhoto(pid);
      if (!photo) {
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
    if (!photo && Config.hideObserverChatter)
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

  function getPhoto(id) {
    if (id == Self.id) return myPhoto;
    if (id == opponentPhoto.playerid) return opponentPhoto;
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
        let gridIdx = (y - 1) * 9 + (x - 1);
        if (Lua.evaluate("Self.role") === "black") {
          gridIdx = (10 - y) * 9 + (9 - x);
        }
        const item = gridPoints.itemAt(gridIdx);
        item.enabled = false;
      }
    });
    uiUpdate["_new"]?.forEach(dat => {
      if (dat.type === "Xiangqi.PointItem") {
        const id = dat.data.id;
        const x = id % 10;
        const y = Math.floor(id / 10);
        let gridIdx = (y - 1) * 9 + (x - 1);
        if (Lua.evaluate("Self.role") === "black") {
          gridIdx = (10 - y) * 9 + (9 - x);
        }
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

        const [xAxis, yAxis] = convertPos(x, y);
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

  function deActivate() {
    for (const id in pieces) {
      pieces[id].selectable = false;
    }
    myPhoto.thinking = false;

    Lua.call("FinishRequestUI");
  }

  function replyToServer(sender, data) {
    ClientInstance.replyToServer("", data);
    deActivate();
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
    photo.role = value === "red" ? '<font color="red"><b>红方</b></font>' : "<b>黑方</b>"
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

  function sendDanmu(msg) {
    danmu.sendLog(msg);
    chat.append(null, {
      msg: msg,
      general: "__server", // FIXME: 基于默认读取貂蝉的数据
      userName: "",
      time: "Server",
    });
  }

  function addToLog(sender, msg) {
    log.append({ logText: msg });
  }

  function resetToInit() {
    App.quitPage();
    Lua.call("ResetClientLua");

    Mediator.notify(this, Command.BackToRoom);
  }

  function gameOver(sender, data) {
    winnerText.text = data === "red" ? "红方胜利" : "黑方胜利";
    gameOverRect.visible = true;
  }

  Component.onCompleted: {
    addCallback("Xiangqi.SyncBoard", syncBoard);
    addCallback("Xiangqi.PlayChess", playChess);
    addCallback("Xiangqi.MovePieceTo", movePieceTo);

    addCallback(Command.UpdateRequestUI, applyChange);
    addCallback(Command.ReplyToServer, replyToServer);
    addCallback(Command.MoveFocus, moveFocus);
    addCallback(Command.PropertyUpdate, propertyUpdate);
    addCallback(Command.NetStateChanged, netStateChanged);
    addCallback(Command.GameLog, addToLog);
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
