String pascal(String snake) =>
    [for (final word in snake.split('_')) word[0].toUpperCase() + word.substring(1)].join();

String camel(String snake) {
  final text = pascal(snake);
  return text[0].toLowerCase() + text.substring(1);
}

/// user_profile to "User profile".
String spaced(String snake) {
  final text = snake.replaceAll('_', ' ');
  return text[0].toUpperCase() + text.substring(1);
}
