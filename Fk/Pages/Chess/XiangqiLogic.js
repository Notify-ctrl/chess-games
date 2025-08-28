// SPDX-License-Identifier: GPL-3.0-or-later

let callbacks={}

function CanMoveTo(piece, bX, bY) {
  return true;
}

const XiangqiPieces = {
  [1]: "red_rook",
  [2]: "red_knight",
  [3]: "red_bishop",
  [4]: "red_advisor",
  [5]: "red_king",
  [6]: "red_advisor",
  [7]: "red_bishop",
  [8]: "red_knight",
  [9]: "red_rook",
  [10]: "red_cannon",
  [11]: "red_cannon",
  [12]: "red_pawn",
  [13]: "red_pawn",
  [14]: "red_pawn",
  [15]: "red_pawn",
  [16]: "red_pawn",
  [-1]: "black_rook",
  [-2]: "black_knight",
  [-3]: "black_bishop",
  [-4]: "black_advisor",
  [-5]: "black_king",
  [-6]: "black_advisor",
  [-7]: "black_bishop",
  [-8]: "black_knight",
  [-9]: "black_rook",
  [-10]: "black_cannon",
  [-11]: "black_cannon",
  [-12]: "black_pawn",
  [-13]: "black_pawn",
  [-14]: "black_pawn",
  [-15]: "black_pawn",
  [-16]: "black_pawn",
}

callbacks["StartGame"] = (sender, jsonData) => {
  roomScene.isStarted = true;

  for (let i = 0; i < photoModel.count; i++) {
    const item = photoModel.get(i);
    item.ready = false;
    item.general = "";
  }
}
