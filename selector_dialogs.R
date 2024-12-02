# When using RStudio, popup dialogs often end up coming in behind the Rstudio window.
# This is very anoying. Solutions like tkraise help, but not always.
# The best option, if using RStudio is to use the Rstudioapi selectFile and selectDirectory
# 
# This will set a generic file_chooser and dir_chooser based on whether or not the session
# is being run in Rstudio. 
#
# Eventually, these should be hidden from the user (when moving to a package, for example)


if(Sys.getenv("RSTUDIO") == 1){
  
  
  file_chooser = function(file_caption, expected_file, expected_dir, filt_typ_ext, new) {
    
    selected = rstudioapi::selectFile(
      caption = file_caption,
      label = file_caption,
      path = expected_dir,
      filter = filt_typ_ext,
      existing = !new
    )
    
    if(is.null(selected)) selected = "" # for consistency with tk based chooser
    
    return(selected)
    
  }
  
  
  dir_chooser = function(expected_dir, dir_caption){
    
    selected = rstudioapi::selectDirectory(caption = dir_caption,
                                label = dir_caption,
                                path = expected_dir)
    
    if(is.null(selected)) selected = "" # for consistency with tk based chooser
    
    return(selected)
    
  }
  
  
} else {
  
  
  file_chooser = function(file_caption, expected_file, expected_dir, filt_typ_ext, new){
    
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
  
  
  dir_chooser = function(expected_dir, dir_caption){
    
    root = tcltk::tktoplevel("width" = 1, "height" = 1)

    tcltk::tkraise(root)
    
    Selected_Dir = tcltk::tkchooseDirectory(initialdir = expected_dir, 
                                            mustexist = FALSE,
                                            title = dir_caption,
                                            parent = root)
    
    
    
    Selected_Dir = tclvalue(Selected_Dir)
    
    
    tcltk::tkdestroy(root) 
    
  }
  
  
}
