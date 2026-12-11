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
            dir = "test")
locate_file(file = "test.txt",
            dir = "test",
            use_rstudioapi = FALSE)


locate_file(file = "test/test.txt")

locate_file(file = "test2.txt", new = TRUE)
locate_file(file = "test/test.txt", new = TRUE)
locate_file(file = "test/test.txt", new = TRUE, use_rstudioapi = FALSE)

locate_file(file = "test/test.txt", dir = "nottest")
locate_file(file = "test/test.txt", dir = "nottest", use_rstudioapi = TRUE)

locate_file(dir = "test/this/is/not/a-real\\dir")
locate_file(dir = "test/this/is/not/a-real\\dir", use_rstudioapi = TRUE)

locate_file(file = "test/test.csv")
locate_file(file = "test/test.csv", dir = "test/test2")

locate_file(file = NA)
locate_file(file = NA,
            dir = NA,
            caption = NA)


locate_file(filters = c("Open Doc" = "*.ods, *.fods"))
locate_file(filters = c("Excel" = "*.xls, *.xlsx"))
locate_file(file = "test/test.txt",
            filters = list(Excel = c("xls", "xlsx"), CSV = "csv"))

dp1 = data_path("test/test.ods", "Sheet1")
dp1
data_path_exists(dp1)
confirm_and_locate_input(dp1)
confirm_and_locate_input("test/test.ods", "Sheet1", always_ask = TRUE)
confirm_and_locate_input(dp1, "Sheet2")  # should issue warning



confirm_and_locate_file("DESCRIPTION")    # should find an return; TBD: return just file, or full path?
confirm_and_locate_file("test/test.csv")  # should find an return
confirm_and_locate_file("test.csv", dir = "test")  # should find an return
confirm_and_locate_file("test.csv", dir = "test", always_ask =  TRUE)  # should find, but ask anyways
confirm_and_locate_file("nosuch")  # should ask
confirm_and_locate_file("Readme.md", always_ask = TRUE)
confirm_and_locate_file(NA)
confirm_and_locate_file(NA, always_ask = TRUE)
confirm_and_locate_file()

locate_sub("test/test.xlsx")
locate_sub("test/test.ods")
locate_sub("test/test.csv")
locate_sub("test/test.csv", warn = FALSE)


locate_sub("test/test.xlsx", multiple = TRUE,
           caption = "Select mutliple sheets")

locate_sub(NA)

confirm_and_locate_sub(file = "test/test.xlsx", always_ask = TRUE)
confirm_and_locate_sub(file = "test/test.xlsx", expected_sub = "Sheet1")
confirm_and_locate_sub(file = "test/test.xlsx", expected_sub = "Sheet1", always_ask = TRUE)
confirm_and_locate_sub("test/test.csv")
confirm_and_locate_sub("nosuch.xls", "doesthisexist")
confirm_and_locate_sub("test/test.xlsx", new = TRUE)  # new doesn't do anything....
# I could add a textbox or button to create new...



confirm_and_locate_input(file = "test/test.xlsx", expected_sub = "Sheet1", always_ask = TRUE)
confirm_and_locate_input("test/test.xlsx", "Sheet1")
confirm_and_locate_input("test/test.xlsx", "Sheet1", always_ask = TRUE)
confirm_and_locate_input(file = "test/nosuch.xlsx", expected_sub = "Sheet2", always_ask = TRUE)
confirm_and_locate_input(file = "test/nosuch.xlsx", expected_sub = "Sheet2", use_rstudioapi = TRUE)
confirm_and_locate_input("test/test.csv", "sheet1")   # Should this warn that no sub exists?

confirm_and_locate_input("test/test.xlsx", "doesntexist")

# NEW doesn't make sense in confirm and locate_input...
confirm_and_locate_input(file = "test/nosuch.xlsx", expected_sub = "Sheet2", new = TRUE, use_rstudioapi = TRUE)



confirm_and_locate_file("test/test.xlsx")
try(confirm_and_locate_file(caption = "confirm this <not defined> file!"))  # now asks. Used to fail.
confirm_and_locate_file("test/nosuch.xlsx", caption = "confirm this <not defined> file!")



locate_file(file = "test.csv")
locate_file(file = "test.csv", new = TRUE)
locate_file(file = "test.csv", new = TRUE, use_rstudioapi = TRUE)
locate_file(file = "test.csv", dir = "nosuch", new = TRUE)

locate_dir("Select a directory")
locate_dir(caption = "Select a directory")
locate_dir(dir = "test")
locate_dir(dir = "nosuch")
try(locate_dir(dir = NA)) # should fail
locate_dir(dir = "test/nosuch/nonsense/morenonsense")
locate_dir(dir = "test\\morenonsense")


### NEXT: TEST with windows style paths / and //

pwd = getwd()
locate_file("test", dir = paste0(pwd,"/test"))
locate_file("test", dir = paste0(pwd,"\\test"))
locate_file("test", dir = paste0(pwd,"/test"), use_rstudioapi = TRUE)
locate_file("test", dir = paste0(pwd,"\\test"), use_rstudioapi = TRUE)

locate_file("test", dir = paste0(pwd,"//test"))
locate_file("test", dir = paste0(pwd,"\\test"))
locate_file("test", dir = paste0(pwd,"//test"), use_rstudioapi = TRUE)
locate_file("test", dir = paste0(pwd,"\\test"), use_rstudioapi = TRUE)

# Illegal characters in dir path; should yield first legit parent dir
locate_file("test", dir = paste0(pwd,"\test"))
locate_file("test", dir = paste0(pwd,"\test"), use_rstudioapi = TRUE)
locate_file("test", dir = paste0(pwd,"\nosuch"))
locate_file("test", dir = paste0(pwd,"\another"))
locate_file("test", dir = paste0(pwd,"/test/&{~"))


dp1 = data_path(file = "a file", sub = "table 1")
dp2 = data_path(list("a file", "table 1"))

confirm_input("test/test.ods", "Sheet1")
dp1 = data_path("test/test.ods", "Sheet1")
confirm_input(dp1)
data_path_exists(dp1)  # equivalent
