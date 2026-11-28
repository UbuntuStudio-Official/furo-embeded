#!/usr/bin/env bash
# Enable/configure a repository's GitHub Pages site for a GitHub Actions workflow.
#
# Usage:
#   bin/enable-gh-pages.sh [--repo OWNER/REPO] [--check]
#   bin/enable-gh-pages.sh [--repo OWNER/REPO] --apply
#   bin/enable-gh-pages.sh [--repo OWNER/REPO] --switch-to-workflow --apply
#
# Default is a read-only plan. --apply is required to create Pages settings. Existing
# legacy Pages settings are left alone unless --switch-to-workflow is also explicit.
# This script changes repository Pages settings only; it creates no workflow and never
# commits or pushes files.
set -euo pipefail

usage() {
  sed -n '2,14p' "$0"
}

die() { printf 'enable-gh-pages: %s\n' "$*" >&2; exit 2; }
say() { printf 'enable-gh-pages: %s\n' "$*"; }

repo=""
apply=0
check=0
switch_to_workflow=0
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) repo="${2:?--repo needs OWNER/REPO}"; shift ;;
    --apply) apply=1 ;;
    --check) check=1 ;;
    --dry-run) apply=0 ;;
    --switch-to-workflow) switch_to_workflow=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (use --help)" ;;
  esac
  shift
done

[ "$apply" = 0 ] || [ "$check" = 0 ] || die "--apply and --check cannot be combined"
[ "$switch_to_workflow" = 0 ] || [ "$check" = 0 ] || die "--switch-to-workflow cannot be combined with --check"

command -v gh >/dev/null 2>&1 || die "gh CLI is required"
gh auth status >/dev/null 2>&1 || die "gh is not authenticated; run 'gh auth login' first"

if [ -z "$repo" ]; then
  repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null)" \
    || die "cannot infer the repository here; pass --repo OWNER/REPO"
fi
[[ "$repo" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || die "invalid repository '$repo'; expected OWNER/REPO"
# Resolve/validate the repo with gh before using it as an API path.
repo="$(gh repo view "$repo" --json nameWithOwner --jq .nameWithOwner 2>/dev/null)" \
  || die "cannot access GitHub repository (check repo name and gh permissions)"
[[ "$repo" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || die "gh returned an invalid repository name"

api() {
  gh api -H 'X-GitHub-Api-Version: 2022-11-28' "$@"
}
get_pages() {
  api "repos/$repo/pages" --jq '[.build_type // "", .html_url // ""] | @tsv'
}

err="$(mktemp)"
trap 'rm -f "$err"' EXIT
if pages="$(get_pages 2>"$err")"; then
  IFS=$'\t' read -r build_type site_url <<<"$pages"
  [ -n "$build_type" ] || build_type="unknown"
  [ -n "$site_url" ] || site_url="(URL not reported)"
  say "Pages is enabled for $repo (build_type=$build_type, url=$site_url)"
  if [ "$build_type" = workflow ]; then
    say "no change needed"
    exit 0
  fi
  if [ "$build_type" != legacy ]; then
    say "existing build type is '$build_type'; leaving it unchanged"
    exit 0
  fi
  if [ "$switch_to_workflow" = 0 ]; then
    say "existing legacy Pages site left unchanged"
    say "to switch it to GitHub Actions, review the workflow then rerun with --switch-to-workflow --apply"
    exit 0
  fi
  if [ "$apply" = 0 ]; then
    say "dry run: would switch $repo from legacy Pages to the GitHub Actions workflow source"
    say "rerun with --switch-to-workflow --apply to make this change"
    exit 0
  fi
  say "switching $repo Pages build type to workflow"
  api --method PUT "repos/$repo/pages" -f build_type=workflow >/dev/null \
    || die "GitHub rejected the Pages update; settings were not confirmed"
else
  if ! grep -Eq 'HTTP 404|404 Not Found' "$err"; then
    cat "$err" >&2
    die "could not read Pages settings for $repo; refusing to assume Pages is disabled"
  fi
  if [ "$check" = 1 ]; then
    say "Pages is not enabled for $repo"
    exit 1
  fi
  [ "$switch_to_workflow" = 0 ] || die "Pages does not exist yet; omit --switch-to-workflow"
  if [ "$apply" = 0 ]; then
    say "dry run: would enable GitHub Pages for $repo with build_type=workflow"
    say "rerun with --apply to create the Pages site"
    exit 0
  fi
  say "enabling GitHub Pages for $repo with build_type=workflow"
  api --method POST "repos/$repo/pages" -f build_type=workflow >/dev/null \
    || die "GitHub rejected the Pages creation; check repository permissions and Pages policy"
fi

# Verify the settings after the write; success means enabled, not necessarily deployed.
if pages="$(get_pages 2>"$err")"; then
  IFS=$'\t' read -r build_type site_url <<<"$pages"
  [ -n "$site_url" ] || site_url="(URL not reported yet)"
  [ "$build_type" = workflow ] || die "Pages exists but reports build_type=${build_type:-unknown}; verify it in repository settings"
  say "verified: Pages is enabled for $repo (build_type=workflow, url=$site_url)"
  say "the first deployment still needs a successful Pages workflow run"
else
  cat "$err" >&2
  die "Pages write succeeded but the follow-up verification failed"
fi
