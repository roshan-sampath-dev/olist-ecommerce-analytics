# Testing and Repository Quality Report

## Summary

The repository has been improved with reusable Python utilities, automated tests, a Python CI workflow,
cleaner notebook setup, and explicit audit documentation. Core data and KPI tests pass.

## Files created

- `docs/audit_report.md`
- `docs/testing_report.md`
- `src/__init__.py`
- `src/data_loader.py`
- `src/data_cleaning.py`
- `src/business_kpis.py`
- `tests/__init__.py`
- `tests/test_data_quality.py`
- `tests/test_business_kpis.py`
- `.github/workflows/python-checks.yml`

## Files modified

- `notebooks/01_data_exploration.ipynb`
- `requirements.txt`
- `README.md`
- `sql/README.md`

## Cleanup and preservation decisions

- The primary notebook was preserved.
- All raw CSV files were preserved.
- `data/processed/orders_clean.csv` was preserved.
- The Power BI PBIX was preserved and not modified.
- Dated backup files and backup notebooks were retained because they may contain recoverable user work.
- The local `.venv/` directory is ignored and was not removed.
- The notebook's `%pip install` cell was removed.
- Machine-specific interpreter output and the stale legend warning were removed from the primary notebook.

## Test results

Command: `python -m pytest -q`

Result: **7 passed**.

Coverage includes:

- Expected raw CSV files exist.
- Candidate primary keys are unique.
- Core foreign-key relationships have no orphan references.
- Negative item price and freight values are absent.
- Order statuses are within the documented dataset domain.
- Processed order IDs match the raw orders dataset.
- KPI denominators and delivered-order revenue filtering.

## Notebook validation

The primary notebook was executed successfully with `nbconvert` in a temporary test copy.

The execution confirmed:

- The notebook loads from repository-relative paths.
- The environment no longer installs packages with `%pip install`.
- The notebook completed without a code-cell execution error.

The temporary executed copy was removed after validation.

## KPI cross-check

The Python implementation produced:

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Delivered orders | 96,478 |
| Canceled orders | 625 |
| Delivered-order share | 97.0203% |
| Cancellation rate | 0.6285% |
| Delivered item revenue | R$ 13,221,498.11 |
| Delivered freight | R$ 2,198,275.64 |
| Delivered average order value | R$ 137.04 |

These differ from all-order revenue and freight figures by design. All-order item revenue is
R$ 13,591,643.70 and all-order freight is R$ 2,251,909.54. Documentation now separates those populations.

## SQL validation

- Static inspection found the schema, key, foreign-key, index, and analysis scripts to be internally consistent.
- The SQL README has been corrected to reference `schema/01_create_schema.sql`.
- PostgreSQL CLI tooling was not available in the environment, so live PostgreSQL execution was not performed.
- No PostgreSQL database was modified.

## Power BI validation

- The PBIX file exists and was preserved.
- Reviewed DAX, model documentation, build guide, theme, blueprint, and validation documentation exist.
- Internal PBIX report pages and visuals could not be opened or verified because supported Power BI Desktop automation is unavailable.
- The dashboard remains documentation-led and should be described as not fully verified until opened and saved in Power BI Desktop.

## Dependencies changed

The requirements file now uses compatible version ranges instead of exact local package versions.
It includes `pytest` for automated testing.

## Repository status

Raw datasets and the primary analysis assets remain present. The repository now includes source utilities,
tests, CI, and audit/report documentation.

## Remaining issues

- Live PostgreSQL syntax/DDL execution needs a disposable database.
- PBIX internal report structure needs verification in Power BI Desktop.
- Dated backup notebooks and README/requirements backups should be reviewed and removed only if the user confirms
  they no longer need recovery copies.
- Dashboard screenshots and public report visuals are not added because their source artifacts are not available.
