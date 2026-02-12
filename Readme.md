# datalocatr (Data Locator)

A set of functions to help confirm and locate data files and sub-elements, such
as excel sheets, database tables, saved-queries or views, spatial layers, etc.

## Author

- Emil Laurin
- emil.laurin@ec.gc.ca


## Functions:

- locate_file:    select a file; may be tcltk::tk_getOpenFile or rstudioapi::selectFile. Set up to avoid being hidden behind RStudio. 
- locate_dir:     select a directory
- locate_sub:     a selection list to choose a sub (sheet/layer/view/saved-query), based on those found in the specified file
- locate_input:   select both a file and a sub (table/layer/view/query). 
- list_subs:      show all tables/sheets/layers/views/saved-queries in the selected file. 
- confirm_and_locate_dir:   test for existence of dir; Requests selection if not found or if `awayas_ask = TRUE`
- confirm_and_locate_file:  test for existence of expected_file. Returns file path; Prompts for selection if not found or if `awayas_ask = TRUE`
- confirm_and_locate_sub:   test for existence of a expected_sub within expected_file. Returns sub; Prompts for selection if expected is not found or if `awayas_ask = TRUE`
- confirm_and_locate_input:   tests for both file and sub. Will confirm & locate expected_file and expected_sub, in order. Returns named list file, sub


locate_sub and list_subs work with file types: 

- Excel (.xls, .xlsx), 
- MS Access (.accdb), 
- SQLite (.db, .sqlite),
- Spatial (vector) (.shp, .gdb, .gpkg, etc),


## Use

    any_file = locate_file()
    a_file = locate_file(expected_dir = "~/Desktop/Dir_with_file_a", caption = "Select 'a' file...")
    b_file = confirm_and_locate_file("expected_file.acccdb", locate = TRUE)
    a_table = confirm_and_locate_sub("test.db", "expected_table_in_file_a", locate = TRUE)
    list_subs(a_file)

These are designed to work well with the **readfile** function. For example:
 
    readfile(confirm_and_locate_input(expected_file = "test.db", expected_sub = "test2"))

This will test for the expected inputs of the table (or view) test2 in the sqlite 
database test.db and read them into R. If these aren't found, the user will be prompted 
to select the file and table/view in turn. 

With the above, confirm_and_locate_input() will test to see if the file 'test.db' exists, 
and prompt the user to select an appropriate file if not. It will then test for
a sub (table or view, in this case) named 'test2'. If it does not exist, it will
prompt the user to select from a list of tables and views in the database.
The final selection of file and sub will be passed to readfile.

