# Families of solution

Find the problem's type below, and propose at least one candidate from each family that could apply. A problem often has two types; use both. When none fits, use **Any problem**.

## Cost, load or latency

Expensive or slow work: upstream API or RPC calls, heavy queries, polling, many users asking for the same thing.

- **Remove the work**: change the flow so the work is not needed. Push changes instead of polling; compute once upstream instead of per request.
- **Share the work**: one execution serves many callers. Coalesce concurrent requests; subscribe once upstream and fan out to every client.
- **Reuse the work**: keep the result for later callers. Cache, materialised view. Only where the freshness constraint allows it.
- **Move the work**: do it earlier, later or elsewhere. Precompute, background job, queue.
- **Shrink the work**: make each unit cheaper. Batch calls, fetch less, a cheaper provider or endpoint.
- **Bound the work**: cap what one caller can cost. Rate limits, quotas, back pressure.

## Data correctness and consistency

Lost updates, duplicates, conflicting writes, stale reads that matter.

- **Prevent the conflict**: one writer per item, a lock, an atomic operation.
- **Detect the conflict**: optimistic concurrency, version checks.
- **Make repeats safe**: idempotency keys, upserts.
- **Accept, then reconcile**: eventual consistency with a repair job.

## Workflow and state

Lifecycles, approvals, multi-step or long-running processes.

- **Make states explicit**: a state machine or statechart.
- **Coordinate the steps**: orchestration (one coordinator) or choreography (events).
- **Survive failure mid-way**: durable workflow, compensation, retry with idempotency.

## Structure and boundaries

How to organise code, modules or services.

- **Keep it together**: transaction script, vertical slices, a modular monolith.
- **Separate by layer**: clean or hexagonal architecture.
- **Separate by deployment**: services, only when teams or scaling demand it.

## Integration and failure

Calls to systems you do not control.

- **Contain the failure**: timeouts, circuit breakers, bulkheads.
- **Decouple in time**: queues, outbox, async messaging.
- **Degrade on purpose**: fallbacks, a last-known value with its age shown.

## Frontend

UI state, data fetching, complex flows.

- **Server state**: a query cache with explicit refetch rules.
- **Client state**: local first, global only when shared.
- **Flow state**: a UI state machine.

## Any problem

- **Do nothing**: what exists today, measured. It may be good enough.
- **Change the requirement**: show the user a cheaper requirement that meets the business goal, such as fewer refreshes or a shorter list.
- **Buy it**: a managed service or library that already solves it.
- **Design it**: from first principles, naming the invariant, the mechanism and how it fails.
