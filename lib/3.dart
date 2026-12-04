void main() {
  a("abc");
  a("xyz");
  print(sum(1, 2));
}

void a(String x) {
  print("A $x");
}


int sum(int a, int b) {
  return a + b;
}