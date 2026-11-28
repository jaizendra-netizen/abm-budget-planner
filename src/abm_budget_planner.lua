-- LinkedIn ABM budget arithmetic. Pure functions, no I/O.
local M = {}

-- Defaults are the minimums quoted in the guide; every one can be overridden
-- because LinkedIn changes its rules. Check LinkedIn's own help pages first.
M.defaults = {
  min_daily = 10,          -- minimum daily budget per campaign
  min_daily_group = 30,    -- minimum daily budget with Dynamic Group Budget on
  min_lifetime_new = 100,  -- minimum lifetime budget, new inactive campaign
  busy_day_factor = 2,     -- a day can run up to 100% over the daily budget
  week_factor = 7,         -- never more than 7x the daily budget in a week
  min_members = 300,       -- matched members needed for an ad set to serve
  min_rows = 300,          -- rows needed in an uploaded company list
  rec_rows = 1000,         -- list size recommended
}

local function positive(v, name)
  if type(v) ~= "number" or v <= 0 then
    error(name .. " must be a positive number", 0)
  end
  return v
end

-- Monthly floor = ad sets x minimum daily budget x days.
function M.floor(ad_sets, daily, days)
  daily = daily or M.defaults.min_daily
  days = days or 30
  positive(ad_sets, "ad sets"); positive(daily, "daily"); positive(days, "days")
  return ad_sets * daily * days
end

-- Plan by the week: the largest single day and the weekly ceiling.
function M.week(daily)
  positive(daily, "daily")
  return {
    daily = daily,
    busy_day_max = daily * M.defaults.busy_day_factor,
    week_max = daily * M.defaults.week_factor,
  }
end

-- Daily budget implied by a weekly number you can live with.
function M.daily_from_week(weekly)
  positive(weekly, "weekly")
  return weekly / M.defaults.week_factor
end

-- Ads per ad set = daily budget / cost per click / clicks wanted per ad per day.
function M.ads(daily, cpc, clicks)
  positive(daily, "daily"); positive(cpc, "cpc"); positive(clicks, "clicks")
  return math.floor(daily / cpc / clicks)
end

-- ROAS = revenue / ad spend. ROI = (revenue - cost) / cost, where cost is the
-- ad spend alone unless other costs (fees, tools) are given.
function M.result(revenue, spend, other)
  positive(revenue, "revenue"); positive(spend, "spend")
  other = other or 0
  if other < 0 then error("other costs cannot be negative", 0) end
  local cost = spend + other
  return {
    roas = revenue / spend,
    roi_pct = (revenue - cost) / cost * 100,
    cost = cost,
  }
end

-- Daily budget check against the floor.
function M.check_daily(daily, group)
  positive(daily, "daily")
  local floor_v = group and M.defaults.min_daily_group or M.defaults.min_daily
  return daily >= floor_v, floor_v
end

-- Audience check: matched members and, optionally, uploaded rows.
function M.check_audience(members, rows)
  local issues = {}
  if members ~= nil and members < M.defaults.min_members then
    issues[#issues + 1] = string.format(
      "only %d matched members; an ad set needs %d to serve", members, M.defaults.min_members)
  end
  if rows ~= nil then
    if rows < M.defaults.min_rows then
      issues[#issues + 1] = string.format(
        "only %d rows; a company list needs at least %d", rows, M.defaults.min_rows)
    elseif rows < M.defaults.rec_rows then
      issues[#issues + 1] = string.format(
        "%d rows is allowed but %d or more is recommended", rows, M.defaults.rec_rows)
    end
  end
  return issues
end

return M
