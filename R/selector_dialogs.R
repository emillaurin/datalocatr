# Configuration for file- and directory- selector dialogs
# Part of datalocatr
# Emil Laurin
# 2026

# When using RStudio, popup dialog often end up coming in behind the Rstudio window.
# This is very annoying. Solutions is to use Tk, generate a root window, raise it, then
# show the dialog relative to that. This isn't 100% reliable.
# The other option, if using RStudio is to use the Rstudioapi selectFile and selectDirectory.
# Some options are lost (like multi-select), but this is often worthwhile for the
# improved user experience.


# A quick function to help wake the Tcl event loop, for dialogs.
# This helps keep the dialogs above RStudio (if not using RStudio's built in selectors via rstudioapi)
if(!exists("datalocatr.env")) datalocatr.env = new.env(parent = emptyenv())
assign("datalocatr_tk_first_load", TRUE, datalocatr.env)  # only need to wake once




attempt_wake_tk = function(){
  #print(paste("Waking Tcl... Was awake before now?", tcltk::tclServiceMode()))
  tcltk::tclServiceMode(TRUE)
  Sys.sleep(0.02)
  assign("datalocatr_tk_first_load", FALSE, datalocatr.env)
}

rstudioapi_is_available = function() {
  rsapi_avail = Sys.getenv("RSTUDIO") == "1" && requireNamespace("rstudioapi", quietly = TRUE)
  return(rsapi_avail)
}

if(is.null(getOption("datalocatr_use_rstudioapi"))) {
  options("datalocatr_use_rstudioapi" = rstudioapi_is_available())
}



rstudio_file_chooser = function(file,
                                dir,
                                caption,
                                filters = NA,
                                multiple = FALSE,
                                new = FALSE){

  # format filters to rstudioapi requirement
  # RStudio api SelectFile uses glob style filers (e.g. R Files (*.R))
  # It only accepts one filter (though that can have several extensions)
  # (e.g.: "name (*.x; *.y; etc)")

  if(all(is.na(filters) | filters == "")){

    formatted_filters = NA

  } else {

    # add extension of expected file to the list, already there
    if(!tools::file_ext(file) == "") {
      filters = c(tools::file_ext(file), filters)
    }

    # strip special characters, including "." or "*.", so we can consistently add these
    fl_nopunct = trimws(lapply(unlist(filters), function(x){gsub("[[:punct:]]", " ", x, perl =TRUE)}))

    # make sure extensions have leading "*.". Both first element, and successive elements
    fl_starfmt = paste0("*.", gsub("[[:space:]]+", " *.", fl_nopunct, perl =TRUE))


    # Prepare the names. RStudio api must have only one category (one name)
    fl_names = names(filters)
    if(is.null(fl_names) | length(fl_names) > 1 || fl_names == "") {
      fl_names = "File Types:"
    }

    # combine name and filter glob
    formatted_filters = paste0(fl_names, " (", paste(fl_starfmt, collapse = " "), ")")

  }


  selected = rstudioapi::selectFile(
    caption = caption,
    path = file.path(dir, file),
    filter = formatted_filters,
    existing = !new
  )

  if(is.null(selected)) selected = "" # for consistency with tk-based chooser
  # tilde expansions (necessary for RStduio api)
  if(substr(selected,1,1) == "~") {
    selected = paste0(path.expand("~"),
                      substr(selected, 2, nchar(selected))
                      )
  }

  return(selected)

} # end rstudio_file_chooser



tk_file_chooser = function(file = "",
                           dir = "",
                           caption = "",
                           filters = NA,
                           multiple = FALSE,
                           new = FALSE){


  # Translate arguments and filters to TK's required format
  if(all(is.na(filters) | filters == "")){

    formatted_filters = "" # no filter

  } else {
    # format filters for tk (as a TCL-list of name = ext, e.g.: "{Excel = *.xlsx} {R = *.R}")

    # add extension of expected file to the list, already there
    exp_ext = tools::file_ext(file)
    if(!exp_ext == "") {
      names(exp_ext) = exp_ext
      filters = c(exp_ext, filters)
    }

    # make sure extensions have leading dot, no invalid puncutation otherwise.
    # Both first element, and successive elements

    fl_nopunct = lapply(filters, function(x){trimws(gsub("[[:punct:]]", "", x, perl =TRUE))})
    fl_nppredot = lapply(fl_nopunct, function(x){paste0(".", x)})

    # add curly-braces, as required for tcl/tk
    fl_tcllist = lapply(fl_nppredot, function(x){paste0("{", paste(x, collapse = " "), "}")})

    # make sure the names of the filters are complete;replace missing names with filter item, stripping the leading dot
    if(is.null(names(fl_tcllist))) {
      fl_names = sapply(filters, function(x){gsub("[[:punct:]]", "", x[[1]])})
    } else {
      fl_names = names(fl_tcllist)
      auto_names = lapply(filters, function(x){gsub("[[:punct:]]", "", x[[1]])})
      fl_names[is.na(fl_names) | fl_names == ""] = auto_names[is.na(fl_names) | fl_names == ""]
    }

    # make a list in tcl format: "{typeName {extension ?extensions ...?}} {typeName 2 {... }}
    #to send to tcl/tk function
    # extra {} are required to properly set up tcl/tk list
    fl_tcltk_named = paste0("{{", fl_names, "} ", fl_tcllist, "}")

    # add an 'all types'; tkgetSaveFile and tkgetOpenFile won't accept single filter type, it seems there is a 2-minimum
    fl_tcltk_complete = c(fl_tcltk_named, "{{All Files} {*}}")

    # combine all filters into one string (parsed back out by Tcl/Tk)
    formatted_filters = paste(fl_tcltk_complete, collapse = " ")

  } # end if/else is.na filters


  # ATTEMPT TO KEEP THE DIALOG ABOVE RSTUDIO
  # create a root, then raise it. Setting the tk_ dialog as a child of this will
  # place it above root (and hopefully above everything else as a consequence))
  root = tcltk::tktoplevel("width" = 1, "height" = 1)
  on.exit(tcltk::tkdestroy(root))
  tcltk::tkraise(root)
  tcltk::tkwm.withdraw(root) # hide it, so it looks cleaner

  # Raise it again, and another time 100ms later... JUUUST to be safe (it's a very annoying bug/quirk to have the popup hidden every time!)
  tcltk::.Tcl(paste("wm attributes", root$ID, "-topmost 1"))
  tcltk::.Tcl(paste("after 100 {wm attributes", root$ID, "-topmost 1}"))

  if(isTRUE(new)){  #allow new file -- use tkgetSaveFile for this

    if(multiple) stop("Mutliple file select (multiple = TRUE) is not possible if new = TRUE")

    ## if new file,
    selected_tcl = tcltk::tkgetSaveFile(
      parent = root,
      initialdir = dir,
      initialfile = file,
      confirmoverwrite = FALSE,
      title = caption,
      filetypes = formatted_filters
    )

  } else {

    selected_tcl = tcltk::tkgetOpenFile(
      parent = root,
      initialdir = dir,
      initialfile = file,
      multiple = multiple,
      title = caption,
      filetypes = formatted_filters
    )

  }

  tcltk::tkwm.withdraw(root)

  selected = tcltk::tclvalue(selected_tcl)

  if(multiple){
    # convert from tcl-list to R-vector
    sel_txt_sub = substr(selected, 2, nchar(selected) - 1)
    sel_txt_split = strsplit(sel_txt_sub, split = "} {", fixed = TRUE)[[1]]
    selected = sel_txt_split
  }

  tcltk::tkdestroy(root)


  return(selected)

}






file_chooser = function(file,
                        dir,
                        caption,
                        filters = NA,
                        multiple = FALSE,
                        new = FALSE,
                        use_rstudioapi = getOption("datalocatr_use_rstudioapi"),  #only applicable if using RStudio
                        ...) {

  if(isTRUE(use_rstudioapi) && !isTRUE(multiple) || is.null(use_rstudioapi) & rstudioapi_is_available()) {

    selected = rstudio_file_chooser(
      file,
      dir,
      caption,
      filters,
      new)

    # tilde expansions (necessary for RStduio api)
    if(substr(selected,1,1) == "~") {
      selected = paste0(path.expand("~"),
                        substr(selected, 2, nchar(selected))
      )
    }

  } else {

    if(Sys.getenv("RSTUDIO") == "1" ) {
      if(datalocatr.env$datalocatr_tk_first_load) { attempt_wake_tk() }
      message("Note: file chooser may be hidden behind RStudio")  #TOOD: remove this message
    }


    selected = tk_file_chooser(
      file,
      dir,
      caption,
      filters,
      multiple,
      new)
  }


  return(selected)

}





dir_chooser = function(dir = "",
                       caption = "",
                       use_rstudioapi = getOption("datalocatr_use_rstudioapi"),
                       ...){

  if(isTRUE(use_rstudioapi) || is.null(use_rstudioapi) & rstudioapi_is_available()) {

    if(is.na(dir)) dir = ""

    selected = rstudioapi::selectDirectory(caption = caption,
                                           path = dir)

    if(is.null(selected)) selected = "" # for consistency with tk based chooser


  } else {

    if(Sys.getenv("RSTUDIO") == "1" ) {
      if(datalocatr.env$datalocatr_tk_first_load) { attempt_wake_tk() }
      message("Note: directory chooser may be hidden behind RStudio")  # TODO: remove this mesage
    }

    # ATTEMPT TO KEEP ABOVE RSTUDIO
    # ATTEMPT TO KEEP THE DIALOG ABOVE RSTUDIO
    # create a root, then raise it. Setting the tk_ dialog as a child of this will
    # place it above root (and hopefully above everything else as a consequence))
    root = tcltk::tktoplevel("width" = 1, "height" = 1)
    on.exit(tcltk::tkdestroy(root))
    tcltk::tkraise(root)
    tcltk::tkwm.withdraw(root) # hide it, so it looks cleaner

    # Raise it again, and another time 100ms later... JUUUST to be safe (it's a very annoying bug/quirk to have the popup hidden every time!)
    tcltk::.Tcl(paste("wm attributes", root$ID, "-topmost 1"))
    tcltk::.Tcl(paste("after 100 {wm attributes", root$ID, "-topmost 1}"))


    selected_tcl = tcltk::tkchooseDirectory(initialdir = dir,
                                            mustexist = FALSE,
                                            title = caption,
                                            parent = root)

    tcltk::tkwm.withdraw(root)

    selected = tcltk::tclvalue(selected_tcl)


    tcltk::tkdestroy(root)

  }

  return(selected)

}
