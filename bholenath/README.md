# Bholenath

**Bholenath** is a rebranded fork of [OpenCode](https://github.com/anomalyco/opencode) — an open-source AI coding agent that runs in your terminal, talks to the model provider of your choice, and can read, edit, and run code in your project.

Bholenath is not affiliated with or endorsed by the OpenCode project. The original code is MIT licensed; see [LICENSE](LICENSE) and [NOTICE](NOTICE).

## Quick start

```bash
bholenath            # open the interactive TUI in the current project
bholenath run "Explain this repository"
bholenath models     # list available models
bholenath --help
```

Bholenath stores its own data, config, cache, state, and logs under XDG paths named `bholenath`
(`~/.config/bholenath`, `~/.local/share/bholenath`, `~/.local/state/bholenath`), separate from OpenCode.

## Works without an API key

Bholenath ships with access to free models through the OpenCode provider (`opencode/<model>`). You do **not**
need a paid API key to get started. Free models are limited-time and rate-limited by the upstream service.

You can also run fully offline with a local model — no account needed:

```bash
ollama serve
ollama pull qwen3:8b
bholenath run --model ollama/qwen3:8b "Explain this repo"
```

Other accounts such as GitHub Copilot Free or ChatGPT/Claude plans can be connected with `bholenath auth login`
instead of an API key.

> Note: the built-in free models are served by OpenCode's hosted inference service, so a public deployment that
> reuses them depends on OpenCode's service and its terms. For a fully independent setup, use local models or your
> own provider key.

## Configuration

Bholenath reads `bholenath.json` / `bholenath.jsonc` (project and global) using the same schema as OpenCode:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "model": "opencode/deepseek-v4.1-flash-free"
}
```

Project `.opencode/` directories remain supported for compatibility with existing plugins, agents, and skills.

## Development

Requires [Bun](https://bun.sh) (see `packageManager` in `package.json`).

```bash
bun install
bun run dev                       # run the CLI/TUI from source
bun run --cwd packages/cli build --single --skip-web-ui   # build a local binary
```

The compiled binary is written under `packages/cli/dist/cli-<platform>-<arch>/bin/bholenath`.

## License

MIT. Bholenath is a fork of OpenCode; the original copyright and license notices are preserved.
