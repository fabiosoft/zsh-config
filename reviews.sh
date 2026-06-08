#!/usr/bin/env bash

# gh - list PRs needing review, grouped in tables.

# My GitHub login, used to skip PRs I have already reviewed.
ME=$(gh api user --jq .login)

# Column widths for the table layout.
W_TITLE=50
W_AUTHOR=20
W_CREATED=20
W_URL=70

# Time unit lengths in seconds, used to render "about N units ago".
MINUTE=60
HOUR=$((60 * MINUTE))
DAY=$((24 * HOUR))
MONTH=$((30 * DAY))
YEAR=$((365 * DAY))

# Print a single PR row from a TSV line: title \t author \t url \t createdAt.
print_pr_row() {
    local title author url created is_draft
    IFS=$'\t' read -r title author url created is_draft <<< "$1"

    # Mark drafts while still listing them.
    [ "$is_draft" = "true" ] && title="[DRAFT] $title"

    # time ago (mac + linux)
    local ago now secs created_str unit value
    ago=$(gdate -d "$created" +"%s" 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$created" +"%s")
    now=$(date +"%s")
    secs=$(( now - ago ))

    if [ "$secs" -lt "$HOUR" ]; then
        value=$(( secs / MINUTE )); unit="minute"
    elif [ "$secs" -lt "$DAY" ]; then
        value=$(( secs / HOUR ));   unit="hour"
    elif [ "$secs" -lt "$MONTH" ]; then
        value=$(( secs / DAY ));    unit="day"
    elif [ "$secs" -lt "$YEAR" ]; then
        value=$(( secs / MONTH ));  unit="month"
    else
        value=$(( secs / YEAR ));   unit="year"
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
# $3 is an optional jq `select(...)` filter applied to each PR.
print_pr_table() {
    local section="$1" search="$2" filter="${3:-true}"

    printf "\n\033[1;33m%s\033[0m\n" "$section"
    printf "\033[1;90m%-${W_TITLE}s  %-${W_AUTHOR}s %-${W_CREATED}s  %s\033[0m\n" \
        "TITLE" "AUTHOR" "CREATED AT" "URL"

    local rows
    rows=$(gh pr list \
        --search "$search" --limit 100 \
        --json title,url,createdAt,author,reviewRequests,reviewDecision,latestReviews,isDraft \
        | jq -r --arg me "$ME" ".[] | select($filter) | [.title, .author.login, .url, .createdAt, (.isDraft | tostring)] | @tsv")

    if [ -z "$rows" ]; then
        printf "\033[90m  no pull requests\033[0m\n"
        return
    fi

    while IFS= read -r line; do
        print_pr_row "$line"
    done <<< "$rows"
}

print_pr_table "PR WAITING FOR MY REVIEW" "review-requested:@me is:open"

# "Needing review": every open PR (not mine) not yet approved or changed, and
# that I have not already reviewed myself.
# review:required alone misses PRs with empty reviewDecision (the repo doesn't
# enforce required reviews), so filter on reviewDecision directly instead.
print_pr_table "PR NEEDING REVIEW" "is:open is:pr -author:@me" \
    '.reviewDecision != "APPROVED" and .reviewDecision != "CHANGES_REQUESTED"
     and (any((.latestReviews // [])[]; .author.login == $me) | not)'
