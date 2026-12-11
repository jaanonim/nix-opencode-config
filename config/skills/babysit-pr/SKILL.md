---
name: babysit-pr
description:
  Takes a pull request through CI and review toward a mergeable state. Reads
  findings, fixes real ones, rebases onto the base, and keeps the PR current.
  Works without a PR watch plugin using GitHub CLI. Use when asked to monitor,
  watch or babysit a PR, or after filing one - 'pilnuj PR-a',
  'doprowadź CI do zielonego', 'popraw uwagi z review'.
---

# Babysit PR

Make the PR correct and current, not narrate waiting. Discover the checks and
merge rules from repository instructions and the base branch ruleset.
The PR watch plugin is optional; a missing or failed `pr_watch` never blocks
starting the work.

## Watching

Handle the checks, comments and reviews already on the PR first.

- **Working plugin available:** use `pr_watch` from the tool catalog and end
  your turn. Its events are news, not proof that the merge gate passes.
  Only the session owning the PR starts a watch; delegated children do not.
  If starting the watch fails, use the CLI fallback instead.
- **Without a working plugin:** use
  `timeout 30m gh pr checks <url> --watch --interval 30` to wait for CI
  (default 30 minutes unless repository policy says otherwise). If `timeout`
  is unavailable, use the harness's equivalent finite process deadline and
  ensure the process is stopped when it expires. Run it in the background when
  the harness supports completion notifications, and resume when it exits.
  Do not repeatedly poll its output or wrap GitHub reads in an unbounded loop.
- **After CI finishes, fails or times out:** read the live PR again with
  `gh pr view <url> --json state,headRefOid,baseRefName,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup,reviews,comments`.
  Read inline comments and review-thread resolution separately through `gh api`;
  paginate list responses so findings are not silently omitted. Check branch
  protection and required checks, not just the command's exit code.

The CI watch does not watch reviews, comments, conflicts or later pushes.
After each fix or rebase, inspect the new head and wait for its CI again.
If checks have not appeared yet, an empty result is not proof of success.
If a required review, approval or other external gate remains pending after
the bounded wait and fresh inspection, hand off with that precise blocker.
Do not claim readiness, automatic resumption or continuous monitoring without
a working event watcher. Do not build a replacement polling daemon.

For every watch:

- Stop any plugin watch with `pr_unwatch` and stop outstanding CLI watches before
  handing off or asking a question.
- Ignore stale events about older commits. Advisory bot comments with no real
  finding require no action. Never post "still waiting" on the PR.
- Follow post-merge workflow runs with a bounded background command that exits
  when they finish.

## Reviews and CI

- Verify findings against the current head; distinguish stale or already-fixed
  comments from unresolved findings that still apply. A bot's claim is a hint,
  not evidence.
- Fix real findings and real CI failures. Distinguish repository failures from
  infrastructure flakes, and say which it was.
- Check which bots are gating and which are advisory in the base branch's
  required checks. Do not hold a merge for advisory ones.
- Decline false positives with a written reason. Use the `leaving-pr-comments`
  skill for every comment posted on the user's behalf.
- Respond only to findings about this diff. Do not expand the review into code
  the PR does not touch.

## Keep the PR the size the goal needs

Fix real bugs in the intended case and decline unnecessary scope expansion,
listing follow-ups where useful: unneeded tests, guards for irrelevant cases,
extra compatibility surfaces or small performance costs. Prefer the change
that deletes or narrows code.

## Base branch

- Check whether the base branch has moved. When the base requires an up-to-date
  branch, a stale PR blocks merging even when CI is green on the old base.
- Rebase onto the current default branch, resolve conflicts according to the
  PR's intent, push with `--force-with-lease`, and wait for green again.
- If base commits after the last green run touch this PR's files, recheck the
  behavior, not just conflict markers.
- If another PR makes this one obsolete, stop and report it. Do not close the PR
  unless authorized.

## Stopping

Stop when the merge gate passes, then either merge (only when explicitly asked,
per `full-send`) or report readiness. Right before merging, fetch, check the
live PR again, and confirm it is not behind, dirty or blocked.
If an external gate remains pending, report the current head, checks, review
state and exact blocker instead of pretending the workflow finished.
