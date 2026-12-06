# tech_notes

Articles written in markdown, one folder each.

```
articles/
  _template/        copied by new-article.sh
  <slug>/
    outline.md      structure + word budget
    draft.md        the article, in its original language
    draft.<lang>.md a translation, e.g. draft.ru.md
    assets/         diagrams, images
scripts/
  new-article.sh <slug>   scaffold a new article
  status.sh               list articles, translations and their status
```

## Lifecycle

File names never change; progress is tracked by the `status:` field in the frontmatter.

| status      | meaning                                              | where it lives |
|-------------|------------------------------------------------------|----------------|
| `outline`   | structure and word budget are being worked out      | `outline.md`   |
| `draft`     | the article is being written                         | `draft.md`     |
| `ready`     | finished and reviewed, waiting to be published       | `draft.md`     |
| `published` | live; `published_url` is filled in                   | `draft.md`     |

Once `draft.md` exists, its status is the article's status; the one in `outline.md` is no longer read.

## Translations

A translation is a separate file next to the original, `draft.<lang>.md`, where `<lang>` is a two-letter language code. It has its own frontmatter, with its own `status` and `published_url`, and goes through the same `draft → ready → published` steps independently of the original. It has no outline of its own; `outline.md` and `assets/` are shared.
