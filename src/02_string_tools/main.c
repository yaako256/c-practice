#include <stdio.h>
#include <assert.h>

// 参考[https://www.cc.kyoto-su.ac.jp/~yamada/programming/string.html]

// 文字列の長さを返す関数
int str_length(const char *str){
  int i= 0;
  // 終端まで数える
  while(str[i] != '\0') i++;
  // 長さを返す
  return i;
}

// 文字列を比較する関数
int str_check(const char *s1, const char *s2){
  int i = 0;

  // 文字列を先頭から比べる
  while(s1[i] == s2[i]) {
    // どちらも終端ならTrueで返す: 1
    if (s1[i] == '\0' && s2[i] == '\0' ) {
      return 1;
    }

    // 次の文字にする
    i++;
  }

  // ここに来た時点で異なる: 0
  return 0;
}


// 文字列をコピーする関数
int str_copy(char *s, char *o, size_t size){
  // サイズが0なら何も書き込まずに返す
  if (size == 0) return 1;

  // コピー
  size_t i = 0;
  while(i < size) {    
    // コピー
    o[i] = s[i];

    // 最後だったら抜ける
    if (s[i] == '\0') {
    
    // 切れていない: 0
    return 0;
    }

    // 次の文字にする
    i++;
  }

  // 終端を上書き (最後余分に次の文字に送った分を-1)
  o[i - 1] = '\0';
  
  // 返す
  return 1;
}


// 文字列を逆順にする関数
void str_return(char *s){
  // 一時保存
  char tmp;

  // 長さ取得
  int size = str_length(s);

  int i = 0;
  int right = size - 1;
  // 入れ替える
  while(i < right) {
    tmp = s[i];
    s[i] = s[right];
    s[right] = tmp;
    i++;
    right = size - i - 1;
  }

  return;
}


// 単語数を数える関数
int str_word(const char *s){
  // 単語の中にいるか
  int is_in_word = 0;
  // 単語数
  int word = 0;
  // 何文字目か
  int i = 0;

  // 終端まで実行
  while(s[i] != '\0') {
    do{
      if(s[i] == ' ') {
        is_in_word = 0;
        break;
      }

      if(is_in_word == 0){
        is_in_word = 1;
        word++;
        break;
      }
    }while(0);
    i++;
  }

  return word;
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
  char str8[] = "  a  bc ";
  
  // 長さ
  printf("長さ\n");
  assert(str_length(str1) == 0);
  assert(str_length(str4) == 3);
  printf("\n");

  // 比較
  printf("比較\n");
  assert(str_check(str4,str4) == 1);
  assert(str_check(str4,str5) == 0);
  assert(str_check(str3,str4) == 0);
  printf("\n");

  // コピー
  printf("コピー\n");
  char a[4];
  assert(str_copy(str7, a , sizeof a) == 1);
  assert(str_check(a,"abc") == 1);
  char b[4];
  assert(str_copy(str4,b, sizeof b) == 0);
  assert(str_check(b,"abc") == 1);
  char c[] = "a";
  assert(str_copy(str7,c, 0) == 1);
  assert(str_check(c,"a") == 1);
  printf("\n");

  // 逆順
  printf("逆順\n");
  str_return(str1);
  assert(str_check(str1,"") == 1);
  str_return(str2);
  assert(str_check(str2,"a") == 1);
  str_return(str6);
  assert(str_check(str6,"dcba") == 1);
  printf("\n");

  // 単語
  printf("単語\n");
  assert(str_word(str1) == 0);
  assert(str_word(str8) == 2);
  printf("\n");



  // 未使用変数が怒られないためのやつ
  printf("%s%s%s%s%s%s%s\n",str1,str2,str3,str4,str5,str6,str7);

  return 0;
}
