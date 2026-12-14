

import os
from urllib.parse import quote_plus
import pandas as pd
from sqlalchemy import create_engine, text

CSV = os.environ.get("BANK_CSV", "bank-additional/bank-additional-full.csv")
URL = "mysql+pymysql://{u}:{p}@{h}/bank_marketing".format(
    u=os.environ.get("MYSQL_USER", "root"), p=quote_plus(os.environ.get("MYSQL_PASSWORD", "Shreyu1654*")), h=os.environ.get("MYSQL_HOST", "localhost"))

df = pd.read_csv(CSV, sep=";")                       # the UCI file uses ';' as separator
df.columns = [c.replace(".", "_") for c in df.columns]   # emp.var.rate -> emp_var_rate (dots not allowed in SQL names)
df = df.rename(columns={"default": "credit_default"})    # `default` is a reserved word in MySQL
df.insert(0, "row_id", range(1, len(df) + 1))            # file order = date order (see profiling notes)

engine = create_engine(URL)
with engine.begin() as con:
    con.execute(text("DELETE FROM bank_marketing"))      # makes the script safe to re-run
df.to_sql("bank_marketing", engine, if_exists="append", index=False, chunksize=5000)

with engine.connect() as con:
    n, yes = con.execute(text("SELECT COUNT(*), SUM(y = 'yes') FROM bank_marketing")).one()
print(f"loaded rows={n} (expected 41188), yes={yes} (expected 4640)")
assert n == 41188 and yes == 4640, "row counts do not match the source file"
