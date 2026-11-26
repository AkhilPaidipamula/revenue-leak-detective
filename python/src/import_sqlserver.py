"""After running 01_create_database.sql, load all ten CSVs in one transaction."""
import os
import csv
from pathlib import Path
import pyodbc
root=Path(__file__).resolve().parents[2]
server=os.getenv('RLD_SQL_SERVER',r'localhost\SQLEXPRESS')
connection=pyodbc.connect(f'DRIVER={{ODBC Driver 18 for SQL Server}};SERVER={server};DATABASE=RevenueLeakDetective;Trusted_Connection=yes;TrustServerCertificate=yes',autocommit=False)
try:
    cur=connection.cursor()
    cur.execute("SET XACT_ABORT ON")
    for f in sorted((root/'data/raw').glob('*.csv')):
        table=f.stem
        if cur.execute(f'SELECT COUNT_BIG(*) FROM dbo.[{table}] WITH (TABLOCKX,HOLDLOCK)').fetchval():
            raise ValueError(f'{table} already contains data. Load into a new empty project database.')
        with f.open(encoding='utf-8-sig',newline='') as source:
            rows=csv.DictReader(source)
            cols=rows.fieldnames
            sql=f"INSERT dbo.[{table}] ("+','.join('['+c+']' for c in cols)+') VALUES ('+','.join('?' for c in cols)+')'
            batch=[]
            for row in rows:
                batch.append(tuple(None if row[c]=='' else int(float(row[c])) if c in ('age','delivery_days') else (1 if row[c]=='True' else 0) if c=='verified_purchase' else row[c] for c in cols))
                if len(batch)==2000:
                    cur.executemany(sql,batch);batch.clear()
            if batch:cur.executemany(sql,batch)
            print(table,cur.execute(f'SELECT COUNT_BIG(*) FROM dbo.[{table}]').fetchval())
    connection.commit()
except BaseException:
    connection.rollback()
    raise
finally:
    connection.close()
