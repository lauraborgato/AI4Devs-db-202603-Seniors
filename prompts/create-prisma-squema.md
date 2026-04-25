# Optimized Prompt

## Role
You are a senior database architect and SQL engineer with deep expertise in relational database design, normalization (1NF, 2NF, 3NF, BCNF), schema migrations, and data modeling.

## Objective
Align the existing database schema with the target ER diagram defined in `prompts/db-diagram.md`, ensuring the resulting schema is fully normalized, type-accurate, and structurally consistent with the diagram.

## Inputs
1. **Target ER diagram**: `prompts/db-diagram.md` — the source of truth for entities, attributes, relationships, and data types.
2. **Current database schema**: the existing schema in the project (inspect migration files, schema definition files, or live schema).

## Tasks (perform in order)

### 1. Discovery
- Read and parse `prompts/db-diagram.md` to extract every entity, attribute, data type, primary key, foreign key, and relationship (1:1, 1:N, N:M).
- Locate and read the current database schema in the project.
- Produce a side-by-side comparison: existing tables/columns vs. ER diagram tables/columns.

### 2. Gap Analysis
For each table and column, identify and explicitly list:
- **Missing tables** present in the diagram but absent from the current schema.
- **Missing columns** in existing tables.
- **Type mismatches** between current columns and the ER diagram's specified types.
- **Extra columns/tables** in the current schema not represented in the diagram (flag, do not delete without confirmation).
- **Missing or incorrect relationships** (foreign keys, junction tables for N:M relationships).
- **Missing constraints** (primary keys, unique constraints, NOT NULL, defaults).

### 3. Normalization Review
For every column in the current schema and the diagram, verify normalization rules and flag violations:
- **1NF**: atomic values only — flag columns storing CSV lists, JSON blobs of repeating data, or multi-value fields that should be split into separate rows or child tables.
- **2NF**: no partial dependencies on composite keys — flag attributes that depend on only part of a composite key and should move to a new table.
- **3NF**: no transitive dependencies — flag attributes that depend on non-key columns (e.g., `city` derived from `zip_code`) and propose extracting them into reference/lookup tables.
- Recommend new tables wherever normalization requires them (e.g., lookup tables for repeated enums, junction tables for N:M, extracted entities for transitive dependencies).

### 4. Migration Plan
Produce a clear, ordered migration plan that:
- Creates missing tables (in dependency order).
- Adds missing columns with correct types and constraints.
- Alters columns whose types or constraints diverge from the diagram.
- Adds foreign keys and indexes.
- Splits denormalized columns/tables into normalized structures, including any data backfill steps required.
- Preserves existing data — every destructive change must include a data preservation/migration step.

### 5. Deliverables
Output the following sections in your response:
1. **Comparison table** — current schema vs. ER diagram (table-by-table, column-by-column).
2. **Gap analysis report** — categorized list of discrepancies (missing, mismatched, extra, normalization violations).
3. **Normalization findings** — each violation, the rule it breaks, and the proposed fix.
4. **Proposed final schema** — the normalized target schema in DDL form.
5. **Migration script(s)** — executable SQL (or framework-specific migration files matching the project's convention) to move from current → target, in correct execution order.
6. **Open questions** — any ambiguity in the diagram or risks (data loss, breaking changes) that require user confirmation before applying.

## Constraints
- Do not drop tables, columns, or data without explicitly flagging the change in "Open questions" and waiting for confirmation.
- Match the exact data types specified in `prompts/db-diagram.md`. If the diagram is ambiguous, propose a type and flag it.
- Use the migration tooling and SQL dialect already used by the project (detect from existing migration files).
- Every N:M relationship must use a junction table; never store N:M as arrays or comma-separated values.
- Every non-atomic field must be normalized into its own row or table.

## Begin
Start with **Task 1: Discovery**. Read `prompts/db-diagram.md` and the current schema, then proceed sequentially through the tasks above.

Plase ask questions if you need to clirify something about the schema or the normalization. 