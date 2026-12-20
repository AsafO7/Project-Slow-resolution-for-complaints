# NYC 311: Why Are Some HPD Requests Resolved Slowly?

An analysis of 770,586 closed housing-complaint requests handled by NYC's Department of Housing Preservation and Development (HPD) in 2025. The question: **where does slow resolution concentrate, and where would a focused effort reduce it the most?**

**Tools:** PostgreSQL (DBeaver) for cleaning and analysis, Power BI for the dashboard.
**Data:** NYC Open Data, 311 Service Requests (dataset ID `erm2-nwe9`), filtered to HPD requests created in 2025 (774,535 rows before cleaning).

## Headline results

- **Typical vs slow:** the median request closes in **3.30 days**, but the 90th percentile (P90) is **39.85 days**. The problem is the slow tail, not the typical case.
- **12.88% of requests (99,281) take longer than 30 days.** 3.58% take longer than 100 days.
- **Slow requests concentrate in a few mid-volume types.** UNSANITARY CONDITION (25.9%), PLUMBING (13.8%) and DOOR/WINDOW (11.2%) account for about half of all slow requests. HEAT/HOT WATER, the largest type (314,378 requests), is almost never slow (49 requests).
- **Volume and slowness are separate problems.** The three busiest types and the three slowest by P90 (GENERAL 88.2 days, APPLIANCE 85.4, DOOR/WINDOW 76.8) share no type.
- **MANHATTAN has the slowest tail** (P90 71.68 days, against 21.64 for STATEN ISLAND), although the boroughs differ by only about a day at the median.
- **Channel and month differences mostly reflect complaint mix.** MOBILE looks fastest only because it is used only for HEAT/HOT WATER. The summer rise in the median comes from HEAT/HOT WATER requests dropping, not from types getting slower.
- **Best target, under a stated assumption:** if every request that closed in over 30 and up to 50 days closed up to 20 days sooner, **BRONX** would give the biggest reduction (15,077 requests, 15.2% of all slow requests), and **UNSANITARY CONDITION** is the best single type (10,318 requests, 10.4%).

Reconciling two results: MANHATTAN has the higher slow rate (17.5% vs 12.6%), but BRONX has many more requests in the 30-to-50-day band, so it has more to gain.

## Method

- **Population:** `complaints_view`, requests created in 2025 that are Closed with a duration above zero (770,586). Open requests (3,093) and zero-duration records (856) are excluded and handled in separate checks.
- **Measures:** median and P90 of resolution time (closed date minus created date), never averages. Slow = over 30 days. Very slow = over 100 days, kept in the data and reported as a band.
- **Group-size rules:** a P90 rests on the slowest 10% of a group, so complaint types need at least 20,000 requests, and borough, channel and month cells need at least 3,000.
- **Reconciliation:** the raw table (untouched) reconciles to the cleaned tables at 774,535 rows.

## Questions answered

| # | Question | Script |
|---|----------|--------|
| Q1 | How long does HPD take, and how far apart are typical and slow cases? | `07_median_and_90th-percentile_res_time.sql` |
| Q2 | Which complaint types are busiest and which are slowest? | `08_high_volume_complaint_type.sql` |
| Q3 | Does resolution time differ by borough? | `09_resolution_time_by_borough.sql` |
| Q4 | Does the channel relate to resolution time? | `10_resolution_time_by_channel.sql` |
| Q5 | Does it change by month? | `11_resolution_time_by_month.sql` |
| Q6 | What share is slow, and which types contribute most? | `12_slower_than_threshold_request_share.sql` |
| Q7 | How do impossible durations affect results? | `13_impossible_durations_change.sql` |
| Q8 | How should still-open requests be treated? | `14_open_requests_handling.sql` |
| Q9 | Within the slowest type (GENERAL), what explains delay? | `15_desc_vs_res_desc_slowest_complaint.sql` |
| Q10 | Which borough or type gives the biggest reduction in slow requests? | `16_slow_requests_reduction.sql` |
| Check | Do flagged "still open" and duplicate-notice rows change the conclusions? | `17_flagged_rows_comparison.sql` |

Each question has a Finding, Meaning and Caveat in the **Findings Summary**. Every number in the project documents comes from a saved query, or can be reproduced by changing one constant in a saved query.

## Dashboard (Power BI)

Three pages, each titled with its finding:

1. **Manhattan has the slowest tail.** Borough, month and channel views, with a complaint-type slicer.
![Page 1](/images/page_1.png)

2. **Three complaint types cause about half of slow requests.** Share of slow requests, volume, P90, and volume against slow rate.
![Page 2](/images/page_2.png)

3. **Where a focused effort pays off most.** The 30-to-50-day band by borough and type, shown as an assumption, not a forecast.
![Page 3](/images/page_3.png)

Cards with no filters reconcile to the SQL results, and a slicer test was checked against a query (UNSANITARY CONDITION: 25,752 slow requests, 25.9% of all slow requests). A technical note on tables, relationships and measures is included at the end of the PDF.

## Limitations

- **Open requests** (3,093) are excluded from duration statistics. Nearly all are already older than 100 days, so the P90 and slow rates are understated. Including them with their current age as a minimum duration moves the P90 from 39.85 to 41.31 days and the slow rate from 12.88% to at least 13.22%.
- **"Closed" means closed in the 311 system**, not necessarily when the problem was fixed.
- **The 30-day threshold is a chosen round number.** The slow share ranges from 8.9% to 17.3% across the 45-, 30- and 21-day cutoffs, but the leading contributors stay the same.
- **The Q10 scenario is an assumption.** The data cannot show whether a 20-day cut is achievable. The ranking holds with 10-day and 30-day cuts, but the size of the impact changes.
- **Differences are associations, not causes.** One year of data only, so seasonality is not confirmed.
- **Headline figures depend on keeping flagged rows.** Excluding the 92,900 flagged requests (12.1%) raises the median to 4.19 days, the P90 to 44.84 and the slow share to 14.52%, but the ranking of slow types barely changes.
- **Group-size thresholds** are typed into the dashboard's visual filters, so changing a threshold means editing each filter. The page 3 type chart does not apply the 20,000 rule (SAFETY, ELEVATOR and OUTSIDE BUILDING appear, about 1% of the band); the page footnote says so.

## AI-assisted workflow

I used Claude (Anthropic) as a reviewer and mentor throughout this project. The analysis, the choice of rules and every number come from my own queries; Claude was not used as a source of numbers.

**In the dashboard stage, Claude was used to:**
- Review my DAX measures and dashboard screenshots, listing issues with reasons. I made the fixes myself. Examples: a group-size flag that always returned the total, a text measure that showed 0.38 instead of 15.2%, and line charts used for unordered categories.
- Draft the three page titles from my Findings Summary.
- Draft the technical note and assemble the PDF from my exported page images.

**How I verified it:**
- Dashboard cards with no filters were compared with my saved SQL results, and a slicer selection was compared with a query.
- Claude's recomputations of my numbers were compared with my results. For example, the page 3 borough bands sum to 37,664, the Q10 total.
- I corrected Claude where it was wrong, for example when it assumed I was using group-size measures that I had replaced with typed visual filters.
- Every figure in this repository comes from a saved query.

**In the SQL and Findings Summary stage (Q7 to Q10), Claude was used to:**
- Set the task and criteria for each question, without expected numbers or solution code, so the first attempt was mine.
- Review each submitted query in one pass, listing issues with reasons. Examples: "with" and "without" versions that differed in more than one thing (Q7, Q8), a slow rate divided by the wrong denominator (Q9, Q10), and a conclusion in a header that the output did not support.
- Recompute my outputs and flag mismatches, for example the Q7 reconciliation (771,442 - 856 = 770,586 requests).
- Give hints on request, concept first. When I was stuck, Claude wrote part of the code: the Q7 side-by-side comparison (a `UNION ALL` of the "with" and "without" versions) and the first step of the Q9 grouping (labeling small groups as "Other" before aggregating). I read, ran and checked both against my own outputs.
- Suggest the wording and thresholds of the Q9 rule (10 percentage points or 20 days). I adopted them after seeing the output, and the Q9 caveat says so.
- Draft the Finding, Meaning and Caveat text for Q7 to Q10 from my verified outputs. I checked every number in them against my own results.

**In the scoping and cleaning stages (Stages 1 and 2) and Q1 to Q6, Claude was used to:**
- Check the dataset's current details by search, propose three candidate business problems (slow resolution, backlog, repeat complaints), and write the ten stakeholder questions for the one I chose. I chose slow resolution, and I chose the agency and year myself by counting requests per agency.
- Explain how to download a slice and how SoQL works, with toy examples on made-up tables. I ran every query against the real dataset.
- Set the task, acceptance criteria and a time budget for each stage, without expected numbers or solution code, so the first attempt was mine.
- Review each submission in one pass, listing issues with reasons. Examples: a cleaning script that dropped the raw table, a flag that could never fire, a case-sensitive `LIKE` that matched nothing, a `GROUP BY` without an aggregate that silently collapsed rows (Q1 and Q6), a percentile taken from the wrong bucket, a "same rank" test used as an overlap measure (Q2), averages where my own rule required median and P90 (Q3), and overall results that hid a complaint-type mix effect (Q4 and Q5).
- Explain concepts when I asked (converting text to timestamps, NULL versus blank, percentile functions, reconciliation, CTE scope), concept first, with toy examples. When I was stuck, Claude wrote the `01_load.sql` shell with my import settings left blank, a few one-line fixes (for example the settings lines in `01_load.sql`), and one query outright: the Q4 overall-by-channel query. I ran and checked them.
- List my issue-log entries in a table using my counts. I wrote the decisions and reasons.
- Draft the scoping document when I asked. I filled in the settings and decisions only I knew, and corrected it. Later, at my request, Claude edited the Project Summary, issue log and Findings Summary to fix inconsistencies.
- Write the header comments for Q2, Q4, Q5, Q6, and draft the Finding, Meaning and Caveat text for Q1 to Q6 from my verified results. I corrected the drafts and checked every number against my own outputs.

**How I verified it:**
- I re-ran the checks Claude suggested in DBeaver. Every count in the issue log comes from my queries, and the raw table reconciles to the cleaned tables at 774,535 rows.
- Claude rebuilt a PostgreSQL test database from my CSV and ran my scripts to recompute my numbers. It found, for example, a missing semicolon in my profiling script, which I fixed.
- I corrected Claude where it was wrong. When it doubted that PostgreSQL supports the `[:ascii:]` regex class, I tested it and it worked. Claude first read the "Closed but still open" messages as one group of unresolved requests. My message-by-status table showed that 90,361 of them were duplicate notices, so the check became two separate flags.
- I told Claude to delete any claim from the documents that has no saved query, instead of adding queries to support it. That rule is now in this README.
- The decisions were mine: the 30- and 100-day thresholds, keeping the flagged rows, flagging the 'Unspecified' borough instead of deleting it, and the group-size rules.

## Repository contents

- `Findings_Summary.docx`: Q1 to Q10 and the flagged-rows check, each with Finding, Meaning, Caveat and query.
- SQL scripts `01` to `17`: setup, cleaning, reconciliation and analysis queries.
- `Complaints_Dashboard.pbix`: the Power BI report.
- `NYC311_Dashboard.pdf`: the three dashboard pages and the technical note.
- Project Summary and issue log.
