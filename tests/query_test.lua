#!/usr/bin/env lua
require 'Test.More'

local url = require 'net.url'

local s
local q

plan(50)

s = "first=abc&a[]=123&a[]=false&b[]=str&c[]=3.5&a[]=last"
q = url.parseQuery(s)
is_deeply(q, {
  first = "abc",
  a = {
    "123", "false", "last"
  },
  b = {"str"},
  c = {"3.5"}
}, "Test string with array values")


s = "first&second=&a[]=&a[]&a[4]=&b[1][1]"
q = url.parseQuery(s)
is_deeply({
  first = "",
  second = "",
  a = {
    "", "", [4] = ""
  },
  b = {{""}}
}, q, "Test with empty string")
is(tostring(q), 'a[1]&a[2]&a[4]&b[1][1]&first&second', "Build query with empty string")


s = "arr[0]=sid&arr[4]=bill"
q = url.parseQuery(s)
is_deeply(q, {arr = {[0] = "sid", [4] = "bill"}}, "Test string containing numerical array keys")


s = "arr[first]=sid&arr[last]=bill"
q = url.parseQuery(s)
is_deeply(q, {arr = {first = "sid", last = "bill"}}, "Test string containing associative keys")


s = "a=%3c%3d%3d%20%20foo+bar++%3d%3d%3e&b=%23%23%23Hello+World%23%23%23"
q = url.parseQuery(s)
is_deeply(q, {
   ["a"] = "<==  foo bar  ==>";
   ["b"] = "###Hello World###";
}, "Test string with encoded data and plus signs")

s = "b[c]=x%20y+z&d[]=%41&d[]=%3d&e[f][g]=%C3%A9"
q = url.parseQuery(s)
is_deeply(q, {
   ["b"] = {["c"] = "x y z"},
   ["d"] = {"A", "="},
   ["e"] = {["f"] = {["g"] = "é"}}
}, "Test nested values are decoded")

s = "a=x%20y&tags[]=x%20y"
q = url.parseQuery(s)
is(tostring(q), "a=x%20y&tags[1]=x%20y", "Nested values are not encoded twice when rebuilt")


s = "firstname=Bill&surname=O%27Reilly"
q = url.parseQuery(s)
is_deeply(q, {
   ["firstname"] = "Bill",
   ["surname"] = "O'Reilly"
}, "Test string with single quotes characters")


s = "sum=10%5c2%3d5"
q = url.parseQuery(s)
is_deeply(q, {
   ["sum"] = "10\\2=5"
}, "Test string with backslash characters")


s = "str=A%20string%20with%20%22quoted%22%20strings"
q = url.parseQuery(s)
is_deeply(q, {
   ["str"] = "A string with \"quoted\" strings"
}, "Test string with double quotes data")


s = "str=A%20string%20with%20%00%00%00%20nulls"
q = url.parseQuery(s)
is_deeply(q, {
   ["str"] = "A string with \0\0\0 nulls"
}, "Test string with nulls")


s = "arr[3][4]=sid&arr[3][6]=fred"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr"] = {
     [3] = {
       [4] = "sid",
       [6] = "fred"
     }
   }
}, "Test string with 2-dim array with numeric keys")


s = "arr[][]=sid&arr[][]=fred"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr"] = {
     [1] = {[1] = "sid"},
     [2] = {[1] = "fred"}
   }
}, "Test string with 2-dim array with null keys")


s = "arr[one][four]=sid&arr[three][six]=fred"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr"] = {
     ["one"] = {["four"] = "sid"},
     ["three"] = {["six"] = "fred"}
   }
}, "Test string with 2-dim array with non-numeric keys")


s = "arr[1][2][3]=sid&arr[1][2][6]=fred"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr"] = {
     [1] = {
       [2] = {
         [3] = "sid",
         [6] = "fred",
       }
      }
   }
}, "Test string with 3-dim array with numeric keys")
is(tostring(q), 'arr[1][2][3]=sid&arr[1][2][6]=fred', "Build query with multi dimensions parameters")

s = "arr[1=sid&arr[4][2=fred&arr[4][3]=test&arr][4]=abc&arr]1=tata&arr[4]2]=titi"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr[1"] = 'sid',
   ["arr"] = {[4] = 'titi'},
   ["arr]"] = {[4] = 'abc'},
   ["arr]1"] = 'tata'
}, "Test string with badly formed strings")


s = "arr1]=sid&arr[4]2]=fred"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr1]"] = "sid",
   ["arr"] = {[4] = "fred"}
}, "Test string with badly formed strings")
is(tostring(q), 'arr[4]=fred&arr1%5D=sid', "Build query with badly formed strings")

s = "arr[one=sid&arr[4][two=fred"
q = url.parseQuery(s)
is_deeply(q, {
   ["arr[one"] = "sid",
   ["arr"] = {[4] = "fred"}
}, "Test string with badly formed strings")
is(tostring(q), 'arr[4]=fred&arr%5Bone=sid', "Build query with badly formed strings")

s = "first=%41&second=%a&third=%b"
q = url.parseQuery(s)
is_deeply(q, {
   ["first"] = "A",
   ["second"] = "%a",
   ["third"] = "%b"
}, "Test string with badly formed % numbers")


s = "arr.test[1]=sid&arr test[4][two]=fred"
q = url.parseQuery(s)
is_deeply(q, {
  ["arr.test"] = {[1] = "sid"},
  ["arr_test"] = {
     [4] = {["two"] = "fred"}
   }
}, "Test string with non-binary safe name")


url.options.separator = ";"
s = ";first=val1;;;;second=val2;third[1]=val3;";
q = url.parseQuery(s)
is_deeply(q, {
   ["first"] = "val1",
   ["second"] = "val2",
   ["third"] = {[1] = "val3"},
}, "Non default separator")
is(tostring(q), 'first=val1;second=val2;third[1]=val3', "Build query with non default separator")

url.options.separator = "&"
url.options.cumulative_parameters = true
s = "param=val1&param=val2";
q = url.parseQuery(s)
is_deeply(q, {
   ["param"] = {[1] = "val1", [2] = "val2"}
}, "Same name parameters create a table")
is(tostring(q), s, "Build query with cumulative_parameters")

url.options.cumulative_parameters = true
s = "param=val1&param=val2&param[test]=val3";
q = url.parseQuery(s)
is_deeply(q, {
   ["param"] = {[1] = "val1", [2] = "val2", ['test'] = "val3"}
}, "Mix brackets and cumulative parameters")
is(tostring(q), s, "Build query with cumulative_parameters and brackets")


-- Ticket #28
url.options.separator = "&"
s = "a=b\"c=d"
q = url.parseQuery(s)
is_deeply(q, {
  a = "b\"c=d",
}, "Test quote and two equal signs in parameters")


-- Tickets #2 and #3
url.options.cumulative_parameters = false

local function count_keys(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

local many = {}
for i = 1, 1001 do many[i] = "p" .. i .. "=" .. i end
many = table.concat(many, "&")

q = url.parseQuery(many)
is(count_keys(q), 1000, "Parameters after max_parameters (1000 by default) are ignored")
is(q.p1001, nil, "Parameter 1001 is ignored by default")

url.options.max_parameters = 2
q = url.parseQuery("a=1&b=2&c=3")
is_deeply(q, {a = "1", b = "2"}, "Parameters after max_parameters are ignored")

url.options.max_parameters = nil
q = url.parseQuery(many)
is(count_keys(q), 1001, "No parameter limit when max_parameters is nil")
url.options.max_parameters = 1000

local deep = "a" .. string.rep("[x]", 64) .. "=1"
q = url.parseQuery(deep .. "&b" .. string.rep("[x]", 65) .. "=2&c=3")
is(q.b, nil, "Parameters deeper than max_depth (64 by default) are ignored")
local t = q.a
for i = 1, 64 do t = t and t.x end
is(t, "1", "Parameters with a depth of 64 are kept by default")

url.options.max_depth = 2
q = url.parseQuery("a[b][c]=1&d[e][f][g]=2&h=3")
is_deeply(q, {a = {b = {c = "1"}}, h = "3"}, "Parameters deeper than max_depth are ignored")

url.options.max_depth = 0
q = url.parseQuery("a[b]=1&c=2")
is_deeply(q, {c = "2"}, "max_depth = 0 ignores all bracketed parameters")

url.options.max_depth = nil
q = url.parseQuery("b" .. string.rep("[x]", 65) .. "=2")
ok(q.b ~= nil, "No depth limit when max_depth is nil")
url.options.max_depth = 64


-- Ticket #5
url.options.query_nesting = "dots"

s = "select=*,actors(*)&actors.order=last_name,first_name&roles.actors.first_name=like.*Tom*"
q = url.parseQuery(s)
is_deeply(q, {
  select = "*,actors(*)",
  actors = {order = "last_name,first_name"},
  roles = {actors = {first_name = "like.*Tom*"}}
}, "query_nesting = dots parses nested names")
is(tostring(q), "actors.order=last_name,first_name&roles.actors.first_name=like.*Tom*&select=*,actors(*)", "query_nesting = dots builds nested names")

s = "not.and=(a.gte.0,a.lte.100)"
is(tostring(url.parseQuery(s)), s, "query_nesting = dots keeps dotted names when rebuilt")

q = url.parseQuery("a.0=x&a.1=y")
is_deeply(q, {a = {[0] = "x", [1] = "y"}}, "query_nesting = dots converts numeric names")

q = url.parseQuery("a[b]=1")
is_deeply(q, {["a[b]"] = "1"}, "query_nesting = dots doesn't parse brackets")

is(url.buildQuery({a = {b = {c = 1}}}), "a.b.c=1", "buildQuery with query_nesting = dots")

url.options.max_depth = 1
q = url.parseQuery("a.b.c=1&d.e=2")
is_deeply(q, {d = {e = "2"}}, "max_depth applies to query_nesting = dots")
url.options.max_depth = 64

url.options.query_nesting = false
q = url.parseQuery("a[b]=1&c.d=2")
is_deeply(q, {["a[b]"] = "1", ["c.d"] = "2"}, "query_nesting = false keeps names as they are")
is(tostring(q), "a%5Bb%5D=1&c.d=2", "query_nesting = false builds names as they are")

url.options.query_nesting = nil
q = url.parseQuery("a[b]=1")
is_deeply(q, {a = {b = "1"}}, "query_nesting = nil uses brackets")

url.options.query_nesting = "brackets"
