invalid_script <- "
def broken_function(x)
    print(x
"

validate_and_run_python(invalid_script)
