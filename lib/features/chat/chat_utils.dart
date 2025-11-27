String buildChatId(String a, String b) {
  return a.compareTo(b) < 0 ? "$a-$b" : "$b-$a";
}

