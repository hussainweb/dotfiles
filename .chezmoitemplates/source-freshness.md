## Analyzing a Service Against Local Source

When I ask you to analyze, debug or investigate a running service and point you to a local checkout of its source, check that the checkout is current before you rely on it. A stale checkout makes the code you read disagree with what is deployed.

- Run `git fetch` in that directory, then compare the current branch with its upstream (`git status -sb`, `git log --oneline HEAD..@{u}`). Fetching is fine without asking; it does not touch the working tree.
- If upstream has commits the local branch lacks, tell me how many and what they are in brief, and ask whether to pull. Never pull, merge, rebase, switch branches or stash on your own. I will usually say yes, but sometimes I want the analysis against the checkout as it is.
- When you ask, mention anything that makes the pull less than routine: uncommitted changes, local commits not upstream, or a branch other than the default one.
- If I say yes, pull with `git pull --ff-only` and stop to tell me if it cannot fast-forward. If I say no, go on with the local code and name the commit the analysis is based on in your report.
- If there is no upstream, or the fetch fails, say so and go on with the local code.

This applies to source I point you to as reference for an analysis, not to the repository you are working in.
