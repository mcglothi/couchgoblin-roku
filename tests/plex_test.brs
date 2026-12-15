' Unit tests for source/plex/Plex.bs (run against the transpiled build/staging copy by scripts/test.sh).
sub Main()
    m.fails = 0
    m.runs = 0
    dev = { clientId: "cid", version: "0.1.1", model: "4230X", osVersion: "9.4.0", friendlyName: "CouchGoblin (Den)" }

    h = Plex_headers(dev)
    check("no token header before sign-in", h["X-Plex-Token"] = invalid)
    check("client id header", h["X-Plex-Client-Identifier"] = "cid")
    check("json accept", h["Accept"] = "application/json")
    check("token header after sign-in", Plex_headers(dev, "tok")["X-Plex-Token"] = "tok")
    check("empty token omitted", Plex_headers(dev, "")["X-Plex-Token"] = invalid)

    check("pin check url", Plex_pinCheckUrl(12345) = "https://plex.tv/api/v2/pins/12345")
    check("pin parse rejects junk", Plex_parsePin({ error: "x" }) = invalid)
    p = Plex_parsePin(ParseJson("{""id"":7,""code"":""ABCD"",""authToken"":null,""expiresIn"":1800}"))
    check("pin parse code", p.code = "ABCD")
    check("pin null token becomes empty", p.authToken = "")
    check("pin expiry", p.expiresIn = 1800)

    json = ParseJson("[{""name"":""Babbage"",""provides"":""server"",""clientIdentifier"":""abc"",""accessToken"":""srv"",""owned"":true,""connections"":[{""uri"":""https://relay"",""local"":false,""relay"":true},{""uri"":""https://remote"",""local"":false,""relay"":false},{""uri"":""https://local"",""local"":true,""relay"":false}]},{""name"":""Phone"",""provides"":""client,player""}]")
    servers = Plex_parseServers(json)
    check("only servers kept", servers.count() = 1)
    s = servers[0]
    check("server fields", s.name = "Babbage" and s.accessToken = "srv" and s.owned = true)
    check("local first", s.connections[0].uri = "https://local")
    check("remote second", s.connections[1].uri = "https://remote")
    check("relay last", s.connections[2].uri = "https://relay")
    check("parseServers tolerates junk", Plex_parseServers(invalid).count() = 0)

    secs = Plex_parseSections(ParseJson("{""MediaContainer"":{""Directory"":[{""key"":""1"",""title"":""Movies"",""type"":""movie""},{""key"":2,""title"":""TV"",""type"":""show""}]}}"))
    check("sections parsed", secs.count() = 2 and secs[0].title = "Movies")
    check("numeric section key stringified", secs[1].key = "2")
    check("sections tolerate empty", Plex_parseSections(ParseJson("{""MediaContainer"":{}}")).count() = 0)

    check("media url adds token", Plex_mediaUrl("https://h:32400/", "/library/metadata/1/thumb", "t") = "https://h:32400/library/metadata/1/thumb?X-Plex-Token=t")
    check("media url appends to query", Plex_mediaUrl("https://h", "/x?a=1", "t") = "https://h/x?a=1&X-Plex-Token=t")

    print "RESULT " + m.runs.toStr() + " run, " + m.fails.toStr() + " failed"
end sub

sub check(name as string, ok as boolean)
    m.runs = m.runs + 1
    if not ok then
        m.fails = m.fails + 1
        print "FAIL " + name
    end if
end sub
