# Campaign Conversion Analysis with SQL

Which leads should a sales team call, and when should it stop calling? This project answers that with SQL, using 45,211 customer records from a Portuguese bank's phone campaigns.

**Tools:** SQL (CTEs, recursive CTEs, window functions), SQLite, Python, Pandas, Matplotlib

## Key findings

| Question | Answer |
|---|---|
| How well did the campaign convert? | 11.7% of customers subscribed (5,289 of 45,211), at about 24 calls per subscription |
| Do repeat calls keep working? | Success falls from 5.7 per 100 first calls to 2.3 per 100 fifth calls and 1.0 per 100 tenth calls |
| What would a 5-call limit have done? | Cut calls by 16.9% and lost 4.8% of subscriptions |
| Was effort spent in the right months? | May had 30% of customers but the lowest conversion (6.7%). March, September, October and December converted at 44-52% on small volumes |
| Who should be called first? | Customers who subscribed in an earlier campaign converted at 64.7%, against 9.2% for people never contacted before |
| Which cold leads look best? | Retired customers in the top balance quartile converted at 24.8%, 2.7 times the cold-lead average |

![Success by call attempt](charts/call_attempts.png)
![Volume and conversion by month](charts/month_volume_vs_conversion.png)
![Conversion by contact history](charts/previous_outcome.png)

## Recommendations

1. Limit most leads to 5 call attempts and move the saved time to new leads.
2. Call past subscribers first.
3. Among new leads, start with the highest-ranked job and balance segments.
4. Test more outreach in March, September, October and December before moving budget, because those months had few customers.

## Limits

- These are patterns in past data, not proof of cause. The high-converting months may reflect who was called, not the month itself.
- The call-limit result assumes customers who subscribed after call 5 would not have subscribed earlier.
- The data covers one bank from 2008 to 2010.

## Run it

```bash
pip install -r requirements.txt
python analyze.py
```

The script loads the CSV into SQLite, runs each query in `sql/`, and writes tables to `results/` and charts to `charts/`.

```text
data/       source data
sql/        one query per business question
results/    query output as CSV
charts/     charts used above
analyze.py  runs everything
```

## Credits

Data: S. Moro, P. Rita and P. Cortez, [Bank Marketing](https://archive.ics.uci.edu/dataset/222/bank+marketing), UCI Machine Learning Repository, CC BY 4.0.

Code and write-up developed with AI assistance (Claude).
