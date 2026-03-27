# ASO Report — {{DATE}}

**App:** {{APP_NAME}}
**Report Type:** {{REPORT_TYPE}}
**Generated:** {{TIMESTAMP}}

---

## Executive Summary

{{1-3 sentences summarizing overall ASO health, notable changes, and any urgent items requiring attention.}}

---

## Keyword Performance

| Metric | Current | Previous | Change |
|--------|---------|----------|--------|
| Keywords Tracked | {{N}} | {{N}} | {{+/-N}} |
| Keywords Ranked (top 100) | {{N}} | {{N}} | {{+/-N}} |
| Keywords in Top 10 | {{N}} | {{N}} | {{+/-N}} |
| Keywords in Top 3 | {{N}} | {{N}} | {{+/-N}} |
| Avg. Rank (ranked keywords) | {{N}} | {{N}} | {{+/-N}} |

### Ranked Keywords by Store

| Store | Tracked | Ranked | Top 10 | Top 3 |
|-------|---------|--------|--------|-------|
| {{store_code}} | {{N}} | {{N}} | {{N}} | {{N}} |

---

## Biggest Movers

### Gainers (rank improved)

| Keyword | Store | Previous | Current | Change | Popularity |
|---------|-------|----------|---------|--------|------------|
| {{keyword}} | {{store}} | {{rank}} | {{rank}} | {{+N}} | {{score}} |

### Losers (rank dropped)

| Keyword | Store | Previous | Current | Change | Popularity |
|---------|-------|----------|---------|--------|------------|
| {{keyword}} | {{store}} | {{rank}} | {{rank}} | {{-N}} | {{score}} |

---

## New Rankings

Keywords that entered the top 100 since last check.

| Keyword | Store | Current Rank | Popularity |
|---------|-------|--------------|------------|
| {{keyword}} | {{store}} | {{rank}} | {{score}} |

## Lost Rankings

Keywords that dropped out of the top 100 since last check.

| Keyword | Store | Previous Rank | Popularity |
|---------|-------|---------------|------------|
| {{keyword}} | {{store}} | {{rank}} | {{score}} |

---

## Competitor Snapshot

| Competitor | Store Rating | Recent Changes | Overlap Keywords |
|------------|-------------|----------------|------------------|
| {{name}} | {{rating}} | {{notes}} | {{count}} |

---

## Revenue Metrics

> Requires RevenueCat MCP. Omit this section if not connected.

| Metric | Current | Previous | Change |
|--------|---------|----------|--------|
| MRR | ${{N}} | ${{N}} | {{+/-$N}} |
| Active Subscribers | {{N}} | {{N}} | {{+/-N}} |
| Active Trials | {{N}} | {{N}} | {{+/-N}} |
| Trial-to-Paid Rate | {{N}}% | {{N}}% | {{+/-N}}% |
| Churn Rate | {{N}}% | {{N}}% | {{+/-N}}% |
| Active Users | {{N}} | {{N}} | {{+/-N}} |

---

## Metadata Changes Made

> List any metadata changes made during this session. If this is a check-only report with no changes, write "No changes made."

| Store | Locale | Field | Action | Details |
|-------|--------|-------|--------|---------|
| {{store}} | {{locale}} | {{field}} | {{updated/created/rolled back}} | {{brief detail}} |

---

## Recommendations for Next Cycle

1. {{Actionable recommendation with context}}
2. {{Actionable recommendation with context}}
3. {{Actionable recommendation with context}}

**Suggested next check:** {{date or timeframe}}

---

## Tool Status

| Tool | Status | Notes |
|------|--------|-------|
| Astro MCP | {{Connected / Not connected}} | {{apps tracked, last sync}} |
| ASC CLI | {{Authenticated / Not available}} | {{active profile}} |
| gplay CLI | {{Authenticated / Not available}} | {{auth status}} |
| RevenueCat MCP | {{Connected / Not configured}} | {{project info}} |
