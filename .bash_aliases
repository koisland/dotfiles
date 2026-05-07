# Split multifasta file by header.
fasta_split() {
    infile="${1}"
    outdir="${2:-.}"
    awk -v OUTDIR="${outdir}" '{
        if (substr($0, 1, 1) == ">") {
            fname=OUTDIR "/" substr($0,2) ".fa"
        } print > fname
    }' "${infile}"
}

wget_index_recursive() {
    url="${1}"
    output_dir="${2:-.}"
    processes="${3:-4}"
    # Skip n rows. Defaults to 1 for header.
    skip_n="${4:-1}"
    npaths=$(echo "${url}" | grep -o "/" | wc -l | xargs -I {} echo "{}-2" | bc)

    # Output index html to stdout
    # Extract all href elements.
    # Strip first / if href is directory.
    # Filter to matches with alphanumeric, period, underscore, and hyphen characters.
    # Add url to string and skip n rows.
    # Download recursively to output directory.
    wget "${url}" -O - | \
    grep -Po '(?<=href=")(.*?)(?=\")' | \
    grep -P '^[A-Za-z0-9\.\/_-]*$' | \
    awk -v SKIP_N="$(echo "${skip_n}+1" | bc)" -v URL="${url}" 'NR > SKIP_N { print URL"/"$1 }' | \
    xargs -P "${processes}" -I {} wget -nH --cut-dirs="${npaths}" --reject="index.html*" --no-parent -r {} -P "${output_dir}"
}
