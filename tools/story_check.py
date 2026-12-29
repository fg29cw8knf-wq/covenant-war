#!/usr/bin/env python3
"""The continuity reader (29 December 2026). Gary: "player says a notary you. But
Corin never mentioned that", and "when you ask to read the letter he never gives
you the letter and you never read anything". The bot had passed both.

Reads what a play-through showed the player, in the order it was shown (the
playtest bot's record/<part>.jsonl), and says where it doesn't follow:
  - the player's character uses a word that belongs to the story (it's rare, and
    somebody else says it later in the same scene) before anyone's said it;
  - the player asks for something (docs/critic/facts.json, `asks`) and it never comes;
  - an answer is picked and nobody answers it;
  - something's said that isn't true in the story (facts.json, `never`).

  python3 tools/story_check.py <record.jsonl> [...]     # ends "STORY CHECK: ok" or the faults
  python3 tools/story_check.py --plant                  # faults on purpose: it has to find them
"""
import collections
import glob
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORD = re.compile(r"[a-z][a-z'’]{3,}")
SOON = 45      # how many things shown on from the hero's word someone else has to say it


def _common():
    try:
        return set(open(os.path.join(REPO, "docs", "critic", "common_words.txt")).read().split())
    except OSError:
        return set()


COMMON = _common()


def stem(w):
    w = w.replace("’", "'").split("'")[0]
    for end in ("ies", "es", "s"):
        if w.endswith(end) and len(w) - len(end) > 3:
            return w[:-len(end)] + ("y" if end == "ies" else "")
    return w


def words(t):
    return [stem(w) for w in WORD.findall(re.sub(r"\[/?[^\]]*\]", "", t.lower()))]


# What's been heard before a part begins, when it's played by itself (the bot
# plays each on its own): what everybody but the hero says in the story up to it.
A = ["scripts/story/white_sky.gd", "scripts/world/areas/ashford_p1.gd", "scripts/world/areas/ashford.gd", "scripts/world/areas/ashford_day.gd"]
N = A + ["scripts/world/areas/ashford_night.gd", "scripts/story/story_film.gd"]
T = N + ["scripts/world/areas/thornwood.gd", "scripts/world/thornwood_shelter.gd"]
BEFORE = {"lantern_night": A, "evening_order": A, "thornwood": N, "chapter1": T, "side_stories": T + ["scripts/world/areas/solhaven.gd", "scripts/world/areas/solhaven/*.gd"]}
# (a stand for the films, which picks answers with no story round them)
NOT_READ = ("story_films",)
SAYS = re.compile(r'"who": "(\w+)", "say": "((?:[^"\\]|\\.)*)"|(?:Cine\.say|_say)\(w, "(\w*)", "((?:[^"\\]|\\.)*)"')


def heard_before(part):
    got = set()
    for pat in BEFORE.get(part, []):
        for f in glob.glob(os.path.join(REPO, pat)):
            for m in SAYS.finditer(open(f, errors="replace").read()):
                if (m[1] or m[3] or "") != "player":
                    got.update(words(m[2] or m[4] or ""))
    return got


def corpus():
    n = collections.Counter()
    for f in glob.glob(os.path.join(REPO, "scripts", "**", "*.gd"), recursive=True):
        for m in re.finditer(r'"say": "((?:[^"\\]|\\.)*)"|Cine\.say\(w, "\w*", "((?:[^"\\]|\\.)*)"', open(f, errors="replace").read()):
            n.update(set(words(m[1] or m[2] or "")))
    return n


def shown(ev):
    """(who, what) for each piece of words an event showed."""
    k = ev.get("kind", "")
    if k in ("line", "subtitle"):
        return [(ev.get("who", ""), ev.get("text", ""))]
    if k == "choice":
        return [("?", o) for o in ev.get("options", [])]
    if k == "picked":
        return [("?", ev.get("text", ""))]
    return [("the game", ev.get("text", ""))] if ev.get("text") else []


def check(events, facts, freq, hero, before=()):
    out = []
    heard = set(before)
    # (everyday words aren't the story's: docs/critic/common_words.txt, the nine
    # thousand commonest in English)
    knows = set(stem(w) for w in facts.get("hero_knows", [])) | COMMON
    told = set()
    for i, ev in enumerate(events):
        k = ev.get("kind", "")
        for who, text in shown(ev):
            if not text:
                continue
            mine = who == "?" or who.split(" (")[0] == hero
            thought = text.strip().startswith("[i]")
            for f in facts.get("never", []):
                m = re.search(f["words"], text, re.I)
                if m and (not f.get("near") or re.search(f["near"], text, re.I)):
                    out.append('"%s" isn\'t so: %s' % (text[:90], f["why"]))
            if mine and not thought:
                for w in dict.fromkeys(words(text)):
                    if w in heard or w in knows or w in told or not 1 <= freq.get(w, 0) <= 14:
                        continue
                    # somebody else's word, said only after he's used it
                    for j in range(i + 1, min(len(events), i + SOON)):
                        if any(w in words(t) for o, t in shown(events[j]) if o not in ("?", hero, "the game", "")):
                            told.add(w)
                            out.append('the player says "%s" ("%s") before anyone has; %s says it after' % (w, text[:70], next(o for o, t in shown(events[j]) if w in words(t))))
                            break
            if not mine or who != "?":
                heard.update(words(text))
        if k == "picked":
            said = ev.get("text", "")
            for a in facts.get("asks", []):
                if re.search(a["hero"], said, re.I) and not any(e.get("kind") == a["then"] for e in events[i + 1:i + 1 + a["within"]]):
                    out.append('"%s": %s' % (said[:80], a["why"]))
            after = [e for e in events[i + 1:i + 7] if e.get("kind") in ("line", "subtitle", "choice", "letter", "duel", "cutscene", "title card", "objective", "talk", "free to move")]
            if after and after[0].get("kind") == "choice" and after[0].get("options") and said and ": " not in said and said not in facts.get("not_talk", []):
                out.append('"%s" is picked, and more questions come up with nobody having answered it' % said[:80])
    return out


def read(path):
    ev = []
    for ln in open(path, errors="replace"):
        try:
            ev.append(json.loads(ln))
        except ValueError:
            pass
    return ev


def hero_of(events):
    # (the name they typed: whoever the picked answers are said back by)
    n = collections.Counter()
    for i, e in enumerate(events):
        if e.get("kind") == "picked":
            for f in events[i + 1:i + 4]:
                if f.get("kind") in ("line", "subtitle") and f.get("text", "").strip() == e.get("text", "").strip():
                    n[f.get("who", "")] += 3
    for e in events:
        if e.get("who") in ("Rowan", "Sprout", "Ash"):
            n[e["who"]] += 1
    return n.most_common(1)[0][0] if n else "Rowan"


def plant(facts, freq):
    freq = collections.Counter(freq)
    freq["notary"] = 6
    ev = [dict(kind="line", who="Corin", text="My way out of this mud-hole!"),
          dict(kind="line", who="Rowan", text="A notary. You."),
          dict(kind="line", who="Corin", text="You're looking at the next Notary of Ironvault."),
          dict(kind="choice", options=["Give it here. Let me read it.", "When do you go?"]),
          dict(kind="picked", text="Give it here. Let me read it."),
          dict(kind="line", who="Corin", text="Mind the seal."),
          dict(kind="choice", options=["When do you go?"]),
          dict(kind="picked", text="When do you go?"),
          dict(kind="choice", options=["Why?"]),
          dict(kind="line", who="Bram", text="Top hook's yours, Sprout. It always has been.")]
    got = check(ev, facts, freq, "Rowan")
    want = [("a word the player can't know yet", "notary"), ("a letter asked for and never shown", "never shown it"),
            ("an answer nobody answers", "nobody having answered"), ("something that isn't so", "isn't so")]
    found = 0
    for what, sign in want:
        if any(sign in g for g in got):
            found += 1
        else:
            print("PLANTED and missed: " + what)
    print("PLANTED: found %d of %d" % (found, len(want)))
    return found == len(want)


def main():
    facts = json.load(open(os.path.join(REPO, "docs", "critic", "facts.json")))
    freq = corpus()
    ok = True
    args = sys.argv[1:]
    if "--plant" in args:
        ok = plant(facts, freq)
        args.remove("--plant")
    faults = []
    seen = 0
    for p in args:
        files = sorted(glob.glob(os.path.join(p, "*.jsonl"))) if os.path.isdir(p) else [p]
        for f in files:
            part = os.path.splitext(os.path.basename(f))[0]
            if part in NOT_READ:
                continue
            ev = read(f)
            seen += len(ev)
            for x in check(ev, facts, freq, hero_of(ev), heard_before(part)):
                line = "%s: %s" % (part, x)
                if line not in faults:
                    faults.append(line)
    print("STORY CHECK: %s (%d things shown)" % ("ok" if not faults and ok else "%d faults" % (len(faults) + (0 if ok else 1)), seen))
    for f in faults:
        print("  FAULT " + f)
    return 0 if ok and not faults else 1


if __name__ == "__main__":
    sys.exit(main())
