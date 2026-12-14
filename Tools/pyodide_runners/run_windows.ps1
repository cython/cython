# untested!
activate_path = Join-Path -Path @args[0] -ChildPath "/scripts/activate" 
& $activate_path
& python @args[1..-1]
