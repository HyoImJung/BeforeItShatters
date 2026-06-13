#define _CRT_SECURE_NO_WARNINGS
#ifndef RANKING_FIXED_H
#define RANKING_FIXED_H

#include <cstdio>

struct PlayInfo {
  char name[200];   // 선수의 이름
  int nMove;        // 퍼즐 조각을 움직인 횟수
  double tElapsed;  // 경기 소요 시간
};

void loadRanking(const char* filename);
void storeRanking(const char* filename);
void printRanking();
int addRanking(int nMove, double tElap);

#endif
