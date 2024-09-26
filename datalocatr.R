# locate-data
# 
# A set of functions to help confirm and locate data files and sub-elements, such
# as excel sheets, database tables, saved-queries or views, spatial layers, etc.
#
#
# Functions:
#
# locate_file         (a wrapper for tk_file chooser, with a few extras such as default directory and raising window to avoid it hiding behind RStudio. )
# locate_dir          (select a directory)
# locate_sub          (a selection list to choose a sub (sheet/layer/view/saved-query))
# locate_input        (select both a file and a sub --table/layer/view/query-- and returns a named list with file and sub)
# list_subs           (show all tables/sheets/layers/views/saved-queries in a given Excel, Access, SQLite or Spatial (vector) file)
# confirm_and_locate_dir    (test for existence of dir --folder--. Returns dir or )
# confirm_and_locate_file   (tests for existence of expected_file. Returns file path; Prompts for selection if expected is not found)
# confirm_and_locate_sub    (tests for existence of a expected_sub, within expected_file. Returns sub; Prompts for selection if expected is not found)
# confirm_and_locate_input  (combination of confirm_and_locate_file and confirm_and_locate_sub. Will confirm & locate expected_file and expected_sub, in order. Returns list(file, sub))
#
#
# These are designed to work well with the readfile function.
#
# For example:
#  
# readfile(confirm_and_locate_input("test.db", "test2")) 
# 
# With teh above, confirm_and_locate will test to see if the file 'test.db' exists, 
# and prompt the user to select an appropriate file if not. It will then test for
# a sub (table or view, in this case) named 'test2'. If it does not exist, it will
# prompt the user to select from a list of tables and views in the database.
# The final selection of file and sub will be passed to readfile.
#
# Ultimately, it will be a simple test of the input with prompts to select if required.
#
#

################################################################################
# Use which tk_list_dialog, which is a customized version of tk_select.list(), 
# but fall back to tk_select.list if necessary
script_dir = utils::getSrcDirectory(function(dummy) {dummy})

if(script_dir == ""){
  # Must be running it interactive
  tryCatch(source("tk_list_dialog_custom.R"),
           error = function(e){ 
             # simply use the built-in 
             tk_list_dialog = function(...) {tcltk::tk_select.list(...)}
           }
  )
} else {
  # likely sourced from another script
  tryCatch(source(file.path(script_dir, "tk_list_dialog_custom.R")),
           error = function(e){ 
             # simply use the built-in 
             tk_list_dialog = function(...) {tcltk::tk_select.list(...)}
           }
  )
}

################################################################################
locate_file = function(expected_file = "",
                       expected_dir = "", 
                       caption = NA, file_caption = caption, 
                       multi = FALSE, 
                       filters = NA,  # named list of extensions e.g. c(Excel = ".xls .xlsx", csv = ".csv", text = ".txt .md")
                       default_extension = NA,
                       new = FALSE ) {
  
  if(length(expected_dir) > 1) stop("expected_dir cannot be a list: ", expected_dir)
  if(length(expected_file) > 1) stop("expected_file cannot be a list: ", expected_file)
  

  if(all(is.na(filters))){
    
    filt_typ_ext = "" # no filter
    
  } else {
    
    fl = filters
    # add extension of expected file to the list, already there
    if(!tools::file_ext(expected_file) == "") {
      fl = c(tools::file_ext(expected_file), fl)
    }
    
    # make sure extensions have leading dot
    fl[substr(fl, 0, 1) != "."] = paste0(".", fl[substr(fl, 0, 1) != "."])
    
    # make sure the names of the filters are complete;replace missing names with filter item, stripping the leading dot
    if(is.null(names(fl))) {
      names(fl) = gsub("^\\.", "", fl)
    } else {
      names(fl)[is.na(names(fl)) | names(fl) == ""] = gsub("^\\.", "", fl[is.na(names(fl)) | names(fl) == ""])
    }

    # make a list in format "list {typeName {extension ?extensions ...?}} {typeName 2 {... }}  to send to tcl/tk function
    # extra {} are req. to properly set up tcl/tk list 
    filt_typ_ext = paste0("{", names(fl), "} ", "{", fl, "}") 
    
    # add an 'all types'; tkgetSaveFile and tkgetOpenFile won't accept single filter type, it seems there is a 2-minimum
    filt_typ_ext = c(filt_typ_ext, "{all files} { * }")  
    
    # Helpfully, append extension from filters to expected file if none provided
    if(new & tools::file_ext(expected_file) == "")expected_file = paste0(expected_file, fl[[1]])  #first in list
  }
  
  #print(filt_typ_ext) # debug
  if(is.na(expected_dir) | expected_dir == "" ) expected_dir = getwd()
  if(is.na(expected_file) | expected_file == "")
  if(is.na(file_caption)) file_caption = paste0("Select ", ifelse(new, "(new) ", ""), "file ", ifelse(expected_file != "", paste0("[", expected_file, "]"), ""))
  
  
  root = tcltk::tktoplevel("width" = 1, "height" = 1)
  tcltk::tkraise(root)
  
  # a low level approach
 
  if(isTRUE(new)){
    ## if new file, 
    Selected_File_Tcl = tcltk::tkgetSaveFile(   
      parent = root,   
      initialdir = expected_dir, 
      initialfile = expected_file,
      title = file_caption,
      filetypes = filt_typ_ext
    )
    
  } else {
    ## if existing file (new = false)
    Selected_File_Tcl = tcltk::tkgetOpenFile(   
      parent = root,   
      initialdir = expected_dir, 
      initialfile = expected_file,
      title = file_caption,
      filetypes = filt_typ_ext
    )
    
  }
  
    
  Selected_File = tclvalue(Selected_File_Tcl)
  
  tcltk::tkdestroy(root) 
  
  return(Selected_File)

}



################################################################################
locate_dir = function(expected_dir = "", caption = "select directory", dir_caption = caption){
  
  
  root = tcltk::tktoplevel("width" = 1, "height" = 1)
  
  Selected_Dir = tcltk::tkchooseDirectory(initialdir = expected_dir, 
                                          mustexist = FALSE,
                                          title = dir_caption,
                                          parent = root)
  
  tcltk::tkraise(root)
  
  Selected_Dir = tclvalue(Selected_Dir)
  
  Sys.sleep(1)
  tcltk::tkdestroy(root) 
  return(Selected_Dir)
  
}


# wrapper for Windows terminology
locate_folder = function(...){ locate_dir(...) }

################################################################################
confirm_and_locate_dir = function(expected_dir = "", caption = "select directory", dir_caption = caption){
  
  if(!is.na(expected_dir) && dir.exists(expected_dir)) return(expected_dir)
  
  locate_dir(expected_dir = expected_dir, caption = dir_caption)
  
}

################################################################################
list_subs = function(file, warn = TRUE){
  
  file_extension = tolower(tools::file_ext(file))
  
  stopifnot(is.character(file) && length(file) == 1)
  if(file_extension == "csv"){ return(NULL)}  # no sub; no warning necessary for csv
  if(file_extension %in% c("xls", "xlsx", "xlsm")){
    
    if(!"readxl" %in% installed.packages()) {
      print("Installing readxl")  
      install.packages("readxl")
    }
    
    Tables = readxl::excel_sheets(file)
    
    return(Tables)  
    
  }
  
  if(file_extension %in% c("gpkg", "shp", "spatialite", "kml", "kmz", "nc4", "grb", "gdb", 
                           "ntf", "osm", "geojson", "gml",
                           "gpx", "vct", "vdc", "dlg", "tab", "dat", "id", "map", "ind",
                           "vmds", "sl3", "sfx", "dwf", "dwg", "dxf", "dem", "hdf")) {
  
    if(!"sf" %in% installed.packages()) {
      print("Installing sf")  
      install.packages("sf")
    }
    
    Tables = sf::st_layers(file)$name
    
    return(Tables)  
    
  }
  
  if(file_extension %in% c("db", "sqlite")){
    
    if(!"RSQLite" %in% installed.packages()) {
      print("Installing RSQLite")  
      install.packages("RSQLite")
    }
    
    tryCatch({db = RSQLite::dbConnect(RSQLite::SQLite(), file)},
             warning = function(w){
               print(paste("Unnable to Connect to database:", file))
               print("Check that the file path is correct")
               stop("Unnable to Connect to database:", file)
             })
    
    
    Tables = RSQLite::dbListTables(db)
    
    RSQLite::dbDisconnect(db)
    
    return(Tables)  
    
  }
  
  if(file_extension == "accdb"){
    
    if(!"RODBC" %in% installed.packages()) {
      print("Installing RODBC")  
      install.packages("RODBC")
    }
    
    tryCatch({db = RODBC::odbcConnectAccess2007( file )},
             warning = function(w){
               print(paste("Unnable to Connect to database:", file))
               print("Check that the file path is correct")
               print("Check that you have the 64 bit MS Access Drivers Installed")
               print("The Drivers can be downloaded from: https://www.microsoft.com/en-us/download/details.aspx?id=54920")
               stop("Unnable to Connect to database:", file)
             })
    
    
    Tables = subset(RODBC::sqlTables(db), TABLE_TYPE %in% c("TABLE", "VIEW"))[["TABLE_NAME"]]
    RODBC::odbcClose(db)
    
    return(Tables)  
  }
  
  
  # Not working with a file-type configured
  if(warn) message(paste("No subs (Table/Sheet/Layer/View/Query) found in", file))
  return(NULL)

}

################################################################################
locate_sub = function(file, caption = NA, sub_caption = caption){
  
  stopifnot(is.character(file) && length(file) == 1)
  
  if(is.na(sub_caption)) sub_caption = paste("Select Table/Layer/Query/View")
  
  if(!file.exists(file)) stop(paste0("file '", file, "' not found"))
  
  Tables =  list_subs(file)
  if(is.null(Tables)) return(NA)
  
  
  Selected_Table = tk_list_dialog(choices = Tables, 
                                  multiple = FALSE,
                                  preselect = FALSE,
                                  title = sub_caption)
  
  return(Selected_Table)
  
}


# wrapper with alternate name
locate_table = function(...) { locate_sub(...) }


################################################################################
confirm_and_locate_file = function(expected_file, 
                                   caption = NA,
                                   file_caption = caption){
  # returns file path or FALSE if it cannot be confirmed
  
  if(!file.exists(expected_file)) {
    
    if(is.na(file_caption)) file_caption = paste(expected_file, "not found. Please locate it!")
    
    Conf_File = locate_file(caption = file_caption,
                       expected_dir = dirname(expected_file),
                       expected_file = basename(expected_file))
    
    # if the user cancels locating, it will return "", set to FALSE for consistent output
    # if(Conf_File == "") conf-file = FALSE  # TBD. "" may still be acceptable in this case
    
  } else {
    
    Conf_File = expected_file
    
  }
  
  return(Conf_File)
  
}
  

################################################################################
confirm_and_locate_sub = function(file, 
                        expected_sub = NA,
                        caption = NA,
                        sub_caption = caption){

  if(!file.exists(file)) stop("file: ", file, " not found")
  
  if(expected_sub %in% list_subs(file)) {
      
      return(expected_sub)
      
  }  
  
  if(is.na(sub_caption)) {
    sub_caption = paste0("Table/Sheet/Query: '", expected_sub, "' not found in '", file, "'.\nPlease select one of the existing:")
  }
  
  Located_Sub = locate_sub(file, caption = sub_caption)
  # if user cancels table-select, it will return "". Set to FALSE for consistency
  # if(located_table == "") located_table = FALSE  # TBD. "" may still be acceptable in this case
  return(Located_Sub)
  
}

# wrapper for alternate name
confirm_and_locate_table = function(...) { confirm_and_locate_sub(...) }

################################################################################
locate_input = function(caption = NA, file_caption = caption, sub_caption = caption){
  
  Sel_File = locate_file(file_caption = file_caption)
  
  Sel_Sub = locate_sub(file = Sel_File,
                           sub_caption = sub_caption)
  
  return(list(file = Sel_File, sub = Sel_Sub))
  
}

################################################################################
confirm_and_locate_input = function(expected_file = "", 
                          expected_sub = NA,
                          locate=TRUE,
                          caption = NA,
                          file_caption = caption,
                          sub_caption = caption){
  
  Conf_File = confirm_and_locate_file(expected_file, file_caption = file_caption)
  
  if(Conf_File == FALSE) return(FALSE)
  
  Conf_Sub = confirm_and_locate_sub(Conf_File, expected_sub, sub_caption = sub_caption)
  
  return(list(file = Conf_File, sub = Conf_Sub))
  
}


################################################################################
# Catch any left-over code using old naming ------------


confirm_and_locate_inputs = function(...){
  warning("confirm_and_locate_inputs has been renamed to confirm_and_locate_input (singular). Please update your code")
  confirm_and_locate_input(...)
}

select_inputs = function(...){
  warning("select_inputs has been renamed to locate_input. Please update your code")
  locate_inputs(...)
}

select_sub = function(...){
  warning("select_sub has been renamed to locate_sub. Please update your code")
  locate_sub(...)
}

select_table = function(...){
  warning("select_table has been renamed to locate_table. Please update your code")
  locate_table(...)
}

select_input = function(...){
  # singular form
  warning("select_input has been renamed to locate_input. Please update your code")
  locate_input(...)
}

select_file = function(...){
  warning("select_file has been renamed to locate_file. Please update your code")
  locate_file(...)
}

