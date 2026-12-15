' Test entry: runs every test suite, then prints one RESULT line that scripts/test.sh checks.
sub Main()
    m.fails = 0
    m.runs = 0
    testPlexBasics()
    testItems()
    print "RESULT " + m.runs.toStr() + " run, " + m.fails.toStr() + " failed"
end sub

sub check(name as string, ok as boolean)
    m.runs = m.runs + 1
    if not ok then
        m.fails = m.fails + 1
        print "FAIL " + name
    end if
end sub

function fixture(name as string) as dynamic
    return ParseJson(fixtureText(name))
end function
