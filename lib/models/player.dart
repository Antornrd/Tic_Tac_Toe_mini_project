import 'package:flutter/material.dart';

class Player {
static String p1 = "X";
static String p2 = "O";

static bool player1 = true;
static bool finished = false;
static bool completed = false;

static int p1Score = 0;
static int p2Score = 0;
static int drawScore = 0;

static List<List<String>> matrix = List.generate(3, (_) => List.filled(3, ""));
static List<List<Color>> cardColors =
List.generate(3, (_) => List.filled(3, Colors.blueGrey));

static int count = 0;
static bool winner = false;
static bool draw = false;

static void resetStaticData() {
p1Score = 0;
p2Score = 0;
drawScore = 0;
completed = false;
finished = false;
matrix = List.generate(3, (_) => List.filled(3, ""));
cardColors =
List.generate(3, (_) => List.filled(3, Colors.blueGrey));
count = 0;
}

static void resetData1() {
finished = false;
matrix = List.generate(3, (_) => List.filled(3, ""));
cardColors =
List.generate(3, (_) => List.filled(3, Colors.blueGrey));
}

void updateMatrix(int x, int y) {
matrix[x][y] = player1 ? p1 : p2;
count++;
}

bool checkWinner(int x, int y) {
String player = player1 ? p1 : p2;


return // horizontales
    matrix[x].every((v) => v == player) ||
    // verticales
    matrix.every((row) => row[y] == player) ||
    // diagonale
    (x == y && matrix.every((row) => row[matrix.indexOf(row)] == player)) ||
    // anti diagonale
    (x + y == 2 &&
        matrix.every((row) => row[2 - matrix.indexOf(row)] == player));


}

static void updateScores() {
if (winner) {
p1Score += player1 ? 3 : 0;
p2Score += !player1 ? 3 : 0;
winner = false;
}


if (draw) {
  p1Score++;
  p2Score++;
  draw = false;
}


}

static void changeProfileCardColor() {
player1 = !player1;
}
}
