# How we work on ParkSpot

The SENG 361 rubric (P3, Collaboration process) gives full marks for **feature branches, reviewed pull requests and a fair spread of commits across members**. It gives zero if everything is committed to `master` by one person. These rules exist so our GitHub history shows that.

## 1. One story, one issue, one branch

Every backlog story (US-01 to US-13) is a GitHub issue with its acceptance criteria as a checklist. Before starting:

1. Assign the issue to yourself.
2. Pull the latest `master` and branch from it:

```bash
git switch master
git pull
git switch -c feature/US-04-permit-request
```

Branch names:

| Kind | Pattern | Example |
|---|---|---|
| New story | `feature/US-<id>-<short-name>` | `feature/US-07-reserve-visitor-spot` |
| Bug from review | `fix/<short-name>` | `fix/reject-reason-not-shown` |
| Client change | `change/<short-name>` | `change/permit-renewal` |
| Docs, setup | `chore/<short-name>` or `docs/<short-name>` | `docs/demo-accounts` |

## 2. Commit often, under your own name

- Commit from your own machine and your own GitHub account, so the commit count is honest.
- Use conventional commit messages:

```
feat(permits): validate plate, vehicle type and period
fix(auth): show a clear error for a wrong password
test(reservations): reject overlapping bookings
docs(readme): add demo accounts
```

- Keep each commit to one logical change. Small commits are easier to review.

## 3. Open a pull request early

```bash
git push -u origin feature/US-04-permit-request
gh pr create --draft --fill
```

- Write `Closes #<issue number>` in the description so the issue closes on merge.
- Fill in the template: tick each acceptance criterion and say how you tested it.
- Mark the PR **Ready for review** when it's done.

## 4. Every PR needs one approving review from someone else

- `master` is protected: a PR can't merge without one approving review.
- Spread reviews around. Don't let the same person review everything.
- Reviewers: run the branch locally, check each acceptance criterion, and leave at least one comment (a question or a suggestion counts). Approve only when the criteria are met.
- The author merges after approval, using **Squash and merge** or **Create a merge commit**. Then delete the branch.

## 5. Definition of Done

A story is Done only when:

- [ ] Every acceptance criterion is met and shown in the PR
- [ ] Tests cover the main behaviour, and CI is green
- [ ] Another member reviewed and approved the PR
- [ ] It is merged into `master` and works there
- [ ] The client accepted it at the review. Until then it counts toward velocity as not done.

## 6. The client's requirement change

The client may change or add one requirement during the project. When that happens:

1. Open an issue with the **Requirement change** template and fill in every section.
2. The team estimates it together. The Product Owner decides what leaves Sprint 2 to make room. Reserve stories go first (US-11, US-13), then US-09.
3. The client confirms the updated Sprint 2 backlog.
4. Build it on a `change/...` branch like any other story.

Keep the issue and its comments. The week 11 report uses them to show how the change was handled.
