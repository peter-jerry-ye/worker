///|
test "method parsing accepts upper and lower case but not unknown verbs" {
  for
    verb in [
      "GET", "HEAD", "POST", "PUT", "DELETE", "CONNECT", "OPTIONS", "PATCH",
    ] {
    let parsed = @lib.HTTP_Request_Method::from_string(verb)
    assert_true(parsed is Some(_))
    assert_true(
      parsed == @lib.HTTP_Request_Method::from_string(verb.to_lower()),
    )
  }
  assert_true(@lib.HTTP_Request_Method::from_string("Get") is None)
  assert_true(@lib.HTTP_Request_Method::from_string("UNKNOWN") is None)
}
