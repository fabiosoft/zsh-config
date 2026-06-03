#!/usr/bin/env bash

# gh - list PRs needing review, grouped in tables.

# Column widths for the table layout.
W_TITLE=50
W_AUTHOR=20
W_CREATED=20
W_URL=70

# Print a single PR row from a TSV line: title \t author \t url \t createdAt.
print_pr_row() {
    local title author url created
    IFS=$'\t' read -r title author url created <<< "$1"

    # time ago (mac + linux)
    local ago now secs created_str unit value
    ago=$(gdate -d "$created" +"%s" 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$created" +"%s")
    now=$(date +"%s")
    secs=$(( now - ago ))

    if [ "$secs" -lt 3600 ]; then
        value=$(( secs / 60 ));        unit="minute"
    elif [ "$secs" -lt 86400 ]; then
        value=$(( secs / 3600 ));      unit="hour"
    elif [ "$secs" -lt 2592000 ]; then
        value=$(( secs / 86400 ));     unit="day"
    elif [ "$secs" -lt 31536000 ]; then
        value=$(( secs / 2592000 ));   unit="month"
    else
        value=$(( secs / 31536000 ));  unit="year"
    fi

    [ "$value" -ne 1 ] && unit="${unit}s"
    created_str="about ${value} ${unit} ago"

    printf "%-${W_TITLE}s  %-${W_AUTHOR}s %-${W_CREATED}s  \033[36m%-${W_URL}s\033[0m\n" \
        "$(echo "$title" | cut -c1-$((W_TITLE - 2)))" \
        "$author" \
        "$created_str" \
        "$(echo "$url" | cut -c1-$((W_URL - 2)))"
}

# Print a titled table for the PRs matching a gh search query.
print_pr_table() {
    local section="$1" search="$2"

    printf "\n\033[1;33m%s\033[0m\n" "$section"
    printf "\033[1;90m%-${W_TITLE}s  %-${W_AUTHOR}s %-${W_CREATED}s  %s\033[0m\n" \
        "TITLE" "AUTHOR" "CREATED AT" "URL"

    local rows
    rows=$(gh pr list \
        --search "$search" \
        --json title,url,createdAt,author \
        | jq -r '.[] | [.title, .author.login, .url, .createdAt] | @tsv')

    if [ -z "$rows" ]; then
        printf "\033[90m  no pull requests\033[0m\n"
        return
    fi

    while IFS= read -r line; do
        print_pr_row "$line"
    done <<< "$rows"
}

print_pr_table "PR WAITING FOR MY REVIEW" "review-requested:@me is:open"
print_pr_table "PR NEEDING REVIEW" "is:open is:pr review:required -author:@me"
