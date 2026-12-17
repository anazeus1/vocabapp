"""Print translated noun and verb lists from a German vocabulary file.

A standalone `end` line marks the end of the vocabulary list.
"""
import argparse


def transformToList(path):
    from translate import Translator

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


def main():
    parser = argparse.ArgumentParser(
        description="Print translated noun and verb lists from a German vocabulary file."
    )
    parser.add_argument("path", help="path to the UTF-8 vocabulary list")
    args = parser.parse_args()
    try:
        nouns, verbs = transformToList(args.path)
    except ModuleNotFoundError as error:
        if error.name != "translate":
            raise
        parser.exit(1, "Missing translator. Install it with: python3 -m pip install translate\n")
    print(nouns, verbs)


if __name__ == "__main__":
    main()
