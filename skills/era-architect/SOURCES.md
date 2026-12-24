# Sources

The research agents draw from every tier below. Books are the canon: most are paywalled, so agents cite them from what the model knows (title and chapter) and back each claim with the author's free material (articles, talks, sample chapters) where it exists. Use the latest edition of each book.

## Tier 1: the canon (books)

### Architecture and design
- Ford, Richards, *Fundamentals of Software Architecture*
- Ford, Richards, Sadalage, Dehghani, *Software Architecture: The Hard Parts*
- Ford, Parsons, Kua, Sadalage, *Building Evolutionary Architectures*
- Martin, *Clean Architecture*
- Ousterhout, *A Philosophy of Software Design*
- Khononov, *Balancing Coupling in Software Design*
- Fowler, *Patterns of Enterprise Application Architecture*
- Gamma, Helm, Johnson, Vlissides, *Design Patterns*

### Domain-driven design
- Evans, *Domain-Driven Design*
- Vernon, *Implementing Domain-Driven Design*
- Khononov, *Learning Domain-Driven Design*
- Millett, Tune, *Patterns, Principles, and Practices of Domain-Driven Design* (C# examples)
- Wlaschin, *Domain Modeling Made Functional*

### Distributed systems and data
- Kleppmann, *Designing Data-Intensive Applications*
- Vitillo, *Understanding Distributed Systems*
- Petrov, *Database Internals*
- Burns, *Designing Distributed Systems*
- Hohpe, Woolf, *Enterprise Integration Patterns*
- Xu, *System Design Interview*, volumes 1 and 2 (worked case studies)

### Microservices
- Newman, *Building Microservices*
- Newman, *Monolith to Microservices*
- Richardson, *Microservices Patterns*

### Reliability and operations
- Nygard, *Release It!*
- Beyer et al., *Site Reliability Engineering* and *The Site Reliability Workbook* (free at sre.google)
- Majors, Fong-Jones, Miranda, *Observability Engineering*

### Code quality and testing
- Fowler, *Refactoring*
- Beck, *Tidy First?*
- Feathers, *Working Effectively with Legacy Code*
- Hunt, Thomas, *The Pragmatic Programmer*
- McConnell, *Code Complete*
- Khorikov, *Unit Testing Principles, Practices, and Patterns* (C# examples)
- Freeman, Pryce, *Growing Object-Oriented Software, Guided by Tests*
- Winters, Manshreck, Wright, *Software Engineering at Google* (free at abseil.io)

### .NET
- Seemann, van Deursen, *Dependency Injection Principles, Practices, and Patterns*
- Seemann, *Code That Fits in Your Head*
- Cleary, *Concurrency in C# Cookbook*
- Smith, *Entity Framework Core in Action*

### Frontend
- Vanderkam, *Effective TypeScript*
- Hallie, Osmani, *Learning Patterns* (free at patterns.dev)

### Teams and delivery
- Skelton, Pais, *Team Topologies*
- Forsgren, Humble, Kim, *Accelerate*

## Tier 2: official and current
- Microsoft Learn (use the Microsoft Learn tools), the Azure Architecture Center, .NET and ASP.NET Core release notes, the devblogs.microsoft.com/dotnet blog
- react.dev, TypeScript handbook, library docs and GitHub release notes
- NuGet and npm pages for versions; licence files in each library's repo

## Tier 3: practitioners
- Authors' sites: martinfowler.com, microservices.io, kleppmann.com, ploeh.dk (Seemann), jimmybogard.com, enterprisecraftsmanship.com (Khorikov), kentcdodds.com, tkdodo.eu (TanStack Query)
- AWS Builders' Library, Google Cloud architecture center
- Thoughtworks Technology Radar, for adopt, trial and hold signals

## Tier 4: practice at scale
- Engineering blogs: Netflix, Uber, Stripe, Shopify, Discord, Slack, Airbnb, LinkedIn, Cloudflare, GitHub, Figma, Stack Overflow (a famously lean .NET monolith)
- Conference talks: QCon and InfoQ, GOTO, NDC (.NET), Strange Loop, React Conf
- Public postmortems and incident write-ups (the danluu/post-mortems collection on GitHub, company status pages)

## Tier 5: papers
For distributed-systems decisions: Dynamo, Spanner, Raft, Paxos Made Simple, Sagas (Garcia-Molina and Salem), Harvest and Yield (Fox and Brewer), CAP and PACELC, Calvin, Chubby. Find them via the authors' pages or the papers' official venues.

## Tier 6: reference implementations
- .NET: `dotnet/eShop`, `kgrzybek/modular-monolith-with-ddd`, `jasontaylordev/CleanArchitecture`, `ardalis/CleanArchitecture`
- React: `alan2207/bulletproof-react`
- Read the code, not only the README: how they actually solved it.

## Tier 7: the other side
Critiques, "why we moved away from X" posts, and migration regrets (for example, Amazon Prime Video's 2023 move from serverless microservices back to a monolith). Every recommendation must survive its strongest counterargument.
