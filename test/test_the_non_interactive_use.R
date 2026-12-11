# Test of running scripts non-interactively

print(paste("Are we interactive:", interactive()))
cat(paste("Are we interactive:", interactive()))


if(interactive()){
  # a quick safety to avoid accidentally creating an infinite loop by calling ourselves

  system_with_output = function(...) {
    stopifnot(!any(names(list(...)) %in% "intern"))
    result = base::system(..., intern = TRUE)
    print(result)
  }

  non_int_test_file = confirm_and_locate_file(file.path("test", "non_interactive.R"))

  cmd = paste( file.path(R.home("bin"), "RScript.exe"), "--vanilla", extras, paste0('"', non_int_test_file, '"'  ))

  #cat(cmd)  # for troubleshooting

  system(cmd)

}


