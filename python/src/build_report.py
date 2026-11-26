"""Generate the Power BI project from the current analysis extracts, with portable embedded M partitions."""
from pathlib import Path
import json, hashlib, base64, gzip
import pandas as pd
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'powerbi'
REPORT=OUT/'Detective.Report'
MODEL=OUT/'Detective.SemanticModel'
DEF=REPORT/'definition'
SCHEMA='https://developer.microsoft.com/json-schemas/fabric/item/'
def dump(path,obj):
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(json.dumps(obj,indent=2,ensure_ascii=False),encoding='utf8')
def ident(label):return hashlib.sha1(label.encode()).hexdigest()[:20]
def schema(part):return SCHEMA+part+'/schema.json'
def typed(part,**kw):return {'$schema':schema(part),**kw}
# A metric specifies its numerator, optional denominator and display scale.
specs=[
 ('Executive Overview','order_summary','year',[('Booked value · ₹m','booked','',1e-6),('Delivered value · ₹m','delivered','',1e-6),('Unrealized value · ₹m','exposure','',1e-6),('Delivered share','delivered','booked',1)], [('month',1),('order_status',0)],'Order-level totals include merchandise, shipping and tax. Processing remains open.'),
 ('Revenue & Profit Analysis','line_trend','year',[('Merchandise · ₹m','merchandise','',1e-6),('Product profit · ₹m','profit','',1e-6),('Product margin','profit','merchandise',1),('Below-cost shortfall · ₹m','shortfall','',1e-6)],[('month',1),('month',2)],'Delivered merchandise only. Product profit excludes shipping, fees, tax and overhead.'),
 ('Customer Behavior & Retention','segments','segment',[('Registered customers','customers','',1),('Delivered buyers','buyers','',1),('Repeat rate','repeat_buyers','buyers',1),('Buyer spend · ₹m','spend','',1e-6)],[('segment',0),('segment',3)],'Snapshot after the final order. Repeat rate uses buyers with two or more delivered orders.'),
 ('Product & Regional Performance','product_region','year',[('Regional profit · ₹m','profit','',1e-6),('Regional margin','profit','merchandise',1),('Below-cost lines','negative_lines','',1),('Delivered lines','lines','',1)],[('category',0),('delivery_state',0)],'Region uses the delivery state. Drill through a category to explore its regional performance.'),
 ('Marketing Campaign Performance','campaign_detail','year',[('Attributed orders','conversions','',1),('Media spend · ₹m','campaign_cost','',1e-6),('Click conversion','conversions','clicks',1),('Delivered ROAS','delivered','campaign_cost',1)],[('channel',3),('channel',2)],'Campaign start year. Spend and clicks are simulated. ROAS uses linked delivered order value.'),
 ('Returns & Revenue Leakage','return_detail','year',[('Return requests','requests','',1),('Register amount · ₹m','amount','',1e-6),('Amount per request · ₹','amount','requests',1)],[('return_reason',0),('return_status',1)],'Return event year. The register includes approved and completed amounts. Payment refunds are a separate ledger.'),
 ('Delivery & Customer Experience','experience','year',[('Dated deliveries','shipments','',1),('Reviewed orders','rated','',1),('Mean stars','rating_sum','rated',1),('Review coverage','rated','shipments',1)],[('timing',2),('shipping_method',2)],'Actual delivery year. Each reviewed order contributes one mean rating. Undated deliveries are excluded.')]
def is_pct(n):return n in ['Delivered share','Product margin','Repeat rate','Regional margin','Click conversion','Review coverage']
def expr(t,k,measure=False):return {('Measure' if measure else 'Column'):{'Expression':{'SourceRef':{'Entity':t}},'Property':k}}
def projection(t,k,m=False):return {'field':expr(t,k,m),'queryRef':t+'.'+k,'nativeQueryRef':k}
def visual(pid,n,t,typ,roles,title,pos):
    name=ident(pid+str(n));x,y,w,h=pos
    query={r:{'projections':[projection(t,k,m) for k,m in fields]} for r,fields in roles.items()}
    titleobj={'title':[{'properties':{'show':{'expr':{'Literal':{'Value':'true'}}},'text':{'expr':{'Literal':{'Value':"'"+title.replace("'","''")+"'"}}}}}]}
    v={'visualType':typ,'query':{'queryState':query},'visualContainerObjects':titleobj,'drillFilterOtherVisuals':True}
    dump(DEF/'pages'/pid/'visuals'/name/'visual.json',typed('report/definition/visualContainer/2.1.0',name=name,position=dict(x=x,y=y,z=n,width=w,height=h,tabOrder=n),visual=v))
def run():
    dump(OUT/'Detective.pbip',{'version':'1.0','artifacts':[{'report':{'path':'Detective.Report'}}],'settings':{'enableAutoRecovery':True}})
    dump(REPORT/'definition.pbir',typed('report/definitionProperties/2.0.0',version='4.0',datasetReference={'byPath':{'path':'../Detective.SemanticModel'}}))
    dump(MODEL/'definition.pbism',typed('semanticModel/definitionProperties/1.0.0',version='1.0',settings={}))
    dump(DEF/'version.json',typed('report/definition/versionMetadata/1.0.0',version='2.0.0'))
    dump(DEF/'report.json',typed('report/definition/report/2.0.0',themeCollection={}))
    tables=[];ids=[];dax=[];preview=[]
    for title,t,slicer,metrics,charts,note in specs:
        f=pd.read_csv(ROOT/'data/processed'/(t+'.csv'),dtype={'year':str})
        pid=ident(title);ids.append(pid)
        # Embed the compressed extract, so refresh is independent of local paths.
        binary=base64.b64encode(gzip.compress(f.to_csv(index=False).encode('utf8'),mtime=0)).decode()
        cols=[];types=[]
        for k in f:
            dt=f[k].dtype.kind
            kind='int64' if dt in 'iu' else 'double' if dt=='f' else 'string'
            cols.append(dict(name=k,dataType=kind,sourceColumn=k,summarizeBy='none'))
            types.append('{"'+k+'", '+{'string':'type text','double':'type number','int64':'Int64.Type'}[kind]+'}')
        ms=[]
        for name,num,den,scale in metrics:
            exp=f"SUM('{t}'[{num}])"
            if den:exp=f"DIVIDE({exp},SUM('{t}'[{den}]))"
            if scale==1e-6:exp=f'DIVIDE({exp},1000000)'
            fmt='0.0%' if is_pct(name) else '#,0.00' if den or scale!=1 else '#,0'
            ms.append(dict(name=name,expression=exp,formatString=fmt));dax.append(f'-- {t}\n{name} = {exp}')
        partition=['let','  Parts = {'+', '.join('"'+binary[j:j+10000]+'"' for j in range(0,len(binary),10000))+'},','  Source = Csv.Document(Binary.Decompress(Binary.FromText(Text.Combine(Parts), BinaryEncoding.Base64), Compression.GZip), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),','  Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),','  Typed = Table.TransformColumnTypes(Headers, {'+', '.join(types)+'}, "en-US")','in','  Typed']
        tables.append(dict(name=t,columns=cols,measures=ms,partitions=[dict(name=t,mode='import',source=dict(type='m',expression=partition))]))
        page=dict(name=pid,displayName=title,displayOption='FitToPage',height=720,width=1280)
        dump(DEF/'pages'/pid/'page.json',typed('report/definition/page/2.0.0',**page))
        visual(pid,0,t,'slicer',{'Values':[(slicer,False)]},'Filter by '+slicer,(12,12,210,142))
        for j,met in enumerate(metrics):
            visual(pid,j+1,t,'card',{'Values':[(met[0],True)]},met[0],(235+j*258,12,249,142))
        for j,(key,mi) in enumerate(charts):
            name=metrics[mi][0]
            visual(pid,j+5,t,'lineChart' if key=='month' else 'clusteredBarChart',{'Category':[(key,False)],'Y':[(name,True)],'Tooltips':[(metrics[(mi+1)%len(metrics)][0],True)]},name+' by '+key.replace('_',' '),(12+635*j,174,617,518))
        preview.append(dict(title=title,filter=slicer,metrics=metrics,charts=charts,note=note,rows=json.loads(f.to_json(orient='records')),percent=[x[0] for x in metrics if is_pct(x[0])]))
    title='Category detail';pid=ident(title);ids.append(pid);t='product_region';field=expr(t,'category')
    dump(DEF/'pages'/pid/'page.json',typed('report/definition/page/2.0.0',name=pid,displayName=title,displayOption='FitToPage',height=720,width=1280,visibility='HiddenInViewMode',pageBinding=dict(name=ident('binding'),type='Drillthrough',parameters=[dict(name=ident('param'),boundFilter=ident('filter'),fieldExpr=field)]),filterConfig={'filters':[dict(name=ident('filter'),field=field,type='Categorical',howCreated='Drillthrough')]}))
    visual(pid,1,t,'tableEx',{'Values':[('category',False),('delivery_state',False),('Regional profit · ₹m',True),('Regional margin',True),('Below-cost lines',True)]},'Category detail by delivery state',(25,25,1220,650))
    dump(DEF/'pages'/'pages.json',typed('report/definition/pagesMetadata/1.0.0',pageOrder=ids,activePageName=ids[0]))
    dump(MODEL/'model.bim',dict(name='Detective',compatibilityLevel=1567,model=dict(culture='en-US',defaultPowerBIDataSourceVersion='powerBI_V3',sourceQueryCulture='en-US',tables=tables)))
    (OUT/'measures.dax').write_text('\n\n'.join(dax),encoding='utf8')
    template=(Path(__file__).with_name('dashboard_template.html')).read_text(encoding='utf8')
    (OUT/'Dashboard.html').write_text(template.replace('/*DATA*/',json.dumps(preview,ensure_ascii=False)),encoding='utf8')
if __name__=='__main__':run()
