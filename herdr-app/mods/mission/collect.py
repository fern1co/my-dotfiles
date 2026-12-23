#!/usr/bin/env python3
"""Telemetry for the Mission Control layout. Prints one JSON document.

Run by mods/mission every few seconds. Slow sources (Leapp, gh) are cached on
disk so a run stays well under a second most of the time.
"""
import json, os, re, subprocess, time, glob

HOME = os.path.expanduser("~")
CACHE_DIR = os.path.join(HOME, ".cache", "herdr-mission")
CACHE = os.path.join(CACHE_DIR, "cache.json")
NOW = time.time()


def sh(args, cwd=None, timeout=8):
    try:
        r = subprocess.run(args, cwd=cwd, capture_output=True, text=True, timeout=timeout)
        return r.stdout if r.returncode == 0 else ""
    except Exception:
        return ""


def load_cache():
    try:
        return json.load(open(CACHE))
    except Exception:
        return {}


def save_cache(c):
    os.makedirs(CACHE_DIR, exist_ok=True)
    tmp = CACHE + ".tmp"
    json.dump(c, open(tmp, "w"))
    os.replace(tmp, CACHE)


def cached(cache, key, ttl, fn):
    hit = cache.get(key)
    if hit and NOW - hit.get("t", 0) < ttl:
        return hit.get("v")
    v = fn()
    cache[key] = {"t": NOW, "v": v}
    return v


# ── environment ────────────────────────────────────────────
def kube_context():
    try:
        for line in open(os.path.join(HOME, ".kube", "config")):
            if line.startswith("current-context:"):
                return line.split(":", 1)[1].strip()
    except Exception:
        pass
    return None


def leapp_active():
    out = sh(["leapp", "session", "list", "--output", "json"], timeout=10)
    try:
        return sorted(s["sessionName"] for s in json.loads(out) if s.get("status") == "active")
    except Exception:
        return None


def vpn_servers():
    ps = sh(["ps", "-axo", "command="])
    ids = set(re.findall(r"pritunl-openvpn --config /tmp/pritunl/([0-9a-f]+)", ps))
    names = []
    base = os.path.join(HOME, "Library", "Application Support", "pritunl", "profiles")
    for i in sorted(ids):
        try:
            names.append(json.load(open(os.path.join(base, i + ".conf"))).get("server") or i)
        except Exception:
            names.append(i)
    return sorted(names)


def memory():
    total = int(sh(["sysctl", "-n", "hw.memsize"]) or 0)
    free_pct = None
    m = re.search(r"free percentage:\s*(\d+)%", sh(["memory_pressure", "-Q"]))
    if m:
        free_pct = int(m.group(1))
    swap = None
    m = re.search(r"used = ([\d.]+)M", sh(["sysctl", "-n", "vm.swapusage"]))
    if m:
        swap = float(m.group(1))
    return {"total_gb": round(total / 2**30) if total else None,
            "used_pct": None if free_pct is None else 100 - free_pct,
            "swap_mb": swap}


def claude_usage():
    try:
        d = json.load(open("/tmp/claude/statusline-usage-cache.json"))
        f = lambda k: {"pct": (d.get(k) or {}).get("utilization"), "resets": (d.get(k) or {}).get("resets_at")}
        return {"five_hour": f("five_hour"), "seven_day": f("seven_day"),
                "age_s": int(NOW - os.path.getmtime("/tmp/claude/statusline-usage-cache.json"))}
    except Exception:
        return None


# ── agents ─────────────────────────────────────────────────
def claude_sessions():
    by_pid = {}
    for p in glob.glob(os.path.join(HOME, ".claude", "sessions", "*.json")):
        try:
            d = json.load(open(p))
            by_pid[int(d["pid"])] = d
        except Exception:
            pass
    return by_pid


def descendants(root, table):
    out, stack = [], [root]
    while stack:
        p = stack.pop()
        out.append(p)
        stack.extend(table.get(p, []))
    return out


def proc_table():
    children, rss = {}, {}
    for line in sh(["ps", "-axo", "pid=,ppid=,rss="]).splitlines():
        try:
            pid, ppid, r = map(int, line.split())
        except ValueError:
            continue
        children.setdefault(ppid, []).append(pid)
        rss[pid] = r
    return children, rss


def transcript_stats(session):
    cwd, sid = session.get("cwd"), session.get("sessionId")
    if not cwd or not sid:
        return {}
    slug = re.sub(r"[^A-Za-z0-9]", "-", cwd)
    path = os.path.join(HOME, ".claude", "projects", slug, sid + ".jsonl")
    if not os.path.exists(path):
        hits = glob.glob(os.path.join(HOME, ".claude", "projects", "*", sid + ".jsonl"))
        if not hits:
            return {}
        path = hits[0]
    try:
        size = os.path.getsize(path)
        with open(path, "rb") as fh:
            fh.seek(max(0, size - 400_000))
            lines = fh.read().decode("utf-8", "ignore").splitlines()
    except Exception:
        return {}
    for line in reversed(lines):
        if '"usage"' not in line:
            continue
        try:
            msg = json.loads(line).get("message") or {}
        except Exception:
            continue
        u = msg.get("usage")
        if not u:
            continue
        tokens = (u.get("input_tokens") or 0) + (u.get("cache_creation_input_tokens") or 0) + (u.get("cache_read_input_tokens") or 0)
        model = msg.get("model") or ""
        # Exact window from the statusline (writes /tmp/claude/ctx/<sid>.json); else a guess.
        window = None
        try:
            window = int(json.load(open(f"/tmp/claude/ctx/{sid}.json"))["size"]) or None
        except Exception:
            pass
        if not window:
            window = 1_000_000 if ("[1m]" in model or "opus-5" in model or tokens > 200_000) else 200_000
        return {"ctx_tokens": tokens, "ctx_pct": round(100 * tokens / window), "ctx_window": window,
                "model": model.replace("claude-", "")}
    return {}


def git_info(cwd):
    out = sh(["git", "status", "--porcelain=v2", "--branch"], cwd=cwd, timeout=4)
    if not out:
        return None
    g = {"branch": None, "ahead": 0, "behind": 0, "dirty": 0}
    for line in out.splitlines():
        if line.startswith("# branch.head "):
            g["branch"] = line.split(" ", 2)[2]
        elif line.startswith("# branch.ab "):
            a, b = line.split()[2:4]
            g["ahead"], g["behind"] = int(a), -int(b)
        elif not line.startswith("#"):
            g["dirty"] += 1
    return g


def pr_info(cwd, branch):
    out = sh(["gh", "pr", "view", branch, "--json", "number,state,isDraft,reviewDecision,statusCheckRollup,url"], cwd=cwd, timeout=15)
    try:
        d = json.loads(out)
    except Exception:
        return None
    checks = {"pass": 0, "fail": 0, "pending": 0}
    for c in d.get("statusCheckRollup") or []:
        s = (c.get("conclusion") or c.get("state") or c.get("status") or "").upper()
        if s in ("SUCCESS", "NEUTRAL", "SKIPPED"):
            checks["pass"] += 1
        elif s in ("FAILURE", "ERROR", "CANCELLED", "TIMED_OUT", "ACTION_REQUIRED"):
            checks["fail"] += 1
        else:
            checks["pending"] += 1
    return {"number": d.get("number"), "state": "DRAFT" if d.get("isDraft") and d.get("state") == "OPEN" else d.get("state"),
            "review": d.get("reviewDecision"), "checks": checks, "url": d.get("url")}


def main():
    cache = load_cache()
    env = {
        "kube": kube_context(),
        "aws": cached(cache, "leapp", 60, leapp_active),
        "vpn": vpn_servers(),
        "mem": memory(),
        "usage": claude_usage(),
    }

    sessions = claude_sessions()
    children, rss = proc_table()
    agents = {}
    try:
        terms = json.loads(sh(["hc", "ls", "--json"])).get("terminals", [])
    except Exception:
        terms = []
    for t in terms:
        if t.get("state") != "live":
            continue
        addr = t["address"]
        try:
            d = json.loads(sh(["hc", "get", addr, "--json"]))
        except Exception:
            continue
        fg = d.get("foreground") or {}
        cwd = fg.get("cwd") or d.get("cwd")
        a = {"msg": (d.get("status") or {}).get("msg"), "status_ms": d.get("status_ms"), "cwd": cwd}
        pid = fg.get("pid")
        if pid:
            a["rss_mb"] = round(sum(rss.get(p, 0) for p in descendants(pid, children)) / 1024)
            s = sessions.get(pid)
            if s:
                a["session"] = s.get("name")
                a["session_id"] = s.get("sessionId")
                a.update(transcript_stats(s))
        if cwd:
            g = git_info(cwd)
            if g:
                a["git"] = g
                br = g.get("branch")
                if br and br not in ("main", "master", "develop", "(detached)"):
                    a["pr"] = cached(cache, f"pr:{cwd}:{br}", 300, lambda: pr_info(cwd, br))
        agents[addr] = a

    # drop stale cache entries
    for k in [k for k, v in cache.items() if NOW - v.get("t", 0) > 3600]:
        cache.pop(k)
    save_cache(cache)
    print(json.dumps({"ts": int(NOW * 1000), "env": env, "agents": agents}))


if __name__ == "__main__":
    main()
