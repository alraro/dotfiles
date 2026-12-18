complete -c preset -f
complete -c preset -n __fish_is_first_arg -a list -d 'List the presets'
complete -c preset -n __fish_is_first_arg -a new -d 'Start a preset from the template'
complete -c preset -n __fish_is_first_arg -a sync -d 'Refresh the app grid entries'
complete -c preset -n __fish_is_first_arg -a '(__preset_names)' -d Preset
