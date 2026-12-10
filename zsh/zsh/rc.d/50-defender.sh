function defender_exclude_folder() {
    if [ -z $1 ]; then
        echo "usage: defender_exclude_folder <directory>"
    fi
    mdatp exclusion folder add --path "$1"
}

function defender_exclude_app() {
    if [ -z $1 ]; then
        echo "usage: defender_exclude_app <binaryname>"
    fi
    mdatp exclusion process add --name "$1"
}

function defender_list_exclusions() {
    mdatp exclusion list
}
