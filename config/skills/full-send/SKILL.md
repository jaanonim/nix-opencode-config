---
name: full-send
description:
  Takes an agreed change all the way to a merged pull request. Proves the
  change, reviews it with sol-loop, files the PR and handles CI and review.
  Uses GitHub CLI when no PR watch plugin is available. Use only when the user
  explicitly asks for it - 'full send', 'doprowadź do końca bez pytania',
  'zrób i zmerguj', 'nie będziemy tego pilnować'.
---

# Full Send

Use this only when the user asked for "full send" in some clear way. If they did
not, work normally and stop before merging.

Own the work from its current state to a merged PR, or an accurate handoff when
a gate cannot be passed. Discover each repository's concrete conventions,
commands and language in step 0 instead of assuming defaults.

## Requirements and optional monitoring

Confirm that `subagent`, used by `sol-loop`, is available. If it is missing,
stop before editing and name the missing review capability. Do not silently
substitute a different reviewer.

The PR watch plugin is optional. Do not refuse to start because `pr_watch` is
missing or fails. Follow `babysit-pr` for the GitHub CLI fallback: wait for CI
with a bounded `gh pr checks <url> --watch --interval 30`, then read the live PR,
comments, inline threads and reviews. Never assume that the CI watch also
monitors reviews or conflicts.

Without a working event watcher, do not promise unattended monitoring after
the session ends. If a required review or other external gate remains pending,
report the actual blocker rather than claiming completion or waiting forever.

## What the request grants

- Commit, push, and rebase this task's branch, including `--force-with-lease`
  after a rebase of that branch only.
- Merge the PR once the merge gate below passes.
- Use the test method that gives direct proof without asking first: running the
  app or a dev server, browser automation, screenshots, visual checks. This
  replaces repo ask-first rules for testing only, not the rules about how to
  test.
- Treat the request as the explicit permission to commit and push that the
  repository instructions otherwise require.

## What it does not grant

- Production changes, deployments, activations, or deleting user data.
- Force-pushing any other branch, closing someone else's PR, or rewriting
  another task's work.
- Bypassing branch protection, required reviews, or `--admin` merges.
- Merging a change whose proof covers behavior that neither you nor a delegate
  whose output you checked actually ran and looked at.

## 0. Learn this repository's conventions

Do this before the first edit, and reuse the answers for the whole task.

- **Instructions.** Read the repository's `AGENTS.md`, `CLAUDE.md`, and any
  `CONTRIBUTING` file, plus nested ones for the directory you touch, and any
  global instructions. Repository rules win over the defaults in this skill.
- **Merge method.** Run
  `gh repo view --json mergeCommitAllowed,squashMergeAllowed,rebaseMergeAllowed,deleteBranchOnMerge`
  and read the base branch ruleset for allowed merge methods and required linear
  history. Confirm with recent history: `git log --first-parent --oneline -10`
  and whether merged PRs carry one commit or a merge commit. Never pick a method
  the repository has disabled.
- **Merge gate.** Read the base branch's protection or ruleset: required status
  checks, whether the branch must be up to date, required reviews, and required
  thread resolution.
- **Branch naming, commit titles, and PR language.** Take them from the
  repository instructions, then from recent merged PRs and the commit log. Match
  the language those PRs are written in, and the language the user writes in
  when that is unclear.
- **Checks.** Find the commands CI runs, from the CI config and the repository
  instructions, and run the same ones locally.

If the repository's instructions forbid something this skill assumes, such as
automatic commits or merging, follow the instructions: stop at that point and
hand off instead of overriding them.

## Steps

1. **Finish the change.** The smallest change that satisfies the request. Fix
   the case that happened, not every case that could. Do not work directly on
   the default branch: create a branch in this checkout unless repository rules
   explicitly require another arrangement.
2. **Prove it.** Evidence observed in this task, for every edit in the diff:
   yours, or a delegate's whose commands and output you checked. Reproduce the
   original failure, apply the fix, watch the same reproduction pass. Run the
   checks CI runs. For UI and runtime behavior, run the app and look at the
   change; green tests are not proof of the experience. When you cannot prove
   something, you do not have full confidence.
3. **Review it.** Run the `sol-loop` skill over the diff before filing. Rebase
   onto the latest default branch first.
4. **File the PR.** Open a real PR, not a draft. Title and description follow
   the conventions from step 0: lead with the problem the change solves, keep
   the body short, and say how you proved it. Do not restate the whole diff.
   Check the body and attachments for secrets and private details.
5. **Babysit it.** Follow the `babysit-pr` skill: fix real findings and CI
   failures, get proof for each fix before pushing, rebase when the base moves.
   Use the CLI fallback if the plugin is unavailable. If an external gate stays
   pending after the bounded wait, hand off with its exact state.
6. **Merge** only when the merge gate passes, with the method and branch deletion
   behavior the repository uses. Do not pass `--delete-branch` against the
   repository's setting, and do not merge in a way the ruleset disallows.
7. **Follow the rollout.** When the merge starts a deployment, such as deploy
   status checks or workflow runs on the default branch, keep following it.
   Wait on a bounded background command that exits when the deployment finishes.
   Then check the merged behavior where it runs. If verification is blocked,
   report it explicitly rather than claiming a successful rollout.
8. **Report** the PR link, the merge commit if merged, the proof, the rollout
   outcome, decisions made without asking, and anything left out. If not merged,
   explicitly say so and name the remaining gate.

If a plugin watch was started, stop it before handing back or asking a question.

## Merge gate

Full confidence means all of these hold on the latest commit:

- Your proof covers every change in the diff.
- Required checks are green.
- Each review finding is fixed, or dismissed with a written reason.
- No human review requests changes, and no required review is missing.
- The branch satisfies the base branch's freshness rule. When checks are strict
  or the branch is behind, rebase, push, and wait for green again.
- GitHub reports the PR mergeable, not dirty or blocked.

Fetch and verify the live PR immediately before merging. Merge through branch
protection as configured. Never bypass it; absence of a watcher changes no gate.

## Asking the user

Use your harness's question tool when a decision is needed, with the PR link,
the blocker and options, your recommendation first. Ask only when you cannot
continue: the change cannot be proven, a gate needs a user decision, the next
step is outside the grant, repository rules forbid it, or the goal is ambiguous
in a way that changes the result. A pending external review can instead be an
accurate waiting handoff; do not ask just because the plugin is missing.

Decide everything else yourself with a sensible default and list those decisions
in the report.
