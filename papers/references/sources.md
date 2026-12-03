# Finding and checking sources

Open scholarly APIs you call with `curl` from the shell, and when to use
each. They return JSON: read it with `jq` or `python3 -c`. Your web tools
(WebFetch, WebSearch) stay for opening a publisher's page or a PDF, and for
what no API covers.

**The gate.** An entry enters the bibliography only when its identifier
(DOI, arXiv id, ePrint id, RFC number, CELEX number, ISBN) resolved in this
job and the resolved record matches it. Never write an entry, an author
list, a year or a DOI from memory. A DOI that resolves to another work is a
failure, however plausible it looked.

## Setup

- `MAIL=$(git config user.email)`: Crossref and Unpaywall ask for a contact
  address. If it is empty, call Crossref without `mailto` and skip Unpaywall.
- Keys are optional and come from the environment: `OPENALEX_API_KEY`,
  `S2_API_KEY`, `ELSEVIER_API_KEY`, `ELSEVIER_INST_TOKEN`. Tinto sets the
  ones the user saved. Check with
  `[ -n "$OPENALEX_API_KEY" ]`. Never print a key, write it to a file or
  ask the user for it in a job; name a missing key in your `summary` when
  it limited the search.
- When Tinto says your stage has the `asta` MCP server, its tools search
  the Semantic Scholar corpus (papers, citations, passages): use them
  instead of the Semantic Scholar calls below. They find and locate; the
  gate above and "Resolve and check an entry" still apply to what they
  return.
- Check the HTTP status of every call (`curl -sS -w '\n%{http_code}'`). On
  429, or a body that is not the format the source returns (JSON; Atom
  XML for arXiv), wait and retry once, then move to the fallback. One
  request at a time per service; arXiv, one every 3 seconds.
- Semantic Scholar allows one request per second per key, shared by every
  job on this machine. Make each call to `api.semanticscholar.org` through
  this lock, which holds it during the call and one second after:
  `flock /tmp/tinto-s2.lock sh -c '"$@"; sleep 1' _ curl -sS -w '\n%{http_code}' -H "x-api-key: $S2_API_KEY" "<url>"`.
  Without `flock`, `sleep 1` after each call. Resolve several works in one
  call, not one each: `POST /graph/v1/paper/batch?fields=<fields>` with
  `{"ids": ["DOI:<doi>", "ARXIV:<id>", ...]}` (up to 500). The `asta`
  tools use the same key but not the lock: call them one at a time.

## Discover

| Source | Call | Notes |
|---|---|---|
| OpenAlex (all fields) | `https://api.openalex.org/works?search=<terms>&per-page=25&api_key=$OPENALEX_API_KEY` | Needs the key: search without one is throttled. Add `&filter=from_publication_date:2020-01-01,type:article` to narrow, `&sort=cited_by_count:desc` for the classics. The abstract comes as `abstract_inverted_index`: rebuild it by position. |
| Semantic Scholar | `-H "x-api-key: $S2_API_KEY" "https://api.semanticscholar.org/graph/v1/paper/search?query=<terms>&limit=25&fields=title,year,venue,externalIds,abstract,citationCount,openAccessPdf"` | Without the key, search is often refused (429); a single paper by id still answers. |
| Scopus (with `ELSEVIER_API_KEY`) | `-H "X-ELS-APIKey: $ELSEVIER_API_KEY" -H "Accept: application/json" "https://api.elsevier.com/content/search/scopus?query=TITLE-ABS-KEY(<terms>)&count=25"` | Curated, all fields. Field syntax: `AND PUBYEAR > 2019`, `AND DOCTYPE(ar)`, `AND SUBJAREA(COMP)`; URL-encode the query. Records in `search-results.entry` (`dc:title`, `prism:doi`, `eid`, `citedby-count`). Add `-H "X-ELS-Insttoken: $ELSEVIER_INST_TOKEN"` when it is set. |
| arXiv | `http://export.arxiv.org/api/query?search_query=all:<terms>&max_results=25` | Atom XML. Preprints: look for the published version before citing. |
| Crossref | `https://api.crossref.org/works?query.bibliographic=<terms>&rows=10&select=DOI,title,author,issued,container-title,type&mailto=$MAIL` | No key. Good fallback for discovery, weak ranking. |
| IACR ePrint | WebSearch `site:eprint.iacr.org <terms>`, then open the page | No search API. |
| OpenReview | `https://api2.openreview.net/notes/search?term=<terms>` | Machine-learning venues. |

Without `OPENALEX_API_KEY`: discover with Semantic Scholar, arXiv, Crossref
and WebSearch, and use OpenAlex only for the calls below that work without
a key.

## Follow the citations

Start from the 5 to 10 most relevant works you already verified.

- Cited by (forward): `https://api.openalex.org/works?filter=cites:<W-id>&per-page=200&sort=cited_by_count:desc`
  (works without a key; the `W` id comes from `https://api.openalex.org/works/doi:<doi>`).
- References (backward): the `referenced_works` list of that same record.
- With `S2_API_KEY`, the sentence in which each work cites it:
  `https://api.semanticscholar.org/graph/v1/paper/DOI:<doi>/citations?fields=contexts,intents,isInfluential,title,year,externalIds&limit=100`
  (and `/references` backward).
- With `ELSEVIER_API_KEY`, Scopus forward: search `query=REF(<id>)`, the
  number after `2-s2.0-` in the work's `eid` (`/content/abstract/doi/<doi>`
  gives it). Its total should match the record's `citedby-count`.
  (`REFEID` is refused to personal keys.)
- Fallback: `https://api.opencitations.net/index/v2/citations/doi:<doi>`
  (`/references/doi:<doi>` backward).

Stop when a round adds almost nothing that passes your inclusion criteria;
two rounds are usually enough.

## Resolve and check an entry

1. `https://api.crossref.org/works/<doi>?mailto=$MAIL`: title, authors,
   `container-title`, `issued`, `type`. Compare each with the entry. A
   reference with no DOI: `query.bibliographic=<the reference as written>`
   and accept the first hit only when title, first author and year all
   match.
2. Retractions and corrections: `updated-by` (and `update-to`) in that same
   Crossref record. A retracted work is not cited as support; report it.
3. Not in Crossref (arXiv, ePrint, standards, regulation): resolve at its
   own source, below.
4. BibTeX: `curl -LH "Accept: application/x-bibtex" https://doi.org/<doi>`,
   then fix it against the Crossref record: the repository's key
   convention, the entry type (`@inproceedings` for a conference paper),
   HTML entities such as `&amp;`, braces around capitals the title needs.
   Prefer the published version over its preprint.

## Read what it says

The abstract shows what a paper is about; a claim needs the passage.

- Open-access copy: `https://api.unpaywall.org/v2/<doi>?email=$MAIL`
  (`best_oa_location.url_for_pdf`), or `openAccessPdf` from Semantic
  Scholar, or the arXiv / ePrint version. Open it and read the part.
- With `S2_API_KEY`, find the passage for a claim across papers:
  `https://api.semanticscholar.org/graph/v1/snippet/search?query=<the claim>&limit=5`.
- An Elsevier work (DOI `10.1016/...`) with `ELSEVIER_API_KEY`: the full
  text through the university's subscription, with the same headers as
  Scopus and `Accept: text/plain`:
  `https://api.elsevier.com/content/article/doi/<doi>`. It answers only on
  the university's network (its VPN) or with `ELSEVIER_INST_TOKEN`; a 403
  means neither, so go on as below and say so in your `summary`. A body
  of a few hundred words is the abstract, not the full text. Read it to
  find the passage; quote only the sentence you need, and never save the
  text to a file or to the repository.
- No open copy: say "abstract only" beside what you report it supports,
  and support nothing the abstract does not state.

## Standards and regulation

| What | Where |
|---|---|
| EU regulation or directive | `curl -L -H "Accept: application/xhtml+xml" -H "Accept-Language: eng" http://publications.europa.eu/resource/celex/<CELEX>` (for example `32024R1781`). `eur-lex.europa.eu` refuses `curl`; open it with WebFetch if you need the page. |
| RFC | `https://www.rfc-editor.org/rfc/rfc<N>.json`; BibTeX at `https://datatracker.ietf.org/doc/rfc<N>/bibtex/`. Check `obsoleted_by`. |
| W3C | `https://api.w3.org/specifications/<shortname>`: cite the dated version and its status. |
| NIST | the publication's page on `csrc.nist.gov` or its DOI (`10.6028/...`); the DOI's BibTeX often lacks title and authors, write them from the page. |
| ISO / IEC | no open API: the catalogue page on `iso.org` gives number, edition, year and status. The text is paywalled: cite it only for what a source you opened says it contains. |

## What usually goes wrong

- A title that matches with other authors or another year: a different
  paper, or a preprint and its published version. Compare all the fields.
- A venue taken from a search result: read it from the Crossref record.
- DBLP refuses `curl` (a bot challenge): do not depend on it.
- A highly cited paper is not the right one because it is cited: read why
  the others cite it (`contexts`).
