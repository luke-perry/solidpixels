def assert_equal(actual, expected):
    if actual != expected:
        fail("expected %r, got %r" % (expected, actual))
