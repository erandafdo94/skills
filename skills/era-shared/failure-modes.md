# Failure-mode categories

Apply each category to the task. Most tasks hit 4 to 8 of them.

## Input
Missing, empty, oversized, malformed, wrong-typed or malicious input. Unicode and whitespace. Values at the edges of their range.

## State
The entity is in a state where this action is illegal (already cancelled, already paid). The record was deleted mid-flow. The task assumes existing data that legacy rows do not have.

## Concurrency
Two users edit the same record at once. The same request arrives twice (double click, client retry). Read-then-write races. Lost updates.

## Partial failure
The database write succeeds and the next step fails (event publish, email, external call). What is left behind, and how is it reconciled?

## Dependencies
An external service is slow, down, returns errors, or returns unexpected data. Timeouts, retries, and what the user sees meanwhile.

## Retries and idempotency
Is the operation safe to run twice? Which layer retries, and could retries stack up across layers?

## Scale
The list has 100,000 rows: is there pagination? N+1 queries. Unbounded loops, payloads or memory. Missing indexes for the new queries.

## Auth
An unauthenticated caller. An authenticated caller acting on someone else's resource (IDOR). Role and tenant boundaries.

## Data and migrations
Migration on a large table (locks, duration). Old and new app versions running side by side during deploy. Changes to nullability and defaults. Rollback.

## Time
Time zones, DST, UTC storage, clock skew between servers, expiry and scheduling edges, and `DateTime.Now` used where `TimeProvider` should be.

## Cancellation and shutdown
The request is cancelled mid-operation; is `CancellationToken` honoured? The app shuts down during a background job.

## Frontend
Loading, error and empty states. Slow network. Double submit. Stale data after a mutation. Navigating away mid-request. Responses arriving out of order. Keyboard and screen-reader use.
