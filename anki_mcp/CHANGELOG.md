# Changelog

## 0.12.1

- Bump anki-notes-mcp-server to 0.5.1 ([release notes](https://github.com/ledhed2222/anki-notes-mcp-server/releases/tag/v0.5.1)). Saving a deck description now turns on Anki's "Interpret as Markdown", so anki-notes charters render in Anki desktop.

## 0.12.0

- **Breaking:** bump to anki-notes-mcp-server 0.5.0, the renamed anki-sync-mcp ([release notes](https://github.com/ledhed2222/anki-notes-mcp-server/releases/tag/v0.5.0)). The server now carries only the tools the anki-notes Claude plugin uses; 43 others are gone, including the delete, card, deck options, preset, FSRS, review history and stats tools.
- The **Scopes** option is removed. Existing tokens and clients keep working.

## 0.11.0

- Bump anki-sync-mcp to 0.4.0 ([release notes](https://github.com/ledhed2222/anki-sync-mcp/releases/tag/v0.4.0)).
- New one-call tools for the anki-notes plugin: `anki_notes_create_and_queue`, `anki_decks_setup`, `anki_stage_apply`, `anki_notes_summary` and `anki_notes_retire`.
- Writes skip their pre-write sync when the server synced in the last minute.
- The server now runs on Python 3.14 and Debian trixie, with Anki 26.9.4.

## 0.10.0

- **Breaking:** bump anki-sync-mcp to 0.3.0. Every install is multi-user, and clients sign in with a user id and password. Your reverse proxy must also forward `/setup`.
- New **Anki MCP** sidebar panel for Home Assistant admins to invite users, send new setup links, reset passwords and remove users.
- Invited users set their own password, sign in to AnkiWeb and watch their collection copy. New mail server options send the setup links by email.
- New **Open collections** option caps memory use.
- The first start moves a 0.9 install into the new layout as `owner`, keeping the password and AnkiWeb sync, then clears the old password and AnkiWeb options.

## 0.9.0

- Bump anki-sync-mcp to 0.2.0-oauth.8; add media URL hosts file and HTTPS proxy settings (#19)
