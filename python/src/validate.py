"""Independent SQL-to-pandas and embedded-model checks. Optional live SQL Server mode."""
from pathlib import Path
import argparse,base64,csv,gzip,io,json,os,re,sqlite3
import numpy as np
import pandas as pd
from pipeline import load,ROOT,OUT
queries=[
('orders','SELECT COUNT(*) FROM orders','order_summary','orders'),
('booked','SELECT SUM(final_amount) FROM orders','order_summary','booked'),
('delivered',"SELECT SUM(final_amount) FROM orders WHERE order_status='Delivered'",'order_summary','delivered'),
('exposure',"SELECT SUM(final_amount) FROM orders WHERE order_status IN ('Failed','Cancelled','Returned')",'order_summary','exposure'),
('merchandise',"SELECT SUM(i.item_revenue) FROM order_items i JOIN orders o ON i.order_id=o.order_id WHERE o.order_status='Delivered'",'product_region','merchandise'),
('product profit',"SELECT SUM(i.profit) FROM order_items i JOIN orders o ON i.order_id=o.order_id WHERE o.order_status='Delivered'",'product_region','profit'),
('below-cost shortfall',"SELECT SUM(-i.profit) FROM order_items i JOIN orders o ON i.order_id=o.order_id WHERE o.order_status='Delivered' AND i.profit<0",'product_region','shortfall'),
('repeat buyers',"SELECT COUNT(*) FROM (SELECT customer_id FROM orders WHERE order_status='Delivered' GROUP BY customer_id HAVING COUNT(*)>=2) t",'segments','repeat_buyers'),
('eligible deliveries','SELECT COUNT(*) FROM shipments WHERE actual_delivery_date IS NOT NULL','experience','shipments'),
('rated dated deliveries','SELECT COUNT(DISTINCT s.order_id) FROM shipments s JOIN customer_reviews v ON s.order_id=v.order_id WHERE actual_delivery_date IS NOT NULL','experience','rated'),
('paid refunds','SELECT SUM(refund_amount) FROM payments','payment_bridge','payment_refunds'),
('return register','SELECT SUM(refund_amount) FROM [returns]','return_detail','amount'),
('campaign orders','SELECT COUNT(*) FROM orders WHERE campaign_id IS NOT NULL','campaign_detail','conversions'),
('campaign delivered',"SELECT SUM(final_amount) FROM orders WHERE campaign_id IS NOT NULL AND order_status='Delivered'",'campaign_detail','delivered')]
def validate(live):
    if live:
        import pyodbc
        server=os.getenv('RLD_SQL_SERVER',r'localhost\SQLEXPRESS')
        db=pyodbc.connect(f'DRIVER={{ODBC Driver 18 for SQL Server}};SERVER={server};DATABASE=RevenueLeakDetective;Trusted_Connection=yes;TrustServerCertificate=yes')
    else:
        db=sqlite3.connect(':memory:')
        for t,f in load().items():f.to_sql(t,db,index=False)
    results=[]
    try:
        for name,q,table,column in queries:
            a=float(db.cursor().execute(q).fetchone()[0]);b=pd.read_csv(OUT/(table+'.csv'))[column].sum()
            results.append([name,a,b,abs(a-b)<.01])
    finally:db.close()
    result=pd.DataFrame(results,columns=['metric','sql_value','pandas_value','within_one_paisa'])
    result.to_csv(OUT/('live_sqlserver_checks.csv' if live else 'portable_sql_checks.csv'),index=False)
    assert result.within_one_paisa.all(),result
    model=json.loads((ROOT/'powerbi/Detective.SemanticModel/model.bim').read_text(encoding='utf8'))
    for table in model['model']['tables']:
        name=table['name'];parts=table['partitions'][0]['source']['expression'][1]
        encoded=''.join(re.findall('"([^"]*)"',parts));data=gzip.decompress(base64.b64decode(encoded))
        actual=pd.read_csv(io.BytesIO(data))
        expected=pd.read_csv(OUT/(name+'.csv'))
        pd.testing.assert_frame_equal(actual,expected,check_dtype=False,rtol=1e-11,atol=1e-8)
    print(result.to_string(index=False));print('All embedded model extracts match their reporting CSVs.')
if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--sqlserver',action='store_true')
    validate(parser.parse_args().sqlserver)
