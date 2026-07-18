# Flight Data Analysis: Excel & Power Query ETL Pipeline

An end-to-end data project: consolidating multiple raw Excel files into a single clean dataset using Power Query (M), followed by analysis of airline booking, revenue, and occupancy patterns.

![Flight Bookings Dashboard](assets/dashboard.png)

> **Note on the data:** This is a synthetic practice dataset. All customer names, contact details, and booking references are fictional and do not correspond to real individuals.

## What this project demonstrates

- Building a **folder-based ETL pipeline** in Power Query that automatically ingests every workbook in a source folder
- **Hand-edited M code** beyond the auto-generated defaults, including:
  - A parameterised source path (`FolderPath`) so the pipeline is portable across machines
  - `try ... otherwise` error handling, so a single corrupt file no longer breaks the entire refresh
  - File-type filtering (`.xlsx` only, excluding Excel lock files)
  - Retained file lineage (`Source.Name`), so every row traces back to its source file
- Data cleaning and enrichment: type casting, date conversion from Excel serial numbers, splitting a combined customer field into ID / first name / last name, and a derived age-group segmentation
- Analysis and reporting on the consolidated dataset (see [`report/`](report/))

## Repository structure

```
flight-data-analysis/
├── data/
│   └── raw/                       # 5 source Excel datasets
├── assets/
│   └── dashboard.png              # Dashboard screenshot
├── mcode/
│   └── FlightDataset.pq           # Full Power Query (M) code for the pipeline
├── analysis/
│   └── flights_analysis.xlsx      # Consolidated workbook: pivots, dashboard, DQ checks
├── report/
│   └── findings.md                # Findings and limitations
└── README.md
```

## The pipeline, step by step

1. **Ingest:** `Folder.Files(FolderPath)` reads every file in the source folder; hidden files, non-xlsx files, and Excel `~$` lock files are filtered out.
2. **Transform per file:** each workbook's first sheet is read, headers promoted, and column types applied via a reusable `Transform File` function.
3. **Error handling:** the transform is wrapped in `try ... otherwise null`; files that fail to parse are excluded rather than failing the refresh, with an audit step to inspect skipped files.
4. **Combine:** all per-file tables are expanded into one consolidated table, keeping `Source.Name` for row-level lineage.
5. **Clean & enrich:** dates converted from serial numbers, the `Customer` field split into `CustomerID` / `Firstname` / `Lastname`, and an `Age Group` column derived (Child / Youth / Adult / SC).
6. **Load:** the final table feeds the analysis workbook in `analysis/`.

## Reproducing this project

1. Clone or download the repository.
2. Open the workbook in `analysis/`.
3. In Power Query (Data → Get Data → Launch Power Query Editor), update the `FolderPath` parameter to point at the `data/raw/` folder on your machine.
4. Refresh All.

## Tools

- Microsoft Excel + Power Query (M)
- Analysis: PivotTables, a KPI dashboard, and formula-based data quality checks (uniqueness, reconciliation, and plausibility tests)

## Findings

Across 10,000 bookings ($1.71B revenue, 20% margin), volume concentrates heavily in the West and South regions, a composition effect of city coverage rather than a demand signal. The most instructive result came from the built-in data quality checks: a profit reconciliation test failed on 99% of rows, and investigation revealed that the "Cost per Seat" column actually behaves as the fare price, meaning the dataset contains no true cost variable. Full write-up, including limitations of the synthetic data, in [`report/findings.md`](report/findings.md).

---

*Author: RK*
