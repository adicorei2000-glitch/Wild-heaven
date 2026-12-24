# ADR 0001: Use Supabase and enforce rules in the database

Status: accepted (recorded retrospectively, 24 December 2026)

## Context
A solo developer needs authentication, a database and file storage without running a server.

## Decision
Use Supabase. Put security and booking rules in Postgres (RLS, triggers, exclusion constraint).

## Consequences
Little backend code, and rules cannot be skipped from the browser. Logic is written in SQL,
is harder to unit test, and ties the project to Supabase.
