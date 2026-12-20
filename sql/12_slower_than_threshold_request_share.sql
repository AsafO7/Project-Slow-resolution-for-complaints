/* Q6. What share of requests take longer than the slow threshold (30 days), and which complaint types contribute the most?
 * Population: complaints_view (770,586 requests).
 * Method: conditional counts per type: contribution = the type's share of all slow requests; slow rate = share of the type's own requests.
 *   Types under 20,000 requests (Q2 rule) are flagged on the rate: SAFETY, ELEVATOR, OUTSIDE BUILDING.
 * Result: 99,281 requests (12.9%) exceed 30 days. UNSANITARY CONDITION 25.9%, PLUMBING 13.8%, DOOR/WINDOW 11.2% of them (50.9% together).
 *   Sensitivity: over 21 days 17.32%, over 45 days 8.85%, over 100 days 3.58% (change 30 in the query for 21, 45 or 100).
 * Output: overall; by type (total, slow count, slow rate, contribution); sensitivity.
 * Meaning and caveat: findings summary, Q6. */

SELECT
  COUNT(*) AS total,
  COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / COUNT(*), 1) AS slow_requests_rate
FROM complaints_view;

SELECT complaint_type,
  COUNT(*) AS total,
  COUNT(*) FILTER (WHERE days_to_close > 30) AS slow_requests,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / COUNT(*), 1) AS slow_requests_rate,
  ROUND(100.0 * COUNT(*) FILTER (WHERE days_to_close > 30) / SUM(COUNT(*) FILTER (WHERE days_to_close > 30)) OVER (), 1) AS pct_of_all_slow
FROM complaints_view
GROUP BY complaint_type
ORDER BY slow_requests DESC;