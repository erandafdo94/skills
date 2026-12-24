# Messaging patterns

## Transactional outbox
- **Use when**: you write to the database and publish an event, and both must happen or neither. Without it, a crash between the two loses or invents events.
- **.NET**: write the event to an `Outbox` table in the same EF Core transaction; a background dispatcher publishes it. Built into MassTransit, Wolverine and NServiceBus.
- **Source**: Richardson, *Microservices Patterns*, ch.3. microservices.io, "Transactional outbox".

## Idempotent consumer (inbox)
- **Use when**: always, with at-least-once delivery, which most brokers give you.
- **.NET**: record processed message IDs in an `Inbox` table in the same transaction as the handler's writes.
- **Source**: Hohpe and Woolf, *Enterprise Integration Patterns*, "Idempotent Receiver".

## Publish/subscribe
- **Use when**: several consumers react to one fact and the publisher does not care who listens.
- **The trap**: events that carry commands ("SendEmail"). Publish facts ("OrderPlaced").
- **Source**: Hohpe and Woolf, *Enterprise Integration Patterns*, "Publish-Subscribe Channel".

## Competing consumers
- **Use when**: you need to scale processing of one queue horizontally.
- **The trap**: ordering is lost. Use partitioned or session-based queues when order per key matters.
- **Source**: Hohpe and Woolf, *Enterprise Integration Patterns*. Azure Architecture Center, "Competing Consumers pattern".

## Dead-letter queue
- **Use when**: always, for poison messages. Alert on it, and give it a replay path.
- **Source**: Hohpe and Woolf, *Enterprise Integration Patterns*, "Dead Letter Channel".

## Request/reply over HTTP vs async messaging
- **Synchronous HTTP** fits when the caller needs the answer now and the callee is reliable.
- **Async messaging** fits when the work can finish later, or the callee is slow or often down.
- **The trap**: chains of synchronous calls multiply latency and failure rates (each hop's availability multiplies).
- **Source**: Richardson, *Microservices Patterns*, ch.3. Nygard, *Release It!*, ch.4 ("Integration Points").

## In-process domain events
- **Use when**: modules inside one deployable react to each other without direct references.
- **.NET**: raise events on the aggregate and dispatch them in `SaveChangesAsync` before or after commit. Choose deliberately: before commit keeps it in one transaction; after commit needs the outbox.
- **Source**: Evans, *Domain-Driven Design*. Microsoft Learn, "Domain events: design and implementation".
