# Research Log — regime_trader

Daily regime detection entries appended here.
Format:

## YYYY-MM-DD — Regime Detection

### Account
- Equity: $X
- Cash: $X
- Open positions: N

### Regime Signal
- Detected regime: LOW_VOL / MID_VOL / HIGH_VOL
- Confidence: X%
- Consecutive bars: N
- Flickering: yes/no

### ETF Snapshot (from Alpaca REST)
- SPY: $X (Xd chg: X%)
- QQQ: $X (Xd chg: X%)
- IWM: $X (Xd chg: X%)

### Cross-Enrichment Signal (from trading-bot)
- Sector momentum: X
- Active earnings/catalyst risk: yes/no (detail)
- Regime gate: OPEN / BLOCKED

### Signals Generated
| ETF | Side | Shares | Entry | Stop | Conf | Reason |
|-----|------|--------|-------|------|------|--------|

### Decision
TRADE or HOLD

## 2026-07-13 — Market Intel (regime_trader)
| Source | Type | Item | Regime Signal | Vol Bias | Relevance |
|--------|------|------|----------------|----------|-----------|
| Yahoo Finance | blog | Strait of Hormuz tensions squeeze Wall St pre-bell; US airstrikes on Iran, Iran retaliates; futures/oil react | Fresh war escalation, risk-off open | HIGH | High — direct SPY/QQQ/IWM driver |
| WSJ Markets | blog | Oil rises, gold slides on fresh U.S.-Iran strikes ("reviving concerns about inflation and prospects of tighter monetary policy") | Inflation-driven risk-off; gold down not up (hike fear dominates) | HIGH | High |
| WSJ Markets | blog | "Oil Prices Could Stay Elevated as Mideast Tensions Rise"; Treasury yields edge higher | Sustained energy/rate pressure | HIGH | High |
| CNBC — Finance | blog | Kalshi traders: Strait of Hormuz traffic won't normalize until 2027 (only 43% odds by Dec 1) | Prediction markets pricing prolonged disruption | HIGH | Med-High |
| CNBC — Finance | blog | Kalshi traders: odds gas >$3.50 through election day jump to 75% | Sustained energy/inflation pressure | HIGH | Med |
| Investing.com — Market Overview (3 headlines) | blog (title-only) | "US Markets Open to a War", "Gulf Tensions Igniting Risk-Off Monday", "Middle East Tensions Fuel Fed Hike Bets" | Risk-off + hawkish repricing | HIGH | High — but headline-only, low confidence detail |
| Seeking Alpha — Market Currents | blog (title-only) | Crude oil climbs >3% as US/Iran fight for Hormuz control | Oil-driven vol confirmation | HIGH | Med — title only |
| Liberty Street Economics (NY Fed) | blog | Tariff pass-through survey: ~47% service / 44% mfg firms still plan further price hikes from tariffs | Sticky, still-building inflation input | Supports HIGH | High — Fed/HMM relevant |
| Liberty Street Economics (NY Fed) | blog | Small Business Credit Survey: majority of goods/retail firms report tariff cost challenges in 2025 | Inflation persistence, corroborates above | Supports MID-HIGH | Med |
| Motley Fool | blog | Fed minutes show rate HIKE (not cut) "fully on the table" 2026; CME FedWatch shows 81.9% odds fed funds ends year above current range | Hawkish Fed regime shift | HIGH | High |
| CNBC — Economy | blog | Fed June minutes show officials split on rate direction ("family fight" could drag on) | Policy uncertainty at the Fed | MID-HIGH | High |
| Federal Reserve (official) | blog | June 16-17 FOMC minutes released; Warsh names task force leadership | Institutional/Fed governance context | Neutral | Med |
| Yahoo Finance | blog | Stocktwits retail sentiment: bullish on SPY, neutral on QQQ during Iran-driven selloff | Rotation: SPY favored over QQQ in sentiment | Rotation signal | High — direct SPY/QQQ split |
| Motley Fool | blog | "3 Dividend Stocks Leading 2026's Rotation Into Value" — tech worst H2 sector so far; capital flowing to energy/financials/healthcare/staples after soft jobs report | Broadening away from AI/tech mega-caps | Rotation (QQQ risk, IWM/value tailwind) | High |
| ETF Trends (VettaFi) | blog | "'Mega-Rotation' Could Lift This Income ETF" — breadth widening beyond AI trade, brief July 7 pullback | Confirms broadening/rotation | Med-High | High |
| ETF Trends (VettaFi) | blog | "Broadening Trade Returns as Conflict Eases. Can It Outlast a Hawkish Fed and Fading Liquidity?" — H1 2026 recap | Rotation thesis now tested by hawkish Fed + fading liquidity | Cautionary | High |
| The Big Picture (Ritholtz) | blog | Monday reads cite WSJ survey: "War Leaves Economy With More Stubborn Inflation," economists raising 2027 inflation forecasts | Confirms sticky-inflation narrative independently | HIGH | Med-High |
| Motley Fool | blog | Michael Burry places AI short bets, calls it "the beginning of the end" (single-name framed but macro AI-bubble theme) | AI-bubble sentiment risk flag | Vol risk | Med |
| WSJ Markets | blog | "The Quarter-Trillion-Dollar Onslaught of AI Bonds Is Testing Investors' Limits" | Credit-market stress from AI capex debt issuance | Vol risk | Med-High |
| WSJ Markets | blog | "AI Jitters Weigh on Nasdaq Futures"; "Tech Stock Jitters Just Went Off the Charts" | Tech-specific volatility elevated | HIGH (QQQ-specific) | High |
| ETF Trends (VettaFi) | blog | Bitcoin ETFs in longest outflow streak on record (~$8B over 8 weeks); early signs of a bounce | Risk-appetite cooling in crypto, tentative stabilization | Med | Low-Med (sentiment proxy, not ETF universe) |
| ETF Trends (VettaFi) | blog | "So Far, So Good" — soft June jobs report (+57k, participation 61.5%) reduced odds of immediate July hike; front-end yield curve rallied | Partial dovish counter-signal to the hawkish narrative | Mixed | High |
| ETF Trends (VettaFi) | blog | Treasury Yields Snapshot 7/10: 10y 4.56%, 2y 4.21% | Rate-level/curve data point (normal curve) | Context | Med |
| Motley Fool + Yahoo Finance (2 sources) | blog | Bank earnings season opens Tue 7/14: JPM, WFC, C, GS, BAC report | Cross-source macro read via bank earnings | Catalyst event (2 days out) | High — earnings/catalyst filter relevant |
| WSJ Markets | blog | "How to Invest When the Global Crises Never Stop" — argues bond yields need higher risk premium in a multi-crisis world | Wealth-mgmt regime framing | Context | Med |
| CNBC — Economy | blog | India inflation accelerates to 4.38% in June (Iran war + food/energy); China CPI soft but PPI near 4-yr high | Global inflation spillover from war, independent of US sources | HIGH | Med |
| ETF Trends (VettaFi) | blog | "Focus on Intent" — post-tax-season reminder to revisit estate planning docs | Wealth-mgmt (generic) | Low direct | Low |
| WSJ Markets | blog | "10 of the Best Financial Advisor Companies" — fiduciary RIA rankings | Wealth-mgmt reference | Low | Low |
| Motley Fool (3 items) | blog | Retirement/Social Security personal-finance pieces ("$500k enough to retire?", SS claim-at-70 math, spousal benefits) | Wealth-mgmt, evergreen | n/a | Low |
| FRED Blog (St. Louis Fed) | blog | Primary vs. total deficit history; foreign-held US assets ~59% equities / ~24% Treasuries | Fiscal/macro background context | Low-Med | Low |
| IG France (Alexandre Baradez) | youtube (title-only) | "MarketLive: derniers tendances graphiques des marchés" | Unknown content — title-only | Low confidence | Low |
| Motley Fool (46 remaining items) | blog | Single-stock/AI-name deep dives (Nvidia, SpaceX, Micron, Nike, Salesforce, UnitedHealth, etc.) and generic index-fund/retirement explainers | — | — | Low — outside ETF-only mandate |
| ETF Trends (VettaFi) (~35 remaining items) | blog | Niche ETF launches and sector pieces (nuclear, drones, dividends, CLOs, healthcare, REITs) | — | — | Low-Med — product-level, not macro |
| WSJ Markets (~35 remaining items) | blog | M&A/deals, opinion columns, company-specific stories (UniCredit/Commerzbank, Circle bank charter, etc.) | — | — | Low |
| Investing.com — Stock Market News (10 items) | blog (title-only) | Single-company headlines (Q32 Bio, Ford/Unifor, Meta data center, Fraport, etc.) | — | — | Low — title-only |
| Seeking Alpha — Market Currents (6 remaining items) | blog (title-only) | Single-company news headlines (CoreCivic, Ocugen, Gamehaus, Cathie Wood trades, etc.) | — | — | Low — title-only |

## 2026-10-24 — YouTube Intel
Note: pipeline now `scripts/intel_monitor.py` (youtube_monitor.py removed); first check since 2026-07-13 → 310 items. YouTube transcripts unavailable (egress CAPTCHA wall; 96 queued for off-cloud fetch) → YouTube rows are TITLE-ONLY, low confidence. Regime reads below lean on blog/news content.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| WSJ Markets + Yahoo (2 sources) | "Stock Selloff Continues as Oil Surges"; "Oil Prices Hit Five-Month High"; "Stocks Fall to End Volatile Week" (10/23) | Oil spike + Middle East escalation → inflation fear, volatile week; risk-off tilt | HIGH — vol regime shifting up |
| Yahoo (IBD) | "S&P 500, Dow Drop As Elevated Oil Prices Stoke Inflation Fears Ahead Of Fed Meeting Next Week" | FOMC next week = catalyst within 2 days of weekend → HOLD filter applies Fri/Mon-Tue | HIGH — catalyst filter |
| WSJ | "U.S. Tech Stocks Drop on AI Spending Concerns"; "Weak Points in AI Bonds"; "Meta's Hunt for AI Capital" | AI-capex credit worry → QQQ weaker vs SPY/IWM | HIGH — QQQ sizing |
| WSJ / Yahoo | "Treasury Yields Rise… French Concerns"; "Blackstone Hit by Rising Rates"; Trump–Fed Chair Warsh friction | Higher yields, Fed-independence risk, European bond stress | MED-HIGH — rates/vol |
| WSJ | "Healthcare Stocks Rallying, Flashing a Warning for the Rest of the Market" | Defensive rotation | MED — risk-off confirmation |
| Federal Reserve | FOMC minutes (Sep 15-16) released 10/07; statement/SEP 9/16 (no body text) | Content not in feed; check manually | MED |
| NY Fed Liberty Street | "Navigating Geoeconomic Risk in the U.S. Stock Market" (10/01) | Export-control/geo shocks hit many US stocks via common exposure — hard to diversify | LOW-MED context |
| Bravos Research | "Something is Going Terribly Wrong at the Federal Reserve…" / "FINAL Domino in the US Debt Crisis" (title-only) | Bearish/alarmist; clickbait-grade | LOW |
| Investing Simplified | "Next 2 Weeks Could Change Everything for Stocks"; "$7.9T in Cash"; "Market Ignoring HUGE Warning Sign" (title-only) | Event-risk/caution; high cash on sidelines | LOW |
| George Gammon | "Stock Market Isn't Going To Crash…It's Going To RESET" (title-only) | Bearish macro-regime thesis | LOW |
| IG France (Baradez) | MarketLive ×5 (10/13–10/23) (title-only) | Unknown | LOW |
| Oseille TV / Finary | Succession-tax, expat/tax-haven shorts (title-only) | Wealth-mgmt, FR-centric | LOW (see report) |

## 2026-11-14 — YouTube Intel
Note: `intel_monitor.py` used (youtube_monitor.py gone). 230 new items since 10/24. YouTube transcripts still IP-blocked (145 queued off-cloud) → YouTube rows TITLE-ONLY, low confidence. Feeds down today: FRED Blog, ETF Trends, CNBC ×2. No trade action; HMM gate unchanged.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| The Big Picture (Ritholtz) | "Quant Quake II? Thoughts on the Selloff" (11/09) | 11/05: S&P −4.4%, SOX −12%, VIX 16→28+ (+69.7%), Nasdaq ~12% off high; argues midterms not the cause | HIGH — HIGH-vol regime shock |
| WSJ + Yahoo | "Nvidia Tumbles as CEO Jensen Huang Departs"; "Tech Stocks Fall as Next Week Brings Big Tests"; AMD −8.75% (11/12–13) | AI single-name shock hitting semis/tech indexes; whipsaw after 11/11 rebound | HIGH — QQQ > SPY risk |
| WSJ / Yahoo | Nvidia earnings, Walmart/Target earnings, Anthropic IPO (Thu 11/19) next week | Catalyst cluster → 2-day HOLD filter likely binds | HIGH — catalyst filter |
| WSJ | "US FX: Dollar Strengthens" (rate-hike expectations); "Inflation Fight May Be About to Turn Painful"; "Next Wave of Food Inflation" | Hawkish repricing; yields + dollar up | HIGH — rates/vol, IWM sensitivity |
| WSJ | Bitcoin < $70k "risk-off mood"; gold/silver weekly losses; yen intervention warning | Cross-asset risk-off | MED-HIGH |
| Yahoo | "S&P 500, Dow, Nasdaq End Lower… But Record Best Week Since August"; "Market Rally Shaky" | Rebound week but unstable → expect non-stable regime bars | MED-HIGH |
| WSJ / NY Fed | "Oil Futures End Week Lower" (2nd weekly decline); "U.S. Oil Sector's Role in Restraining Prices" | Oil shock fading; soft PPI | MED — vol-dampening offset |
| WSJ | "Don't Trust the Market's Knee-Jerk Reaction to the Midterms"; Warren to head Senate Banking | Political regime change (Dem landslide 11/03) | MED |
| Federal Reserve | FOMC statement 10/28 (no body text); 2027 FOMC schedule revised (11/12) | Content not in feed; check manually | MED |
| NY Fed Liberty Street | "Banking System Vulnerability: 2026 Update" (11/12) | Conclusions not in excerpt | LOW-MED context |
| Bravos Research | "Biggest Rug Pull in History" ×2; "The UNTHINKABLE…"; "Opportunity… (Emergency Update)" (title-only) | Bearish pre-selloff, dip-buy after | LOW |
| Investing Simplified | "S&P 500 Is Hiding a Very Different Stock Market"; "DOUBLE DOWN"; "BUYING HEAVY TODAY" (title-only) | Narrow breadth; retail dip-buying | LOW |
| George Gammon | "Black Swan That Will Trigger The Crash"; "Fed's New Plan (Interest Rate Reset)" (title-only) | Bearish / rates uncertainty | LOW |
| IG France (Baradez) | MarketLive ×4 (title-only) | Unknown | LOW |
| Finary / Oseille TV | Mega-IPO "piège"; AI-bubble shorts; FR tax/offshore banking; richest family in Africa (title-only) | Wealth-mgmt (see report); no actionable UEMOA content | LOW |

## 2026-11-28 — YouTube Intel
Note: `intel_monitor.py` used. 210 new items since 11/14. YouTube transcripts still IP-blocked (180 queued off-cloud) → YouTube rows TITLE-ONLY, low confidence. Feeds down: FRED Blog, ETF Trends, CNBC ×2. No trade action; HMM gate unchanged. Catalyst: OPEC+ meeting 11/29–30 → 2-day HOLD window covers Mon 11/30.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| WSJ | "Wall Street Can't Find Its Footing in the Chaos of the New AI Trade" (Nasdaq −4.5% intraday 11/25); "Has the AI Bubble Already Burst?" | HIGH-vol persisted through 11/25 | HIGH — vol regime |
| WSJ / Ritholtz | Huang ousted then reinstated (govt input); CA AG subpoena; probes, Capitol Hill | Single-name governance shock in top index weight | HIGH — QQQ/SPY headline risk |
| Yahoo / WSJ / Motley Fool | Best week >1yr (S&P, Nasdaq); Dow best since 10/2022; 11/27 SPX +1.60%, NDX +2.61% | Sharp risk-on rebound; QQQ beta > SPY | HIGH — likely regime transition, unstable bars |
| Investing.com / Ritholtz | "Thin Liquidity Raises False Breakout Risks"; "Nvidia Squeeze, Vol Spike and Short Losses" | Rebound partly short covering on holiday liquidity | MED-HIGH — don't trust stability yet |
| Investing.com / Yahoo | GDP 4.3% → aggressive Fed risk; long-end yields 5.29%; ECB signals hikes; Fed AI-financing worry | Hawkish rates | HIGH — IWM most sensitive |
| WSJ / Motley Fool | Bitcoin < $60k; gold/silver surge 11/27; OPEC+ meeting weekend | Crypto risk-off; metals rebound; oil catalyst | MED |
| WSJ | Situational Awareness −65% Q3; Citi $35B RWA error; tech outages; card-data leak | Pockets of financial stress | MED |
| Motley Fool / Yahoo | Anthropic/SpaceX broke IPO price then rebounded; Anthropic unlock Dec 15 | Supply/sentiment catalyst | MED — catalyst calendar |
| Federal Reserve | FOMC minutes Oct 27–28 (11/18, no body text) | Content not in feed; read manually | MED |
| Bravos Research | "Once in a Lifetime Market Reset"; "Bubble's Final Phase Has Begun" (title-only) | Bearish / blow-off | LOW |
| George Gammon | "Market May Not Survive What Just Happened"; "Worse Than A Crash" (title-only) | Bearish systemic | LOW |
| Investing Simplified | "MAJOR Stock Sell-Off Begins.. (My Buy Plan)"; "Only 5 ETFs you NEED 2027" (title-only) | Selloff + dip-buy | LOW |
| Finary / Oseille TV | Low-yield savings; ETF explainer; Huang return; Panama/Japan tax residency; foreign-account declaration (title-only) | Wealth mgmt; no UEMOA content | LOW |

## 2026-12-05 — YouTube Intel
Note: `intel_monitor.py` used. 187 new items since 11/28. YouTube transcripts are still IP-blocked (199 queued off-cloud), so YouTube rows are TITLE-ONLY and low confidence. Feeds down: FRED Blog, ETF Trends, CNBC ×2. No trade action; HMM gate unchanged. Catalysts: Huang at the House Intel panel Thu 12/10, so the 2-day HOLD covers 12/8–12/10. Fed and BOJ meetings mid-Dec (verify FOMC date). Anthropic unlock 12/15. S&P rebalance 12/21.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| Yahoo / IBD | "Review & Preview: Endless Volatility"; "S&P 500 Breaks Support" (week flat, Fri selloff) | HIGH-vol persists; the 11/28 rebound did not stabilize | HIGH — vol regime |
| WSJ / Investing.com / SA | Nvidia delays 10-Q (material weakness); weak Huang testimony; OpenAI misses revenue targets; NVDA < $140 (−40%) | AI crisis of confidence resumes | HIGH — QQQ underweight |
| WSJ / Investing.com | Nov payrolls negative; yields and dollar fall; earlier bets on back-to-back hikes unwound | Hawkish → growth scare | HIGH — rates/IWM mixed |
| Yahoo (Citi) | 2027 S&P target reset; 2H27 Fed pivot | Dovish medium term | MED |
| WSJ / Motley Fool / Yahoo | BTC < $50k (−62%), crypto market cap < $2T on encryption fears | Risk-off appetite gauge | MED-HIGH |
| WSJ / Motley Fool (BofA FMS) | "Bond Market Flashing Warning on AI"; 31% expect a hyperscaler credit event; 12% overweight tech | Hidden credit risk | MED-HIGH |
| WSJ | Blockbuster IPO stock supply; 23/5 trading launches; yen intervention risk before Fed/BOJ | Supply and gap risk | MED |
| George Gammon | "Amazon… Canary In The Coal Mine"; "Michael Burry's New Warning" (title-only) | Bearish | LOW |
| Investing Simplified | "Survive a 30% Stock Market Crash" (title-only) | High-vol expectation | LOW |
| Bravos Research | "China… 3 Month Countdown For Gold" (title-only) | Gold | LOW |
| Finary / Oseille TV | Bank-advisor conflicts; France downgrade risk; Mauritius tax hub; BTC holder rotation (title-only) | Wealth mgmt; Mauritius is the closest Africa item, no UEMOA | LOW |

## 2026-12-12 — YouTube Intel
Note: `intel_monitor.py` used. 185 new items since 12/05. **Revised 12/14:** the local Mac sync fetched 33 transcripts, and YouTube items without one now use their RSS description. Window coverage: 2 transcripts, 10 descriptions, 6 title-only; 31 back-filled transcripts (11/24–12/05) also analysed. Feeds down: FRED Blog, ETF Trends, CNBC ×2. No trade action; HMM gate unchanged. Catalysts: Anthropic unlock 12/15, so HOLD Mon 12/14 to Tue 12/15. Oracle and Micron earnings the week of 12/14. Quad witching 12/18. Nasdaq-100 reshuffle (Anthropic in, CoreWeave out) and S&P rebalance on 12/21, so HOLD 12/17–12/21.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| Ritholtz / WSJ / Yahoo | "Market Volatility Update" (Dow −1,500 on 12/10; VIX 35.9); "Stocks Tumble on Fears Fed Might Break Bull Market"; "Baby Bounce"; worst December start since 2018 | HIGH-vol re-intensified | HIGH — vol regime |
| WSJ / Investing.com / Fed / NY Fed | FOMC 12/8–9 (WSJ implies a hike); core CPI 2.9% makes a Jan hike the base case; DSGE shows higher r* | Hawkish again; reverses the 12/05 pivot read | HIGH — rates/IWM |
| WSJ / Investing.com / Motley Fool | Nscale data-center pause; "Alarm Bells in AI Ecosystem"; NVDA −42%, PwC/Huang; Broadcom +9% beat | AI epicentre persists; headline bounces | HIGH — QQQ underweight |
| Ritholtz | R2K +10.2% vs SPX +4.3% YTD; equal-weight gap 11.2 points | Relative IWM ≥ SPY > QQQ | MED-HIGH — rotation |
| WSJ | Oil at a 4-month low; DXY about 100 (safe haven); BTC < $47k; Indiana bank fails on apartment debt | Cross-asset risk-off; credit stress | MED-HIGH |
| Investing.com / Yahoo | Anthropic joins Nasdaq 100 on 12/21; Oracle and Micron earnings; quad witching | Catalyst calendar | MED — HOLD windows |
| George Gammon | "Amazon… Canary" (12/05, transcript): $13B dot-com-style borrowing; bear-market rallies of 50–80% trap retail | Bounces fail; HIGH vol | MED |
| George Gammon | "Burry's New Warning" (12/03, back-filled transcript): hyperscaler CDS spreads near or above pre-collapse Lehman/Bear (ORCL 316bp, NVDA 129, META 112) | Credit stress | MED-HIGH |
| Bravos Research | "Bubble's Final Phase" (11/26, back-filled transcript): Treasuries +7% while growth tech −15%; flight to safety as in 2000/2008/2020 | Risk-off, cycle downturn | MED-HIGH |
| Bravos Research | Gold ×2 (11/24, 12/02, transcripts): gold −35% while M2 +$10T; 2013 analogue → liquidity rollover | Liquidity warning | MED |
| Bravos / Gammon | "China POP AI Bubble"; "Nvidia Could Be Next" (title-only) | Bearish QQQ | LOW |
| Investing Simplified | "Survive a 30% Crash" (transcript): don't sell; size safe money by horizon. SPMO, MS/JPM "buy" (title-only) | Behavioural; contrarian | LOW-MED |
| Finary | France: S&P outlook negative, 2 quarters of GDP contraction (transcript); Livret A sizing (description); bank fees and advisor targets (transcript) | EUR rates risk; wealth mgmt | MED |
| Oseille TV | Mauritius tax regime (transcript; Africa); Japan non-permanent resident; impatrié; Dereeper "5 years left", USD/INR (descriptions) | Wealth mgmt; no UEMOA | LOW-MED |

## 2026-12-19 — YouTube Intel
Note: `intel_monitor.py` used (`youtube_monitor.py` is missing). 182 new items since 12/12. YouTube coverage: 11 descriptions, 4 title-only, 0 transcripts (15 queued for the local sync). Feeds down: FRED Blog, ETF Trends, CNBC ×2. No trade action; HMM gate unchanged. Catalysts: the S&P and Nasdaq-100 rebalance takes effect Mon 12/21, so 12/21 is HOLD. Christmas week has thin liquidity (half day 12/24, closed 12/25), so expect false breakouts.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| WSJ / Yahoo / IBD | Best 3 days since April 2025; Nasdaq +4.1% on 12/17; S&P reclaims 7,300 (about 6.5% below its record) | Relief rally inside HIGH vol; not yet a regime change | HIGH — vol regime |
| Motley Fool / Yahoo | Two 3%+ S&P days within 30 days: only 9 precedents in 99 years, and the next month was usually down | HIGH-vol signature | HIGH |
| Investing.com / Yahoo / WSJ | BoJ hikes again; global tightening; Treasuries sold; dollar up 8 weeks in a row (100.65); Fed hike expectations; Warsh unbothered by selloffs | Hawkish; IWM/QQQ headwind | HIGH — rates |
| WSJ / Yahoo / Investing | Micron's cautious guidance; NY AG probes Nvidia; doubts over Nvidia margins; >$400B of AI bonds expected in 2027; Chanos on AI "victims" | AI fragility persists | HIGH — QQQ at 50% size |
| Ritholtz (BofA FMS) | Cash 3.5%; managers still long; "Santa rally punt"; value pricier than growth (WSJ) | Contrarian caution | MED |
| George Gammon | "A Housing Market Crash Just Started" (title-only) | Bearish; IWM rate risk | LOW |
| Bravos Research | "China… HUGE on Gold" (title-only) | Gold/de-dollarisation | LOW |
| Investing Simplified | "This Dip Won't Last"; "Market FLIPPING" (title-only); "55 → retire by 60" (description) | Contrarian risk-on; wealth mgmt | LOW |
| Oseille TV | Dereeper: France and Japan trigger the 2027 crisis; AI and jobs, collapse in 2034. Roland: central banks' gold > UST; African CBI passport + Schengen; impatrié; Dubai freelance (descriptions) | Sovereign tail risk; wealth mgmt (Africa item, no UEMOA) | LOW-MED |
| Finary | Emergency fund for a civil servant; Finary Day (descriptions) | Wealth mgmt | LOW |

## 2026-12-21 — YouTube Intel
Note: local run (`youtube_intel.sh` digest, 138 items). YouTube coverage: 5 transcripts / 0 descriptions / 0 title-only. No new items or fetch failed: George Gammon, IG France, Real Vision, Fed press releases, Liberty Street (NY Fed), FRED Blog, CNBC Economy. No trade action; HMM gate unchanged. Catalysts: the index rebalance takes effect Mon 12/21 and PCE is due Wed 12/23, so **HOLD 12/21–12/23**. Half day Thu 12/24, closed Fri 12/25, so liquidity is thin. Watch the new Congress seated Sun 1/3 (AI data-center ban risk) and the late-Jan FOMC (83% hike odds), both outside this week's HOLD window.

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| WSJ / Yahoo / Investing.com | S&P 7,301 (+4.5% wk), Nasdaq +6.8% wk; VIX 17.55 (−29% wk); "credit fails to confirm" the rally; ES double bottom | Vol compressing: HIGH → MID candidate; await 3 stable bars | HIGH — vol regime |
| Yahoo / Investing.com / Motley Fool / WSJ | 83% odds of a Jan Fed hike (Williams); 10y at 4.98%; CPI 3.7%; dollar firm; "global wave of rate hikes"; Warsh: no Fed put | Hawkish; IWM/QQQ duration headwind | HIGH — rates |
| Bravos Research | "Don't Walk Into This Trap" (T): the AI ban bill and new Democratic Congress (1/3) are the #1 risk; data-center capex ~$600B; the +10% bounce is a trap; Bravos is in cash | Risk-off; QQQ policy tail | HIGH — QQQ at 50% size |
| WSJ / Motley Fool | AI debt yield premiums are widening; Dan Niles sold Nvidia; only 3 of the Mag 7 are up in 2026; Alphabet's Gemini cost win | AI fragility persists despite the rebound | MED-HIGH — SPY > QQQ |
| Investing Simplified | "S&P 500 by 2030" (T): +40% by 2030, but a ≥20% drawdown likely first; 10y ~5% raises the hurdle; energy/grid, healthcare, automation | Long-term bullish, near-term HIGH-vol risk | MED |
| Oseille TV | "Euro : diviser sa valeur par deux" (T): France pensions ~300% of GDP → inflation or default; "IA 20× moins chère" (T): 2027 a jobs "carnage" | EUR sovereign tail; labour disruption | LOW-MED |
| Finary | "Tesla avec 2 000 €/mois" (T): 25-year-old with €21k, 90% cash; DCA into MSCI World/EM via PEA; adjust goals for inflation; question de-risking to bonds | Wealth mgmt | LOW (no regime) |

## 2026-12-26 — YouTube Intel
Note: local run (`youtube_intel.sh` digest, 220 items). YouTube coverage: 14 transcripts / 0 descriptions / 0 title-only; 7 of the 14 are cut off at about 8,000 characters, so their conclusions were not seen. No new items or fetch failed: IG France, Real Vision, FRED Blog. No VIX level in this digest (last: 17.55 on 12/18). No trade action; HMM gate unchanged. Catalysts: the digest shows no FOMC decision or CPI for 12/28–1/1, so **no calendar HOLD**; the 12/21–12/23 HOLD has expired. Thin liquidity, closed Fri 1/1. Undated headline risk: Trump signing the chip-export bill and Beijing's retaliation. New Congress Sun 1/3: avoid new QQQ entries Thu 12/31. Next rate catalyst: late-Jan FOMC (confirm Jan jobs and CPI dates).

| Channel | Video | Regime Signal | Relevance |
|---|---|---|---|
| WSJ / Investing.com | Santa rally window opens; US-China truce extended 6 months; Dow crosses 50,000; "From Panic to Buying In Just 1 Week" | Risk-on; supports HIGH → MID, await 3 stable bars | HIGH — vol regime |
| CNBC / WSJ / ETF Trends | Core PCE at a 3-year high, above forecasts; 10y touched 5.032%; Fed hiked in Dec, three more expected in 2027; ECB-area and BoJ hikes | Hawkish; IWM/QQQ headwind | HIGH — rates |
| Bravos Research | "Biggest Gold Trap" (T, cut off): real 10y 1.7% → 2.8%; 2y/10y curve 0.7% → 0.1%, near inversion; bear flattening = tighter liquidity; contrarian bullish gold | Liquidity tightening; late cycle | HIGH — IWM negative |
| George Gammon | "Central Banks Are Now SELLING GOLD" (T, cut off): RBA sold 45% of its gold (36t); dollar "crashing up"; expects FX stress in 2027 | Dollar squeeze; risk-off tail | MED (bearish bias) |
| Yahoo / ETF Trends | Regional banks at their weakest vs the S&P in KRE's 20 years; small/mid caps led the December sell-off; new home sales −11.1% to a 4-year low | IWM underweight; reverses the 12/12 IWM ≥ SPY read | HIGH — rotation |
| Investing.com / WSJ / Yahoo | Chip-export bill to be signed, Beijing threatens retaliation; Nvidia −24% while the average stock leads; AI debt premiums; AI-cyberattack fear | QQQ headline risk; breadth favours SPY | HIGH — QQQ at 50% size |
| Investing Simplified | "Best Investment… 2027" (T, cut off): broad ETFs S-tier, stocks A, bonds B; "STOP Investing & Retire Rich" (T, cut off): Coast FIRE in real terms | None (wealth mgmt) | LOW |
| Finary | France ×2 (T): only euro economy to shrink over a year; rescue cost €1,270B vs €500B fund capacity; election spring 2027. Finary Day (T, cut off): cash at 2.84%, free tracking from Jan | EUR sovereign tail; wealth mgmt | MED |
| Oseille TV | 7 videos (T): sell French property, move to USD, soft capital controls in 2–3 years; "States don't get past 2035"; under $500k earn rather than trade; 3 business/lifestyle, 1 jobs | EUR tail, unsourced; no UEMOA | LOW |
