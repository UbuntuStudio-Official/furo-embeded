# language and version selector

For documentation that has translated or versioned builds, this optional sidebar
component provides one compact, collapsed-by-default control. Its one-line
summary shows the current language and version; opening it reveals the available
choices. The template is at
`docs/source/_templates/sidebar/version-language-selector.html`; its styles
are in `docs/source/_static/version-language-selector.css`.

## add it to the sidebar

Keep Furo's default sidebar fragments and insert the selector after
`scroll-end.html`:

```py
html_sidebars = {
    "**": [
        "sidebar/scroll-start.html",
        "sidebar/brand.html",
        "sidebar/search.html",
        "sidebar/navigation.html",
        "sidebar/ethical-ads.html",
        "sidebar/scroll-end.html",
        "sidebar/version-language-selector.html",
        "sidebar/variant-selector.html",
    ]
}
```

`html_sidebars` replaces Furo's fragment list, so preserve the surrounding
fragments. In particular, keep both `scroll-start.html` and `scroll-end.html`.
See [sidebar and toc](06-sidebar-and-toc.md) for the caveat about this Furo API.

Add the stylesheet alongside the template's existing CSS in `conf.py`:

```py
html_css_files = ["footer.css", "version-language-selector.css"]
```

## provide destinations

Pass the entries through `html_context`. Each entry has a display `name`, a
destination `url`, and a `current` boolean. Set exactly one current entry per
nonempty group. URLs should be relative to the generated page or absolute.

```py
html_context = {
    "version_language_selector": {
        "languages": [
            {"name": "English", "url": "../en/index.html", "current": False},
            {"name": "简体中文", "url": "../zh_CN/index.html", "current": True},
        ],
        "versions": [
            {"name": "Latest (master)", "url": "../latest/zh_CN/index.html", "current": True},
            {"name": "Ardour 9.0", "url": "../9.0/zh_CN/index.html", "current": False},
        ],
        "source_url": "https://github.com/Ardour/manual/tree/master",
        "source_name": "Upstream source",
    }
}
```

Either `languages` or `versions` can be omitted or empty. `source_url` and
`source_name` are optional. If `version_language_selector` is not configured,
the partial renders nothing.
