# Soaig benchmark, instructions for coding agents

The scripts that measure [Soaig](https://github.com/soaig-org/soaig-core), and that compare it with other gateways. They only use the image of the gateway, published or built from soaig-core, never its code.

## Structure

| Path | Role |
| --- | --- |
| `run.sh`, `compare.sh`, `tls.sh`, `waf.sh` | One script for each measure |
| `common.sh` | What they share. Names the versions of Soaig and Kong |
| `gateways/` | The same configuration for each gateway |
| `load/` | Load generator: its image, and its requests |
| `upstream.conf` | API behind the gateways |
| `test.sh` | Checks that the scripts work, on rounds of one second |
| `tools/` | Checks of the names of branches and commits |

## Commands

```bash
./test.sh                 # needs Docker only, and 4 CPUs
./test.sh tls             # or run, compare, waf
shellcheck -x ./*.sh gateways/*.sh tools/*.sh
luacheck load
```

## Rules of this repository

- What says whether a change of soaig-core is good stays there: unit, integration, endurance and chaos tests. What measures Soaig from the outside is here.
- Every gateway does the same work, with its default settings elsewhere. A setting that favors one of them says why in a comment.
- The other gateways are set up from their own documentation, in their open source version, with an image pinned by digest.
- A change of the load, of the upstream or of a configuration makes the next results impossible to compare with the previous ones. Say it in the pull request.
- soaig-docs reads the lines `MEASURE {json}`, with `tools/abaques.py`. Their fields change in both repositories together.
- No result is written here. soaig.org publishes them, with their machine and their date, and never those of a hosted runner.

## Rules of every Soaig repository

- **Commits** follow [Conventional Commits](https://www.conventionalcommits.org/): `type: subject` or `type(scope): subject`, 72 characters at most. Types: feat, fix, docs, test, refactor, perf, build, ci, chore. One subject for each commit.
- **Branches**: `main` only changes through a pull request whose checks pass. Never force push to it.
- **One issue for each branch**: open an issue in the repository first, or take an open one, then name the branch `type/issue-description`, with the types of the commits, in lowercase: `feat/123-short-description`. A name given by a tool, such as `claude/…`, is not one: create the right branch before the first push. The pull request says `Closes #123`. A change in several repositories has an issue and a branch in each.
- **Hooks**: run `lefthook install` once. Do not bypass them with `--no-verify`.
- **Clean code**: small functions with one purpose, names that explain, no dead code. A comment says why, not what.
- **Tests** come with the code, and a bug fix comes with a test that fails without it.
- **Original work**: never start from the code, the schemas or the documentation of a competing product. Start from the need, from a standard or from the documentation of the tools that we use. A table or an algorithm that comes from a standard names it in a comment.
- **Minimalism**: prefer less code, and add a dependency only when there is no reasonable way without it.
- **Security**: never commit a secret, not even for tests. Certificates and development tokens are generated on the machine, and [gitleaks](https://github.com/gitleaks/gitleaks) checks every commit. GitHub Actions are pinned by commit SHA, with the smallest permissions.
- **Documentation** is in simple English, changes with the code, and never announces what does not exist or a number that was not measured.
- **License**: Apache 2.0. Do not add code under an incompatible one.
