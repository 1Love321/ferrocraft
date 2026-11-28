# Ferrocraft

Ferrocraft is a Minecraft 1.8.9 client written in Rust. It joins vanilla 1.8.9 servers (protocol 47) in offline mode and in online mode.
It draws the world with wgpu and runs original Forge 1.8.9 mods through a Java 8 mod host.
Each part of the game is ported method by method from the vanilla client and tested against the real 1.8.9 client classes.
The goal is vanilla behavior on PvP servers.
Ferrocraft is in development. It is not affiliated with Mojang or Microsoft, and it needs your own copy of the vanilla 1.8.9 client jar.

![Ferrocraft 1.8.9 client in a local offline server: terrain, water, hotbar and held item](docs/media/screenshot.png)

## Requirements

- To install a release: a Microsoft account that owns Minecraft: Java Edition. See [docs/install.md](docs/install.md).
- To build from source (verified on Linux x86_64):
  - Rust 1.100.0. The file `rust-toolchain.toml` selects it when you use [rustup](https://rustup.rs).
  - A C compiler and `pkg-config`, the ALSA development files (`libasound2-dev`), and Vulkan (a GPU driver, or `mesa-vulkan-drivers` for software drawing).
  - Java 8 or newer (`java` and `javac`) for the local test server and the tests. Java 17 is tested.
  - `curl`. The run script downloads the vanilla 1.8.9 client jar from Mojang.

## Install, build and run

Install a release (no Rust toolchain needed). Close OneClient first.

    curl -fsSL https://github.com/i098/ferrocraft/releases/latest/download/install.sh | sh

On Windows, use PowerShell:

    irm https://github.com/i098/ferrocraft/releases/latest/download/install.ps1 | iex

Uninstall with `~/.ferrocraft/ferrocraft-launcher uninstall`.
For the steps that follow the installer, launcher setups, uninstall details and the mod folders, read [docs/install.md](docs/install.md).
Put Forge 1.8.9 mods in `mods/` or `mods/1.8.9/` under the installation's game directory. Press F8 in the game to reload them.

Build from source and join a local offline server. Run the commands from the root of the repository, in two terminals. A clean build takes about 2 minutes on a fast machine.

    cargo build --release -p ferrocraft-engine
    harness/testserver/run.sh

The server prints a log line that contains `Done (` when it is ready. The first start also prints some `FileNotFoundException` stack traces for missing JSON files. They are normal. In the second terminal, run:

    harness/client/run.sh --width 1280 --height 720

The script downloads the client jar to `$TMPDIR/ferrocraft-game` (checks its SHA-1) and starts the engine on `127.0.0.1:25565`.
The server console prints a log line that contains `Player joined the game` when the client joins. The client prints only `no sound: assets index or output device not found`, which is normal without the launcher assets. Set `FC_PORT` in both terminals to use a port other than 25565. For a machine with no desktop, the other options and the tests, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Status and parity

The target is Minecraft 1.8.9 only. Minecraft 1.7.10 is not supported and is not scheduled (scope decision of 2026-11-07).
Every row compares Ferrocraft with the vanilla 1.8.9 client. A row is `Works` (with a source), `Partial` (with the open issues), or `Not yet`.
The issue counts were read on 2026-11-28.

| Area | Status | Source |
| --- | --- | --- |
| Network protocol 1.8.9 (version 47): handshake, login, play, compression, encryption | Works | [`crates/protocol/tests/roundtrip.rs`](crates/protocol/tests/roundtrip.rs), CI job `check` |
| Join a server in offline mode | Works | [`crates/net-client/tests/server.rs`](crates/net-client/tests/server.rs), run against [`harness/testserver`](harness/testserver/README.md) |
| Join a server in online mode (Mojang session, encryption) | Works | `online_mode_login_joins_the_local_server`, see [`harness/testserver/README.md`](harness/testserver/README.md) |
| Player movement and physics | Works | Differential tests against the real 1.8.9 client classes ([`crates/world/README.md`](crates/world/README.md)), CI job `check` |
| Break and place blocks | Works | [`crates/engine/tests/place_server.rs`](crates/engine/tests/place_server.rs) and the break-speed tests in `crates/world` |
| Blocks, block models and terrain | Partial: 12 open issues: [#900](https://github.com/i098/ferrocraft/issues/900), [#872](https://github.com/i098/ferrocraft/issues/872), [#859](https://github.com/i098/ferrocraft/issues/859), [#849](https://github.com/i098/ferrocraft/issues/849), [#846](https://github.com/i098/ferrocraft/issues/846), [#636](https://github.com/i098/ferrocraft/issues/636), [#577](https://github.com/i098/ferrocraft/issues/577), [#574](https://github.com/i098/ferrocraft/issues/574), [#569](https://github.com/i098/ferrocraft/issues/569), [#560](https://github.com/i098/ferrocraft/issues/560), [#559](https://github.com/i098/ferrocraft/issues/559), [#547](https://github.com/i098/ferrocraft/issues/547) | [`crates/render/README.md`](crates/render/README.md) |
| Sky, clouds, light and fog | Partial: 10 open issues: [#913](https://github.com/i098/ferrocraft/issues/913), [#908](https://github.com/i098/ferrocraft/issues/908), [#897](https://github.com/i098/ferrocraft/issues/897), [#865](https://github.com/i098/ferrocraft/issues/865), [#863](https://github.com/i098/ferrocraft/issues/863), [#862](https://github.com/i098/ferrocraft/issues/862), [#844](https://github.com/i098/ferrocraft/issues/844), [#778](https://github.com/i098/ferrocraft/issues/778), [#687](https://github.com/i098/ferrocraft/issues/687), [#638](https://github.com/i098/ferrocraft/issues/638) | [`crates/render/README.md`](crates/render/README.md) |
| Mobs, dropped items and item frames | Partial: 14 open issues: [#919](https://github.com/i098/ferrocraft/issues/919), [#870](https://github.com/i098/ferrocraft/issues/870), [#818](https://github.com/i098/ferrocraft/issues/818), [#766](https://github.com/i098/ferrocraft/issues/766), [#761](https://github.com/i098/ferrocraft/issues/761), [#701](https://github.com/i098/ferrocraft/issues/701), [#619](https://github.com/i098/ferrocraft/issues/619), [#615](https://github.com/i098/ferrocraft/issues/615), [#613](https://github.com/i098/ferrocraft/issues/613), [#612](https://github.com/i098/ferrocraft/issues/612), [#595](https://github.com/i098/ferrocraft/issues/595), [#590](https://github.com/i098/ferrocraft/issues/590), [#538](https://github.com/i098/ferrocraft/issues/538), [#620](https://github.com/i098/ferrocraft/issues/620) | [`crates/render/README.md`](crates/render/README.md) |
| Held items and first-person view | Partial: 7 open issues: [#899](https://github.com/i098/ferrocraft/issues/899), [#858](https://github.com/i098/ferrocraft/issues/858), [#842](https://github.com/i098/ferrocraft/issues/842), [#754](https://github.com/i098/ferrocraft/issues/754), [#600](https://github.com/i098/ferrocraft/issues/600), [#599](https://github.com/i098/ferrocraft/issues/599), [#866](https://github.com/i098/ferrocraft/issues/866) | [`crates/render/README.md`](crates/render/README.md) |
| Player skins and capes | Partial: 3 open issues: [#867](https://github.com/i098/ferrocraft/issues/867), [#598](https://github.com/i098/ferrocraft/issues/598), [#621](https://github.com/i098/ferrocraft/issues/621) | [`crates/engine/README.md`](crates/engine/README.md) |
| Particles | Partial: 14 open issues: [#855](https://github.com/i098/ferrocraft/issues/855), [#854](https://github.com/i098/ferrocraft/issues/854), [#853](https://github.com/i098/ferrocraft/issues/853), [#852](https://github.com/i098/ferrocraft/issues/852), [#851](https://github.com/i098/ferrocraft/issues/851), [#843](https://github.com/i098/ferrocraft/issues/843), [#838](https://github.com/i098/ferrocraft/issues/838), [#699](https://github.com/i098/ferrocraft/issues/699), [#697](https://github.com/i098/ferrocraft/issues/697), [#583](https://github.com/i098/ferrocraft/issues/583), [#582](https://github.com/i098/ferrocraft/issues/582), [#580](https://github.com/i098/ferrocraft/issues/580), [#579](https://github.com/i098/ferrocraft/issues/579), [#575](https://github.com/i098/ferrocraft/issues/575) | [`crates/render/README.md`](crates/render/README.md) |
| HUD and F3 screen | Partial: 8 open issues: [#905](https://github.com/i098/ferrocraft/issues/905), [#856](https://github.com/i098/ferrocraft/issues/856), [#690](https://github.com/i098/ferrocraft/issues/690), [#645](https://github.com/i098/ferrocraft/issues/645), [#626](https://github.com/i098/ferrocraft/issues/626), [#629](https://github.com/i098/ferrocraft/issues/629), [#627](https://github.com/i098/ferrocraft/issues/627), [#611](https://github.com/i098/ferrocraft/issues/611) | [`crates/gui/README.md`](crates/gui/README.md) |
| Inventory and other screens | Partial: 6 open issues: [#793](https://github.com/i098/ferrocraft/issues/793), [#662](https://github.com/i098/ferrocraft/issues/662), [#661](https://github.com/i098/ferrocraft/issues/661), [#610](https://github.com/i098/ferrocraft/issues/610), [#602](https://github.com/i098/ferrocraft/issues/602), [#716](https://github.com/i098/ferrocraft/issues/716) | [`crates/gui/README.md`](crates/gui/README.md) |
| Keyboard, mouse and window | Partial: 3 open issues: [#888](https://github.com/i098/ferrocraft/issues/888), [#658](https://github.com/i098/ferrocraft/issues/658), [#543](https://github.com/i098/ferrocraft/issues/543) | [`crates/input-audio/README.md`](crates/input-audio/README.md) |
| Sound | Partial: 1 open issues: [#728](https://github.com/i098/ferrocraft/issues/728) | [`crates/input-audio/README.md`](crates/input-audio/README.md) |
| Forge mod host | Partial: 2 open issues: [#871](https://github.com/i098/ferrocraft/issues/871), [#917](https://github.com/i098/ferrocraft/issues/917) | [Mod host](docs/mod-host.md) |
| Installer | Partial: 2 open issues: [#830](https://github.com/i098/ferrocraft/issues/830), [#831](https://github.com/i098/ferrocraft/issues/831) | [`crates/launcher/README.md`](crates/launcher/README.md) |
| Minecraft 1.7.10 client, protocol and mods | Not yet: not supported and not scheduled | Scope decision of 2026-11-07 |

## Roadmap

Open epics:

- [#540](https://github.com/i098/ferrocraft/issues/540): full vanilla-parity play test in the windowed client.
- [#545](https://github.com/i098/ferrocraft/issues/545): placement audit of every particle effect and every made or ported texture against vanilla.

Next steps:

- Fix the open parity issues in the table above, one issue for each change. A maintainer closes an issue only after a test in the live client against vanilla 1.8.9.
- Make the installer work for a new user with no launcher: [#830](https://github.com/i098/ferrocraft/issues/830) and [#831](https://github.com/i098/ferrocraft/issues/831).
- Keep Forge HUD mods in step with the game state: [#871](https://github.com/i098/ferrocraft/issues/871).
- Remove the slow-CI failure in the mod host tests: [#917](https://github.com/i098/ferrocraft/issues/917).

All open issues: [github.com/i098/ferrocraft/issues](https://github.com/i098/ferrocraft/issues).

## Documentation

- [Install](docs/install.md)
- [Architecture](docs/architecture.md)
- [Workspace layout](docs/layout.md)
- [Mod host](docs/mod-host.md)
- [Third-party credits and notices](THIRD_PARTY.md)

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before you open an issue or a pull request.

## Credits

Thanks to [Polyfrost](https://polyfrost.org/projects/oneclient/) and the OneLauncher contributors for OneClient.
Thanks to the [Ornithe](https://ornithemc.net/) and [Fabric](https://fabricmc.net/) contributors for the mod platform.

## License

Ferrocraft is licensed under the [MIT License](LICENSE). Minecraft is a trademark of Mojang AB. The vanilla client jar is not part of this repository.
