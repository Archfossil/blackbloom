"""Turn the Silver Moons & Golden Suns wiki export into data/rules/*.json for the game.

    python tools/import_rules.py "<path to smgs-tiddlers.json>"

The wiki is the source of truth: fix a number there, export, and run this again.
Never edit the JSON by hand. Stops with an error if a page no longer has the shape it expects.
"""
import json
import re
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "data" / "rules"
ATTRIBUTES = ["STR", "DEX", "CON", "INT", "PER", "CHA", "ATT", "ESS", "WIS"]
SKILL = re.compile(r"\[\[((?:%s) \([^)\]]+\))\]\]" % "|".join(ATTRIBUTES))
NUMBERS = {"two": 2, "three": 3, "four": 4, "any three": 3}


def plain(text):
    """Wiki markup to readable text."""
    text = re.sub(r"\[\[([^\]|]+)\|[^\]]+\]\]", r"\1", text)
    text = re.sub(r"\[\[([^\]]+)\]\]", r"\1", text)
    text = re.sub(r"<[^>]+>", "", text)
    return re.sub(r"''|//|__", "", text).strip()


def tables(text):
    """Every table in the text, as lists of {column: cell}."""
    found, header = [], None
    for line in text.split("\n"):
        line = line.strip()
        if not line.startswith("|") or line.endswith("|k"):
            if not line.startswith("|"):
                header = None
            continue
        # A [[label|Page]] link hides a pipe from the column split.
        cells = [plain(c) for c in re.sub(r"\[\[([^\]|]+)\|[^\]]+\]\]", r"\1", line).strip("|h").split("|")]
        cells = [c.strip() for c in cells if c.strip()]
        if line.endswith("|h"):
            header = cells
            found.append([])
        elif header:
            found[-1].append(dict(zip(header, cells)))
    return found


def table_with(text, *columns):
    for table in tables(text):
        if table and all(c in table[0] for c in columns):
            return table
    raise SystemExit("No table with columns %s" % (columns,))


def bullets(text):
    """'* ''Name.'' words' lines as [name, words]."""
    out = []
    for name, words in re.findall(r"^\* ''([^']+?)[.:]?''\s*(.*)$", text, re.M):
        if name not in ("Age", "Size", "Skill"):
            out.append([name, plain(words)])
    return out


def section(text, heading):
    match = re.search(r"^!! %s\s*$(.*?)(?=^!! |\Z)" % re.escape(heading), text, re.M | re.S)
    if not match:
        raise SystemExit("No section '%s'" % heading)
    return match.group(1)


def heritage_skills(body):
    """(always trained, [options to choose one from]). '*' means any skill."""
    fixed, choices = [], []
    for sentence in re.findall(r"Trained in ([^\n]*?)\.(?:\s|$)", body):
        if "one more skill of your choice" in sentence:
            choices.append("*")
            continue
        head, either, tail = sentence.partition("either")
        if either:
            fixed += SKILL.findall(head)
            choices.append(SKILL.findall(tail))
        elif "your choice" in sentence:
            choices.append(SKILL.findall(sentence))
        else:
            fixed += SKILL.findall(sentence)
    return fixed, choices


def for_heritage(cell, name):
    """A Size or Speed cell for one heritage: 'Medium (Terris: Small; Borustus: Large)' -> 'Small' for Terris."""
    usual, _, exceptions = cell.partition(" (")
    for exception in filter(None, exceptions.rstrip(")").split("; ")):
        who, value = exception.split(": ")
        if name == who or name.startswith(who + " "):
            return value
    return usual


def heritages(pages):
    text = pages["Lineages"]
    # Orc and Troll are also monsters, so their lineage pages have longer names than their labels.
    page_of = dict(re.findall(r"^\| \[\[([^\]|]+)\|([^\]]+)\]\]", text, re.M))
    arrays = table_with(text, "Heritage", "STR", "BP")
    homes = {}
    for row in table_with(text, "Heritage", "Usual Homeland"):
        for name in row["Heritage"].split(", "):
            homes[name] = row["Language"]
    out = {}
    for row in table_with(text, "Lineage", "Heritages"):
        lineage = row["Lineage"]
        page = pages[page_of.get(lineage, lineage)]
        for name in row["Heritages"].split(", "):
            array = next(a for a in arrays if a["Heritage"] == name)
            heading = next(h for h in re.findall(r"^!! (.+ Heritage)\s*$", page, re.M) if h.startswith(name + " "))
            body = section(page, heading)
            fixed, choices = heritage_skills(body)
            scores = {a: int(array[a]) for a in ATTRIBUTES}
            assert sum(scores.values()) + int(array["BP"]) == 100, name
            assert fixed or choices, name
            speed = re.search(r"Your speed is (\d+) ft", body)
            out[name] = {
                "lineage": lineage, "array": scores, "bp": int(array["BP"]),
                "speed": int(speed.group(1)) if speed else int(re.match(r"\d+", for_heritage(row["Speed"], name)).group()),
                "size": "Small" if "You are Small" in body else for_heritage(row["Size"], name).split(" ")[0],
                "skills": fixed, "choices": choices, "language": homes[name],
                "traits": bullets(section(page, "Lineage Traits")) + bullets(body),
            }
    return out


def origins(pages):
    features = dict(re.findall(r"^''([\w-]+: [^']+?)\.''\s*(.*)$", pages["Origins"], re.M))
    out = {}
    for row in table_with(pages["Origins"], "Origin", "Skills", "Treasure"):
        title = next(f for f in features if f.startswith(row["Origin"] + ":"))
        out[row["Origin"]] = {
            "skills": re.findall(r"[A-Z]{3} \([^)]+\)", row["Skills"]), "treasure": row["Treasure"],
            "feature": [title.split(": ")[1], plain(features[title])],
        }
        assert len(out[row["Origin"]]["skills"]) == 2, row
    return out


def classes(pages):
    out = {}
    for name, text in pages.items():
        basics = re.search(r"^\* ''Hit Die:'' d(\d+)", text, re.M)
        if not basics or "!! Class Basics" not in text:
            continue
        line = re.search(r"^\* ''Skills:'' Trained in (any three|\w+)(.*)$", text, re.M)
        first = next(r for r in table_with(text, "Level", "Features") if r["Level"] == "1")
        source = re.search(r"^\* ''Magic Source:'' (\w+)\. Trained at level (\d)", text, re.M)
        mana = first.get("Class Mana Dice", "—")
        features = [f.strip() for f in first["Features"].split(",")]
        words = dict((n, plain(w)) for n, w in re.findall(r"^''(.+?)\.''\s*(.*)$", text, re.M))
        out[name] = {
            "hit_die": int(basics.group(1)),
            "role": re.search(r"''Role:'' (\w+)", text).group(1),
            "saves": re.findall(r"[A-Z]{3}", re.search(r"^\* ''Saves:'' Trained in (.*)$", text, re.M).group(1)),
            "skill_count": NUMBERS[line.group(1)],
            "skills": SKILL.findall(line.group(2)),
            "source": source.group(1) if source else "",
            "source_level": int(source.group(2)) if source else 0,
            "mana_dice": int(mana) if mana.isdigit() else 0,
            "features": [[f, words.get(f, "")] for f in features],
            "pitch": plain(re.search(r"^! .+\n+(.+)$", text, re.M).group(1)),
            "simple_gear": simple_gear(pages.get(name + " Gear", "")),
            "gear": catalog_gear(pages.get(name + " Gear", "")),
        }
    return out


def simple_gear(text):
    """Simple items by name. Armour carries its type and AR, shields their passive DEF."""
    out = {}
    # Tables: only those under a Simple heading. Focus tables mark the tier per row instead.
    for chunk in re.split(r"^(?=!!)", text, flags=re.M):
        simple = chunk.startswith("!!! Simple")
        for table in tables(chunk):
            for row in table:
                if not simple and row.get("Tier") != "Simple":
                    continue
                price = re.match(r"(\d+) gp", row.get("Price", ""))
                if not price:
                    continue
                item = {"price": int(price.group(1))}
                if "AR" in row:
                    item.update(armour=row["Type"], ar=int(row["AR"]))
                passive = re.search(r"\+(\d)", row.get("Passive DEF", "")) or \
                    re.search(r"Passive DEF \+(\d)", row.get("Qualities", ""))
                if passive:
                    item["shield"] = int(passive.group(1))
                if "Damage" in row and "shield" not in item:
                    item["damage"] = row["Damage"]
                out[re.sub(r" \(.*\)", "", next(iter(row.values())))] = item
    for name, price in re.findall(r"^\* ''(.+?):?'' ?(?:\(Simple, )?(\d+) gp", text, re.M):
        out.setdefault(name, {"price": int(price)})
    return out


def catalog_gear(text):
    """Every item in a class's catalogs, by name: its catalog (arsenal, armory, equipment), its tier
    (Simple, Advanced, Elite), price, and what the table says of it."""
    out = {}
    catalog, tier = "", ""
    for chunk in re.split(r"^(?=!!)", text, flags=re.M):
        head = re.match(r"^(!!!?) (.*)$", chunk, re.M)
        if head and head.group(1) == "!!":
            words = head.group(2).lower()
            catalog = next((c for c in ("arsenal", "armory", "equipment") if c in words), "")
            tier = ""
        elif head:
            tier = next((t for t in ("Simple", "Advanced", "Elite") if head.group(2).startswith(t)), tier)
        if not catalog:
            continue
        for table in tables(chunk):
            for row in table:
                price = re.match(r"(\d+) gp", row.get("Price", ""))
                row_tier = row.get("Tier", tier)
                if not price or row_tier not in ("Simple", "Advanced", "Elite"):
                    continue
                item = {"catalog": catalog, "tier": row_tier, "price": int(price.group(1))}
                if "AR" in row:
                    first = re.search(r"\d+", row["AR"])
                    item.update(armour=row["Type"], ar=int(first.group(0)) if first else 0)
                    if not row["AR"].isdigit():
                        item["ar_text"] = row["AR"]
                    if row.get("Extra", "—") != "—":
                        item["extra"] = row["Extra"]
                passive = re.search(r"\+(\d)", row.get("Passive DEF", "")) or \
                    re.search(r"Passive DEF \+(\d)", row.get("Qualities", ""))
                if passive:
                    item["shield"] = int(passive.group(1))
                    item["raised"] = row.get("Raised DEF", "")
                if "Damage" in row and "shield" not in item:
                    item["damage"] = row["Damage"]
                for column in ("Group", "Qualities", "Slots"):
                    if row.get(column, "—") not in ("—", ""):
                        item[column.lower()] = row[column]
                out[re.sub(r" \(.*\)", "", next(iter(row.values())))] = item
    return out


def average(dice):
    """'1d10+2' -> 7.5. The game never rolls: a monster's hit always deals its average."""
    match = re.fullmatch(r"(?:(\d+)d(\d+))?\+?(\d+)?", dice)
    count, sides, flat = (int(g or 0) for g in match.groups())
    return count * (sides + 1) / 2 + flat


DAMAGE = "Crush Pierce Slash Rend Cold Curse Disruption Eldritch Heat Psychic Radiant Shock Soul Toxic".split()


def reactions(text):
    """Damage types a monster is vulnerable to, resists or is immune to. Conditions are left out.
    Resistances that magic gets round are kept apart, as resists_mundane."""
    out = {}
    for label in ("Vulnerable", "Resists", "Immune"):
        found = re.search(r"''%s:'' (.*?)(?=''|$)" % label, text, re.M)
        for part in found.group(1).split(";") if found else []:
            kinds = [d for d in DAMAGE if re.search(r"\b%s\b" % d, plain(part))]
            if kinds:
                out.setdefault(label.lower() + ("_mundane" if "unless" in part else ""), []).extend(kinds)
                if "unless" in part and "silvered" in part:
                    out["silver_bites"] = True  # a silvered weapon gets through as well as magic
    return out


AFFINITIES = ("Air Arcane Body Cold Earth Electric Fire Holy Metal Mind Radiant Realm Sonic Spirit Toxic Umbra "
              "Void Water").split()
QUALITIES = ("Junk", "Low", "Good", "High", "Amazing")


def harvest(text):
    """Its Spoils' Harvest line: the Affinity Materials it can be cut for, and the best quality. {} for nothing."""
    found = re.search(r"''Harvest:''\s*(.*?)(?:''Carries|$)", text, re.M)
    if not found:
        return {}
    line = plain(found.group(1))
    best = re.search(r"best quality (\w+)", line)
    kinds = [a for a in AFFINITIES if re.search(r"\b%s\b" % a, line.split("(")[0])]
    if not kinds or not best:
        return {}
    assert best.group(1) in QUALITIES, line
    return {"harvest": kinds, "harvest_best": best.group(1)}


def monsters(pages):
    out = {}
    for row in table_with(pages["Monster Index"], "Level", "Monster", "Role"):
        text = pages[row["Monster"]]
        body = table_with(text, "HP", "DEF", "ATK")[0]
        attacks = [{"name": name, "ap": int(ap), "damage": average(dice), "type": kind} for name, ap, dice, kind in
                   re.findall(r"^''([^'(]+?) \((\d) AP\)\.'' (\d+d\d+(?:\+\d+)?|\d+) (\w+)", text, re.M)]
        # A few only cast or grapple: they come in without an attack rather than with a guess.
        out[row["Monster"]] = {
            "level": int(row["Level"]), "role": row["Role"], "type": row["Type"], "size": row["Size"],
            "hp": int(body["HP"]), "def": int(body["DEF"]), "atk": int(body["ATK"]), "attacks": attacks,
            **reactions(text), **harvest(text),
        }
    return out


def main():
    source = Path(sys.argv[1])
    pages = {t["title"]: t.get("text", "") for t in json.loads(source.read_text(encoding="utf-8"))}
    skills = sorted(t for t in pages if re.fullmatch(r"(?:%s) \(.+\)" % "|".join(ATTRIBUTES), t))
    languages = table_with(pages["INT (Language)"], "Language", "Where it's spoken")
    colours = re.findall(r"^\| ''(\w+)'' \|", pages["Alignment"], re.M)
    factions = table_with(pages["Factions"], "Colour", "Faction", "Favours")
    assert len(colours) == 10 and len(factions) == 30, (len(colours), len(factions))
    files = {
        "heritages": heritages(pages), "origins": origins(pages), "classes": classes(pages), "monsters": monsters(pages),
        "lists": {
            "skills": skills, "colours": colours,
            "languages": [r["Language"] for r in languages if r["Language"] != "Madaic"],
            "factions": [{k.lower(): v for k, v in f.items()} for f in factions],
        },
    }
    for name, c in files["classes"].items():
        assert set(c["skills"]) <= set(skills), name
    OUT.mkdir(parents=True, exist_ok=True)
    for name, data in files.items():
        (OUT / (name + ".json")).write_text(json.dumps(data, indent="\t", ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
        print("%s: %d entries" % (name, len(data)))


main()
