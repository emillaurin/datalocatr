

print("Hello! Testing datalocatr functions in non-interactive session")
# we expect many of the interactive functions to fail in a non-interactive use.
# Some should work, some should partially work. Test this just in case a user
# expects the (logical) partial functionality

if(interactive()) {
  stop("This is an interactive session. These tests are irrelevant. Use 'RScript --vanilla test/non_int.R' to test")

}


# A few quick tools to test for failures (error conditions)
expect_fail = function(expr = NULL, message = "") {
  recieved_err = FALSE
  res = tryCatch(expr,
                 error = function(e){recieved_err <<- TRUE},
                 warning = function(w){ paste("Error:", conditionMessage(w))}
                 )

  if(message != "") cat(message, ":", "\t")
  if(isTRUE(recieved_err)) {

    print("Failed as expected? [OK]")
    output = TRUE
  } else {
    res_text = substr(paste(res, collapse = ","), 1, 100)  # collapse in case > 1, limit to 100 chrs
    if(nchar(res_text) == 100) res_text = paste0(res_text, "...")
    print(paste("Failed as expected? [NO] -- recieved:", res_text))
    output = FALSE
  }
  invisible(output)
}

expect_pass = function(expr, message = "") {
  recieved_err = FALSE
  recieved_warn = FALSE
  res = tryCatch(expr,
                 error = function(e){recieved_err <<- TRUE; paste("Error:", conditionMessage(e)) },
                 warning = function(w){recieved_warn <<- TRUE; paste("Warning:", conditionMessage(w)) }) #names(last.warning))
  if(message != "") cat(message, ":", "\t")
  if(isTRUE(recieved_err) | isTRUE(recieved_warn)) {
    res_text = substr(paste(res, collapse = ","), 1, 100)  # collapse in case > 1, limit to 100 chrs
    if(nchar(res_text) == 100) res_text = paste0(res_text, "...")

    print(paste("Passed as expected? [NO] -- recieved:", res_text))
    output = FALSE
  } else {
    print("Passed as expected? [OK]")
    output = TRUE
  }
  invisible(output)
}


print("Quick check of our checks...")
temp_do_warn = function(){warning("this is just a warning")}
expect_fail(stop("this is an error"), "Should be ok")
expect_fail(temp_do_warn(), "should be 'no'")
expect_fail(FALSE, "should be 'no'")
expect_fail(stop(), "should be 'ok'")
expect_fail(NULL, "should be 'no'")

expect_pass("OK", "should be 'ok'")
expect_pass(warning("hmm"), "should be 'no'")
expect_pass(temp_do_warn("hmm"), "should be 'no'")
expect_pass(stop("hmm"), "should be 'no'")
expect_pass(NULL, "should be 'no'")

if(!interactive()) {
  # These tests should only be run in non-interative session

  cat("\n\nMain Tests --------------")
  devtools::load_all()

  # These won't work non-interactively. So should fail
  # locate_file, locate_dir,

  expect_fail(locate_file(),
              "locate_file()")

  expect_fail(locate_dir(),
              "locate_dir()")


  # These should work non-interactively
  # confirm_input list_subs
  if(file.exists("test/test.xlsx")) {

    expect_pass(confirm_input("test/test.xlsx", "Sheet1"),
                "confirm_input(<valid input>)")

    expect_pass(list_subs("test/test.xlsx"),
                "list_subs(<valid file>)")

  } else {
    print("Unable to test confirm_input. Test input file is missing")
  }


  # These can partially work (the confirm- part, but will fail if going to the locate)
  # for non-interactive sessions, they should return the file/sub/datapath if confirmed, but fail (error) if not
  #confirm_and_locate_file, confirm_and_locate_sub, confirm_and_locate_input

  # expect pass
  expect_pass(confirm_and_locate_file("test/test.xlsx"),
              "confirm_and_locate_file(<valid file>)")

  expect_pass(confirm_and_locate_sub("test/test.xlsx", "Sheet1"),
              "confirm_and_locate_sub(<valid file>)")

  # always_ask should trigger a fail, even for a valid file/sub
  expect_fail(confirm_and_locate_sub("test/test.xlsx", "Sheet1", always_ask = TRUE),
              "confirm_and_locate_sub(<valid file>, always_ask)")

  expect_pass(confirm_and_locate_input("test/test.xlsx", "Sheet1"),
              "confirm_and_locate_input(<valid file>)")

  # confirm_and_locate_file, expect fail
  expect_fail(confirm_and_locate_file("nosuch.file"),
              "confirm_and_locate_file(<invalid file>)")

  # confirm_and_locate_sub, expect fail
  expect_fail(confirm_and_locate_sub("nosuch.xlsx", "nosuch"),
              "confirm_and_locate_sub(<invalid file>)")

  expect_fail(confirm_and_locate_sub("test/test.xlsx", "nosuch"),
              "confirm_and_locate_sub(<invalid sub>)")

  expect_fail(confirm_and_locate_sub("test/test.nosuchext", "Sub1"),
              "confirm_and_locate_sub(<invalid type>)")


  # confirm_and_locate_input, expect fail
  expect_fail(confirm_and_locate_input("nosuch.file"),
              "confirm_and_locate_input(<invalid file>)")

  expect_fail(confirm_and_locate_input("nosuch.xlsx", "nosuch"),
              "confirm_and_locate_input(<invalid file>)")

  expect_fail(confirm_and_locate_input("test/test.xlsx", "nosuch"),
              "confirm_and_locate_input(<invalid sub>)")

  expect_fail(confirm_and_locate_input("test/test.nosuchext", "Sub1"),
              "confirm_and_locate_input(<invalid type>)")


}


