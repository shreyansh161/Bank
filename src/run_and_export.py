
import csv, os, re
from decimal import Decimal

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.environ.get("MODULE_ROOT", os.path.dirname(HERE))
FILES = ["create_view.sql", "profiling.sql", "funnel.sql", "attempt_cutoff.sql"]

def parse(path):
    """Split a .sql file into (comment lines, statement) pairs."""
    out, com, sql = [], [], []
    for line in open(path, encoding="utf8"):
        s = line.rstrip("\n")
        if not sql and (s.strip().startswith("--") or not s.strip()):
            if s.strip():
                com.append(s)
            continue
        sql.append(s)
        if s.rstrip().endswith(";"):
            out.append((com, "\n".join(sql)))
            com, sql = [], []
    return out

def cell(v):
    if v is None:
        return ""
    if isinstance(v, (float, Decimal)):
        return f"{float(v):.4f}".rstrip("0").rstrip(".")
    return str(v)

def fmt(cols, rows):
    t = [[cell(v) for v in r] for r in rows]
    w = [max([len(str(c))] + [len(r[i]) for r in t]) for i, c in enumerate(cols)]
    lines = [" | ".join(str(c).ljust(w[i]) for i, c in enumerate(cols)), "-+-".join("-" * x for x in w)]
    return lines + [" | ".join(r[i].ljust(w[i]) for i in range(len(cols))) for r in t]

def run(conn, engine_name="MySQL"):
    os.makedirs(os.path.join(ROOT, "outputs"), exist_ok=True)
    cur = conn.cursor()
    master = ["-- ==========================================================================",
              "-- MODULE 1 SUBMISSION: Bank Telemarketing Funnel Analytics",
              "-- Data Profiling & Funnel in SQL | every query is followed by its output",
              f"-- Outputs below were produced by running these exact queries on {engine_name} (bank-additional-full.csv, 41,188 rows)",
              "-- =========================================================================="]
    for f in FILES:
        master += ["", f"-- ##### FILE: {f} #####", ""]
        for com, sql in parse(os.path.join(ROOT, "sql", f)):
            master += com + [sql]
            qid = next((m.group(1) for m in (re.match(r"--\s*([QV]\d+\.\d+)", c) for c in com) if m), None)
            first = sql.lstrip().split(None, 1)[0].upper()
            if engine_name.startswith("SQLite") and first in ("SET", "USE"):
                continue                                   
            cur.execute(sql.rstrip().rstrip(";"))
            if cur.description:
                cols = [c[0] for c in cur.description]
                rows = cur.fetchall()
                master += [f"-- OUTPUT {qid or ''} ({len(rows)} rows):"] + ["-- " + l for l in fmt(cols, rows)] + [""]
                if qid:
                    with open(os.path.join(ROOT, "outputs", f"{qid}.csv"), "w", newline="") as fh:
                        w = csv.writer(fh); w.writerow(cols); w.writerows([[cell(v) for v in r] for r in rows])
            elif first not in ("SET", "USE"):
                master += ["-- (statement executed)", ""]
    out = os.path.join(ROOT, "module1_funnel_analysis_with_outputs.sql")
    open(out, "w", encoding="utf8").write("\n".join(master))
    print("written", out)

if __name__ == "__main__":
    import pymysql
    conn = pymysql.connect(host=os.environ.get("MYSQL_HOST", "localhost"), user=os.environ.get("MYSQL_USER", "root"),
                           password=os.environ["MYSQL_PASSWORD"], database="bank_marketing", autocommit=True)
    cur = conn.cursor(); cur.execute("SELECT VERSION()")
    ver = cur.fetchone()[0]
    assert int(ver.split(".")[0]) >= 8, f"MySQL 8+ required (window functions), found {ver}"
    run(conn, f"MySQL {ver}")
