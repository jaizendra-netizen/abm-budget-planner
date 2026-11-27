# abm-budget-planner

A Lua command-line calculator for the budget arithmetic in
[LinkedIn ABM in 2026: How to Run Account-Based Marketing on LinkedIn, Step by Step](https://www.onegtmlab.dev/blog/linkedin-abm).
The guide says to start from LinkedIn's own rules, not from a number someone quoted you. This tool turns those rules into
commands, so a plan can be checked in seconds. Lua 5.3 or newer, no dependencies.

## What it calculates

| Command | Question it answers | Rule it applies |
| --- | --- | --- |
| `floor` | What is the least I can spend a month? | ad sets x minimum daily budget x days |
| `week` | How much can a day or a week really cost? | a busy day can run up to twice the daily budget, never more than seven times the daily budget in a week |
| `ads` | How many live ads can one ad set test fairly? | daily budget / cost per click / clicks wanted per ad per day |
| `result` | What did the spend return? | ROAS = revenue / ad spend; ROI = (revenue - cost) / cost |
| `daily` | Is this daily budget above the minimum? | minimum per campaign, higher with Dynamic Group Budget on |
| `audience` | Will this audience and company list serve? | 300 matched members per ad set; 300 rows in a company list, 1,000 or more recommended |

The defaults are the minimums the guide quotes (read on 29 October 2026): $10 a day per campaign, $30 with Dynamic Group
Budget on, 300 members, 300 rows. LinkedIn changes these, so check its help pages before you plan and edit the table at
the top of `src/planner.lua` if they have moved.

## Use

```bash
bin/abm-budget floor --ad-sets 4                         # $1200.00 a month at the floor
bin/abm-budget week --daily 50                           # busiest day $100.00, weekly ceiling $350.00
bin/abm-budget week --weekly 700                         # work backwards from a weekly number
bin/abm-budget ads --daily 50 --cpc 8 --clicks 2         # 3 live ads
bin/abm-budget result --revenue 100000 --spend 20000 --other 5000
bin/abm-budget daily --daily 20 --group-budget           # BELOW the $30 minimum (exit 1)
bin/abm-budget audience --members 450 --rows 1200
```

Two audiences in two regions is four ad sets, so the floor is at least $1,200 a month before you test anything. Plan the
weekly number, not the daily one: LinkedIn may spend double on a busy day and pay it back later in the same week. Measure
return over months, because buying committees take that long to close. The cost-per-click numbers in the examples are made
up to show the arithmetic; use your own from the first two weeks of spend. `examples/plan.sh` runs a full example.

Commands that check a rule (`daily`, `audience`) exit 1 when the check fails, so they work in scripts.

## Test

```bash
lua tests/test.lua
```

MIT licensed.
