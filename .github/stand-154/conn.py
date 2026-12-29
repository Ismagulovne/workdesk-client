"""Стенд 1.5.3 <-> 1.5.4: клиент `--mcp` одной версии подключается к хосту другой версии.

python conn.py <exe клиента> <ID хоста> <пароль> <метка>
ID и пароль в вывод не попадают.
"""
import base64, json, subprocess, sys, threading, time

exe, peer_id, password, label = sys.argv[1:5]
proc = subprocess.Popen([exe, "--mcp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                        text=True, encoding="utf-8", bufsize=1)
threading.Thread(target=lambda: [None for _ in proc.stderr], daemon=True).start()
n = 0


def hide(s):
    return s.replace(peer_id, "<ID>").replace(password, "<PASS>")


def call(method, params=None, timeout=180):
    global n
    n += 1
    proc.stdin.write(json.dumps({"jsonrpc": "2.0", "id": n, "method": method, "params": params or {}}) + "\n")
    proc.stdin.flush()
    t0 = time.time()
    while time.time() - t0 < timeout:
        line = proc.stdout.readline()
        if not line:
            raise SystemExit(f"[{label}] {method}: MCP закрыл stdout (код {proc.poll()})")
        msg = json.loads(line)
        if msg.get("id") == n:
            if "error" in msg:
                raise SystemExit(f"[{label}] {method}: {hide(str(msg['error']))}")
            return msg["result"]
    raise SystemExit(f"[{label}] {method}: нет ответа за {timeout} с")


def tool(name, args=None):
    r = call("tools/call", {"name": name, "arguments": args or {}})
    t = "\n".join(c.get("text", "") for c in r.get("content", []) if c.get("type") == "text")
    print(f"[{label}] {name}: {'ОШИБКА ' if r.get('isError') else ''}{hide(t)[:300]}")
    return r, t


init = call("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "stand", "version": "1"}})
proc.stdin.write(json.dumps({"jsonrpc": "2.0", "method": "notifications/initialized"}) + "\n"); proc.stdin.flush()
r, _ = tool("workdesk_connect", {"id": peer_id, "password": password, "timeout_sec": 90})
if r.get("isError"):
    raise SystemExit(f"[{label}] ПОДКЛЮЧЕНИЕ НЕ УДАЛОСЬ")
r, _ = tool("workdesk_screenshot")
img = [c for c in r.get("content", []) if c.get("type") == "image"]
png = base64.b64decode(img[0]["data"]) if img else b""
ok_png = png[:8] == b"\x89PNG\r\n\x1a\n"
print(f"[{label}] снимок экрана: {'ДА, ' + str(int.from_bytes(png[16:20], 'big')) + ' px' if ok_png else 'НЕТ'}")
tool("workdesk_disconnect")
proc.stdin.close(); proc.wait(timeout=30)
if not ok_png:
    raise SystemExit(f"[{label}] нет снимка")
print(f"[{label}] ДА: подключение, снимок, отключение")
