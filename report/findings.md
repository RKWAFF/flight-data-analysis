# Flight Bookings Analysis: Findings Report

**Dataset:** 10,000 flight booking records, 2022–2026, across 16 US cities and 8 airlines (synthetic practice data).

**Tools:** Excel Power Query (M) for the ETL pipeline; PivotTables and formula-based data quality checks for analysis.

**Author:** RK

## Summary

The consolidated dataset covers 10,000 bookings generating **$1.71B in revenue** and **$342.6M in profit** (a flat 20% margin), with a passenger volume of 2.13M across 2,000 distinct customers. Booking volume is heavily concentrated in the West (35.7%) and South (35.6%) regions, with the East accounting for just 11.7%. Volume is otherwise remarkably stable: exactly 2,000 bookings per year, near-equal airline market shares, and a uniform ~75% occupancy rate across all cabin classes. A formula-based data quality check surfaced the report's most important structural finding: the *Cost per Seat* column does not behave as a cost at all, but as the fare price, which means the dataset contains no true cost variable and the profit figures rest on an undocumented assumption.

## Dataset at a glance

| Metric | Value |
|---|---|
| Total bookings | 10,000 |
| Passenger volume | 2,128,470 |
| Total revenue | $1,710,029,260 |
| Total profit | $342,623,518 (20.0% margin) |
| Distinct customers | 2,000 |
| Overall occupancy | 75.1% |
| Loss-making flights | 2,006 (20.1%) |

## Findings

### 1. Bookings concentrate in the West and South

The West (3,566 bookings) and South (3,557) together account for over 71% of all volume, and a similar share of revenue ($617M and $602M, respectively). The East region, despite containing New York and Boston, contributes only 1,171 bookings and $201M in revenue, roughly a third of either leading region. At city level, volume is evenly spread within each region (each city holds 544–637 bookings), so the regional gap is driven by the *number* of cities per region rather than any standout hub: the South and West have six cities each in the dataset, the East only two. This is a composition effect, not a demand signal, and that distinction matters when interpreting the regional totals.

### 2. Volume is flat across time, by construction

The time-series pivot shows exactly 2,000 bookings in every year from 2022 to 2026, with monthly counts fluctuating only narrowly (753–884 across the full period) and no discernible seasonality. Real airline data shows strong seasonal peaks (summer, December holidays); their absence here indicates the records were generated uniformly at random over the date range. Trend and seasonality analysis on this dataset is therefore uninformative, and no forecasting was attempted for that reason.

### 3. The market is implausibly balanced

All eight airlines hold between 12.2% and 12.9% of bookings. Profit margins by airline sit in a band from 19.5% (American Airlines) to 20.7% (Alaska Airlines). Occupancy is 75% in every cabin class, and average revenue per booking varies by less than 6% across every age-group × cabin-class combination (roughly $167K–$176K). The five booking websites each hold 19.5–20.5% of bookings. In a real market, First Class and Economy would show dramatically different revenue profiles and airlines would show meaningful share differences; the uniformity here again reflects random generation. The practical consequence for this analysis: segment-level comparisons (by airline, class, age group, or booking channel) do not yield actionable differences, and the report deliberately does not claim any.

### 4. Data quality checks: four passes and one instructive failure

Five formula-based checks were built into the workbook: PNR uniqueness, seat reconciliation (occupied + vacant = capacity), profit reconciliation, age plausibility, and revenue completeness. Four pass. The profit reconciliation check, which tests whether Profit = Revenue − (Cost per Seat × Seats Occupied), fails on 9,908 of 10,000 rows.

Investigation revealed why: **Revenue equals Cost per Seat × Seats Occupied on every single row.** The column labelled "Cost per Seat" is therefore functioning as the fare *price*, not a cost. Profit is an independently generated figure averaging 20% of revenue, with no cost variable in the dataset to derive it from. The check did not fail because the data is corrupt; it failed because a column's name misrepresents its meaning: exactly the class of silent error that reconciliation checks exist to catch. The broader conclusion: this data is structurally valid but semantically wrong. Every column passes type and format validation, and only a logic-level check comparing the columns' actual relationships could expose the problem. Any analysis treating "Cost per Seat" as an operating cost (for example, computing break-even occupancy) would be built on a false premise.

### 5. Profitability is uniform, with a persistent loss-making tail

The overall margin is 20.0%, and 20.1% of flights (2,006) record a loss. Losses are not concentrated in any airline, region, class, or status, consistent with the margin being randomly assigned around a 20% centre rather than driven by operational factors. One internal inconsistency worth noting: flights marked *Cancelled* (33% of records) still carry full revenue and profit figures, contributing 32.7% of total revenue. In real accounting, cancelled flights would show refunded or zero revenue; here, cancellation status has no financial consequence in the data.

## Limitations

**The data is synthetic, and visibly so.** Uniform yearly volume, near-identical airline shares, flat occupancy across classes, and undifferentiated revenue by segment all indicate random generation. Findings in this report describe the dataset's structure; none should be read as claims about real aviation markets.

**The unit of analysis is ambiguous.** Each row carries one named customer *and* full flight-level seat data (capacity, occupancy, revenue for the whole aircraft). A row is therefore neither cleanly a booking nor cleanly a flight, and per-customer revenue figures would be misleading if read literally: the ~$171K average "revenue per booking" is plainly aircraft-level, not passenger-level.

**Key operational fields are unrealistic or absent.** A 33% cancellation rate (versus 1–3% in reality), revenue recorded on cancelled flights, no destination airport (origin only, so no route-level analysis is possible), no true cost column, and only 2,000 distinct customers recycled across 10,000 bookings (an average of five bookings each, drawn from a small pool of first/last names).

**The date range extends into the future.** Records run through December 2026, which is beyond the date of this analysis and a further marker of generated data.

**Scope of the analysis itself.** The workbook's pivots summarise counts and averages; no statistical testing was performed, and given the uniformity documented above, tests would confirm the absence of segment effects rather than uncover them.

## What I would do differently with real data

With production data, the immediate priorities would be: obtaining a data dictionary before analysis (the Cost-per-Seat finding shows why), resolving the row grain into separate bookings and flights tables, adding route (origin–destination) fields to enable network-level analysis, and validating financial fields against a source of truth. The data quality check framework built here (five reconciliation formulas that caught a real semantic error) is the component that transfers directly to real-world work.
