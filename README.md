# tech_notes

Articles written in markdown and published as a Jekyll blog on GitHub Pages, in English and Russian.

```
_drafts/                  writing workspace: shown only in preview
  _template/              copied by new-article.sh
  <slug>/
    _outline.md           structure + word budget (never built)
    <slug>.md             the article in English
    ru/<slug>.md          the Russian translation
_posts/                   published English posts
ru/_posts/                published Russian posts
assets/<slug>/            images, used by drafts and posts alike
_config.yml, _layouts/, _includes/, index.md, ru/index.md   the site
scripts/
  new-article.sh <slug>   scaffold a new article
  preview.sh              serve the site with drafts
```

The language comes from the folder: anything under a `ru/` folder is Russian, the rest is English. The slug (the filename) links the two language versions, so it must be the same in both.

## Writing

1. `scripts/new-article.sh <slug>` creates `_drafts/<slug>/`.
2. Work out the structure in `_outline.md`, then write `<slug>.md`.
3. A translation goes to `_drafts/<slug>/ru/<slug>.md`.
4. Images go straight to `assets/<slug>/` and are referenced as `![alt]({{ site.baseurl }}/assets/<slug>/image.png)`, so the links work in preview and after publishing.

## Preview

```sh
bundle install          # once
scripts/preview.sh      # http://localhost:4000, reloads on save
```

Drafts show up at the same URLs they will have once published, with today's date. Without an `origin` remote the script uses a placeholder repository name.

## Publishing

Publishing moves the article file from `_drafts/` to `_posts/` and adds the publication date to its name.

```sh
slug=sdd-intro; day=$(date +%F)
mkdir -p _posts ru/_posts
git mv _drafts/$slug/$slug.md    _posts/$day-$slug.md
git mv _drafts/$slug/ru/$slug.md ru/_posts/$day-$slug.md
```

Before moving, remove any remaining `<!-- ... -->` comments: they are not shown on the page but stay in the HTML source.

A translation can be published later than the original: it gets its own date. Posts dated in the future are not built.

The post goes live after a push to `main`. `_outline.md` can stay in `_drafts/<slug>/` or be deleted.

## URLs

| file | URL |
|------|-----|
| `_posts/2026-12-07-sdd-intro.md` | `/sdd-intro/` |
| `ru/_posts/2026-12-07-sdd-intro.md` | `/ru/sdd-intro/` |
| `index.md`, `ru/index.md` | `/`, `/ru/`: post lists per language |

## GitHub Pages setup

Repository settings → Pages → Deploy from a branch → `main`, `/ (root)`. For a project site (`https://<user>.github.io/<repo>/`), set `baseurl: "/<repo>"` in `_config.yml`.
