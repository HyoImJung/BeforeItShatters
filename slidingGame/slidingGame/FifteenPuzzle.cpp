#define _CRT_SECURE_NO_WARNINGS
#include "Ranking.h"

#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <thread>
#include <chrono>

#ifdef _WIN32
#include <conio.h>
#else
#include <termios.h>
#include <unistd.h>
#endif

#define DIM 4    // 4x4 퍼즐

enum Direction { Left = 75, Right = 77, Up = 72, Down = 80 };
static int DirKey[4] = { Left, Right, Up, Down };
static int map[DIM][DIM];    // 퍼즐 맵
static int x, y;             // 빈 칸의 위치 (행:y, 열:x)
static int nMove;            // 이동한 횟수
static clock_t tStart;       // 기준 시각

class Position {  // Position 클래스
public:
  int row;
  int col;

  Position(int r = 0, int c = 0) : row(r), col(c) {}

  Position operator+(const Position& rhs) const {
    return Position(row + rhs.row, col + rhs.col);
  }

  Position& operator+=(const Position& rhs) {
    row += rhs.row;
    col += rhs.col;
    return *this;
  }

  bool operator==(const Position& rhs)const {
    return row == rhs.row && col == rhs.col;
  }
};

#ifndef _WIN32
static int getch_portable() {
  termios oldt{};
  termios newt{};
  tcgetattr(STDIN_FILENO, &oldt);
  newt = oldt;
  newt.c_lflag &= static_cast<unsigned>(~(ICANON | ECHO));
  tcsetattr(STDIN_FILENO, TCSANOW, &newt);
  int ch = getchar();
  tcsetattr(STDIN_FILENO, TCSANOW, &oldt);
  return ch;
}

static int getche_portable() {
  int ch = getch_portable();
  if (ch != EOF) {
    putchar(ch);
    fflush(stdout);
  }
  return ch;
}
#else
static int getch_portable() { return _getch(); }
static int getche_portable() { return _getche(); }
#endif

static void sleep_ms(int ms) {
  std::this_thread::sleep_for(std::chrono::milliseconds(ms));
}

static void clearScreen() {
#ifdef _WIN32
  std::system("cls");
#else
  std::printf("\033[2J\033[H");
#endif
}

static void init() {
  for (int i = 0; i < DIM * DIM - 1; i++)
    map[i / DIM][i % DIM] = i + 1;
  map[DIM - 1][DIM - 1] = 0;
  x = DIM - 1;
  y = DIM - 1;

  std::srand(static_cast<unsigned>(std::time(nullptr)));
  tStart = std::clock();
  nMove = 0;
}

static void display() {
  clearScreen();
  std::printf("\tFifteen Puzzle\n\t");
  std::printf("--------------\n\t");
  for (int r = 0; r < DIM; r++) {
    for (int c = 0; c < DIM; c++) {
      if (map[r][c] > 0)
        std::printf("%3d", map[r][c]);
      else
        std::printf("   ");
    }
    std::printf("\n\t");
  }
  std::printf("--------------\n\t");
  clock_t t1 = std::clock();
  double d = static_cast<double>(t1 - tStart) / CLOCKS_PER_SEC;
  std::printf("\n\t이동 횟수:%6d\n\t소요 시간:%6.1f\n\n", nMove, d);
}

static bool move(int dir) {

  if (dir == Right && x > 0) {
    map[y][x] = map[y][x - 1];
    map[y][--x] = 0;
  }
  else if (dir == Left && x < DIM - 1) {
    map[y][x] = map[y][x + 1];
    map[y][++x] = 0;
  }
  else if (dir == Up && y < DIM - 1) {
    map[y][x] = map[y + 1][x];
    map[++y][x] = 0;
  }
  else if (dir == Down && y > 0) {
    map[y][x] = map[y - 1][x];
    map[--y][x] = 0;
  }
  else {
    return false;
  }

  nMove++;
  return true;
}

static void shuffle(int nShuffle) {
  for (int i = 0; i < nShuffle; i++) {
    int key = DirKey[std::rand() % 4];
    if (!move(key)) {
      i--;
      continue;
    }
    display();
    sleep_ms(50);
  }
}

static bool isDone() {
  for (int r = 0; r < DIM; r++) {
    for (int c = 0; c < DIM; c++) {
      if (map[r][c] != r * DIM + c + 1)
        return (r == DIM - 1) && (c == DIM - 1);
    }
  }
  return true;
}

static int getDirKey() {
#ifdef _WIN32
  return getche_portable() == 224 ? getche_portable() : 0;
#else
  int ch = getch_portable();
  if (ch == '\n' || ch == '\r') return 0;
  if (ch == 27) {
    int ch2 = getch_portable();
    int ch3 = getch_portable();
    if (ch2 == '[') {
      if (ch3 == 'D') return Left;
      if (ch3 == 'C') return Right;
      if (ch3 == 'A') return Up;
      if (ch3 == 'B') return Down;
    }
  }
  return 0;
#endif
}

int playFifteenPuzzle() {
  init();
  display();
  printRanking();
  std::printf("\n 퍼즐을 섞어주세요(엔터) ...");
  getche_portable();
  shuffle(20);
  std::printf("\n 게임이 시작됩니다...");
  getche_portable();

  nMove = 0;
  tStart = std::clock();
  while (!isDone()) {
    move(getDirKey());
    display();
  }
  clock_t t1 = std::clock();
  double d = static_cast<double>(t1 - tStart) / CLOCKS_PER_SEC;
  return addRanking(nMove, d);
}
