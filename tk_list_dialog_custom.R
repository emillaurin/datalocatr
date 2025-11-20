# A custom list dialog -- a touch nicer looking that then defaults. 
#

library(tcltk)

tk_list_dialog = function(choices, 
                          preselect = NULL, 
                          multiple = FALSE, 
                          title = "",
                          label_header = "Select from the list",
                          theme = NULL){

  # much of this is taken from the original tk_select.list
  
  limit_between = function(x, min, max){
    
    min(max, max(x, min))
    
  }
  
  # assume character height of 8px
  win_width = limit_between(max(nchar(choices))*8,  200, 500)
  win_height = limit_between(length(choices)*10, 200, 500) 
  
  
  
  
  min(500, max(nchar(choices)*8, 100))
  
  if(is.null(title) | is.na(title)) title = ""
  stopifnot("mutliple must be TRUE or FALSE"=is.logical(multiple))
  
  # for fun, allow selecting tk theme; revert to previous after
  old_theme = as.character(tcl('ttk::style', 'theme', 'use'))
  if(!is.null(theme)){
    themes = as.character(tcl("ttk::style", "theme", "names"))
    selected_theme = match(theme, themes)
    if(!is.na(selected_theme))  tcl("ttk::style", "theme", "use", themes[[selected_theme]])
  }
  on.exit({tcl("ttk::style", "theme", "use", old_theme);  tcltk::tkdestroy(list_dialog)})


  select_mode = if(multiple) "multiple" else "single"
  
  tcl_choices = tcltk::tclVar()
  tcltk::tclObj(tcl_choices) = choices
  
  
  list_dialog = tcltk::tktoplevel(
    height = win_height,
    width = win_width
  )
  tcltk::tktitle(list_dialog) = title
  
  oldmode = tcltk::tclServiceMode(FALSE) # pause Tcl event servicing while we set-up
  tcltk::tkwm.withdraw(list_dialog) 
  tcltk::tkwm.minsize(list_dialog, win_width, win_height)
  
  tcltk::tkgrab.set(list_dialog)
  tcltk::tkfocus(list_dialog)
  tcltk::tkraise(list_dialog)
  
  # Functions (in R, these need to be defined before specified in the tk widgets)
  selection_made = function(){
    sel_index = as.integer(tcltk::tkcurselection(lstbox)) + 1L # Convert to R, interger and from 0-index to 1-index
    selection <<- choices[sel_index]   
    
    tcltk::tkgrab.release(list_dialog)
    tcltk::tkdestroy(list_dialog)
    
  }
  
  cancel_made = function(){
    tcltk::tkgrab.release(list_dialog)
    tcltk::tkdestroy(list_dialog)
  }
  
  # Define tk widgets -------
  lbl_title = tcltk::ttklabel(parent=list_dialog, text = title)
  lbl_select = tcltk::ttklabel(parent=list_dialog, text = label_header)
  lstfrm = tcltk::ttkframe(parent=list_dialog) 
  lstbox = tcltk::tklistbox(parent=lstfrm,   
                     height = if(length(choices) <= 15) length(choices) + 1 else 15,
                     listvariable = tcl_choices,
                     selectmode = select_mode,
                     yscrollcommand = function(...)tkset(lstscrly,...),
                     xscrollcommand = function(...)tkset(lstscrlx,...)) 
  lstscrly = tcltk::ttkscrollbar(parent=lstfrm, 
                        command = function(...)tkyview(lstbox, ...))
  lstscrlx = tcltk::ttkscrollbar(parent=lstfrm, 
                                 orient = "horizontal",
                                command = function(...)tkxview(lstbox, ...))
  btnfrm = tcltk::ttkframe(parent=list_dialog) 
  btnok = tcltk::ttkbutton(parent=btnfrm, text = "OK", command  = selection_made)
  btncancel = tcltk::ttkbutton(parent=btnfrm, text = "Cancel", command  = cancel_made)
  
  # Grid (place widgets) -------------
  tcltk::tkgrid(lbl_title, column = 0, row = 0, sticky="nw", padx=5, pady = 5)
  tcltk::tkgrid(lbl_select, column = 0, row = 1, sticky="ew", padx=5, pady = 5)
  tcltk::tkgrid(lstfrm, column = 0, row = 2, sticky="nwes", padx=5, pady = 5)
    tcltk::tkgrid(lstbox, column = 0, row = 0, sticky="nwes")
    tcltk::tkgrid(lstscrly, column = 1, row=0, sticky="ns")
    tcltk::tkgrid(lstscrlx, column = 0, row=1, sticky="ew")

  tcltk::tkgrid(btnfrm, column = 0, row=3, sticky = "swe")
    tcltk::tkgrid(btnok, column = 0, row = 0, stick="ew", padx=5, pady = 5)
    tcltk::tkgrid(btncancel, column = 1, row = 0, sticky="ew", padx=5, pady = 5)
  
  # Weights to handle resize properly
    tcltk::tkgrid.columnconfigure(list_dialog, 0, weight = 1, minsize = 100)
    
    tcltk::tkgrid.rowconfigure(list_dialog, 0, weight = 0) 
    tcltk::tkgrid.rowconfigure(list_dialog, 1, weight = 0) 
    tcltk::tkgrid.rowconfigure(list_dialog, 2, weight = 4, minsize = 80)
    tcltk::tkgrid.rowconfigure(list_dialog, 3, weight = 0) 
  
    tcltk::tkgrid.rowconfigure(lstfrm, 0, weight = 1, minsize = 80)
    tcltk::tkgrid.rowconfigure(lstfrm, 1, weight = 0) 
    tcltk::tkgrid.columnconfigure(lstfrm, 0, weight = 1)
    tcltk::tkgrid.columnconfigure(lstfrm, 1, weight = 0)
    
  # Handle any preselect --------
  preselect_indexes = match(preselect, choices)
  preselect_indexes = preselect_indexes[preselect_indexes > 0L] - 1L # convert to 0-based
  if(length(preselect_indexes)) {
    if(select_mode == "single") {
      tcltk::tkselection.set(lstbox, preselect_indexes[1]) 
    } else {
      for(i in preselect_indexes) { 
        tcltk::tkselection.set(lstbox, i)
      }
    }
    #show first pre-selection
    tcltk::tkyview(lstbox, preselect_indexes[1L])
  }
  
  # define selection here, so we can find it in the proper environment (the updt_tk_select_list environment)
  # when using <<- in the selection_made sub-function
  selection = character()

  # Event bindings 
  tcltk::tkbind(lstbox, "<Double-1>", selection_made)
  tcltk::tkbind(list_dialog, "<Destroy>", cancel_made)

  # get event-loop going. Wait for user input
  tcltk::tkfocus(lstbox)
  
  tcltk::tclServiceMode(oldmode) # re-enable Tcl event servicing
  tcltk::tkwm.deiconify(list_dialog)
  tcltk::tkwait.window(list_dialog)
  
  # Finishing up
  Sys.sleep(0.02) # allow time for window to be removed
  if(!multiple && !length(selection)) selection = ""
  return(selection)
  
}




