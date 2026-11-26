-- Attribute only linked orders. Ratio of sums avoids overweighting small campaigns.
WITH actual AS (SELECT campaign_id,COUNT(*) AS orders,SUM(final_amount) AS booked,
SUM(CASE WHEN order_status='Delivered' THEN final_amount ELSE 0 END) AS delivered
FROM dbo.orders WHERE campaign_id IS NOT NULL GROUP BY campaign_id)
SELECT m.channel,SUM(m.impressions) AS impressions,SUM(m.clicks) AS clicks,SUM(m.conversions) AS conversions,
1.0*SUM(m.conversions)/NULLIF(SUM(m.clicks),0) AS click_conversion,
(SUM(m.revenue_generated)-SUM(m.campaign_cost))/NULLIF(SUM(m.campaign_cost),0) AS booked_revenue_roi,
SUM(COALESCE(a.delivered,0))/NULLIF(SUM(m.campaign_cost),0) AS delivered_roas,
SUM(ABS(m.conversions-COALESCE(a.orders,0))) AS count_discrepancies,
SUM(ABS(m.revenue_generated-COALESCE(a.booked,0))) AS amount_discrepancies
FROM dbo.marketing_campaigns m LEFT JOIN actual a ON m.campaign_id=a.campaign_id GROUP BY m.channel;
