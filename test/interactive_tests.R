# Testing bits and bobs
# Part of datalocatr
# Emil Laurin
# 2026
#
#
# This set of "tests" is meant to be run interactively. It's a non-exhaustive set
# of attempts to locate directories, files and sub-elements, and to confirm- and
# locate the same. Some tests are designed to fail (to ensure if fails properly)
#
# Because these are mean to be fun interactively, they aren't suitable for automated
# test suites.
#
##################################



if(!interactive()) stop("These tests all require interactive use")

# assuming we're working in a devtools package environment...
if(require(devtools)){
  devtools::load_all()
} else {
  stop("Devtools is not installed. Load the datalocatr package manually before testing...")
}

test_dir = system.file("extdata", package = "datalocatr")


# The problem with interactive dialogs -- testing is difficult to automate :/
# below are a few simple use cases, a few possible gotchas, etc.


locate_file()
locate_file(use_rstudioapi = FALSE)
locate_file(use_rstudioapi = TRUE)

locate_dir()
locate_dir(use_rstudioapi = FALSE)
locate_dir(use_rstudioapi = TRUE)

locate_file("Select a file")  # caption where file should be. Still works.
locate_file(caption = "Select a file for testing purposes")
locate_file("First Argument is this text...")
locate_file(file = "test.txt")

locate_file(file = "test.txt",
            dir = test_dir)
locate_file(file = "test.txt",
            dir = test_dir,
            use_rstudioapi = FALSE)

# Testing selecting a "new" file

locate_file(file = file.path(test_dir, "test2.txt"), new = TRUE)
locate_file(file = file.path(test_dir, "test.txt"), new = TRUE)
locate_file(file = file.path(test_dir, "test.txt"), new = TRUE, use_rstudioapi = TRUE) # can't save 'new' files


# Testing specifying both a file-path for file, and a dir
# (will use specified dir first, and will only use full-file-path specified in file if dir is not specified)

locate_file(file = file.path(test_dir, "test.txt"))

locate_file(file = file.path(test_dir, "test.txt"),
            dir = test_dir)

locate_file(file = file.path(test_dir, "test.txt"),
            dir = file.path(test_dir, "test"))

locate_file(file = file.path(test_dir,  "test.txt"),
            dir = file.path(test_dir, "test"),
            use_rstudioapi = TRUE)


# Testing directory falling back to first 'real' directory in the specified path

locate_file(dir = file.path(test_dir, "this/is/not/a-real\\dir"))
locate_file(dir = file.path(test_dir, "this/is/not/a-real\\dir"),
            use_rstudioapi = TRUE)

locate_file(file = file.path(test_dir, "test", "random_not_idr", "test.csv"))
locate_file(file = "test.csv",
            dir = file.path(test_dir, "test2.csv")) #-- not a dir

locate_file(file = NA)
locate_file(file = NA,
            dir = NA,
            caption = NA)


  # testing filters
  locate_file(filters = c(""))
  locate_file(filters = c("Open Doc" = c("*.ods", "*.fods")))  # not exactly the target format, should be list(ODS = c(".ods", "fods")), not 'c' (messes up names) and no *, but this should still work
  locate_file(filters = list("Open Doc" = c("*.ods", "*.fods")))  # correct format
  locate_file(filters = c("Excel" = "*.xls, *.xlsx"))   # technically incorrect, but still works
  locate_file(file = file.path(test_dir, "test.txt"),
              filters = list(Excel = c("xls", "xlsx"), CSV = "csv"))   # correct format, but missing specified file type, which will be added

dp1 = data_path(file.path(test_dir, "test.ods"), "Sheet1")
dp1
data_path_exists(dp1)
confirm_and_locate_input(dp1)
confirm_and_locate_input(file.path(test_dir, "test.ods"), "Sheet1", always_ask = TRUE)
confirm_and_locate_input(dp1, "Sheet2")  # should issue warning


confirm_and_locate_file(file.path(test_dir, "test.csv"))  # should find an return
confirm_and_locate_file("test.csv", dir = test_dir)  # should find an return
confirm_and_locate_file("test.csv", dir = test_dir, always_ask =  TRUE)  # should find, but ask anyways
confirm_and_locate_file("nosuch")  # should ask
confirm_and_locate_file(NA)
confirm_and_locate_file(NA, always_ask = TRUE)
confirm_and_locate_file()

locate_sub(file.path(test_dir, "test.xlsx"))
locate_sub(file.path(test_dir, "test.ods"))
locate_sub(file.path(test_dir, "test.csv"))
locate_sub(file.path(test_dir, "test.csv", warn = FALSE))


locate_sub(file.path(test_dir, "test.xlsx"), multiple = TRUE,
           caption = "Select mutliple sheets")

locate_sub(NA)

confirm_and_locate_sub(file = file.path(test_dir, "test.xlsx"), always_ask = TRUE)
confirm_and_locate_sub(file = file.path(test_dir, "test.xlsx"), expected_sub = "Sheet1")
confirm_and_locate_sub(file = file.path(test_dir, "test.xlsx"), expected_sub = "Sheet1", always_ask = TRUE)
confirm_and_locate_sub(file.path(test_dir, "test.csv"))
confirm_and_locate_sub("nosuch.xls", "doesthisexist")
confirm_and_locate_sub(file.path(test_dir, "test.xlsx"), new = TRUE)  # new doesn't do anything....
# I could add a textbox or button to create new...



confirm_and_locate_input(file = file.path(test_dir, "test.xlsx"), expected_sub = "Sheet1", always_ask = TRUE)
confirm_and_locate_input(file.path(test_dir, "test.xlsx", "Sheet1"))
confirm_and_locate_input(file.path(test_dir, "test.xlsx", "Sheet1"), always_ask = TRUE)
confirm_and_locate_input(file = file.path(test_dir, "nosuch.xlsx"), expected_sub = "Sheet2", always_ask = TRUE)
confirm_and_locate_input(file = file.path(test_dir, "nosuch.xlsx"), expected_sub = "Sheet2", use_rstudioapi = TRUE)
confirm_and_locate_input(file.path(test_dir, "test.csv"), "sheet1")   # Should this warn that no sub exists?

confirm_and_locate_input(file.path(test_dir, "test.xlsx"), "doesntexist")

# NEW doesn't make sense in confirm and locate_input...
confirm_and_locate_input(file = file.path(test_dir, "nosuch.xlsx"), expected_sub = "Sheet2", new = TRUE, use_rstudioapi = TRUE)



confirm_and_locate_file(file.path(test_dir, "test.xlsx"))
try(confirm_and_locate_file(caption = "confirm this <not defined> file!"))  # now asks. Used to fail.
confirm_and_locate_file(file.path(test_dir, "nosuch.xlsx"), caption = "confirm this <not defined> file!")



locate_dir("Select a directory")
locate_dir(caption = "Select a directory")
locate_dir(dir = test_dir)
locate_dir(dir = "nosuch")
try(locate_dir(dir = NA)) # should fail
locate_dir(dir = file.path(test_dir, "nosuch/nonsense/morenonsense"))
locate_dir(dir = file.path(test_dir, "\\morenonsense"))


### NEXT: TEST with windows style paths / and //

locate_file("test", dir = paste0(test_dir,"/test"))
locate_file("test", dir = paste0(test_dir,"\\test"))
locate_file("test", dir = paste0(test_dir,"/test"), use_rstudioapi = TRUE)
locate_file("test", dir = paste0(test_dir,"\\test"), use_rstudioapi = TRUE)

locate_file("test", dir = paste0(test_dir,"//test"))
locate_file("test", dir = paste0(test_dir,"\\test"))
locate_file("test", dir = paste0(test_dir,"//test"), use_rstudioapi = TRUE)
locate_file("test", dir = paste0(test_dir,"\\test"), use_rstudioapi = TRUE)

# Illegal characters in dir path; should yield first legit parent dir
locate_file("test", dir = paste0(test_dir,"\test"))
locate_file("test", dir = paste0(test_dir,"\test"), use_rstudioapi = TRUE)
locate_file("test", dir = paste0(test_dir,"\nosuch"))
locate_file("test", dir = paste0(test_dir,"\another"))
locate_file("test", dir = paste0(test_dir,"/test/&{~"))


dp1 = data_path(file = file.path(test_dir, "a file"), sub = "table 1")
dp2 = data_path(list(file.path(test_dir, "a file"), "table 1"))

confirm_input(file.path(test_dir, "test.ods"), "Sheet1")
dp1 = data_path(file.path(test_dir, "test.ods"), "Sheet1")
confirm_input(dp1)
data_path_exists(dp1)  # equivalent
