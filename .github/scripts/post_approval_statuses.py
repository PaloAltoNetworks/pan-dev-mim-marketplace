#!/usr/bin/env python3
"""Evaluate the owner-approval and final-approval gates and report each as a
commit status on the PR's current head SHA.

The required status checks `owner-approval` and `final-approval` are commit
statuses with those exact context names, posted here. A commit status context
holds only its latest state, so each run replaces the previous result. Check
runs don't work that way: a failed check run from an earlier event stays on
the SHA next to a later passing one and keeps the PR blocked (PR #29). The
workflow's own job is therefore named `approval-gates`, which is not a
required context, and it stays green when a gate is merely unsatisfied.

Which PR(s) to evaluate:
- PR set (pull_request_target, workflow_dispatch): that PR.
- Otherwise (workflow_run, after a pull_request_review event): every open PR
  whose head SHA equals RUN_HEAD_SHA or whose head branch name equals
  RUN_HEAD_BRANCH. workflow_run carries no PR number for fork PRs, and
  nothing is read from the triggering run itself. Matching an extra PR is
  harmless because the gates are recomputed from the PR's live state.

Usage:  post_approval_statuses.py

Env:    GH_TOKEN            token with statuses:write + pull-requests:read
        GITHUB_REPOSITORY   "owner/repo"
        TARGET_URL          link for the status (this workflow run)
        PR                  PR number, or empty
        RUN_HEAD_SHA        head SHA of the triggering run (workflow_run)
        RUN_HEAD_BRANCH     head branch of the triggering run (workflow_run)
"""

import json
import os
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check_final_approval  # noqa: E402
import check_owner_approval  # noqa: E402
from check_owner_approval import API, _token, api_get, die, fetch_pr  # noqa: E402

GATES = (
    ("owner-approval", check_owner_approval.evaluate),
    ("final-approval", check_final_approval.evaluate),
)
DESCRIPTION_LIMIT = 140  # GitHub truncates longer commit status descriptions


def post_status(repo, sha, context, state, description, target_url):
    if len(description) > DESCRIPTION_LIMIT:
        description = description[: DESCRIPTION_LIMIT - 1] + "…"
    body = {"state": state, "context": context, "description": description}
    if target_url:
        body["target_url"] = target_url
    req = urllib.request.Request(
        f"{API}/repos/{repo}/statuses/{sha}",
        data=json.dumps(body).encode(),
        method="POST",
    )
    req.add_header("Authorization", f"Bearer {_token()}")
    req.add_header("Accept", "application/vnd.github+json")
    req.add_header("X-GitHub-Api-Version", "2022-11-28")
    req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req):
            pass
    except urllib.error.HTTPError as e:
        die(f"Could not post {context}={state} on {sha}: {e.code} {e.read().decode(errors='replace')}")
    print(f"status {context} = {state} on {sha[:12]}: {description}")


def prs_to_evaluate(repo):
    pr = (os.environ.get("PR") or "").strip()
    if pr:
        return [pr]
    sha = (os.environ.get("RUN_HEAD_SHA") or "").strip()
    branch = (os.environ.get("RUN_HEAD_BRANCH") or "").strip()
    if not sha and not branch:
        die("Neither PR nor RUN_HEAD_SHA/RUN_HEAD_BRANCH is set")
    matches = [
        str(p["number"])
        for p in api_get(f"/repos/{repo}/pulls?state=open")
        if (sha and p["head"]["sha"] == sha) or (branch and p["head"]["ref"] == branch)
    ]
    if not matches:
        print(f"No open PR has head {sha[:12] or '-'} or branch {branch or '-'}; nothing to do.")
    return matches


def evaluate_pr(repo, pr, target_url):
    """Post pending, evaluate both gates, post results. Returns True if a
    gate errored (as opposed to being unsatisfied)."""
    pr_data = fetch_pr(repo, pr)
    if pr_data.get("state") != "open":
        print(f"PR #{pr} is {pr_data.get('state')}; skipping.")
        return False
    sha = pr_data["head"]["sha"]
    print(f"\n=== PR #{pr} @ {sha[:12]} ===")

    for context, _ in GATES:
        post_status(repo, sha, context, "pending", "Evaluating approvals…", target_url)

    results, errored = [], False
    for context, evaluate in GATES:
        print(f"\n--- {context} ---")
        try:
            ok, desc = evaluate(repo, pr)
            results.append((context, "success" if ok else "failure", desc))
        except SystemExit as e:
            # die() inside a gate means an API or config error, not an
            # unsatisfied gate. Report it as `error` so it still blocks.
            errored = True
            print(f"{context} errored: {e.code}", file=sys.stderr)
            results.append((context, "error", "Gate could not be evaluated. See the workflow run."))

    # A push during evaluation moves the head. The pull_request_target run for
    # that push owns the new SHA, so don't post results computed for this one.
    current = fetch_pr(repo, pr)["head"]["sha"]
    if current != sha:
        print(f"PR #{pr} head moved to {current[:12]} during evaluation; leaving the new head to its own run.")
        return errored

    for context, state, desc in results:
        post_status(repo, sha, context, state, desc, target_url)
    return errored


def main():
    repo = os.environ.get("GITHUB_REPOSITORY")
    if not repo:
        die("GITHUB_REPOSITORY not set")
    target_url = os.environ.get("TARGET_URL", "")
    errored = False
    for pr in prs_to_evaluate(repo):
        errored |= evaluate_pr(repo, pr, target_url)
    if errored:
        sys.exit(1)


if __name__ == "__main__":
    main()
