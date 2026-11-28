"""Turn a German word list (assets/texts/post.txt) into Dart Word(...) lines.

Usage: python3 words.py path/to/post.txt
"""
import sys

from translate import Translator


def transformToList(path):
    translator = Translator(from_lang="de", to_lang="en")

    f = open(path, "r", encoding="utf-8")
    words = []
    nouns = []
    verbs = []
    o = "&"
    while(o):
        o = f.readline()
        line = o.split(" ")
        result = map(remove, line)
        words = list(result)
        translation = translator.translate(words[0])
        words.append(translation)
        if(words[0][0].isupper()):
            nouns.append(words)
        else:
            verbs.append(words)
    return nouns, words


def remove(word):
    a = word.replace(",", "")
    b = a.replace("\n", "")
    return b


def convertToClass(words):
    for word in words:

        print('Word("{}","{}","{}","{}"),'.format(
            word[3], word[0], word[1], word[2]))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python3 words.py path/to/post.txt")
    a, b = transformToList(sys.argv[1])
    print(a, b)
