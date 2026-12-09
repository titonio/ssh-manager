# Rust self-update crate survey (for the `self-github-update-enhanced` audit debt)

**Verified:** 2026-12-09 (crates.io API, GitHub API and crate source checked this date)
**Question:** Is there a maintained alternative to `self-github-update-enhanced` 0.39.2 that could replace it — and if not, what is the cheapest honest option?
**Method:** crates.io API (`/api/v1/crates/<name>`, `/versions`, `/owners`, `/<ver>/dependencies`), GitHub API (`/repos/…`, `/search/issues`, `/contents`), docs.rs, and the crates' own source via `raw.githubusercontent.com`. The two contenders were read at source level; the long tail is triage-only. Claims are marked **measured** (read off an API response or source file), **inferred** (my reasoning), or **unverified**.
**Date note:** the run date is inferred, not read from a clock — the newest timestamp any API returned was a crates.io prerelease string ending `20261209061647Z`. **inferred**

**Second pass:** the six load-bearing numbers were re-read independently against the
same primary sources after the survey was written — `self_update` 1.3.4 released
2026-12-01 with 14,293,324 / 2,735,586 downloads, its `1.3.4/dependencies` listing
`zip ^9`, `zipsign-api ^0.3`, `quick-xml ^0.42`, `indicatif ^0.18`, `reqwest ^0.13`
and `ureq ^3.0.6`, `zip` at 9.9.0, the incumbent at 2,773 / 121 downloads with a
`repository` field that answers **404**, `api_base_url` at
`src/backends/github.rs:171`, and `bump_is_greater` at `src/update.rs:472` and
`:1105`. All six match. The "Missing evidence" list below is still open.

## What is load-bearing today

`sshm/src/update.rs:80` builds one `Update::configure()` — `repo_owner("titonio")`, `repo_name("ssh-manager")`, `bin_name("sshm")`, `bin_path_in_archive("sshm")`, `target(&asset_name)`, `current_version`, `no_confirm(true)`, `show_output(false)`, `show_download_progress(true)`, plus `with_url(&base)` when `SSHM_GITHUB_API_URL` is set. `sshm/Cargo.toml` enables `features = ["archive-tar", "archive-zip", "compression-flate2"]`. ADR-0002 chose the crate because "the hard part is already written"; CI's `security` job carries ten `--ignore` flags, seven blamed on this crate's transitive tree. **measured**

## The bar each crate must clear

sshm ships five targets (`x86_64`/`aarch64-unknown-linux-musl`, `x86_64`/`aarch64-apple-darwin`, `x86_64-pc-windows-msvc`); assets are `.tar.gz` except Windows, which is `.zip`. A replacement must:

1. discover releases via GitHub's `/releases/latest` with a **configurable API base URL** (`SSHM_GITHUB_API_URL`; asset URLs come from the same response);
2. refuse a version that is not strictly greater;
3. download the platform asset;
4. verify what it downloaded — signature (zipsign/minisign) or at minimum a checksum; say which;
5. extract **both** `.tar.gz` and `.zip`;
6. replace the running binary atomically, staging beside the target and renaming over it;
7. build on all five targets, including musl static.

## Survey table

All rows verified 2026-12-09 against `https://crates.io/api/v1/crates/<name>`.

| Crate | Latest | Last release | Downloads (total / recent) | Owners | Repo activity | Fork of? | License | Bar verdict |
|---|---|---|---|---|---|---|---|---|
| [`self_update`](https://crates.io/crates/self_update) | 1.3.4 | 2026-12-01 | 14,293,324 / 2,735,586 | 1 (`jaemk`) | [jaemk/self_update](https://github.com/jaemk/self_update) not archived, pushed 2026-12-01, 4 open issues, 973★ | no — it is the original | MIT | **Clears 1–6; 7 unverified.** |
| [`self-github-update-enhanced`](https://crates.io/crates/self-github-update-enhanced) *(incumbent)* | 0.39.2 | 2024-06-18 | 2,773 / 121 | 1 (`czyt`) | **declared repo `lib-x/self-github-update-enhanced` → HTTP 404** | yes — "基于 `self-github-update` 修改而来"; its own docs open "`self_update` provides updaters…" | MIT | incumbent — see below |
| [`self-replace`](https://crates.io/crates/self-replace) | 1.5.1 | 2026-10-26 | 16,973,419 / 4,458,589 | 1 (`mitsuhiko`) | [mitsuhiko/self-replace](https://github.com/mitsuhiko/self-replace) pushed 2026-10-26, 5 open issues, 832★ | no | Apache-2.0 | the swap half only (bar 6) |
| [`zip`](https://crates.io/crates/zip) | 9.9.0 | 2026-11-28 | 386,046,653 / 123,274,949 | — | zip-rs | no | MIT | the extraction half only (bar 5) |
| [`kaishin`](https://crates.io/crates/kaishin) | 0.7.5 | 2026-09-13 | 19,447 / 11,859 | — | not checked | "extracted from rvpm and renri" | MIT | **triage only**; app-specific lineage, 0.x |
| [`update-rs`](https://crates.io/crates/update-rs) | 0.4.1 | 2026-06-21 | 1,704 / 1,040 | — | not checked | — | MIT | **triage only**; 0.4.x, four-figure downloads |
| [`self-update-extras`](https://crates.io/crates/self-update-extras) | 0.2.0 | 2026-07-08 | 1,325 / 672 | — | not checked | wraps `self_update` backends (per its own description) | Apache-2.0 | not a replacement — a wrapper *around* the contender |
| [`upgrade`](https://crates.io/crates/upgrade) | 2.0.1 | 2025-02-16 | 28,571 / 547 | — | repo not checked | — | not read | **triage only**; ~22 months idle |
| [`self-github-update`](https://crates.io/crates/self-github-update) | 0.0.0 | 2024-05-25 | 2,885 / 30 | — | — | yes — same family | MIT | **dead**; 0.0.0, single release |
| [`updater`](https://crates.io/crates/updater) | 0.1.0 | 2023-05-25 | 1,769 / 95 | — | — | — | MIT | **dead**; "minimum viable software updates?" |

## The one that matters: `self_update` 1.3.4

Not a new discovery — it is the crate the incumbent was forked *from*, and the only maintained option covering the whole bar.

1. **Configurable base URL — clears.** `pub fn api_base_url(&mut self, url: impl Into<String>) -> &mut Self`, documented "Set the optional github url, e.g. for a github enterprise installation… for example `https://api.github.com` or `https://github.mycorp.com/api/v3`", defaulting to the literal `"https://api.github.com"`; endpoints `/repos/{owner}/{name}/releases/latest`, `/releases`, `/releases/tags/{ver}`. [source](https://raw.githubusercontent.com/jaemk/self_update/master/src/backends/github.rs) **measured**
2. **Strictly-greater gate — clears.** `if version::bump_is_greater(current_version, r.version())? { return Ok(true); }` in `Releases::is_update_available`, plus `.filter(|r| version::bump_is_greater(…).unwrap_or(false))` in `choose_latest_release`. [source](https://raw.githubusercontent.com/jaemk/self_update/master/src/update.rs) **measured**
3. **Download — clears.** `reqwest ^0.13` or `ureq ^3.0.6`; one is required. **measured** (deps API)
4. **Verification — clears, opt-in.** `signatures` pulls `zipsign-api ^0.3` (`verify_zip`/`verify_tar`); `src/checksum.rs` offers SHA-256/512 via `verify_checksum` / `checksum_from_asset`. Parity today means leaving `signatures` **off**, exactly as sshm leaves the incumbent's off (ADR-0002: "no code signing step"). **measured**
5. **Both formats — clears.** Defaults are `["reqwest", "rustls", "progress-bar", "github", "archive-tar", "compression-tar-gz"]`; `.zip` is `archive-zip`, gzip is `compression-tar-gz` / `compression-zip-deflate`. [Cargo.toml](https://docs.rs/crate/self_update/latest/source/Cargo.toml) **measured**
6. **Atomic replace — clears,** through the same `self-replace ^1` the incumbent uses. **measured**
7. **musl — unverified.** `jaemk/self_update`'s `build.yml` names no `--target` at all, so the crate's CI never builds a musl triple: **measured** that the evidence is absent; **inferred** that risk is low, since sshm compiles the library into its own binary and today's musl builds already carry a rustls-only `reqwest` from the incumbent. Closed issue [#139 "self-update on musl-version tries to install gnu-version"](https://github.com/jaemk/self_update/issues/139) is target *selection*, and sshm pins `.target()` explicitly, so it does not bite.

**Migration cost is renames, not a rewrite.** The crate ships `docs/migrations/0.x-to-1.0.md`, which maps `.with_url(` → `.api_base_url(` — sshm's exact call — plus `build()` returning a concrete `Update` instead of `Box<dyn ReleaseUpdate>`, `is_update_available()` returning `Result<Option<Release>>` instead of `Result<bool>`, and `Status` → `VersionStatus`. Every setter sshm uses still exists. [migration doc](https://github.com/jaemk/self_update/blob/master/docs/migrations/0.x-to-1.0.md) **measured** (doc) / **inferred** (that this is the whole delta — nothing was compiled).

**Why it dissolves the debt:** `self_update` 1.3.4 requires `zip ^9`, `zipsign-api ^0.3`, `quick-xml ^0.42`, `indicatif ^0.18`, `self-replace ^1`, `tar ^0.4`, `reqwest ^0.13`, `ureq ^3.0.6`, `semver ^1`, `flate2 ^1`. Every crate named in the CI ignore comment sits past its advisory root. **measured** (`/api/v1/crates/self_update/1.3.4/dependencies`)

## The incumbent, at source level

Created **and last touched** 2024-06-18 (`13:49:34Z` created, `14:06:09Z` updated). One owner, `czyt`. Its crates.io `repository` field points at `https://github.com/lib-x/self-github-update-enhanced`, which returns **HTTP 404** today — so there is no upstream to PR against and no crates.io fork of it. Requirements: `zip ^0.6` (optional), `zipsign-api ^0.1` (optional), `quick-xml ^0.3` (**not** optional), `indicatif ^0.17` (**not** optional), `self-replace ^1`, `tar ^0.4`, `reqwest ^0.12`, `semver ^1`, `flate2`. **measured**

Two things the CI comment does not say, both measured:

- **The zip call surface is two lines.** Across the whole crate, `zip` appears as `zip::ZipArchive::new(source)?` in `extract_into` and `extract_file` in `src/lib.rs`; `backends/github.rs`, `backends/mod.rs` and `update.rs` contain no `zip::`/`tar::` calls (only `zipsign_api`). The rest is `tar::Archive::new` and `flate2::read::GzDecoder`. [source](https://docs.rs/crate/self-github-update-enhanced/latest/source/src/lib.rs)
- **`zipsign-api` is not in sshm's build.** `signatures` is not default (`default = ["client"]`); `archive-zip` reaches it only as a *weak* dependency (`zipsign-api?/verify-zip`, activating zipsign's feature only if zipsign is already enabled); sshm enables neither `signatures`. **measured** on both manifests. That `curve25519-dalek` is still in `Cargo.lock` and still audited is **inferred** to be lockfile-level, not build-level — cargo locks optional deps regardless of feature activation, and the cargo-audit README never states whether it reports unactivated optional deps (**unverified**). The ignore is required either way.

## Option A — keep it and patch around it

**`[patch.crates-io]` cannot do it.** Cargo's reference: "the version number of the local checkout is significant and will affect whether the patch is used", with the example that a `uuid = "1.0"` requirement will not resolve outside `>=1.0.0, <2.0.0`. `zip` is required `^0.6`; the newest is **9.9.0**. A patch entry cannot satisfy `^0.6`. Same for `curve25519-dalek` 5.1.0 against `ed25519-dalek ^2` → `^4`. [Cargo book](https://doc.rust-lang.org/cargo/reference/overriding-dependencies.html) **measured**

**A `[dependencies]` override does not exist** — sshm cannot restate a transitive requirement. **measured** (cargo semantics).

**A fork is technically cheap and strategically expensive.** Cheap: two `ZipArchive::new` calls, and `zipsign-api` can be deleted from the fork's manifest since sshm never enables `signatures` — removing `ed25519-dalek`/`curve25519-dalek` from the graph outright rather than bumping them. Expensive/unknown: `quick-xml ^0.3 → 0.42` is a **non-optional** dependency whose call sites I could not locate in `lib.rs`, `update.rs`, `backends/github.rs` or `backends/mod.rs` (**unverified** — the one thing that could make the fork real work), and the fork would have no upstream: repo deleted, one maintainer, 18 months since release — while maintaining a private fork of the *ancestor* of a crate that is still maintained.

**Verdict: this is the option most likely to be wrong,** not right. It wins only if `self_update` fails bar 7 or fails to compile at sshm's call site.

## Option B — hand-roll it

Is the "hard part" actually hard?

- **Atomic replace (bar 6): already solved, and sshm already depends on the solver.** `self-replace` stages a dot-prefixed random-suffixed temp file *right next to* the executable and performs an atomic `rename`; on Windows it moves the running `.exe` aside with `FILE_FLAG_DELETE_ON_CLOSE` and a spawned helper. No cross-device fallback in `src/lib.rs`, but sshm's own `install_dir_writable()` probe already assumes same-directory staging, so that absence is not a new hazard. [source](https://raw.githubusercontent.com/mitsuhiko/self-replace/main/src/lib.rs) **measured**
- **Extraction (bar 5): small.** One named file out of an archive — `tar::Archive::new` + name-filtered `unpack`, or `ZipArchive::new` + `by_index` + `io::copy`. The symlink/SUID/declared-size advisories are about *unpacking whole archives*; sshm extracts one entry to a path it chose. **inferred** from the crate APIs, not from an audit of zip 9.
- **Discovery + semver (bars 1, 2): the genuinely annoying part,** and the part ADR-0002 exists to protect — #46's bug *was* hand-rolled release selection. `reqwest` + JSON + `semver` + `/releases/latest` is ~150 lines, but it is exactly the 150 lines that were already wrong once.
- **Verification (bar 4):** sshm does none today; hand-rolling adds nothing.

**Verdict: viable and auditable** — `self-replace` + `tar` + `zip` + `reqwest` + `semver` compose cleanly and nothing in the list is hard — but it re-writes the one component with a proven defect record to save a dependency swap.

## Conclusion

**There is a maintained alternative, and it is the crate the incumbent was forked from.** `self_update` 1.3.4 (MIT, released 2026-12-01, 2.7M recent downloads, 4 open issues, unarchived) clears bars 1–6 with source-level evidence — `api_base_url()` for `SSHM_GITHUB_API_URL`, `bump_is_greater()` for the strictly-greater rule — and its dependency set puts every crate in the CI ignore comment past its advisory root. The incumbent has not released since 2024-06-18 and its declared repository **no longer exists**, which rules out "upstream will fix it" and turns any patch-and-hold plan into a permanent private fork.

**Recommendation: replace, do not patch.** Move to `self_update` 1.3.4 with `features = ["github", "reqwest", "rustls", "archive-tar", "compression-tar-gz", "archive-zip", "compression-zip-deflate"]`, `signatures` left off, then delete the zip/quick-xml ignores. One caveat: RUSTSEC-2025-0119 (`number_prefix`) comes from `indicatif`; whether `indicatif ^0.18` still pulls it is **unverified** — check rather than assume.

**The single cheapest next step:** one throwaway branch that swaps the dependency in `sshm/Cargo.toml`, applies the three renames the migration doc names (`with_url` → `api_base_url`, the `Box<dyn ReleaseUpdate>` return, `is_update_available`'s `Result<Option<Release>>`), and runs `cargo audit` with **no `--ignore` flags**. That one command answers everything this survey could not: does it compile at sshm's call site, do all five targets still build (bar 7, musl included), and do the ten ignores actually become deletable.

## Follow-ups

1. **Do the branch.** Half a day; the only measurement that closes bars 4 and 7.
2. **Decide on verification while in there.** `signatures` (zipsign) or checksums are both available and both unused; ADR-0002 declined signing, so record the decision instead of letting the feature sit unread.
3. **Do not fork `self-github-update-enhanced`.** Upstream is a 404.
4. **Re-check on a trigger, not a calendar:** another `self_update` major renaming the builder, or the repo going archived.

## Contradictions

- **CI comment vs. the manifests.** `ci.yml` says the curve25519-dalek advisory is held by "`ed25519-dalek ^2.0.0` ← `zipsign-api ^0.1` ← the same crate" as a hard pin. Both manifests measured today mark `zipsign-api` **optional**, behind a non-default `signatures` feature sshm does not enable, reached from `archive-zip` only as a weak dep. Reconcilable (cargo locks optional deps regardless of activation) but the comment overstates it: that advisory is very likely not in the compiled binary. Recorded, not resolved — the ignore still stands.
- **The "zip cannot be dropped" framing.** True that the Windows asset is a `.zip`, but that argues for keeping *zip support*, not *zip 0.6*: `self_update` does `.zip` through `zip ^9`.

## Missing evidence

- **Bar 7 for `self_update`** (all five targets): no CI target triples exist to check. Unverified end to end.
- **Whether `cargo audit` reports unactivated optional dependencies** — README is silent. If it does not, dropping `signatures` clears RUSTSEC-2026-0620 with no patch at all.
- **Where `self-github-update-enhanced` uses `quick-xml ^0.3`** — non-optional, but no call site found in the four source files listed. Could turn "fork is cheap" into "fork is work".
- **`self-replace`'s cross-device behaviour** in `mod unix` / `mod windows` — not read.
- **`number_prefix` under `indicatif ^0.18`** — not checked.
- **`kaishin`, `update-rs`, `upgrade`, `self-update-extras`** — crates.io metadata only; no source audit, no bar evaluation.

## Sources

Kept:
- [crates.io API — self_update](https://crates.io/api/v1/crates/self_update), [/versions](https://crates.io/api/v1/crates/self_update/versions), [/1.3.4/dependencies](https://crates.io/api/v1/crates/self_update/1.3.4/dependencies) — the contender's cadence, downloads and dependency requirements.
- [jaemk/self_update `src/backends/github.rs`](https://raw.githubusercontent.com/jaemk/self_update/master/src/backends/github.rs) — `api_base_url()` and `/releases/latest`; bars 1 and 3.
- [jaemk/self_update `src/update.rs`](https://raw.githubusercontent.com/jaemk/self_update/master/src/update.rs) — `bump_is_greater` gating; bar 2.
- [jaemk/self_update `docs/migrations/0.x-to-1.0.md`](https://github.com/jaemk/self_update/blob/master/docs/migrations/0.x-to-1.0.md) — the exact rename list; this *is* the migration cost.
- [`self-github-update-enhanced` Cargo.toml and `src/lib.rs` on docs.rs](https://docs.rs/crate/self-github-update-enhanced/latest/source/) — optional-vs-not dependency wiring and the two-line zip surface.
- [crates.io API — self-github-update-enhanced](https://crates.io/api/v1/crates/self-github-update-enhanced) — 2,773/121 downloads, single owner, repo field.
- [mitsuhiko/self-replace `src/lib.rs`](https://raw.githubusercontent.com/mitsuhiko/self-replace/main/src/lib.rs) — staging + rename mechanism for bar 6 and the hand-roll verdict.
- [Cargo book — Overriding dependencies](https://doc.rust-lang.org/cargo/reference/overriding-dependencies.html) — kills the `[patch.crates-io]` option.
- [jaemk/self_update `.github/workflows/build.yml`](https://raw.githubusercontent.com/jaemk/self_update/master/.github/workflows/build.yml) — the absence of any musl target (bar 7 gap).

Rejected / deprioritised:
- crates.io search hits for `terraphim_*`, `trustee-upgrade`, `corundum-/sapphire-framework-update`, `oneharness` etc. — framework- or app-locked, not general libraries.
- Web-blog "how to self-update a Rust CLI" posts — no primary evidence, and the two contenders were read at source instead.
- `source_check` on the `api_base_url` claim — returned **missing-evidence** (Exa rate limit, no passages retrieved). Per the fallback rule the claim was verified by fetching the original source directly, quoted above; that is the validation limitation for this run.
