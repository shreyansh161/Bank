"""
    python verify_module1.py
"""
import os
from urllib.parse import quote_plus
import numpy as np
import pandas as pd

CSV = os.environ.get("BANK_CSV", "bank-additional/bank-additional-full.csv")
ok = True
def check(name, sql_val, pd_val, tol=1e-9):
    global ok
    good = abs(float(sql_val) - float(pd_val)) <= tol
    ok &= good
    print(("PASS " if good else "FAIL ") + f"{name}: sql={sql_val} pandas={pd_val}")

def run(conn):
    d = pd.read_csv(CSV, sep=";")
    d["y1"] = (d["y"] == "yes").astype(int)
    q = lambda s: pd.read_sql(s, conn)

    # 1) overall
    t = q("SELECT COUNT(*) n, SUM(campaign) calls, SUM(y_flag) dep FROM bank_calls").iloc[0]
    check("rows", t.n, len(d)); check("total calls", t.calls, d.campaign.sum()); check("deposits", t.dep, d.y1.sum())

    # 2) attempt funnel: deposits on call k and clients reaching call k
    f = q("SELECT k, deposits, reached FROM attempt_funnel ORDER BY k").set_index("k")
    g = d.groupby("campaign").y1.agg(["size", "sum"]).reindex(range(1, d.campaign.max() + 1), fill_value=0)
    reach = g["size"][::-1].cumsum()[::-1]
    check("sum(reached) = total calls", f.reached.sum(), d.campaign.sum())
    for k in (1, 2, 3, 4, 5, 10):
        check(f"deposits on call {k}", f.loc[k, "deposits"], g.loc[k, "sum"])
        check(f"clients reaching call {k}", f.loc[k, "reached"], reach.loc[k])

    # 3) segments
    s = q("SELECT poutcome, ROUND(100.0*SUM(y_flag)/COUNT(*), 4) c FROM bank_calls GROUP BY poutcome").set_index("poutcome").c
    for k, v in (d.groupby("poutcome").y1.mean() * 100).round(4).items(): check(f"conversion poutcome={k}", s[k], v, 1e-3)
    s = q("SELECT contact, ROUND(100.0*SUM(y_flag)/COUNT(*), 4) c FROM bank_calls GROUP BY contact").set_index("contact").c
    for k, v in (d.groupby("contact").y1.mean() * 100).round(4).items(): check(f"conversion contact={k}", s[k], v, 1e-3)
    s = q("SELECT month, ROUND(100.0*SUM(y_flag)/COUNT(*), 4) c FROM bank_calls GROUP BY month").set_index("month").c
    for k, v in (d.groupby("month").y1.mean() * 100).round(4).items(): check(f"conversion month={k}", s[k], v, 1e-3)

    # 4) pdays = 999 rules and inferred year
    check("pdays=999 rows", q("SELECT COUNT(*) c FROM bank_calls WHERE pdays=999").c[0], (d.pdays == 999).sum())
    check("previous>0 and pdays=999", q("SELECT COUNT(*) c FROM bank_calls WHERE previous>0 AND pdays=999").c[0], ((d.previous > 0) & (d.pdays == 999)).sum())
    mi = {m: i for i, m in enumerate(["jan","feb","mar","apr","may","jun","jul","aug","sep","oct","nov","dec"], 1)}
    mn = d.month.map(mi); yr = 2008 + (mn < mn.shift()).cumsum()
    check("rows in inferred 2010", q("SELECT COUNT(*) c FROM bank_calls WHERE contact_year=2010").c[0], (yr == 2010).sum())
    check("duplicate extra rows", q("""SELECT COALESCE(SUM(cnt-1),0) c FROM (SELECT COUNT(*) cnt FROM bank_marketing
        GROUP BY age,job,marital,education,credit_default,housing,loan,contact,month,day_of_week,duration,campaign,
        pdays,previous,poutcome,emp_var_rate,cons_price_idx,cons_conf_idx,euribor3m,nr_employed,y HAVING COUNT(*)>1) x""").c[0], d.duplicated().sum())
    print("\nALL CHECKS PASSED" if ok else "\nSOME CHECKS FAILED")

if __name__ == "__main__":
    from sqlalchemy import create_engine
    url = "mysql+pymysql://{u}:{p}@{h}/bank_marketing".format(u=os.environ.get("MYSQL_USER", "root"),
          p=quote_plus(os.environ["MYSQL_PASSWORD"]), h=os.environ.get("MYSQL_HOST", "localhost"))
    with create_engine(url).connect() as conn:
        run(conn)
