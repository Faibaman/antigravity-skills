---
name: agent-reach
description: Navigate, inspect, and plan workflows for the Agent-Reach Python multi-channel agent toolkit. Use when working with Agent-Reach channels, backends, runtime modules, transcription scripts, or archive structure from Agent-Reach-main.zip.
---

# agent-reach

Provide structured guidance for exploring, configuring, and extending the Agent-Reach multi-channel agent toolkit based on its archive layout.

## When to Use

- Locating channel implementations (such as GitHub, YouTube, Reddit, X/Twitter, Bilibili, V2EX, Xiaohongshu, Xueqiu, Xiaoyuzhou, LinkedIn, Instagram, Facebook, Boss, or Web)
- Inspecting backend adapters (`boss_native`, `cloak`, `opencli`) or runtime orchestration modules (`dispatch`, `browser`, `cdp`, `manage`, `onboarding`, `sessions`, `tools`)
- Planning audio/podcast transcription workflows (`transcribe.py` and `transcribe_xiaoyuzhou.sh`)
- Mapping test suites and release acceptance scripts before making changes

## Steps

1. Identify the target layer first: channels (`agent_reach/channels/`), backends (`agent_reach/backends/`), runtime (`agent_reach/runtime/`), or transcription (`agent_reach/transcribe.py`, `agent_reach/scripts/transcribe_xiaoyuzhou.sh`).
2. Check existing plugin and packaging metadata (`pyproject.toml`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `llms.txt`) before altering entry points or CLI behavior.
3. Review matching tests in `tests/` (for example `test_channels.py`, `test_browser.py`, `test_transcribe.py`, `test_unified_entry.py`, `test_security_report_fixes.py`) and release checks (`scripts/check_release_acceptance.py`, `.github/release-acceptance.json`).
4. Note any missing raw file contents when working strictly from archive metadata, and verify exact symbols or APIs directly after extracting `Agent-Reach-main.zip`.

## Gotchas

- Only the zip manifest and file sizes were present in the source metadata; do not invent unverified function signatures, CLI flags, or config schemas.
- Keep cookie/credential scrubbing (`test_scrub_credentials.py`) and private file write guards (`test_private_file_writes.py`) in mind when modifying runtime or session code.
