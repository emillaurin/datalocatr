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
# With the above, confirm_and_locate will test to see if the file 'test.db' exists, 
# and prompt the user to select an appropriate file if not. It will then test for
# a sub (table or view, in this case) named 'test2'. If it does not exist, it will
# prompt the user to select from a list of tables and views in the database.
# The final selection of file and sub will be passed to readfile.
#
# Ultimately, it will be a simple test of the input with prompts to select if required.
#
# 
# locate_file = function(caption = NA, expected_file = "", expected_dir = "", multiple = FALSE, filters = NA,  new = FALSE )
# locate_dir = function(caption = "select directory", expected_dir = "")
# locate_sub = function(file, caption = NA){
# locate_input = function(caption = NA, file_caption = caption, sub_caption = caption)
#
# confirm_and_locate_dir = function(expected_dir = "", caption = "select directory", dir_caption = caption)
# confirm_and_locate_file = function(expected_file, caption = NA, file_caption = caption)
# confirm_and_locate_input = function(expected_file = "", expected_sub = NA, caption = NA, file_caption = caption, sub_caption = caption)
#


  ################################################################################
  # Source relevant modules. Path differs if script is run interactively or 
  # if it was sourced by another script. 
  
  script_dir = utils::getSrcDirectory(function(dummy) {dummy})
  
  if(script_dir == ""){
    # The script is running it interactive. Paths are relative. Use . to construct proper paths
    script_dir = "."
  } 
    

  ## list_subs (required for helpers for opening files to reveal sub-elements -- tables, layers, queries, sheets )
  source(file.path(script_dir, "R", "list_subs.R"))
  
  ## file and directory selectors better for use with RStudio
  source(file.path(script_dir, "R", "selector_dialogs.R"))
  
  ## s3 oop class and methods for a 'data_path', describing located data
  source(file.path(script_dir, "R", "S3_data_path.R"))

  ## list selector dialog
  source(file.path(script_dir, "R", "tk_list_dialog.R"))
  
  
## Internal Helpers
  
  try_parent_dir_if_non_existent = function(x) {
    ## Handle missing or non-existent expected_dir
    # work up recursively until we have a directory that exists
    depth = sum(unlist(gregexpr("(/)|(\\\\)", x)) > 0)
    while(!dir.exists(x) & !x %in% c(".", "") & depth > 0) {
      message(paste("dir:", x, "not found. Trying one level higher"))
      x = dirname(x)
      depth = depth - 1
    }
    return(x)
  }
  

################################################################################
#' locate_file
#'
#' @param expected_file (optional) a default file 
#' @param caption (optional) a custom caption for the file selector
#' @param expected_dir (optional) a default directory  
#' @param multiple TRUE/FALSE, whether to allow multiple file selections
#' @param filters file-type filters. Can be either of two formats: a named list or 
#' @param new 
#' @param ... 
#'
#' @return  chr() path to selected file or ""
#' @export
#'
#' @details 
#'  filters can be specified in two forms:
#'  Option 1: name = space-separated extensions
#'   filters = c("Text" = ".txt .md", 
#'                CSV = ".csv", 
#'                Excel = ".xlsx .xls")  
#'   
#'   # Option 2: a (named) list of vectors of extensions: 
#'   filters = list(Text = c(".txt", ".md"), 
#'                  CSV = ".csv", 
#'                  "Open Doc" = c("ods", ".fods"))
#'                  
#'  Note that the leading "." for extensions is optional
#' 
#' @examples
#' locate_file(caption = "select a file")
#' locate_file(filters = c("Text" = ".txt, .md", CSV = ".csv", OpenDocSpreadsheet = ".ods .fods"))
#' 
#' 
#' locate_file(expected_file = "test.R", 
#'             filters = list(test = ".test", text = c(".txt", ".md"), 
#'             Excel = c("xlsx", "xls"), "Open Doc" = c(".ods", "fods"), CSV = ".csv"))
#'             
locate_file = function(expected_file = "",
                       caption = NA, 
                       expected_dir = "", 
                       multiple = FALSE, 
                       filters = NA,  # named list of extensions e.g. c(Excel = ".xls .xlsx", csv = ".csv", text = ".txt .md")
                       new = FALSE,
                       ...) {
  
  # TEPORARY Transition Help. TODO: Remove after a few months
  if("default_file" %in% ...names()){
    warning("datalocatr has been updated. Use expected_file instead of default_file")
    expected_file = list(...)[["default_file"]]
  }
  
  if("default_dir" %in% ...names()){
    warning("datalocatr has been updated. Use expected_dir instead of default_dir")
    expected_dir = list(...)[["default_dir"]]
  }
  
  
  stopifnot(new %in% c(TRUE, FALSE))
  if(length(expected_dir) > 1) stop("expected_dir cannot be a list: ", expected_dir)
  if(length(expected_file) > 1) stop("expected_file cannot be a list: ", expected_file)
  
  
  ## Defaults ----
  if(is.na(expected_file)) expected_file = ""
  
  # Move any leading path in expected_file to expected_dir, unless it was also specified, in which case expected_dir takes precedence
  if(is.na(expected_dir) | expected_dir == "") {
    expected_dir = dirname(expected_file) 
  }
  if(expected_dir == "") expected_dir = getwd()
  expected_file = basename(expected_file) 
  
  ## Handle missing or non-existent expected_dir
  expected_dir = try_parent_dir_if_non_existent(expected_dir)
  
  
  if(is.na(caption)){

    caption = paste0(
      na.omit(c("Locate",
              ifelse(new, "(new)", ""),
              "file",
              ifelse(expected_file != "",  paste0("'", expected_file, "'"), "")
              )
      ),
      collapse = " "
    )
  }
    
  
  Selected_File = file_chooser(expected_dir = expected_dir, 
                               expected_file = expected_file,
                               caption = caption,
                               filters = filters,
                               multiple = multiple,
                               new = new,
                               ...)

  return(Selected_File)

}




#' locate_dir
#'
#' @param expected_dir 
#' @param caption 
#' @param ... other arguments to be passed to the dir chooser. Currently only 'use_rstudioapi' to force use of rstudioapi 
#'
#' @return
#' @export
#'
#' @examples
locate_dir = function(expected_dir = "",
                      caption = "select directory", 
                      ...){
  
  # TEPORARY Transition Help. TODO: Remove after a few months
  if("default_dir" %in% ...names()){
    warning("datalocatr has been updated. Use expected_dir instead of default_dir")
    expected_dir = list(...)[["default_dir"]]
  }
  
  if(is.na(expected_dir) | expected_dir == "") expected_dir = getwd() 
  
  ## Handle missing or non-existent expected_dir
  expected_dir = try_parent_dir_if_non_existent(expected_dir)

  dir_chooser(expected_dir = expected_dir, 
              caption = caption,
              ...)

}


# wrapper for Windows terminology
locate_folder = function(...){ locate_dir(...) }


################################################################################
confirm_and_locate_dir = function(expected_dir = "", 
                                  caption = "select directory", 
                                  dir_caption = caption,
                                  ...){
  
  if(!is.na(expected_dir) && dir.exists(expected_dir)) return(expected_dir)
  
  locate_dir(expected_dir = expected_dir, caption = dir_caption, ...)
  
}


################################################################################
locate_sub = function(file, caption = NA, 
                      warn = TRUE,
                      multiple = FALSE,
                      expected_sub = NA, 
                      always_ask = FALSE, 
                      ...){
  
  stopifnot(is.character(file) && length(file) == 1)
  
  if(is.na(caption)) caption = paste("Select sub (table/sheet/layer/query/view)")
  
  if(!file.exists(file)) stop(paste0("file: '", file, "' not found"))
  
  subs_in_file = list_subs(file, warn = warn)
  
  if(length(subs_in_file) == 0 & !always_ask) {
    #if(warn) warning("No subs in ", file)
    return(NA)
  }
  
  selected_sub = tk_list_dialog(choices = subs_in_file, 
                                multiple = multiple,
                                preselect = expected_sub,
                                title = caption)
  
  return(selected_sub)
  
}


# wrapper with alternate name
locate_table = function(...) { locate_sub(...) }


################################################################################
confirm_and_locate_file = function(expected_file, 
                                   caption = NA,
                                   file_caption = caption,
                                   always_ask = FALSE,
                                   ...){
  # returns file path or FALSE if it cannot be confirmed
  
  expected_file = as.character(expected_file)
  file_exists = file.exists(expected_file)
  if(is.na(caption)){
    caption = ifelse(file_exists,
                     paste("Please Confirm file:", expected_file),
                     paste(expected_file, "not found. Please locate it!")
    )
  }
  
  if(!file_exists | always_ask) {
    
    confirmed = locate_file(caption = file_caption,
                            expected_dir = dirname(expected_file),
                            expected_file = basename(expected_file),
                            new = FALSE)
    
  }  else {
    
    confirmed = expected_file
    
  }
  
  if(confirmed == "") confirmed = FALSE
  return(confirmed)
  
}
 


################################################################################
confirm_and_locate_sub = function(file, 
                        expected_sub = NA,
                        caption = NA,
                        always_ask = FALSE,
                        ...){

  if(!file.exists(file)) stop("file: '", file, "' not found. Use confirm_and_locate_input() to locate both the file and sub")

  available_subs = list_subs(file)
  if(length(available_subs) == 0) available_subs = ""  # TODO: maybe stop? maybe warn?
  
  if(expected_sub %in% available_subs) {  
    
    found = TRUE
    
    if(is.na(caption)) {
      caption = paste0("Please confirm Table/Sheet/Query: '", expected_sub)
    }
    
  } else {
    
    found = FALSE 
    
    if(is.na(caption)) {
      caption = paste0("Table/Sheet/Query: '", expected_sub,
                       "' not found in '", file, "'.\nPlease select one of the existing:")
    }
    
  } 
  
  
  if(always_ask | !found) {
    
    located_sub = tk_list_dialog(choices = available_subs, 
                                 multiple = FALSE,
                                 preselect = expected_sub,
                                 title = caption)
    
    # if user cancels table-select, it will return "". Set to NA for consistency
    if(!is.na(located_sub) && located_sub  == "") located_sub = NA
    
    return(located_sub)
    
  } else {
    
    return(expected_sub) # which has been found/confirmed
  
  }
  
}

# wrapper for alternate name
confirm_and_locate_table = function(...) { confirm_and_locate_sub(...) }

################################################################################
locate_input = function(expected_file = NA,
                        caption = NA, 
                        file_caption = caption, 
                        sub_caption = caption, 
                        always_ask = FALSE,
                        multiple = FALSE,  # applicable to subs
                        warn = FALSE,
                        ...){
  
  selected_file = locate_file(expected_file = expected_file,
                              caption = file_caption, 
                              multiple = FALSE,  # cannot handle >1 file and subs
                              ...)
  available_subs = list_subs(selected_file, warn = warn)
  
  if(length(available_subs) > 0 | always_ask){
    
    selected_sub = locate_sub(file = selected_file,
                              caption = sub_caption,
                              multiple = multiple,
                              ...)
    
  } else {
    
    selected_sub = NA
    
  }
  
  
  # allow returning list with multiple data_paths (one file, many subs)
  if(multiple == TRUE){
    
    
    dp = list()
    for(i in 1:length(selected_sub)){
      
      dp[[i]] = data_path(selected_file, selected_sub[[i]])
      
    }
    
  } else {
    
    dp = data_path(file = selected_file, sub = selected_sub)
    
  }
    
    
  return(dp)
  
}

################################################################################
confirm_and_locate_input = function(expected_file = "", 
                          expected_sub = NA,
                          caption = NA,
                          file_caption = caption,
                          sub_caption = caption,
                          always_ask = FALSE,
                          ...){
  
  confirmed_file = confirm_and_locate_file(expected_file, 
                                      file_caption = file_caption,
                                      always_ask = always_ask,
                                      new = FALSE,   # Not appropriate for confirm_
                                      ...)
  
  if(confirmed_file == FALSE | confirmed_file == "") return(FALSE)
  
  confirmed_sub = confirm_and_locate_sub(confirmed_file, expected_sub, 
                                    caption = sub_caption,
                                    always_ask = always_ask,
                                    ...)
  
  return(data_path(file = confirmed_file, sub = confirmed_sub))
  
}

