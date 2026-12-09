## A Robust URL Parser and Builder for Lua

This small Lua library provides a few functions to parse URL with querystring and build new URL easily.

```lua
url = require "net.url"
```

### URL parser

The library converts an URL to a table of the elements as described in RFC : scheme, host, path, etc.

```lua
u = url.parse("http://www.example.com/test/?start=10")
print(u.scheme)
-- http
print(u.host)
-- www.example.com
print(u.path)
-- /test/
```

### URL normalization

```lua
u = url.parse("http://www.FOO.com:80///foo/../foo/./bar"):normalize()
print(u)
-- http://www.foo.com/foo/bar
```

### URL resolver

URL resolution follows the examples provided in the [RFC 2396](http://tools.ietf.org/html/rfc2396#appendix-C).

```lua
u = url.parse("http://a/b/c/d;p?q"):resolve("../../g")
print(u)
-- http://a/g
```

### Path builder

Path segments can be added using the `__div` metatable or `u.addSegment()`.

```lua
u = url.parse('http://example.com')
u / 'bands' / 'AC/DC'
print(u)
-- http://example.com/bands/AC%2FDC
```

### Module Options

- `separator` is used to specify which separator is used between query parameters. It is `&` by default.
- `cumulative_parameters` is false by default. If true, query parameters with the same name will be stored in a table.
- `legal_in_path` is a table of characters that will not be url encoded in path components.
- `legal_in_query` is a table of characters that will not be url encoded in query values. Query parameters on the other hand only support a small set of legal characters (`-_.`).
- `query_plus_is_space` is true by default, so a plus sign in a query value will be converted to %20 (space), not %2B (plus).
- `max_parameters` is 1000 by default. Query parameters after this number are ignored. Set it to `nil` for no limit.
- `max_depth` is 64 by default. Query parameters nested deeper than this number of levels, like `a[b][c]` (depth 2), are ignored. Set it to `nil` for no limit.
- `query_nesting` sets how nested query parameter names are written:
  - `"brackets"` (default): `a[b][c]=1`, as in PHP.
  - `"dots"`: `a.b.c=1`, as in [PostgREST](https://postgrest.org). Brackets are then not parsed.
  - `false`: parameter names are kept as they are, `a[b]=1` gives the key `"a[b]"`. Nested tables passed to `url.buildQuery()` are still built with brackets.

```lua
url.options.query_nesting = "dots"
q = url.parseQuery("select=*,actors(*)&actors.order=last_name")
print(q.actors.order)
-- last_name
```

If one wants to have the `+` sign as is in path segments, one can add it to the list of
legal characters in path. For example:

```lua
url = require "net.url"
url.options.legal_in_path["+"] = true;
```

### Querystring parser

The library supports brackets in querystrings, like PHP. It means you can use brackets to build multi-dimensional tables. The parsed querystring has a tostring() helper. As usual with Lua, if no index is specified, it starts from index 1.

```lua
query = url.parseQuery("first=abc&a[]=123&a[]=false&b[]=str&c[]=3.5&a[]=last")
print(query)
-- a[1]=123&a[2]=false&a[3]=last&b[1]=str&c[1]=3.5&first=abc
print(query.a[1])
-- 123
```

### Querystring builder

```lua
u = url.parse("http://www.example.com")
u.query.foo = "bar"
print(u)
-- http://www.example.com/?foo=bar

u:setQuery{ json = true, skip = 100 }
print(u)
-- http://www.example.com/?json=true&skip=100
```

### API reference

#### Fields of a parsed URL

`url.parse()` returns a table with the following fields. Fields that are not in the URL are `nil`, except `authority`, `path` and `query`, which are always set. Unless stated otherwise, values are not percent-decoded.

| Field | Type | Description | Example for `HTTP://User:p%40ss@WWW.Example.com:8080/a/b?x=1#top` |
|---|---|---|---|
| `scheme` | string | Scheme, lowercased, without `:`. | `http` |
| `authority` | string | Everything between `//` and the path, exactly as written: user info, host and port. Empty string if the URL has no authority. | `User:p%40ss@WWW.Example.com:8080` |
| `userinfo` | string | Everything before `@` in the authority. `nil` if it contains characters RFC 3986 doesn't allow, or if the user name is empty. | `User:p%40ss` |
| `user` | string | Part of `userinfo` before the last `:`. | `User` |
| `password` | string | Part of `userinfo` after the last `:`. `nil` if there is no `:`. | `p%40ss` |
| `host` | string | Host name, lowercased, **without the port**. IPv6 addresses keep their brackets. `nil` if it isn't a valid IPv4 address, IPv6 address or domain name (letters, digits, `-` and `.`). | `www.example.com` |
| `port` | number | Port as a number, leading zeros removed. Kept even when it's the default port of the scheme. `nil` if not in the URL. | `8080` |
| `path` | string | Path, percent-encoded: characters that must be encoded are encoded, and already encoded characters stay encoded (an encoded `%2F` is not turned into `/`). `.` and `..` are kept until `normalize()` is called. Empty string if there is no path. | `/a/b` |
| `query` | table | Parsed query string, see `url.parseQuery()`. Empty table if there is no query string. | `{ x = "1" }` |
| `fragment` | string | Everything after `#`. | `top` |

The table can be modified directly: changing `host`, `port`, `path`, `query` or any other field changes the URL returned by `tostring()`.

Without a scheme, the URL is kept as relative: `url.parse("/a?b=1")` has a `path` and a `query` but no `host`, and `url.parse("//cdn.example.com/lib.js")` has a `host` but no `scheme`. With a scheme that has no authority, like `mailto:John.Doe@example.com`, everything after `:` is in `path`.

#### Functions

| Function | Description |
|---|---|
| `url.parse(str)` | Parses a URL string into the table described above. |
| `u:build()` or `tostring(u)` | Returns the URL as a string. The port is left out when it's the default port of the scheme, as listed in `url.services`. |
| `u:setQuery(query)` | Replaces `u.query`. `query` can be a query string or a table. Returns the query string. |
| `u:setAuthority(str)` | Replaces `authority`, `userinfo`, `user`, `password`, `host` and `port` by parsing `str`. |
| `u:addSegment(str)` or `u / str` | Adds a segment at the end of the path. Leading `/` are removed and the segment is encoded, `/` included. Modifies `u` and returns it. |
| `u:normalize()` or `url.normalize(str)` | Removes `.` and `..` segments and duplicate `/` from the path. Modifies `u` and returns it. |
| `u:resolve(other)` or `url.resolve(base, other)` | Resolves `other` (a string or a parsed URL) against `u`, as described in RFC 2396. Returns a new URL table: neither `u` nor `other` is modified. |
| `u .. str` or `str .. u` | Returns the URL as a string, concatenated with `str`. |
| `url.parseQuery(str [, sep])` | Parses a query string into a table. Keys and values are percent-decoded, and spaces in keys are replaced by `_`. Values are always strings: `n=10` gives `"10"`, and a parameter without `=` gives `""`. `sep` defaults to `url.options.separator`. |
| `url.buildQuery(t [, sep])` | Builds a query string from a table, with keys sorted. Nested tables use the syntax set by `url.options.query_nesting`. Values are converted with `tostring()`. |
| `url.removeDotSegments(path)` | Returns `path` without `.` and `..` segments. |
| `url.services` | Table of known schemes and their default port, for example `url.services.https` is `443`. |
| `url.options` | Module options, see above. |
| `url.version` | Library version. |

### Differences with luasocket/url.lua

- Luasocket/url.lua can't parse http://www.example.com?url=net correctly because there are no path.
- Luasocket/url.lua can't clean and normalize url, for example by removing default port, extra zero in port, empty authority, uppercase scheme, domain name.
- Luasocket/url.lua doesn't parse the query string parameters.
- Luasocket/url.lua is less compliant with RFC 2396 and will resolve `http://a/b/c/d;p?q` and :
    `../../../g` to `http://ag` instead of `http://a/g`
    `../../../../g` to `http://a../g` instead of `http://a/g`
    `g;x=1/../y` to `http://a/b/c/g;x=1/../y` instead of `http://a/b/c/y`
    `/./g` to `http://a/./g` instead of `http://a/g`
    `g;x=1/./y` to `http://a/b/c/g;x=1/./y` instead of `http://a/b/c/g;x=1/y`

