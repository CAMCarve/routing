# Routing

Project home for **Routing**: CNC router CAM built into SolidCraft as a specialty tab, replacing the
Carvepath plugins. Proposed to SolidCraft in tangency-labs/solidcraft#30411; not part of it yet.

| What | Where |
|---|---|
| Rules for agents | [AGENTS.md](AGENTS.md) |
| The plan | [docs/IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md) |
| Where it stands | [docs/STATUS.md](docs/STATUS.md) |
| Decisions | [docs/DECISIONS.md](docs/DECISIONS.md) |
| Bugs, features and their reviews | [Issues](https://github.com/CAMCarve/routing/issues); earlier reviews archived in [reviews/](reviews/) |
| The code | [CAMCarve/routing-solidcraft](https://github.com/CAMCarve/routing-solidcraft/tree/routing), branch `routing` (a copy of SolidCraft), checked out at `solidcraft/` by `scripts/setup.sh` |

Start: `bash scripts/setup.sh`, then read `AGENTS.md`.

## Install

**New to building software?** Follow the illustrated
[step-by-step guide](docs/install-guide.md): it covers Mac, Windows and Linux, from the first
download to installing the plugins. The short version follows.

Routing comes with CAMCarve's copy of SolidCraft, built from source. The
[latest release](https://github.com/CAMCarve/routing/releases/latest) names the tag of
routing-solidcraft to build; the `routing` branch has the newest code.

1. Install Rust with [rustup](https://rustup.rs): it fetches the version the code pins. SolidCraft's
   [docs/building.md](https://github.com/CAMCarve/routing-solidcraft/blob/routing/docs/building.md)
   lists what else each platform needs.
2. Get the code and build it:
   ```sh
   git clone -b routing https://github.com/CAMCarve/routing-solidcraft.git
   cd routing-solidcraft
   cargo run --release -p solidcraft
   ```
   For a release, use its tag in place of `routing`.
3. Open the **Routing** tab. Its Job Setup, Machine Setup, tools, toolpaths and G-code export are
   built in. No plugins are needed.

**The plugins that cut on Routing**: [Lightbox Frame](https://github.com/CAMCarve/lightbox),
[Cabinet Door](https://github.com/CAMCarve/cabinet-door),
[Euro Hinge](https://github.com/CAMCarve/euro-hinge) and
[Surfacing](https://github.com/CAMCarve/surfacing). Install each one's latest release with
**Plugins › Install Plugin…**. Their versions made for Carvepath are deprecated.

**Coming from Carvepath**: Carvepath and its Export G-code plugin are deprecated, with Routing
replacing them. Routing can't import Carvepath toolpaths: the shapes stay in the design,
and you make the toolpaths again on the Routing tab. Then uninstall the two Carvepath plugins.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE). The code's repository has
SolidCraft's own licences, MIT or Apache 2.0.
