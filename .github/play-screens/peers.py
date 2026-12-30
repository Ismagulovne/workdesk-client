"""Вымышленные компьютеры в «Последних сеансах» для снимков Google Play.
python3 peers.py ru|kk|en <ID демо> <real.toml> <папка>  — файлы <id>.toml на основе настоящего
python3 peers.py --name ru|kk|en                         — имя демо-компьютера (для долгого нажатия)
Первый в списке - настоящий демо-компьютер (в сети), остальные выдуманные (не в сети)."""
import json
import os
import re
import sys

PEERS = {
    "ru": ["Бухгалтерия", "Касса 2", "Сервер 1С", "Склад", "Ноутбук директора"],
    "kk": ["Бухгалтерия", "Касса 2", "1С сервері", "Қойма", "Директордың ноутбугі"],
    "en": ["Accounting", "Cash desk 2", "1C Server", "Warehouse", "Director's laptop"],
}
# id, пользователь, имя компьютера, система (первый - для настоящего демо-компьютера)
INFO = [
    (None, "buh", "BUH-PC", "Linux"),
    ("482915307", "kassa", "KASSA-02", "Windows"),
    ("517300248", "admin", "SRV-1C", "Windows"),
    ("390664152", "sklad", "SKLAD-PC", "Windows"),
    ("1204837765", "director", "MacBook-Air", "Mac OS"),
]


def q(v):
    return json.dumps(v, ensure_ascii=False)


def set_key(text, section, key, value):
    lines = text.splitlines()
    head = f"[{section}]"
    if head not in [ln.strip() for ln in lines]:
        return text.rstrip("\n") + f"\n\n{head}\n{key} = {q(value)}\n"
    out, cur, done = [], None, False
    for ln in lines:
        s = ln.strip()
        if s.startswith("[") and s.endswith("]"):
            if cur == section and not done:
                out.append(f"{key} = {q(value)}")
                done = True
            cur = s[1:-1]
            out.append(ln)
            continue
        if cur == section and re.match(rf"^{re.escape(key)}\s*=", s):
            out.append(f"{key} = {q(value)}")
            done = True
            continue
        out.append(ln)
    if cur == section and not done:
        out.append(f"{key} = {q(value)}")
    return "\n".join(out) + "\n"


def drop_password(text):
    out, skip = [], False
    for ln in text.splitlines():
        s = ln.strip()
        if skip:
            skip = "]" not in s
            continue
        if re.match(r"^password\s*=", s):
            out.append("password = []")
            skip = "[" in s and "]" not in s
            continue
        out.append(ln)
    return "\n".join(out) + "\n"


def main():
    if sys.argv[1] == "--name":
        print(PEERS[sys.argv[2]][0])
        return
    lang, real_id, real, outdir = sys.argv[1:5]
    os.makedirs(outdir, exist_ok=True)
    order = []
    base = open(real, encoding="utf-8").read()
    for i, (alias, (pid, user, host, plat)) in enumerate(zip(PEERS[lang], INFO)):
        t = base if pid is None else drop_password(base)
        t = set_key(t, "options", "alias", alias)
        t = set_key(t, "info", "username", user)
        t = set_key(t, "info", "hostname", host)
        t = set_key(t, "info", "platform", plat)
        name = f"{real_id}.toml" if pid is None else f"{pid}.toml"
        with open(os.path.join(outdir, name), "w", encoding="utf-8") as f:
            f.write(t)
        order.append(name)
        print("peer", name, alias)
    # порядок в списке «последних» (сверху вниз); файлы кладутся в обратном порядке
    with open(os.path.join(outdir, "..", "order.txt"), "w") as f:
        f.write("\n".join(reversed(order)) + "\n")


if __name__ == "__main__":
    main()
