# Research fan-out

Launch every **lens** below as its own background agent, all at once, so they read in parallel. Run fewer only when the user asks for a quick answer; then run lenses 1, 2 and 6.

Give every agent the same packet: the problem line from step 1, the confirmed forces with the hard constraints first, the surviving candidates from step 3, the stack (.NET / React and versions), and the path to [SOURCES.md](SOURCES.md).

## The lenses

1. **Canon**: what the Tier 1 books say about this problem and the candidates. Cite the book and chapter. Back each claim with the author's free material where it exists.
2. **Current facts**: Tier 2. Versions, licences, framework features, and service limits for every library or service the candidates need. Each fact carries its date.
3. **Practitioners**: Tier 3. Expert write-ups on this exact problem, and the Thoughtworks Radar position for every technology involved.
4. **At scale**: Tier 4. How companies solved this exact problem in production, at what scale, and what it cost them. Prefer talks and posts with numbers.
5. **Theory**: Tier 5. Only for consistency, replication, consensus, ordering or partitioning questions; skip otherwise and report "not applicable".
6. **The other side**: Tier 7. The strongest case against each candidate: failures, regrets, migrations away from it.
7. **Reference code**: Tier 6, plus a GitHub search for well-maintained repos solving the same problem in .NET or React. Report how they structure it, with file paths.

Each lens goes past its tier when the problem needs it: any high-quality source counts. Rank a source by how directly it is grounded (the author's own work, production numbers, real code) over how popular it is.

## The brief for each agent

"Research this from your lens only. Report up to 10 findings. For each finding give: the claim, the source (URL, or book and chapter), the source's date, and which candidate it supports or weakens. Flag every place where sources disagree. If your sources solve this problem with a pattern that is not in the candidate list, report it as a **new candidate** with its source. End with your lens's verdict in one line. Under 500 words."

## Synthesis

When every agent has reported:

- **Agreement**: where three or more lenses back the same candidate, treat it as strong evidence.
- **Conflict**: where the lenses disagree, name the force that decides it for this requirement.
- **Freshness**: a Tier 2 fact beats an older claim from any other tier.

Offer to save the findings to `docs/research/{topic}.md` with every citation, as the user's learning record.
