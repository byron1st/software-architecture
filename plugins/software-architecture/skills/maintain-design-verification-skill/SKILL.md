---
name: maintain-design-verification-skill
description: Periodic pass that keeps a system's design verification skill (`.agents/skills/verify-design-*/`) honest against the code. Re-sweeps the connector boundary and compares it with the accepted inventory, checks the evidence behind every confirmed driver and decision, and puts every candidate change to the user before it lands. Use for /maintain-design-verification-skill, "audit the design oracle", or after a stretch of structural changes.
disable-model-invocation: true
---

# Maintain a design verification skill

The oracle that `create-design-verification-skill` made goes stale as the code moves. This pass finds where code and references disagree and asks the user, item by item, which one is right. It never decides that alone: whether a new boundary call is a connector, and whether a change is intended or erosion, are the user's calls. No script and no lint does this check; the comparison only produces candidates.

A change whose design check returned an accepted `structure` verdict updates the references in its own commit. This pass catches what that misses: changes nobody checked, evidence that moved, and hypotheses nobody confirmed.

## Outcomes

Pick one, and say which:

- **clean**: no candidate, or the user kept the references as they are for every candidate. No commit.
- **changed**: one commit per repository lands the corrections the user accepted.
- **blocked**: a repository could not be read, or the user's answers left the references inconsistent. Say exactly what blocked it.

## Edit scope

Edit only the verification skill's own directories: the owner skill and the member pointers. Never edit product code in this pass. A candidate the user calls erosion is a product gap: record it for the user as a separate fix or refactoring; do not paper over it in the references.

Run notes go into a directory inside the git dir (`$(git rev-parse --absolute-git-dir)/verify-design/`), never into the working tree, and are deleted once the outcome is reported.

## Pass

0. **Locate the target.** Find `.agents/skills/verify-design-*/` in the current repository. When it is a pointer, follow its first step to the owner checkout. Read the owner's `references/repos.md` and check that every member is checked out locally (ask the user for any path that is missing) and that every repository's `.claude/skills` and `.grok/skills` entries are symlinks to the skill, not copies. None found → stop and point at `create-design-verification-skill`.

1. **Re-sweep the boundary.** Read [cnc-view-reconstruction](../cnc-view-reconstruction/SKILL.md) and run its procedure steps 2 to 5 over all the repositories: the sweep, the classification, the candidates, and the grouping into connectors. Skip its reviews and its drawing; this pass has its own review.

2. **Compare.** Key every connector by `(class, identifier)` and compare the result with the committed `inventory.json`. A key the sweep found and the inventory lacks is a divergence; an inventory key the sweep did not find is an absence; a key in both whose attached components differ is a moved connector. A change only in `operation` evidence is not a divergence or an absence, and operation lists are not a comparison key. If the inventory still uses operation-level keys and the sweep uses interface keys for the same interaction, report a regroup candidate, not a product structure change. Identifiers left `unresolved` are compared by `repo`, `file`, and `symbol` instead, and an unmatched one is reported as unresolved, never as a divergence.

3. **Check the evidence.** For every confirmed item in `DRIVERS.md` and `DECISIONS.md` (the members' too), check that each cited `file:line` still holds what it cited, and that every measure clue (a timeout, a replica count, an alert threshold) still has the same value. A changed or missing citation is a stale candidate.

4. **Sweep the history.** Since the commit `repos.md` records for each repository, list the commits that touched a file cited as connector evidence in the inventory, or whose body cites a driver or decision ID. Add any structural change the earlier steps missed as a candidate.

5. **Review with the user.** Show every candidate, one line each, grouped as divergence, absence, moved, regroup, stale, and unresolved, each with a recommended answer so that "yes" accepts it:
   - divergence: add it to the view, or erosion to fix in the code;
   - absence: an intended removal, or erosion;
   - moved: update the attachments;
   - regroup: rewrite the inventory keys to the current identifier normal form;
   - stale: update the evidence, re-ask the item's measure or reason, or supersede the decision.

   Then put the unconfirmed items (`H-N`, `AD?-N`) to the user in the format of [question-rounds.md](../create-design-verification-skill/references/question-rounds.md), as `create-design-verification-skill` step 5 does. Wait for the answers, apply them, and show what changed until the user accepts.

6. **Apply.** Write only what the user accepted, in the formats of [drivers.md](../create-design-verification-skill/references/drivers.md) and [decisions.md](../create-design-verification-skill/references/decisions.md). A superseded decision keeps its entry with `Status: superseded by AD-M`. A stale item the user has not answered gets a `Stale:` line and stays confirmed. Redraw `runtime.cnc` under `cnc-view-authoring` from the updated inventory, and re-derive `context.md` by the rule in `create-design-verification-skill` step 2. Point the owner `SKILL.md` at `context.md`. If the owner `references/` still holds a C&C context drawing from an earlier run, delete that file. Update each repository's commit in `repos.md`.

7. **Land or stop.** For changed: re-read every changed file, then commit once per repository on a branch of its own, following that repository's commit conventions. Do not push. Open a PR or MR only when the request asked for one.

**Reply:** the outcome, the candidates by group with the user's answers, the items confirmed, superseded, or deleted, the erosion left to fix in the code, and the commits.
