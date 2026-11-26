"""Rebuild portable reporting tables from untouched CSVs. Run from any folder."""
from pathlib import Path
import hashlib
import pandas as pd
import numpy as np
from scipy import stats

ROOT = Path(__file__).resolve().parents[2]
RAW, OUT = ROOT/'data/raw', ROOT/'data/processed'

def load():
    return {p.stem:pd.read_csv(p, dtype={'pincode_prefix':'string'} if p.stem=='customers' else None)
            for p in sorted(RAW.glob('*.csv'))}

def write(name, frame):
    frame.to_csv(OUT/(name+'.csv'),index=False,float_format='%.8f')

def audit(d):
    dictionary=d['data_dictionary']
    checks=[]
    def count(test,mask):
        checks.append((test,int(mask.sum())))
    inventory=[]
    columns=[]
    categories=[]
    for t,f in d.items():
        inventory.append((t,len(f),len(f.columns),hashlib.sha256((RAW/(t+'.csv')).read_bytes()).hexdigest()))
        if t=='data_dictionary':continue
        key=f.columns[0]
        count(t+' repeated primary key',f[key].duplicated())
        count(t+' exact duplicate',f.duplicated())
        for c in f:
            spec=dictionary[(dictionary.table_name==t)&(dictionary.column_name==c)]
            columns.append((t,c,str(f[c].dtype),int(f[c].isna().sum()),f[c].nunique(), 'missing' if spec.empty else spec.nullable.iloc[0]))
            if f[c].dtype=='object' and f[c].nunique()<80:
                for val,n in f[c].value_counts(dropna=False).items():categories.append((t,c,val,n))
                count(t+'.'+c+' noncanonical spaces',f[c].dropna().str.strip()!=f[c].dropna())
                labels=f[c].dropna().drop_duplicates()
                count(t+'.'+c+' case/space alias',labels.str.strip().str.casefold().duplicated())
            if c.endswith('_date'):
                count(t+'.'+c+' malformed',f[c].notna()&pd.to_datetime(f[c],errors='coerce').isna())
            if c in ('customer_id','order_id','campaign_id','product_id') and c!=key:
                parent={'customer_id':'customers','order_id':'orders','campaign_id':'marketing_campaigns','product_id':'products'}[c]
                count(t+'.'+c+' orphan',f[c].notna()&~f[c].isin(d[parent][c]))
        if f[key].isna().any() or f[key].duplicated().any():raise ValueError(t+' primary key')
    o=d['orders'].set_index('order_id');i=d['order_items'];s=d['shipments'];p=d['payments'];m=d['marketing_campaigns'].set_index('campaign_id')
    count('line subtotal differs > 1 paisa',(o.subtotal-i.groupby('order_id').item_revenue.sum()).abs()>.010001)
    count('header arithmetic differs > 1 paisa',(o.final_amount-o.subtotal-o.shipping_fee-o.tax_amount).abs()>.010001)
    count('line profit differs > 1 paisa',(i.profit-i.item_revenue+i.item_cost).abs()>.010001)
    count('nonpositive quantity',i.quantity<=0)
    count('invalid discount',~i.discount_percentage.between(0,100))
    count('rating outside 1 to 5',~d['customer_reviews'].rating.between(1,5))
    count('order predates signup',o.order_date<o.customer_id.map(d['customers'].set_index('customer_id').customer_signup_date))
    count('line ordered before product launch',i.order_id.map(o.order_date)<i.product_id.map(d['products'].set_index('product_id').product_launch_date))
    count('delay flag disagrees with dated delivery',s.actual_delivery_date.notna()&pd.to_datetime(s.actual_delivery_date).gt(pd.to_datetime(s.expected_delivery_date)).ne(s.delayed_flag.astype(bool)))
    for t,date in [('payments','payment_date'),('returns','return_date'),('customer_reviews','review_date'),('shipments','dispatch_date')]:
        f=d[t];count(t+' event before order',f[date]<f.order_id.map(o.order_date))
    for t in ['returns','customer_reviews']:
        f=d[t];count(t+' customer disagrees with order',f.customer_id!=f.order_id.map(o.customer_id))
        count(t+' product absent on order',~pd.MultiIndex.from_frame(f[['order_id','product_id']]).isin(pd.MultiIndex.from_frame(i[['order_id','product_id']])))
    for t in ['payments','shipments','customer_reviews','returns']:
        count(t+' additional rows per order',d[t].order_id.duplicated())
    count('orders without line',~o.index.to_series().isin(i.order_id))
    count('orders without payment',~o.index.to_series().isin(p.order_id))
    count('successful payment amount differs > 1 paisa',p.payment_status.eq('Success')&((p.amount_paid-p.order_id.map(o.final_amount)).abs()>.010001))
    attributed=o.dropna(subset=['campaign_id'])
    count('attributed orders outside campaign dates',(attributed.order_date<attributed.campaign_id.map(m.campaign_start_date))|(attributed.order_date>attributed.campaign_id.map(m.campaign_end_date)))
    grouped=attributed.groupby('campaign_id').final_amount.agg(['sum','size']).reindex(m.index,fill_value=0)
    count('campaign order count mismatch',grouped['size']!=m.conversions)
    count('campaign revenue differs > 1 paisa',(grouped['sum']-m.revenue_generated).abs()>.010001)
    write('inventory',pd.DataFrame(inventory,columns=['table','rows','columns','sha256']))
    write('column_profile',pd.DataFrame(columns,columns=['table','column','inferred_type','nulls','distinct','dictionary_nullable']))
    write('category_frequencies',pd.DataFrame(categories,columns=['table','column','value','rows']))
    write('audit',pd.DataFrame(checks,columns=['check','rows_or_groups']))

def build(d):
    o=d['orders'].copy();i=d['order_items'];s=d['shipments'].copy();c=d['customers'];p=d['payments'];r=d['returns'];v=d['customer_reviews'];m=d['marketing_campaigns'].copy()
    o['month']=o.order_date.str[:7]
    o['year']=o.order_date.str[:4]
    o['delivered_value']=o.final_amount.where(o.order_status=='Delivered',0)
    o['exposure']=o.final_amount.where(o.order_status.isin(['Returned','Cancelled','Failed']),0)
    keys=['year','month','order_status']
    order_summary=o.groupby(keys).agg(orders=('order_id','size'),booked=('final_amount','sum'),delivered=('delivered_value','sum'),exposure=('exposure','sum')).reset_index()
    write('order_summary',order_summary)
    line=i.merge(o[['order_id','order_status','delivery_state','year','month']],validate='many_to_one').merge(d['products'][['product_id','product_name','category']],validate='many_to_one')
    kept=line[line.order_status=='Delivered'].copy()
    kept['below_cost']=(-kept.profit).clip(lower=0)
    kept['negative_lines']=(kept.profit<0).astype(int)
    product=kept.groupby(['year','category','delivery_state']).agg(merchandise=('item_revenue','sum'),profit=('profit','sum'),shortfall=('below_cost','sum'),negative_lines=('negative_lines','sum'),lines=('profit','size')).reset_index()
    write('product_region',product)
    write('product_rank',kept.groupby(['product_id','product_name','category']).agg(profit=('profit','sum'),merchandise=('item_revenue','sum')).reset_index().sort_values('profit',ascending=False))
    write('line_trend',kept.groupby(['year','month']).agg(merchandise=('item_revenue','sum'),profit=('profit','sum'),shortfall=('below_cost','sum')).reset_index())
    delivered=o[o.order_status=='Delivered']
    rf=delivered.groupby('customer_id').agg(last=('order_date','max'),frequency=('order_id','size'),monetary=('final_amount','sum')).reindex(c.customer_id)
    snapshot=pd.to_datetime(o.order_date.max())+pd.Timedelta(days=1)
    rf['recency']=(snapshot-pd.to_datetime(rf['last'])).dt.days
    rf[['frequency','monetary']]=rf[['frequency','monetary']].fillna(0)
    rf['segment']=np.select([rf.frequency==0,rf.recency>180,(rf.frequency>=3)&(rf.monetary>=delivered.groupby('customer_id').final_amount.sum().median())&(rf.recency<=90),rf.frequency>=2],['No delivered order','Inactive >180d','Recent high value','Other repeat'],'Other one-time')
    rf['repeat']=(rf.frequency>=2).astype(int);rf['buyer']=(rf.frequency>0).astype(int)
    write('customer_rfm',rf.reset_index())
    write('segments',rf.groupby('segment').agg(customers=('frequency','size'),buyers=('buyer','sum'),repeat_buyers=('repeat','sum'),spend=('monetary','sum')).reset_index())
    active=delivered[['customer_id','month']].drop_duplicates().copy()
    active['cohort']=active.groupby('customer_id').month.transform('min')
    cohorts=active.groupby(['cohort','month']).size().rename('active').reset_index()
    cohorts['cohort_size']=cohorts.groupby('cohort').active.transform('first')
    cohorts['retention']=cohorts.active/cohorts.cohort_size
    write('cohort_retention',cohorts)
    m['delivered']=m.campaign_id.map(delivered.groupby('campaign_id').final_amount.sum()).fillna(0)
    m['year']=m.campaign_start_date.str[:4];write('campaign_detail',m)
    ref=r.groupby('order_id').agg(requests=('return_id','size'),request_amount=('refund_amount','sum')).reset_index()
    pay=p.merge(o[['order_id','order_status','year','final_amount']],validate='one_to_one').merge(ref,on='order_id',how='left',validate='one_to_one')
    pay['request_amount']=pay.request_amount.fillna(0)
    write('payment_bridge',pay.groupby(['year','order_status','payment_status']).agg(orders=('order_id','size'),charged=('amount_paid','sum'),payment_refunds=('refund_amount','sum'),return_amount=('request_amount','sum'),order_value=('final_amount','sum')).reset_index())
    r=r.copy();r['year']=r.return_date.str[:4]
    write('return_detail',r.groupby(['year','return_reason','return_status']).agg(requests=('return_id','size'),amount=('refund_amount','sum')).reset_index())
    rated=v.groupby('order_id').rating.mean().rename('rating')
    obs=s[s.actual_delivery_date.notna()].merge(rated,on='order_id',how='left',validate='one_to_one')
    obs['year']=obs.actual_delivery_date.str[:4];obs['timing']=np.where(obs.actual_delivery_date>obs.expected_delivery_date,'Late','On time')
    write('experience',obs.groupby(['year','shipping_method','timing']).agg(shipments=('shipment_id','size'),rated=('rating','count'),rating_sum=('rating','sum')).reset_index())
    late=obs.loc[obs.timing=='Late','rating'].dropna();ontime=obs.loc[obs.timing=='On time','rating'].dropna()
    test=stats.ttest_ind(late,ontime,equal_var=False)
    ci=test.confidence_interval()
    write('rating_test',pd.DataFrame([dict(late_n=len(late),on_time_n=len(ontime),late_mean=late.mean(),on_time_mean=ontime.mean(),difference=late.mean()-ontime.mean(),ci_low=ci.low,ci_high=ci.high,p_value=test.pvalue)]))
    return o,kept,rf,obs

if __name__=='__main__':
    OUT.mkdir(exist_ok=True,parents=True)
    data=load();audit(data);build(data)
    print('Reporting tables and quality checks written to',OUT)
