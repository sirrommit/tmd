---
title: Messy markdown sample
tags: [test]
---

# Project Overview

This is a paragraph that was hard-wrapped
at a narrow width by its author, and it should be
reflowed to fit the terminal. It has **bold**, *italic*, ***both***, `inline code`,
~~strikethrough~~, a [link](https://example.com/some/long/path), snake_case_words,
2 * 3 * 4 arithmetic, an entity &amp; an escaped \*star\*, and a bare URL https://example.org/x.
Line with a hard break  
right here.

## Badly aligned table

| Name | Role | Notes |
|---|:---:|---|
| Alice | Engineer | Works on the `parser` module |
| Bob | PM | Owns roadmap<br>and planning |
| Carol Christensen-Smith | Designer | |
| Dave | QA | Extra | cell |

## Numbers

| Item | Qty | Price |
|------|-----|-------|
| Widget | 3 | $1,200.50 |
| Gadget | 1000 | $3.10 |
| Thing | 42 | 15% |

## A very wide table

| ID | Service | Region | Status | Latency p50 | Latency p99 | Owner | Description |
|----|---------|--------|--------|-------------|-------------|-------|-------------|
| 1 | authentication-gateway | us-east-1 | healthy | 12ms | 88ms | identity-team | Handles OAuth token exchange, session refresh, and SSO federation for all customer-facing applications |
| 2 | billing-ledger | eu-west-2 | degraded | 40ms | 1200ms | payments | Double-entry ledger for invoices; currently experiencing elevated p99 due to a lock contention issue in the reconciliation job |
| 3 | search-indexer | ap-south-1 | healthy | 5ms | 30ms | discovery | Consumes the change stream and updates the inverted index |

## Misnumbered lists

1. First step
1. Second step
1. Third step
   - nested bullet
   - another nested bullet
     1. deep ordered
     5. deep ordered two
1. Fourth step
8. Fifth
9. Sixth
10. Seventh

Starting at five:

5. five
7. six
2. seven

- [ ] task not done
- [x] task done
* mixed bullet char

Loose list:

- item one

- item two with a continuation
  paragraph line

- item three

## Code

```python
def hello(name: str) -> str:
    return f"Hello, {name}! This line is intentionally very long so that it overflows the terminal width and needs horizontal scrolling."
```

    indented code block
    second line

> A blockquote with **bold** text
that continues lazily.
>
> - and a list inside

> [!WARNING]
> GitHub style alert.

Setext Heading
==============

Another setext
--------------

***

Reference [link][ref] and [shortcut] and footnote[^1].

[ref]: https://example.com/ref
[shortcut]: https://example.com/short

<!-- hidden comment -->

<details>
<summary>Click</summary>
</details>

### Third level heading
#### Fourth level heading ####

Final paragraph with emoji 🎉 and CJK 漢字 text.

## More code

```js
// fetch a user
async function getUser(id) {
  const res = await fetch(`/api/users/${id}`); /* inline */
  return res.json();  // returns 42 or null
}
```

```diff
- old line
+ new line
```

```sql
SELECT name, count(*) FROM users -- trailing comment
WHERE id > 10 GROUP BY name;
```

```
untagged block: def not_highlighted(): return "x"
```
