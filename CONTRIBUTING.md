# Contributing to Ferrocraft

Ferrocraft targets Minecraft 1.8.9 only. Read [README.md](README.md) first.

## Build on Linux

You need:

- Rust 1.100.0. Install [rustup](https://rustup.rs); `rust-toolchain.toml` picks the version and the `rustfmt` and `clippy` components.
- A C compiler and `pkg-config`.
- `libasound2-dev` (ALSA) and Vulkan: a GPU driver, or `mesa-vulkan-drivers` and `libvulkan1` for software drawing. On Debian or Ubuntu: `sudo apt-get install build-essential pkg-config libasound2-dev libvulkan1 mesa-vulkan-drivers`.
- Java 8 or newer (`java` and `javac`) for the local server and for the tests. Set `JAVA_HOME` or put them on `PATH`.
- `curl`.

Build the engine:

    cargo build --release -p ferrocraft-engine

The binary is `target/release/ferrocraft-engine`. Set `CARGO_TARGET_DIR` to build in another folder.
The build needs no Minecraft files.

## Minecraft files

Ferrocraft ships no Mojang files. It reads textures, the font and the language files from the vanilla 1.8.9 client jar.

| File | Who needs it | How you get it |
| --- | --- | --- |
| Client jar `1.8.9.jar` | The run | `harness/client/run.sh` downloads it from Mojang to `$FC_GAME_DIR/versions/1.8.9/1.8.9.jar` (default `$TMPDIR/ferrocraft-game`) and checks its SHA-1 |
| Server jar `server.jar` | The local server | `harness/testserver/run.sh` downloads it from Mojang and checks its SHA-1 |
| Client jar, libraries, mappings | `cargo test` (the oracle) | The first test run downloads them from the Mojang manifest and caches them in `target/oracle` (override with `FERROCRAFT_ORACLE_DIR`) |

Without the client jar the engine runs, but it logs a warning and draws without the font and the textures.
Sounds need the asset files of the official launcher (`assets/indexes` and `assets/objects`). Pass their folder with `--assetsDir`. The client runs without sound if they are missing.
No Mojang or Microsoft login is needed for any of these steps.

## Run the client against a local server

Use a local offline server only (`127.0.0.1`, `online-mode=false`). Never point a test client at a public server.

1. Start the server in the first terminal: `harness/testserver/run.sh`. It makes a flat world in `$TMPDIR/ferrocraft-testserver`, listens on `127.0.0.1:25565`, and prints `Done` when it is ready. Set `FC_PORT` to use another port and `FC_JAVA` when `java` is not on `PATH`.
2. Start the client in the second terminal: `harness/client/run.sh --width 1280 --height 720`. It needs a display (a desktop, or `Xvfb`). Set `FC_USERNAME` to change the player name, and `FC_PORT` if you changed the server port.
3. Use the server console in the first terminal to change the game, for example `gamemode 1 Player` or `give Player minecraft:diamond_sword`.
4. Stop the client by closing its window, and the server with `stop`.

The engine accepts these launch arguments: `--username`, `--assetsDir`, `--gameDir`, `--version`, `--server`, `--port`, `--width`, `--height` and `--fullscreen`. See [crates/engine/README.md](crates/engine/README.md).

## Run the tests

Enable the pre-push hook once per clone: `git config core.hooksPath .githooks`. It runs `cargo fmt` and `cargo clippy` on the crates that your pushed commits change.
It refuses to run unless you push the clean checked-out HEAD (untracked files count as unclean).

Each ported method is tested against the real 1.8.9 client. The test runs the real client classes headless (the oracle) and compares each tick with the Rust port, bit for bit.

    cargo fmt --all --check
    cargo clippy --workspace --all-targets -- -D warnings
    cargo test -p <crate>

`cargo test --workspace` runs everything that CI runs. The render tests need a Vulkan driver.
Tests that need a local server are marked `#[ignore]`. Run them with `-- --ignored` after you start `harness/testserver/run.sh` (see [harness/testserver/README.md](harness/testserver/README.md)).

## File an issue

Use the issue forms on GitHub:

- **Bug report** for a crash, a hang or a fault that is not a difference from vanilla.
- **Parity difference** for a place where Ferrocraft draws or acts differently from vanilla 1.8.9. Add a picture of vanilla and a picture of Ferrocraft from the same scene, and say how you can measure that the difference is gone.

Write the title as `[area] Sentence`, for example `[render] Clouds extend closer to the horizon at render distance 4`.
Do not post a token, a password or the name of a real player.
Ferrocraft supports Minecraft 1.8.9 only. Requests for 1.7.10 or another version are out of scope.

## Send a pull request

1. Start from an open issue. File one first if there is none.
2. Branch from `main`: `git checkout -b <your-branch> origin/main`.
3. Port the vanilla 1.8.9 behavior. Do not guess it. Keep one issue in one pull request and keep the change near 10 hand-written files.
4. Add a test for algorithm logic, boundary input and integration flows. Do not add tests for wiring or for text.
5. Run the checks in "Run the tests" for each crate that you changed.
6. Write each commit subject as a Conventional Commit with a scope: `fix(render): draw the beacon beam above a 3x3 iron base (Refs #859)`.
7. Open the pull request. The form asks for `Refs #N`, before and after pictures, your numbers and a `Review plan:` line.
   Write `Refs #N` and never `Closes`, `Fixes` or `Resolves`. A maintainer closes the issue after a test in the live client.
8. CI must pass. The quality gate fails when a file grows too large: put new code in a small module.

Write issue text, pull request text, commit messages and documents in [Simplified Technical English](https://www.asd-ste100.org/): short sentences, active voice, one meaning for each word, and keep the articles.

## License

You license your contribution under the [MIT License](LICENSE).
