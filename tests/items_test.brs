' Hub, metadata and children parsing against the fixtures in src/fixtures.
sub testItems()
    rows = Plex_parseHubs(fixture("hubs"))
    check("only non-empty video hubs kept", rows.count() = 3)
    check("hub title", rows[0].title = "Continue Watching")
    check("hub items", rows[0].items.count() = 2)
    check("more flag", rows[1].more = true)

    movie = rows[0].items[0]
    check("movie fields", movie.ratingKey = "101" and movie.type = "movie" and movie.year = 1999)
    check("movie label is year", movie.label = "1999")
    check("movie resume offset", movie.viewOffset = 1800000)
    check("movie progress", Abs(Plex_progress(movie) - 0.3333) < 0.01)

    ep = rows[0].items[1]
    check("episode uses show poster", ep.poster = "/library/metadata/200/thumb/1")
    check("episode keeps own thumb", ep.thumb = "/library/metadata/201/thumb/1")
    check("episode label", ep.label = "Sample Show · S1 E1")
    check("episode show key", ep.showKey = "200")

    check("watched count", rows[1].items[0].viewCount = 1)
    check("unstarted progress is 0", Plex_progress(rows[1].items[0]) = 0)

    md = Plex_parseMetadata(fixture("metadata_101"))
    check("metadata parsed", md <> invalid and md.title = "Sample Movie One")
    check("genres", md.genres.count() = 2 and md.genres[1] = "Comedy")
    check("resolution", md.videoResolution = "1080")
    check("rating float", Abs(md.rating - 7.9) < 0.01)
    check("metadata of junk is invalid", Plex_parseMetadata({}) = invalid)

    seasons = Plex_parseChildren(fixture("show_200_children"))
    check("seasons", seasons.count() = 2 and seasons[1].index = 2)
    check("season label", seasons[0].label = "2 episodes")
    eps = Plex_parseChildren(fixture("season_210_children"))
    check("episodes", eps.count() = 2 and eps[1].title = "The Second One")

    check("string numbers", Plex_toInt("42") = 42)
    check("duration short", Plex_formatDuration(2700000) = "45 min")
    check("duration long", Plex_formatDuration(5400000) = "1 h 30 min")
    check("duration hours", Plex_formatDuration(7200000) = "2 h")
    check("photo path encodes url", Plex_photoPath("/library/metadata/1/thumb/9", 300, 450) = "/photo/:/transcode?width=300&height=450&minSize=1&upscale=1&url=%2Flibrary%2Fmetadata%2F1%2Fthumb%2F9")
    check("photo path empty", Plex_photoPath("", 1, 1) = "")

    dev = { clientId: "cid", version: "0.1.1", model: "4230X", osVersion: "9.4.0", friendlyName: "CouchGoblin (Den)" }
    sp = Plex_streamPath("101", "sess1", dev)
    check("stream is hls start", Left(sp, 45) = "/video/:/transcode/universal/start.m3u8?path=")
    check("stream path encoded", Instr(1, sp, "path=%2Flibrary%2Fmetadata%2F101&") > 0)
    check("stream session twice", Instr(1, sp, "&session=sess1&X-Plex-Session-Identifier=sess1") > 0)
    check("stream has client id", Instr(1, sp, "X-Plex-Client-Identifier=cid") > 0)
    check("stream has no token", Instr(1, sp, "X-Plex-Token") = 0)
    check("timeline", Plex_timelinePath("101", "paused", 5000, 9000) = "/:/timeline?ratingKey=101&key=%2Flibrary%2Fmetadata%2F101&state=paused&time=5000&duration=9000&playbackTime=5000")
    check("section page", Plex_sectionItemsPath("1", 60, 60) = "/library/sections/1/all?sort=titleSort&X-Plex-Container-Start=60&X-Plex-Container-Size=60")
    lib = fixture("library_1_all")
    check("library total", Plex_totalSize(lib) = 3)
    check("library items", Plex_parseChildren(lib).count() = 3)
    check("total falls back to size", Plex_totalSize(ParseJson("{""MediaContainer"":{""size"":7}}")) = 7)
    check("search path", Plex_searchPath("star wars") = "/hubs/search?limit=20&query=star%20wars")
    found = Plex_parseHubs(fixture("search"))
    check("search keeps video hubs only", found.count() = 2 and found[1].items[0].type = "show")
    check("stop", Plex_stopTranscodePath("sess1") = "/video/:/transcode/universal/stop?session=sess1")
end sub
