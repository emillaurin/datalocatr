# datalocatr (Data Locator)

A set of functions to help confirm and locate data files and sub-elements, such
as excel sheets, database tables, saved-queries or views, spatial layers, etc. 


## Author

- Emil Laurin
- emil.laurin@fastmail.com; emil.laurin@ec.gc.ca


## Overview

datalocatr provides dialogs for selecting directories, files and sub-elements, 
such as Excel or ODS worksheets, or RSQLite or (on Windows) MS Access tables 
and saved queries/views. The accessible sub-elements is extensible as well.

- `locate_file()` can be used as a drop-in replacement for `file.choose()`, and
`choose.files()`. It offers offer more consistent naming, and a few extra options 
(such as file-type filters and selecting multiple files).
- `locate_dir()` is a drop-in replacement for `dir.choose()`. 
- `list_subs()` can show the available sub elements (sheets, tables, etc) for a file 
- `locate_sub()` can be used to select a sub-element
- `locate_input()` can be used to select both a file- and a sub-element (sheet, table, layer),
if appropriate for the file type.
- confirm_and_locate functions, `confirm_and_locate_dir()`, `confirm_and_locate_file()`,
`confirm_and_locate_sub()` and `confirm_and_locate_input()` can be used
to automate verifying and returning an expected file/sub-element if they exists, and
prompting the user to find select them if they were not found.


Additional file-sub-element methods can be added using `add_datalocatr_sub_type()`,
to specify the appropriate function (and packages). To see supported file types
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
- Spatial (vector) (.shp, .gdb, .gpkg, etc, supported by the `sf` package),


## Installation

To install from github:
  
``` r
# install.packages("devtools")
devtools::install_github("https://github.com/emillaurin/datalocatr")
```


## Use

- Use `locate_file()` and, `locate_dir()` in the same way one would use `file.choose()` or `choose.files()` or `choose.dir()`.
- use `locate_sub()` to select a sheet, table, or layer in an appropriate file type
- use locate_input() to select both a file and sub (each in turn)
  + this is perhaps the most useful piece of datalocatr
- use `confirm_and_locate_`  functions to automate scripts with file or sub-elements that should exist,
  with the fallback of a dialog requesting the user locate if they don't
  
See examples for more.
    
## Details

locate_file, locate_dir return a character file-path or "" if nothing is selected.
The path returned is the absolute. The confirm_and_locate_ variants will return a
character vector of the specified path, in the same format provided (relative or absolute).
If the file or directory is not found, the path selected by the user is absolute (or "").


The locate_input and confirm_and_locate_input functions return a (s3) data_path object, 
which is effectively a two-element named list of 'file' and 'sub'.

One can use `data_path_exists(file, sub)` to test if the data path points to a valid, 
existing item. 


## Examples

```r

# locate a directory

  locate_dir(caption = "choose a directory")


# locate_file
  
  locate_file(caption = "choose a file")
  
  # locating a file, the selector dialog will start at the file/directory specified and will pre-select if it exists.
  chosen_file = locate_file(file = "~/Desktop/nosuch.ods",
                            caption = "example of selecting a file")  
  chosen_file
  
  # Using package example files:
  examples_dir = system.file("extdata", package = "datalocatr")
  
  
  test_ods = locate_file(file = "test.ods", dir = examples_dir)
  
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
    confirm_and_locate_input(file = "test.xlsx",
                             dir = examples_dir,
                             sub = "Sheet1",
                             always_ask = TRUE)
                           
  # if the file or sub don't exist, the user will be prompted to select (each that is missing, in turn)
  confirm_and_locate_input(file.path(examples_dir, "test.xlsx"), 
                           sub = "NoSuchWorkSheet")
                           
                           

```

