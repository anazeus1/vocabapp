class Word {
  String english;
  String german;
  String article;
  String plural;
  String type;

  Word(this.english, this.german, this.article, this.plural, this.type);

  String get displayText {
    if (type == "Noun") {
      return article + " " + german + " | die " + plural;
    } else if (type == "Verb") {
      return german + " | " + article + " " + plural;
    } else {
      return german;
    }
  }
}
