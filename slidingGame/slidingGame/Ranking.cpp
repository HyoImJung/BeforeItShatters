#define _CRT_SECURE_NO_WARNINGS
#include "Ranking.h"

#define NUM_MVP 5

static PlayInfo MVP[NUM_MVP];   // 랭킹 배열
static int nMVP = NUM_MVP;      // 랭킹 배열의 길이

static void initRanking() {
  PlayInfo noname = { "C++좋아요", 1000, 1000.0 };
  for (int i = 0; i < nMVP; i++) {
    MVP[i] = noname;
  }
}

void loadRanking(const char* fname) {
  FILE* fp = std::fopen(fname, "r");
  if (fp == nullptr) {
    initRanking();
    return;
  }

  for (int i = 0; i < nMVP; i++) {
    if (std::fscanf(fp, "%d %199s %lf", &MVP[i].nMove, MVP[i].name, &MVP[i].tElapsed) != 3) {
      // 파일 형식이 불완전하면 나머지는 기본값으로 채움
      PlayInfo noname = { "C++좋아요", 1000, 1000.0 };
      MVP[i] = noname;
    }
  }
  std::fclose(fp);
}

void storeRanking(const char* fname) {
  FILE* fp = std::fopen(fname, "w");
  if (fp == nullptr) return;

  for (int i = 0; i < nMVP; i++) {
    std::fprintf(fp, "%4d %-16s %-5.1f\n", MVP[i].nMove, MVP[i].name, MVP[i].tElapsed);
  }
  std::fclose(fp);
}

void printRanking() {
  for (int i = 0; i < nMVP; i++) {
    std::printf(" [%2d위]  %4d  %-16s %5.1f\n", i + 1, MVP[i].nMove, MVP[i].name, MVP[i].tElapsed);
  }
}

int addRanking(int nMove, double tElap) {
  if (nMove < MVP[nMVP - 1].nMove) {
    int pos = nMVP - 1;
    for (; pos > 0; pos--) {
      if (nMove >= MVP[pos - 1].nMove) break;
      MVP[pos] = MVP[pos - 1];
    }

    MVP[pos].nMove = nMove;
    MVP[pos].tElapsed = tElap;

    std::printf(" %d위입니다. 이름을 입력하세요: ", pos + 1);
    std::scanf("%199s", MVP[pos].name);
    return pos + 1;
  }
  return 0;
}
