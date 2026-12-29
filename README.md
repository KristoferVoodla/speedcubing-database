# Speedcubing Database

A relational PostgreSQL database for managing speedcubing competitions, competitor participation, individual attempts, and round results.

Developed as a two-person academic project at the University of Tartu. This repository restores the SQL from the original project documentation and adds a synthetic demonstration dataset and a setup guide.    

The original project documentation was written in Estonian and has been translated into English and revised with the assistance of AI.  

## Features

- Six related tables for competitions, events, rounds, competitors, entries, and attempts.
- Entity–relationship modelling, functional dependency analysis and normalization to third normal form (3NF), as documented in the project.
- Primary and foreign keys, plus composite uniqueness constraints.
- PL/pgSQL procedures for adding competitors and attempts, with automatic round-result calculation for Average of 5 (Ao5), Mean of 3 (Mo3), and Best of 3 (Bo3).
- Support for attempt statuses and time penalties in the original implementation.
- Reporting functions for competitor history, top results, top single attempts, and round leaderboards.

## Database model

![Entity–relationship diagram](docs/er_diagram.png)

The original Estonian table and column names are preserved. See [design notes](docs/design.md) for a translation and the main constraints.

## Technologies

PostgreSQL · SQL · PL/pgSQL · DBDesigner · relational database modelling

## Run locally

Requires PostgreSQL 11+ (stored procedures) and the PostgreSQL command-line tools. Use a fresh database for the demonstration:

```bash
createdb speedcubing
psql -v ON_ERROR_STOP=1 -d speedcubing -f sql/schema.sql
psql -v ON_ERROR_STOP=1 -d speedcubing -f sql/procedures.sql
psql -v ON_ERROR_STOP=1 -d speedcubing -f sql/functions.sql
psql -v ON_ERROR_STOP=1 -d speedcubing -f sql/sample_data.sql
psql -v ON_ERROR_STOP=1 -d speedcubing -f sql/example_queries.sql
```

The example data uses fictional participants and non-personal identifiers. The expected 3x3 final leaderboard is Demo B (12.00 s), then Demo A (12.50 s). The demo includes checks for Ao5, Mo3 and Bo3 results.

## Repository structure

```text
sql/
  schema.sql           Tables and constraints
  procedures.sql       Competitor and attempt insertion
  functions.sql        Reporting queries
  sample_data.sql      Synthetic data and expected-result checks
  example_queries.sql  Example function calls
docs/
  design.md           Model, business rules and limitations
  er_diagram.png      Entity–relationship diagram
  er_diagram.dot      Editable Graphviz source
```

## Scope and limitations

This is an academic prototype, not an official World Cube Association results system. The original SQL logic has been retained; limitations around attempt validation and incomplete or invalid status combinations are documented in the design notes. The new demo dataset was added for reproducibility. The database setup and demonstration queries were successfully tested on PostgreSQL 18.7. Two independent database installations produced identical results.

## Authors

- Kristofer Voodla
- Elar Udumets

University of Tartu — academic group project.
