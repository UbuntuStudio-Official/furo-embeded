# version landing page

For a versioned or translated documentation site, this optional root landing
page provides a dark first paint, a system-aware theme selector with a saved
manual override, and a cancellable timed redirect to the configured default
version. It checks browser language preferences against configured languages
and uses the configured fallback when no language matches. The favicon, CSS,
and JavaScript are inline or same-site, so the first frame does not wait on
external assets.

The template is `docs/source/_templates/version-landing.html`. Enable it with
Sphinx's `html_additional_pages` option; doing so replaces the normal Sphinx
home page, so retain the current `index.md` content in another page if needed.

```py
html_additional_pages = {"index": "version-landing.html"}

html_context = {
    "version_landing": {
        "title": "Ubuntu Studio Documentation",
        "description": "Choose an Ubuntu Studio documentation version.",
        "icon_url": "_static/favicon.png",
        "fallback_language": "en",
        "redirect_seconds": 10,
        "languages": [
            {"code": "en", "name": "English", "browser_tags": ["en"]},
        ],
        "default_title": "Development (tenacious)",
        "default_urls": {
            "en": "development/index.html",
        },
        "versions": [
            {
                "name": "Ubuntu Studio 24.04 LTS",
                "ref": "noble",
                "url": "24.04/index.html",
            },
            {
                "name": "Ubuntu Studio 26.04 LTS",
                "ref": "resolute",
                "url": "26.04/index.html",
            },
            {
                "name": "Ubuntu Studio 26.10",
                "ref": "stonking",
                "url": "26.10/index.html",
            },
            {
                "name": "Development (tenacious)",
                "ref": "tenacious",
                "url": "development/index.html",
            },
        ],
    }
}
```

Set `default_urls` for each language you build. The template only routes to
URLs supplied by the project; it does not build version or translation
variants. If translations are not configured, list only English and use
`"fallback_language": "en"`.

The root index starts in dark mode even if JavaScript is unavailable. With
JavaScript enabled, it follows system appearance by default, listens for live
OS theme changes, and stores an explicit System/Dark/Light choice in
`localStorage`. The redirect begins after the configured delay and can be
canceled so readers can choose another version.
