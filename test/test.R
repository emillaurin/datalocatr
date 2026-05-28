# Test
source("datalocatr.R")



locate_file()
locate_file(use_rstudioapi = FALSE)

locate_dir()
locate_dir(use_rstudioapi = FALSE)

locate_file("Select a file")
locate_file(caption = "Select a file for testing purposes")
locate_file("First Argument is this text...")
locate_file(expected_file = "test.txt")

locate_file(file = "test.txt",
            dir = "test")
locate_file(file = "test.txt",
            dir = "test",
            use_rstudioapi = FALSE)


locate_file(expected_file = "test/test.txt")

locate_file(expected_file = "test2.txt", new = TRUE)
locate_file(expected_file = "test/test.txt", new = TRUE)
locate_file(expected_file = "test/test.txt", new = TRUE, use_rstudioapi = FALSE)

locate_file(expected_file = "test/test.txt", expected_dir = "nottest")
locate_file(expected_file = "test/test.txt", expected_dir = "nottest", use_rstudioapi = TRUE)

locate_file(expected_dir = "test/this/is/not/a-real\\dir")
locate_file(expected_dir = "test/this/is/not/a-real\\dir", use_rstudioapi = TRUE)

locate_file(expected_file = "test/test.csv")
locate_file(expected_file = "test/test.csv", expected_dir = "test/test2")

locate_file(expected_file = NA)
locate_file(expected_file = NA,
            expected_dir = NA,
            caption = NA)


locate_file(filters = c("Open Doc" = "*.ods, *.fods"))
locate_file(filters = c("Excel" = "*.xls, *.xlsx"))
locate_file(expected_file = "test/test.txt",
            filters = list(Excel = c("xls", "xlsx"), CSV = "csv"))

dp1 = data_path("test/test.ods", "Sheet1")
dp1
data_path_exists(dp1)
confirm_and_locate_input(dp1)
confirm_and_locate_input("test/test.ods", "Sheet1", always_ask = TRUE)
confirm_and_locate_input(dp1, "Sheet2")  # should issue warning



confirm_and_locate_file("Readme.md")
confirm_and_locate_file("test/test.csv")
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



confirm_and_locate_input(expected_file = "test/test.xlsx", expected_sub = "Sheet1", always_ask = TRUE)
confirm_and_locate_input("test/test.xlsx", "Sheet1")
confirm_and_locate_input("test/test.xlsx", "Sheet1", always_ask = TRUE)
confirm_and_locate_input(expected_file = "test/nosuch.xlsx", expected_sub = "Sheet2", always_ask = TRUE)
confirm_and_locate_input(expected_file = "test/nosuch.xlsx", expected_sub = "Sheet2", use_rstudioapi = TRUE)
confirm_and_locate_input("test/test.csv", "sheet1")   # Should this warn that no sub exists? 

confirm_and_locate_input("test/test.xlsx", "doesntexist")

# NEW doesn't make sense in confirm and locate_input...
confirm_and_locate_input(expected_file = "test/nosuch.xlsx", expected_sub = "Sheet2", new = TRUE, use_rstudioapi = TRUE)



confirm_and_locate_file("test/test.xlsx")
try(confirm_and_locate_file(caption = "confirm this <not defined> file!"))  # now asks. Used to fail.
confirm_and_locate_file("test/nosuch.xlsx", caption = "confirm this <not defined> file!")



locate_file(expected_file = "test.csv")
locate_file(expected_file = "test.csv", new = TRUE)
locate_file(expected_file = "test.csv", new = TRUE, use_rstudioapi = TRUE)
locate_file(expected_file = "test.csv", expected_dir = "nosuch", new = TRUE)

locate_dir("Select a directory")
locate_dir(caption = "Select a directory")
locate_dir(expected_dir = "test")
locate_dir(expected_dir = "nosuch")
try(locate_dir(expected_dir = NA)) # should fail
locate_dir(expected_dir = "test/nosuch/nonsense/morenonsense")
locate_dir(expected_dir = "test\\morenonsense")


### NEXT: TEST with windows style paths / and //

pwd = getwd()
locate_file("test", expected_dir = paste0(pwd,"/test"))
locate_file("test", expected_dir = paste0(pwd,"\\test"))
locate_file("test", expected_dir = paste0(pwd,"/test"), use_rstudioapi = TRUE)
locate_file("test", expected_dir = paste0(pwd,"\\test"), use_rstudioapi = TRUE)

locate_file("test", expected_dir = paste0(pwd,"//test"))
locate_file("test", expected_dir = paste0(pwd,"\\test"))
locate_file("test", expected_dir = paste0(pwd,"//test"), use_rstudioapi = TRUE)
locate_file("test", expected_dir = paste0(pwd,"\\test"), use_rstudioapi = TRUE)

# Illegal characters in dir path; should yield first legit parent dir
locate_file("test", expected_dir = paste0(pwd,"\test"))             
locate_file("test", expected_dir = paste0(pwd,"\test"), use_rstudioapi = TRUE)
locate_file("test", expected_dir = paste0(pwd,"\nosuch"))           
locate_file("test", expected_dir = paste0(pwd,"\another"))           
locate_file("test", expected_dir = paste0(pwd,"/test/&{~"))          


dp1 = data_path(file = "a file", sub = "table 1")
dp2 = data_path(list("a file", "table 1"))

confirm_input("test/test.ods", "Sheet1")
dp1 = data_path("test/test.ods", "Sheet1")
confirm_input(dp1)
data_path_exists(dp1)  # equivalent
