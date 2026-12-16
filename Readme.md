# datalocatr (Data Locator)

A set of functions to help confirm and locate data files and sub-elements, such
as excel sheets, database tables, saved-queries or views, spatial layers, etc. 


## Author

- Emil Laurin
- emil.laurin@ec.gc.ca

## Overview

`locate_file()` can be used as a drop-in replacement for `file.choose()`, 
choose.files(). `locate_dir()` is a drop-in repalcement for `dir.choose()`. Both offer
more consistent naming, and a few extra options (such as selecting multiple files).

`datalocatr` also allows easy listing and selection of sub-elements, such as Excel or 
ODS worksheets, or RSQLite or (on Windows) MS Access tables and saved queries/views. 
`list_subs()` can show the available sub elements (sheets, tables,etc),`locate_sub()` 
provides a dialog to select from available sub-elements. locate_input() is a 
combination of `locate_file()` and `locate_sub()` and returns a two-element list
of the file- and sub- selected.

`datalocatr` also provides functions to confirm (and return) a file, directory, 
sub-element, or a full input (file-path and sub-element), and will prompt a user
to find and select if the specified input isn't found. 

Additional file-sub-element methods can be added using `add_datalocatr_sub_type()`,
and providing the appropriate function (and packages). To see supported file types
use `datalocatr_supported_sub_extensions()`


## Functions:

- locate_file:    select a file
- locate_dir:     select a directory
- locate_sub:     a selection list to choose a sub (sheet/layer/view/saved-query), based on those found in the specified file
- locate_input:   select both a file and a sub (table/layer/view/query). 
- list_subs:      show all tables/sheets/layers/views/saved-queries in the selected file. 
- confirm_and_locate_dir:   test for existence of dir; Requests selection if not found or if `awayas_ask = TRUE`
- confirm_and_locate_file:  test for existence of file. Returns file path; Prompts for selection if not found or if `awayas_ask = TRUE`
- confirm_and_locate_sub:   test for existence of a sub within file. Returns sub; Prompts for selection if expected is not found or if `awayas_ask = TRUE`
- confirm_and_locate_input:   tests for both file and sub. Will confirm & locate file and sub, in order. Returns named list file, sub
- add_datalocatr_sub_type:   add a method for listing available sub-elements for a set of file-extensions
- datalocatr_supported_sub_extensions:  show supported file types (file extensions)

locate_sub and list_subs work (out of the box) with file types: 

- Excel (.xls, .xlsx), 
- MS Access (.accdb)   (if appropriate drivers are available),  
- SQLite (.db, .sqlite),
- Spatial (vector) (.shp, .gdb, .gpkg, etc),



## Use

  Use locate_file, locate_dir in the same way one would use file.choose or choose.files or choose.dir.
  use locste_sub to select a sheet, table, or layer in an appropriate file type
  use locate_input to select both a file and sub
  use confirm_and_locate_  functions to generally proceeed if files/subs exist but select them if not (can also be used to pre-select files and subs)
  
    any_file = locate_file()
    a_file = locate_file(dir = "~/Desktop/Dir_with_file_a", caption = "Select 'a' file...")
    
    b_file = confirm_and_locate_file("file.sqlite")
    
    a_table = confirm_and_locate_sub("test/test.xlsx", "Sheet1")   # won't ask if the file / sub(sheet) are found
    a_table = confirm_and_locate_sub("test/test.xlsx", "Sheet1", always_ask = TRUE)   # will ask
    
    list_subs("test/test.xlsx")

## Details

the locate_input and confirm_and_locate_input functions return a data_path object, 
which is effectively a named list of 'file' and 'sub'.

One can use `data_path_exists(file, sub)` to test if the data path points to a valid, 
existing item. 

### Use with readfile 
The data_path objects are designed to work well with the `readfile` function. For example:
 
    readfile(confirm_and_locate_input(file = "test.db", sub = "test2"))

This will test for the expected inputs of the table (or view) test2 in the sqlite 
database test.db and read them into R. If these aren't found, the user will be prompted 
to select the file and table/view in turn. 

With the above, confirm_and_locate_input() will test to see if the file 'test.db' exists, 
and prompt the user to select an appropriate file if not. It will then test for
a sub (table or view, in this case) named 'test2'. If it does not exist, it will
prompt the user to select from a list of tables and views in the database.
The final selection of file and sub will be passed to readfile.

## Examples

```r

# locate_file
  
  # Using a file that (probably) doesn't exist:
  # the selector dialog will start at the file/directory specified, and will pre-select if it exists.
  chosen_file = locate_file(file = "~/Desktop/nosuch.ods",
                            caption = "example of selecting a file")  
  
  # Using packaged example files:
  examples_dir = system.file("extdata", package = "datalocatr")
  
  test_ods = locate_file(file = file.path(examples_dir, "test.ods"))
  
  test_ods
  
  # if the dialog is 'cancel'ed, the returned value would be ""
  
  
# list_subs, and locate_sub (to choose one)
  
  list_subs(test_ods)

  locate_sub(file = test_ods)
 
 
# locate both a file and a sub-element together

  # select a file-type with a sub-element such as .xlsx, .ods, .squlite
  locate_input(dir = examples_dir)
  
  
# confirm a file, and locate on if not found

  # a file that exists will return the filepath
  confirm_and_locate_file(file = file.path(examples_dir, "test.xlsx"))
  
  # a file that doesn't exist
  confirm_and_locate_file(file = "nosuch.file",
                          dir = examples_dir,
                          caption = "for this example, select a file -- any file")

 
  
# confirm and locate both a file, and it's sub-element

  # if both the file and sub exist, it will return the datapath (list of file- and sub-)
  confirm_and_locate_input(file = file.path(examples_dir, "test.xlsx"), 
                           sub = "Sheet1")
  
  # you cal also force the dialog to show, with always_ask = TRUE
    confirm_and_locate_input(file = file.path(examples_dir, "test.xlsx"), 
                           sub = "Sheet1",
                           always_ask = TRUE)
                           
  # if the file or sub don't exist, the user will be prompted to select (each in turn)
  confirm_and_locate_input(file.path(examples_dir, "test.xlsx"), 
                           sub = "NoSuchWorkSheet")
                           
                           

```

