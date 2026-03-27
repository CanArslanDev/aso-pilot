# Rating & Review Strategy Prompt

Analyze current ratings, compare with competitors, identify trends, and build a strategy for improving ratings and managing reviews.

---

## Step 1: Load Configuration

1. Read `config/default.yaml` for app IDs and competitor IDs
2. Read `config/locales.yaml` for target markets
3. Read `history/` for previous rating snapshots (to identify trends)

---

## Step 2: Pull Current Ratings

### Your App

```
get_app_ratings(app_id, country="US")
```

Repeat for each Tier 1 locale market.

Record:
- Overall rating (all time)
- Recent rating (last 30/90 days if available)
- Total number of ratings
- Rating distribution (1-star through 5-star counts)
- Recent review sentiment

### Competitors

For each competitor:
```
get_app_ratings(competitor_id, country="US")
```

Record the same metrics for comparison.

---

## Step 3: Rating Comparison

### Comparison Table

| App | Overall | Recent | Total Reviews | 5-star % | 1-star % | Trend |
|-----|---------|--------|---------------|----------|----------|-------|
| Your App | 4.5 | 4.3 | 12,340 | 68% | 5% | Down |
| Comp A | 4.7 | 4.7 | 89,200 | 78% | 3% | Stable |
| Comp B | 4.2 | 4.0 | 5,600 | 55% | 12% | Down |
| Comp C | 4.6 | 4.5 | 34,100 | 72% | 4% | Stable |

### Key Metrics to Analyze

**Rating Gap**: Difference between your overall rating and the category average
- If below category average: critical issue, directly impacts conversion rate
- If at category average: baseline, focus on improving
- If above category average: competitive advantage, maintain

**Review Volume**: Total ratings compared to competitors
- Low volume + high rating = fragile (a few bad reviews can tank it)
- High volume + stable rating = resilient
- Low volume + low rating = urgent problem

**Trend Direction**: Is the recent rating higher or lower than overall?
- Recent > Overall: improving, keep doing what you are doing
- Recent < Overall: deteriorating, investigate cause
- Recent = Overall: stable

---

## Step 4: Analyze Rating Trends

### Historical Comparison

If previous rating data exists in `history/`, compare:

| Metric | 3 Months Ago | 1 Month Ago | Current | Trend |
|--------|-------------|-------------|---------|-------|
| Overall Rating | 4.6 | 4.5 | 4.5 | Slight decline |
| Monthly New Ratings | 450 | 380 | 320 | Declining volume |
| 1-star Rate | 4% | 5% | 6% | Increasing |

### Decline Investigation

If ratings are declining, investigate:
1. Was there a recent app update that introduced bugs?
2. Did a competitor launch a better feature?
3. Is there a specific version that correlates with bad reviews?
4. Are negative reviews concentrated in a specific market/locale?
5. Is there a pattern in negative review topics (crashes, UI, pricing)?

---

## Step 5: Review Analysis

### Negative Review Patterns

Analyze 1-star and 2-star reviews to identify recurring themes:

| Theme | Frequency | Example | Actionable? |
|-------|-----------|---------|-------------|
| Crashes on launch | 15% of 1-stars | "App crashes every time I open it" | Yes - fix bugs |
| Subscription price | 25% of 1-stars | "Too expensive for what it offers" | Maybe - pricing review |
| Missing feature | 10% of 1-stars | "No offline mode" | Yes - feature request |
| Slow performance | 20% of 1-stars | "Takes forever to load photos" | Yes - performance fix |
| UI confusing | 8% of 1-stars | "Can't find the export button" | Yes - UX improvement |

### Positive Review Patterns

Analyze 4-star and 5-star reviews to understand what users love:

| Theme | Frequency | Insight |
|-------|-----------|---------|
| AI features | 40% of 5-stars | Core differentiator - emphasize in ASO |
| Easy to use | 30% of 5-stars | UX is a strength - mention in descriptions |
| Filter quality | 20% of 5-stars | Popular feature - expand |

---

## Step 6: Rating Prompt Strategy (SKStoreReviewController / In-App Review API)

### When to Prompt for Ratings

Timing is critical. Prompt at moments of **peak satisfaction**, never during frustration.

#### Optimal Trigger Points

| Trigger | Why It Works | Platform |
|---------|-------------|----------|
| After completing a successful action | User just achieved their goal | Both |
| After using app X times (e.g., 5th session) | Invested user, likely positive | Both |
| After a feature milestone | User discovered value | Both |
| After saving/sharing a creation | Peak satisfaction moment | Both |
| After returning from a break (3+ days) | Engaged enough to come back | Both |

#### When NOT to Prompt

| Situation | Why It's Bad |
|-----------|-------------|
| First app launch | No relationship yet |
| After an error or crash | User is frustrated |
| During onboarding | Interrupts first experience |
| After a failed purchase | User is annoyed |
| Too frequently | Prompt fatigue, may leave 1-star out of spite |
| Immediately after update | May have bugs, user hasn't experienced changes |

### Implementation Guidelines

**Apple (SKStoreReviewController):**
- Apple limits to 3 prompts per 365-day period per app per device
- Apple controls when/if the prompt actually appears
- You cannot customize the prompt UI
- Call `requestReview()` at optimal trigger points
- Track when you last requested (locally) to spread out requests

**Google (In-App Review API):**
- Google has a quota but does not publish exact limits
- The review flow is managed by Google -- you cannot force it
- Call `launchReviewFlow()` at optimal trigger points
- Google may not show the prompt every time you call it
- No way to know if the user actually left a review

### Smart Prompt Logic

```
should_prompt_for_review():
  if days_since_last_prompt < 30: return false
  if total_prompts_this_year >= 3: return false  // Apple limit
  if user_reported_bug_recently: return false
  if app_crashed_this_session: return false
  if session_count < 5: return false
  if user_just_completed_positive_action: return true
  return false
```

---

## Step 7: Review Response Strategy

### Response Templates

#### Positive Review (4-5 stars)

```
Thank you for the kind words, {name}! We're glad you enjoy {specific_feature_they_mentioned}.
Your support means a lot to our team. If you have any suggestions for improvement,
we'd love to hear them at {support_email}.
```

**Rules:**
- Always thank the user
- Reference something specific from their review
- Keep it personal, not corporate
- Respond within 24-48 hours

#### Negative Review - Bug Report (1-2 stars)

```
We're sorry about this issue, {name}. Our team is aware of {the_specific_issue} and
we're working on a fix for the next update. In the meantime, please try {workaround}
or contact us at {support_email} so we can help resolve this for you directly.
```

**Rules:**
- Acknowledge the issue specifically
- Provide a workaround if possible
- Offer direct support channel
- Follow up after fixing the issue

#### Negative Review - Feature Request (1-2 stars)

```
Thank you for the feedback, {name}. We understand that {requested_feature} is important to you.
This is on our roadmap and we're working to bring it in a future update.
We'd love to hear more about your use case at {support_email}.
```

**Rules:**
- Validate their need
- Be honest about whether it's planned
- Invite further conversation

#### Negative Review - Pricing Complaint (1-2 stars)

```
Thank you for your feedback, {name}. We understand pricing is an important factor.
Our subscription helps us maintain and improve the app with regular updates and new features.
We offer {mention_free_features} at no cost. If you have specific suggestions about
our pricing, please reach out to {support_email}.
```

**Rules:**
- Don't be defensive about pricing
- Explain the value provided
- Mention free tier if applicable

#### Negative Review - Irrelevant/Spam

Do not respond to reviews that are clearly spam, about a different app, or contain offensive content. Flag them for removal through the platform's reporting tools.

---

## Step 8: Generate Strategy Report

Save to `data/ratings/{date}-rating-strategy.md`:

### Report Structure

```markdown
# Rating Strategy Report - {date}

## Current State
- Overall rating: X.X (X,XXX reviews)
- Recent trend: [improving/stable/declining]
- vs Category average: [above/at/below]
- vs Top competitor: [gap]

## Competitor Comparison
[Table from Step 3]

## Key Findings
1. [Most impactful finding]
2. [Second finding]
3. [Third finding]

## Negative Review Patterns
[Table from Step 5]

## Action Items

### Immediate (This Week)
- [ ] Fix: [specific bug from reviews]
- [ ] Respond to: [X unanswered negative reviews]

### Short Term (This Month)
- [ ] Implement review prompt at [specific trigger points]
- [ ] Address [top complaint theme] in next update

### Medium Term (This Quarter)
- [ ] Feature: [most requested feature from reviews]
- [ ] A/B test: different prompt timing strategies
- [ ] Goal: reach X.X rating by [date]

## Rating Improvement Targets
- Current: X.X
- 30-day target: X.X
- 90-day target: X.X
- Required actions to reach target: [specific steps]
```

---

## Step 9: Monitoring Cadence

| Activity | Frequency | Action |
|----------|-----------|--------|
| Check new reviews | Daily | Respond to negative reviews within 24h |
| Rating snapshot | Weekly | Record to track trends |
| Competitor rating check | Monthly | Compare and adjust strategy |
| Full rating strategy review | Quarterly | This full prompt |
| Prompt timing evaluation | Monthly | Analyze if current triggers are optimal |

---

## Impact on ASO

Ratings directly impact ASO in several ways:

1. **Search ranking**: Both Apple and Google factor ratings into search algorithm
2. **Conversion rate**: Higher rating = higher tap-to-install rate
3. **Featured eligibility**: Apple and Google prefer highly-rated apps for featuring
4. **Category ranking**: Rating contributes to category chart position
5. **Ad performance**: Higher-rated apps see better ad conversion rates

A 0.1-point rating improvement can increase conversion rate by 2-5%. Prioritize rating improvement alongside keyword optimization for maximum ASO impact.
