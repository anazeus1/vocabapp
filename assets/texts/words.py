"""Print translated noun and verb lists from a German vocabulary file.

A standalone `end` line marks the end of the vocabulary list.

Usage: python3 words.py path/to/post.txt
"""
import sys

from translate import Translator


def transformToList(path):
    translator = Translator(from_lang="de", to_lang="en")

    nouns = []
    verbs = []
    with open(path, "r", encoding="utf-8") as source:
        for line in source:
            if line.strip() == "end":
                break
            words = [part.replace(",", "") for part in line.split()]
            if not words or not words[0]:
                continue
            words.append(translator.translate(words[0]))
            if words[0][0].isupper():
                nouns.append(words)
            else:
                verbs.append(words)
    return nouns, verbs


def convertToClass(words):
    for word in words:

        print('Word("{}","{}","{}","{}"),'.format(
            word[3], word[0], word[1], word[2]))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python3 words.py path/to/post.txt")
    nouns, verbs = transformToList(sys.argv[1])
    print(nouns, verbs)
