validate_and_run_python <- function(python_code) {
  # Write the Python code to a temporary file
  temp_py <- tempfile(fileext = ".py")
  writeLines(python_code, temp_py)
  on.exit(unlink(temp_py), add = TRUE)
  
  # Use Python's ast module to parse the file without running it
  check_cmd <- sprintf(
    "import ast, sys; ast.parse(open(r'%s', encoding='utf-8').read())", 
    temp_py
  )
  
  # Capture any SyntaxError output from stderr
  syntax_check <- suppressWarnings(
    system2("python", args = c("-c", shQuote(check_cmd)), stdout = TRUE, stderr = TRUE)
  )
  
  # Check the exit status (0 = valid syntax, non-zero = syntax error)
  status <- attr(syntax_check, "status")
  
  if (!is.null(status) && status != 0) {
    message("Invalid Syntax. Execution aborted:\n")
    cat(paste(syntax_check, collapse = "\n"), "\n")
    return(invisible(FALSE))
  }
  
  # If syntax is valid, execute the Python script
  message(" Syntax valid. Running script...\n")
  system2("python", args = shQuote(temp_py))
  return(invisible(TRUE))
}
