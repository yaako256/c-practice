// 数当てゲーム
// 1 から 100 までの数を当てる。Ctrl+D でいつでも終われる

#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define NUMBER_MIN 1
#define NUMBER_MAX 100
#define LINE_SIZE 32

// 1行読み、末尾の改行を取り除く。入力が終わっていたら false を返す
static bool read_line(char *line, int size) {
  if (fgets(line, size, stdin) == NULL) {
    return false;
  }

  char *newline = strchr(line, '\n');
  if (newline != NULL) {
    *newline = '\0';
  }
  else {
    // 長すぎて読み残した分を捨てる。残すと、次の入力として読まれてしまう
    int c;
    do {
      c = getchar();
    } while (c != '\n' && c != EOF);
  }
  return true;
}

// 文字列を、範囲の中の整数に変える。できなければ false を返し、number は変えない
static bool parse_number(const char *text, int *number) {
  char *end;
  long value = strtol(text, &end, 10);

  // 1文字も読めなかった ("abc")、または後ろに余りがある ("12abc")
  if (end == text || *end != '\0') {
    return false;
  }
  if (value < NUMBER_MIN || value > NUMBER_MAX) {
    return false;
  }

  *number = (int)value;
  return true;
}

// 1回遊ぶ。途中で入力が終わったら false を返す
static bool play(void) {
  int answer = NUMBER_MIN + rand() % (NUMBER_MAX - NUMBER_MIN + 1);
  int count = 0;
  char line[LINE_SIZE];

  printf("%d から %d までの数を当ててください\n", NUMBER_MIN, NUMBER_MAX);

  while (true) {
    printf("> ");
    fflush(stdout);
    if (!read_line(line, sizeof line)) {
      return false;
    }

    int guess;
    if (!parse_number(line, &guess)) {
      printf("%d から %d までの整数を入れてください\n", NUMBER_MIN, NUMBER_MAX);
      continue;
    }

    count++;
    if (guess < answer) {
      printf("もっと大きいです\n");
    }
    else if (guess > answer) {
      printf("もっと小さいです\n");
    }
    else {
      printf("当たり! %d 回で当てました\n", count);
      return true;
    }
  }
}

// もう一度遊ぶかを聞く
static bool ask_again(void) {
  char line[LINE_SIZE];

  printf("もう一度遊びますか? (y/n) > ");
  fflush(stdout);
  return read_line(line, sizeof line) && (strcmp(line, "y") == 0 || strcmp(line, "Y") == 0);
}

int main(void) {
  // 毎回違う数にするため、今の時刻を乱数の種にする
  srand((unsigned int)time(NULL));

  while (play() && ask_again()) {
  }

  printf("\n終わります\n");
  return 0;
}
