# When using RStudio, popup dialog often end up coming in behind the Rstudio window.
# This is very annoying. Solutions is to use Tk, generate a root window, raise it, then
# show the dialog relative to that. This isn't 100% reliable.
# The other option, if using RStudio is to use the Rstudioapi selectFile and selectDirectory
#

# TEMPORARY: Use namespace for this variable
datalocatr_default_use_rstudio_api = FALSE

rstudioapi_pkg_installed_er = function(){
  
  if(!"rstudioapi" %in% installed.packages()) {
    sel_inst = menu(
        choices = c("Yes", "No"),
        title = "rstudioapi package is recommended when using RStudio. Install?"
      )
    
    if(sel_inst == 1) {
      message("installing")
      pacman::p_load(rstudioapi)
    } else {
      message(
        "opting for tcltk selectors for remainder of the session",
        "\n",
        "To use the RStudio file and directory selectors, install the rstdudioapi package manually"
      )
      
      # TODO: Change this to namespace when this is a package
      p = parent.env(environment())
      p[["datalocatr_default_use_rstudio_api"]] = FALSE
    }
   
  }
  
  # confirm install was successful
  if("rstudioapi" %in% installed.packages()){
    return(TRUE)
  } 
  
  return(FALSE)
  
}


rstudio_file_chooser = function(expected_file, 
                                expected_dir, 
                                caption, 
                                filters = NA, 
                                multiple = FALSE,
                                new = FALSE){
  
  # format filters to rstudioapi requirement
  # RStudio api SelectFile uses glob style filers (e.g. R Files (*.R))
  # It only accepts one filter (though that can have several extensions)
  # (e.g.: "name (*.x; *.y; etc)")
  
  if(all(is.na(filters))){
    
    formatted_filters = NA
    
  } else {
    
    fl = filters
    # add extension of expected file to the list, already there
    if(!tools::file_ext(expected_file) == "") {
      fl = c(tools::file_ext(expected_file), fl)
    }
    
    # strip special characters, including "." or "*.", so we can consistently add these
    fl_nopunct = gsub("[[:punct:]]", "", fl, perl = TRUE)
    
    # make sure extensions have leading "*.". Both first element, and successive elements
    fl_starfmt = paste0("*.", gsub("[[:space:]]", " *.", fl_nopunct, perl =TRUE))
    
    # Make sure names are complete....
    fl_names = names(fl)
    if(is.null(fl_names) | length(fl_names) > 1 || fl_names == "") {fl_names = "File Types:"}
    
    # combine name and filter glob
    formatted_filters = paste0(fl_names, " (", paste(fl_starfmt, collapse = " "), ")")
    
  } 
  
  
  selected = rstudioapi::selectFile(
    caption = caption,
    path = file.path(expected_dir, expected_file),
    filter = formatted_filters,
    existing = !new
  )
  
  if(is.null(selected)) selected = "" # for consistency with tk-based chooser
  
  return(selected)
  
} # end rstudio_file_chooser



tk_file_chooser = function(expected_file, 
                           expected_dir, 
                           caption, 
                           filters = NA, 
                           multiple = FALSE,
                           new = FALSE){
  
  
  # Translate arguments and filters to TK's required format
  if(all(is.na(filters))){
    
    formatted_filters = "" # no filter
    
  } else {
    # format filters for tk (as a TCL-list of name = ext, e.g.: "{Excel = *.xlsx} {R = *.R}")
    
    fl = filters
 
    # add extension of expected file to the list, already there
    exp_ext = tools::file_ext(expected_file)
    if(!exp_ext == "") {
      names(exp_ext) = exp_ext
      fl = c(exp_ext, fl)
    }
    
    # make sure extensions have leading dot. Both first element, and successive elements
    fl_pre = lapply(fl, \(x) gsub("[[:punct:]]", " ", x, perl =TRUE)) |>
      lapply(trimws) |>
      lapply(\(x)paste0(".", x)) |>
      lapply(\(x) paste0("{", paste(x, collapse = " "), "}"))
    
    
    # make sure the names of the filters are complete;replace missing names with filter item, stripping the leading dot
    if(is.null(names(fl_pre))) {
      fl_names = sapply(fl, \(x) gsub("[[:punct:]]", "", x[[1]]))
    } else {
      fl_names = names(fl_pre)
      auto_names = lapply(fl, \(x) gsub("[[:punct:]]", "", x[[1]]))
      fl_names[is.na(fl_names) | fl_names == ""] = auto_names[is.na(fl_names) | fl_names == ""]
    }
    
    # make a list in tcl format: "{typeName {extension ?extensions ...?}} {typeName 2 {... }}  
    #to send to tcl/tk function
    # extra {} are required to properly set up tcl/tk list 
    fl_fmt1 = paste0("{{", fl_names, "} ", fl_pre, "}") 
    
    # add an 'all types'; tkgetSaveFile and tkgetOpenFile won't accept single filter type, it seems there is a 2-minimum
    fl_fmt2 = c(fl_fmt1, "{{All Files} {*}}")  
    
    # combine all filters into one string (parsed back out by Tcl/Tk)
    formatted_filters = paste(fl_fmt2, collapse = " ")
    
  } # end if/else isna filters
  
  
  # ATTEMPT TO KEEP THE DIALOG ABOVE RSTUDIO  
  root = tcltk::tktoplevel("width" = 1, "height" = 1)
  on.exit( tcltk::tkdestroy(root) )
  
  tcltk::tkraise(root)
  #tcltk::tkwm.deiconify(root)
  #tcltk::tkraise(root)
  tcltk::tkgrab.set(root)
  tcltk::tkfocus(root)
  tcltk::tkwm.withdraw(root)
  
  if(isTRUE(new)){  #allow new file -- use tkgetSaveFile for this
    
    if(multiple) stop("Mutliple file select (multiple = TRUE) is not possible if new = TRUE")
    
    ## if new file, 
    selected_tcl = tcltk::tkgetSaveFile(   
      parent = root,   
      initialdir = expected_dir, 
      initialfile = expected_file,
      confirmoverwrite = FALSE,
      title = caption,
      filetypes = formatted_filters
    )
    
  } else { 
    
    selected_tcl = tcltk::tkgetOpenFile(   
      parent = root,   
      initialdir = expected_dir, 
      initialfile = expected_file,
      multiple = multiple,
      title = caption,
      filetypes = formatted_filters
    )
    
  }   
  
  selected = tclvalue(selected_tcl)
  
  if(multiple){
    # convert from tcl-list to R-vector
    sel_txt_sub = substr(selected, 2, nchar(selected) - 1) 
    sel_txt_split = strsplit(sel_txt_sub, split = "} {", fixed = TRUE)[[1]] 
    selected = sel_txt_split
  }
  
  tcltk::tkdestroy(root) 
  
  
  return(selected)
  
}






file_chooser = function(expected_file, 
                        expected_dir, 
                        caption, 
                        filters = NA, 
                        multiple = FALSE,
                        new = FALSE, 
                        use_rstudioapi = datalocatr_default_use_rstudio_api,  #only applicable if using RStudio
                        ...) {
  
  if(use_rstudioapi 
     && 
     Sys.getenv("RSTUDIO") == "1" 
     && 
     rstudioapi_pkg_installed_er()) { 
    

    if(multiple) stop("multiple-select is not possible with RStudiO API selectFile. Use use_rstudioapi = FALSE to allow multiple selections")
    
    selected = rstudio_file_chooser(
      expected_file, 
      expected_dir, 
      caption, 
      filters,
      new)  
    
  } else {
      
    selected = tk_file_chooser(
      expected_file, 
      expected_dir, 
      caption, 
      filters,
      multiple,
      new)  
  }
    
  
  return(selected)
  
}





dir_chooser = function(expected_dir, 
                       caption, 
                       use_rstudioapi = datalocatr_default_use_rstudio_api,
                       ...){
  
  if(use_rstudioapi && Sys.getenv("RSTUDIO") == "1" && rstudioapi_pkg_installed_er()){
    
    if(is.na(expected_dir)) expected_dir = ""
    
    selected = rstudioapi::selectDirectory(caption = caption, 
                                           path = expected_dir)
                                           
    if(is.null(selected)) selected = "" # for consistency with tk based chooser
    

  } else {
    
    # ATTEMPT TO KEEP ABOVE RSTUDIO  
    root = tcltk::tktoplevel("width" = 1, "height" = 1)
    on.exit( tcltk::tkdestroy(root) )
    
    tcltk::tkraise(root)
    #tcltk::tkwm.deiconify(root)
    #tcltk::tkraise(root)
    tcltk::tkgrab.set(root)
    tcltk::tkfocus(root)
    tcltk::tkwm.withdraw(root)
    
    selected_tcl = tcltk::tkchooseDirectory(initialdir = expected_dir, 
                                            mustexist = FALSE,
                                            title = caption,
                                            parent = root)
        
        
        
    selected = tclvalue(selected_tcl)
        
        
    tcltk::tkdestroy(root) 
        
  }

  return(selected)
  
}
