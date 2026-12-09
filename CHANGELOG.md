# Changelog

## [1.3] - 2026-12-09
### Added
- `max_parameters` option: query parameters after this number are ignored by `parseQuery`.
  Defaults to 1000, set it to `nil` for no limit ([#2](https://github.com/golgote/neturl/issues/2)).
- `max_depth` option: query parameters nested deeper than this number of brackets are ignored
  by `parseQuery`. Defaults to 64, set it to `nil` for no limit ([#3](https://github.com/golgote/neturl/issues/3)).
- `query_nesting` option: nested query parameter names can use dots (`a.b.c=1`, as in PostgREST)
  instead of brackets, or be kept as they are with `false`. Defaults to `"brackets"`
  ([#5](https://github.com/golgote/neturl/issues/5)).

### Changed
- Query strings with more than 1000 parameters or more than 64 levels of nesting are now
  truncated by default. Set `max_parameters` or `max_depth` to `nil` to keep the previous behavior.

### Fixed
- User names and passwords containing `_`, `-`, `~` or other characters allowed by RFC 3986
  were dropped. Issue reported by [@huntkalio](https://github.com/huntkalio) in [#30](https://github.com/golgote/neturl/issues/30).
- Values of multidimensional query parameters were not decoded, and were encoded twice when the
  query was rebuilt. Fix by [@chirkin](https://github.com/chirkin) in [#24](https://github.com/golgote/neturl/pull/24).
- `resolve` modified the url passed as argument when it was a table, and could share its query table
  with the base url. It now always returns a new table, as documented. Code that relied on the argument
  being modified must use the returned value instead.

### Documentation
- API reference in the README, with the exact meaning of each field of a parsed url
  ([#27](https://github.com/golgote/neturl/issues/27)).

## [1.2] - 2024-12-07
### Fixed
- Fixed a bug in query string parsing when escaped quote was present.
- Fixed a bug in query string parsing when multiple equal signs were present.
  Issues reported by [@GitSparTV](https://github.com/GitSparTV) in [#28](https://github.com/golgote/neturl/issues/28).
