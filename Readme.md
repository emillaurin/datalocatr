# datalocatr (Data Locator)

A set of functions to help confirm and locate data files and sub-elements, such
as excel sheets, database tables, saved-queries or views, spatial layers, etc.

## Author

- Emil Laurin
- emil.laurin@ec.gc.ca


## Functions:

- locate_file         (a wrapper for tk_file chooser, with a few extras such as default directory and raising window to avoid it hiding behind RStudio. )
- list_subs           (show all tables/sheets/layers/views/saved-queries in a given Excel, Access, SQLite or Spatial (vector) file)
- locate_sub          (a selection list to choose a sub (sheet/layer/view/saved-query))
- locate_input       (select both a file and a sub --table/layer/view/query-- and returns a named list with file and sub)
- locate_dir          (select a directory)
- confirm_and_locate_file   (tests for existence of file. Returns file path or FALSE)
- confirm_and_locate_sub    (tests for existence of a sub, within 'file'. Returns sub name or FALSE)
- confirm_and_locate_inputs  (combination of confirm_and_locate_file and confirm_and_locate_sub. Will confirm & locate them in order)


## Use

    a_file = locate_file(default_dir = "~/Desktop", caption = "Select a file...")
    b_file = confirm_and_locate_file("expected_file.acccdb", locate = TRUE)
    a_table = confirm_and_locate_sub("test.db", "expected_table", locate = TRUE)


These are designed to work well with the **readfile** function. For example:
 
    readfile(confirm_and_locate_inputs("test.db", "test2"))

This will test for the expected inputs of the table (or view) test2 in the sqlite 
database test.db and read them into R. If these aren't found, the user will be prompted 
to select the file and table/view in turn. 

With the above, confirm_and_locate_inputs() will test to see if the file 'test.db' exists, 
and prompt the user to select an appropriate file if not. It will then test for
a sub (table or view, in this case) named 'test2'. If it does not exist, it will
prompt the user to select from a list of tables and views in the database.
The final selection of file and sub will be passed to readfile.

