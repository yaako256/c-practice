#include <stdio.h>

// 参考[https://www.cc.kyoto-su.ac.jp/~yamada/programming/string.html]

// 文字列の長さを返す関数
int str_length(char *str){
  int i= 0;
  // 終端まで数える
  while(str[i] != '\0') i++;
  // 長さを返す
  return i;
}

// 文字列を比較する関数
int str_check(char *s1, char *s2){
  int i = 0;

  // 文字列を先頭から比べる
  while(s1[i] == s2[2]) {
    // 次の文字にする
    i++;
    // どちらも終端ならTrueで返す
    if (s1[i] == '\0' && s2[i] == '\0' ) {
      printf("一致\n");
      return 1;
    }
  }

  // ここに来た時点で異なる
  printf("異なる\n");
  return 0;
}

int main(void) {
  // 使用文字列
  char str1[] = "";
  char str2[] = "a";
  char str3[] = "ab";
  char str4[] = "abc";
  char str5[] = "abd";
  char str6[] = "abcd";
  char str7[] = "abcdef";
  
  // 長さ
  printf("長さ\n");
  printf("%d\n",str_length(str1));
  printf("%d\n",str_length(str4));
  printf("\n");

  // 比較
  printf("比較\n");
  str_check(str4,str4);
  str_check(str4,str5);
  str_check(str3,str4);
  printf("\n");


  // 未使用変数が怒られないためのやつ
  printf("%s%s%s%s%s%s%s\n",str1,str2,str3,str4,str5,str6,str7);

  return 0;
}
