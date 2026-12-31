# Initial Repository Audit

## Audit scope

The initial review covered tracked files, repository structure, raw and processed datasets,
the primary notebook, SQL scripts, DAX documentation, Power BI assets, dependency declarations,
Git ignore rules, and local repository state. The PBIX was identified but not opened or modified
because no supported Power BI Desktop automation tool is available.

## Repository state

- The repository has no tracked source package and no automated test suite.
- A local `.venv/` directory exists but is ignored and is not a tracked repository dependency.
- Two dated README/requirements backup files are ignored by the broad `_backup_*` rule:
  `README_backup_20261222_131945.md` and
  `requirements_backup_20261222_131945.txt`.
- Three dated notebook backup files exist locally and are ignored by `.gitignore`; the primary
  notebook is `notebooks/01_data_exploration.ipynb`.
- All nine source CSV files and the primary processed CSV are present.
- The PBIX and supporting Power BI documentation are present.
- No source-code files or test files are currently present.
- The working tree has no changes and no currently tracked accidental generated files.

## Data baseline

The supplied CSV snapshots contain:

| Dataset | Rows | Columns | Full-row duplicates |
|---|---:|---:|---:|
| Customers | 99,441 | 5 | 0 |
| Geolocation | 1,000,163 | 5 | 261,831 |
| Order items | 112,650 | 7 | 0 |
| Payments | 103,886 | 5 | 0 |
| Reviews | 99,224 | 7 | 0 |
| Orders | 99,441 | 8 | 0 |
| Products | 32,951 | 9 | 0 |
| Sellers | 3,095 | 5 | 0 |
| Category translation | 71 | 2 | 0 |
| Processed orders | 99,441 | 10 | 0 |

The processed order file has no duplicate `order_id` values.

## Critical findings

1. **Notebook contains environment-output artifacts.** The primary notebook retains pip output,
   an absolute interpreter path, and an existing warning. This is stale machine-specific output,
   but the notebook should not install packages as part of normal execution.
2. **Notebook paths are relative.** Existing paths such as `../data/raw` assume the notebook working
   directory is `notebooks/`. They are repository-relative but are not robust if the notebook is
   launched elsewhere.
3. **No reusable Python package.** The repository cannot expose or test cleaning/KPI logic outside
   the notebook.
4. **No automated tests or CI.** Data quality and KPI behavior are not regression-tested.
5. **Requirements are unbounded.** Exact versions are pinned, including future/current package
   versions. Compatibility should be validated before retaining exact pins.
6. **SQL documentation is substantial, but live PostgreSQL execution is unverified.**
   The PostgreSQL files should remain conservative about existing database definitions.
7. **SQL README calls a schema file in the wrong place.** It references
   `schema/01_create_tables.sql`, but the actual file is `schema/01_create_schema.sql`.
   This is a broken relative reference.
8. **Power BI internals cannot be verified in this environment.** Documentation indicates the PBIX
   is a v2 asset and that report-page implementation still needs confirmation against the actual
   report.
9. **Dated backup files are duplicate candidates, not original source data.** They require
   explicit preservation decisions because they may contain recoverable user work.

## Safe cleanup assessment

The following cleanup is safe only as a targeted, non-destructive repository cleanup:

- Add package/test/CI structure for active project code.
- Remove machine-specific notebook code output and remove the in-notebook `%pip install` cell.
- Keep all raw CSV and processed CSV files.
- Keep the primary notebook and PBIX.
- Retain backup notebooks and dated backup files until their content is compared and their removal
  is explicitly approved. They are useful recovery snapshots and are not source datasets.
- Keep the local `.venv/` because it is ignored and may be used for development; do not rely on it
  for reproduction.

## PostgreSQL and package assessment

The SQL schema scripts are static and repository-relative. No PostgreSQL server or disposable test
database was initially identified for live execution. Static syntax and logical checks can proceed,
but live DDL/DML execution remains to be reported separately.

The currently declared Python packages cover notebook analysis and plotting. The data-validation
and testing workflow additionally requires `pytest`; notebook execution requires `nbconvert`.
Exact package versions may differ between local environment and CI, so compatibility should be
checked rather than assumed.
