<!-- start elevator-pitch -->
# Ubuntu Studio Furo template
A Sphinx documentation template with the Furo theme, GitHub Actions, and Ubuntu Studio branding by default.
## quick start
see [tutorial](zz-editing/tutorial/00-quickstart)
<!-- end elevator-pitch -->

## Enable GitHub Pages

The Actions workflow deploys this documentation with GitHub Pages. Enable the
repository Pages setting with the helper after reviewing its dry-run plan:

```bash
bin/enable-gh-pages.sh --repo UbuntuStudio-Official/furo-embeded
bin/enable-gh-pages.sh --repo UbuntuStudio-Official/furo-embeded --apply
```

This changes Pages settings only; it does not commit or push repository files.
See the [GitHub Pages guide](docs/source/zz-editing/tutorial/05-github-pages.md)
for existing Pages settings and permissions.
