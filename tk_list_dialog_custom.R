# A custom list dialog -- a touch nicer looking that then defaults. 
#

library(tcltk)

tk_list_dialog = function(choices, 
                          preselect = NULL, 
                          multiple = FALSE, 
                          title = NULL,
                          theme = NULL){

  # much of this is taken from the original tk_select.list
  
  # for fun, allow selecting tk theme; revert to previous after
  old_theme = as.character(tcl('ttk::style', 'theme', 'use'))
  if(!is.null(theme)){
    themes = as.character(tcl("ttk::style", "theme", "names"))
    selected_theme = match(theme, themes)
    if(!is.na(selected_theme))  tcl("ttk::style", "theme", "use", themes[[selected_theme]])
  }
  on.exit({tcl("ttk::style", "theme", "use", old_theme)})


  select_mode = if(multiple) "multiple" else "single"
  
  #tcl_choices = tclVar(choices)
  tcl_choices = tcltk::tclVar()
  tcltk::tclObj(tcl_choices) = choices
  
  
  list_dialog = tcltk::tktoplevel()
  tcltk::tktitle(list_dialog) = title
  
  oldmode = tcltk::tclServiceMode(FALSE) # pause Tcl event servicing while we set-up
  tcltk::tkwm.withdraw(list_dialog) 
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
  lbl = tcltk::ttklabel(parent=list_dialog, text = "Select from the list")
  lstfrm = tcltk::ttkframe(parent=list_dialog, height = 250, width = 100)
  lstbox = tcltk::tklistbox(parent=lstfrm,   
                     height = 10,
                     listvariable = tcl_choices,
                     selectmode = select_mode,
                     yscrollcommand = function(...)tkset(lstscrl,...) ) 
  lstscrl = tcltk::ttkscrollbar(parent=lstfrm, 
                        command = function(...)tkyview(lstbox, ...))
  btnok = tcltk::ttkbutton(parent=list_dialog, text = "OK", command  = selection_made)
  btncancel = tcltk::ttkbutton(parent=list_dialog, text = "Cancel", command  = cancel_made)
  
  # Grid (place widgets) -------------
  tcltk::tkgrid(lbl, column = 0, row = 0, columnspan = 2, sticky="ew", padx=5, pady = 5)
  tcltk::tkgrid(lstfrm, column = 0, row = 1, columnspan = 2, sticky="ew", padx=5, pady = 5)
  tcltk::tkgrid(lstbox, column = 0, row = 0, sticky="nsew")
  tcltk::tkgrid(lstscrl, column = 1, row=0, sticky="nse")
  tcltk::tkgrid(btnok, column = 0, row = 2, stick="ew", padx=5, pady = 5)
  tcltk::tkgrid(btncancel, column = 1, row = 2, sticky="ew", padx=5, pady = 5)
  
  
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


# for testing
#some_choices = c("A","B", "C", "A longer choice", "x", "y", "z", "lot", "more", "options", "the", "goal", "is", "a", "long","list")

#tk_list_dialog(some_choices, preselect = c("B", "x"), title = "Testking new tk dialog", multiple = TRUE, theme = "xpnative")


