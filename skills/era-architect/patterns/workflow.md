# Workflow and state patterns

## State machine
- **Use when**: an entity has named states and only some transitions are legal (order: Draft, Submitted, Paid, Shipped, Cancelled). The tell is `if (status == X && ...)` checks spread across services.
- **Avoid when**: two or three states with no guarded transitions; an enum plus one method is enough.
- **.NET**: the Stateless library for in-process machines, or a hand-written transition table on the aggregate. Persist the state as a column and use optimistic concurrency on it.
- **Source**: Gamma et al., *Design Patterns*, the State pattern. Harel, "Statecharts: A Visual Formalism for Complex Systems" (1987).

## Statechart (hierarchical state machine)
- **Use when**: states nest or run in parallel (a checkout UI with payment sub-states while a timer runs).
- **Avoid when**: a flat state machine covers it.
- **React**: XState (stately.ai docs).
- **Source**: Harel (1987). XState documentation.

## Saga: orchestration
- **Use when**: one business transaction spans several services or modules and each step needs a compensating action on failure.
- **Avoid when**: everything lives in one database; use a local transaction.
- **.NET**: a saga state machine in MassTransit, or a durable workflow engine (below). Every step and every compensation is idempotent.
- **Source**: Richardson, *Microservices Patterns*, ch.4. Garcia-Molina and Salem, "Sagas" (1987).
- **Licensing**: MassTransit v9 is commercial; v8 stays open source. Verify the current terms.

## Saga: choreography
- **Use when**: 2 or 3 steps with simple compensation, where each service reacts to the previous event.
- **Avoid when**: more steps than that; the flow becomes invisible and hard to debug.
- **Source**: Richardson, *Microservices Patterns*, ch.4.

## Process manager
- **Use when**: routing depends on intermediate results and you need one place that holds the process state.
- **Source**: Hohpe and Woolf, *Enterprise Integration Patterns*, "Process Manager".

## Durable workflow engine
- **Use when**: long-running processes (hours to weeks), timers, human approvals, retries with full history.
- **Avoid when**: short request/response flows. The engine is real infrastructure to run.
- **.NET**: Temporal (.NET SDK), Azure Durable Functions, Elsa Workflows.
- **Source**: Temporal docs. Microsoft Learn, "Durable Functions overview".

## Background job
- **Use when**: work can run after the response (emails, exports, reports).
- **.NET**: `BackgroundService` plus `System.Threading.Channels` for in-process work that may be lost on restart. Hangfire or Quartz.NET for durable, scheduled work.
- **Source**: Microsoft Learn, "Background tasks with hosted services in ASP.NET Core".
