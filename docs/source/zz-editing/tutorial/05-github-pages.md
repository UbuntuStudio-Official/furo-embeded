# enable github pages

The template includes a GitHub Actions workflow that builds the Sphinx site and deploys the HTML
artifact with `actions/deploy-pages`. GitHub Pages must also be enabled in the repository settings.

## use the helper

Install and authenticate the GitHub CLI (`gh`), then from the repository root:

```bash
bin/enable-gh-pages.sh --repo OWNER/REPO
bin/enable-gh-pages.sh --repo OWNER/REPO --apply
```

The first command is read-only and shows the planned action. The second creates a GitHub Pages site
with `build_type=workflow`. The authenticated user needs repository administrator/maintainer access
or the repository's Pages-settings permission. `gh auth status` is checked before calling the REST
API.

The script can infer the repo from the current `gh` context when `--repo` is omitted. Pass an
explicit `OWNER/REPO` when working outside its checkout or when the target is not obvious.

## existing Pages configuration

- If Pages is already set to `workflow`, the script reports success and does nothing.
- If Pages is already set to `legacy`, it leaves that configuration untouched. To explicitly switch
  to the template's Actions deploy workflow, review the repo workflow and run:

  ```bash
  bin/enable-gh-pages.sh --repo OWNER/REPO --switch-to-workflow
  bin/enable-gh-pages.sh --repo OWNER/REPO --switch-to-workflow --apply
  ```

- `--check` reports whether a Pages site exists and exits nonzero if it does not.

This changes repository Pages settings only. It does not create, commit or push a workflow, grant
workflow permissions, or trigger the first deployment. Ensure `.github/workflows/build.yml` is
present on the default branch and has `pages: write` and `id-token: write`; then push a docs change
or run the workflow manually to publish.
