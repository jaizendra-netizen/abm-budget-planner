package.path = "src/?.lua;" .. package.path
local P = require("abm_budget_planner")
local n = 0
local function eq(a, b, msg)
  n = n + 1
  if a ~= b then error(string.format("FAIL %s: got %s expected %s", msg, tostring(a), tostring(b))) end
end
local function fails(f, ...)
  n = n + 1
  if pcall(f, ...) then error("expected an error") end
end

eq(P.floor(4), 1200, "two audiences in two regions is four ad sets")
eq(P.floor(1), 300, "one ad set")
eq(P.floor(2, 30), 1800, "group budget minimum")
eq(P.floor(3, 10, 7), 210, "custom days")
fails(P.floor, 0)
fails(P.floor, 2, -1)

local w = P.week(20)
eq(w.busy_day_max, 40, "twice the daily")
eq(w.week_max, 140, "seven times daily")
eq(P.daily_from_week(700), 100, "weekly to daily")
fails(P.week, 0)

eq(P.ads(50, 8, 2), 3, "50 / 8 / 2 rounds down to 3")
eq(P.ads(10, 8, 2), 0, "too thin for one ad")
fails(P.ads, 50, 0, 2)

local r = P.result(300, 60)
eq(string.format("%.1f", r.roas), "5.0", "roas")
eq(string.format("%.0f", r.roi_pct), "400", "roi on ad spend alone")
local r2 = P.result(300, 60, 40)
eq(string.format("%.0f", r2.roi_pct), "200", "roi with other costs")
eq(r2.cost, 100, "cost includes other")
fails(P.result, 100, 0)
fails(P.result, 100, 10, -5)

eq(select(1, P.check_daily(10)), true, "10 meets the floor")
eq(select(1, P.check_daily(9.99)), false, "below floor")
eq(select(1, P.check_daily(20, true)), false, "20 below group floor")
eq(select(1, P.check_daily(30, true)), true, "30 meets group floor")

eq(#P.check_audience(300, 1000), 0, "ok audience")
eq(#P.check_audience(299), 1, "too few members")
eq(#P.check_audience(500, 299), 1, "too few rows")
eq(#P.check_audience(500, 500), 1, "allowed but below recommended")
eq(#P.check_audience(100, 100), 2, "both")

print("ok: " .. n .. " checks")
