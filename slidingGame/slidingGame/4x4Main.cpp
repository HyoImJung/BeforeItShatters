#define _CRT_SECURE_NO_WARNINGS
#include "Ranking.h"

int playFifteenPuzzle();

int main() {
  loadRanking("ranking.txt");
  int rank = playFifteenPuzzle();
  //(void)rank;
  printRanking();
  storeRanking("ranking.txt");
  return 0;
}
