class Note {
  String text;
  bool isPinned;
  String tag;

  Note({
    required this.text,
    this.isPinned = false,
    this.tag = 'General',
  });
}
