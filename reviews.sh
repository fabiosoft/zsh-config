#!/usr/bin/env bash

# gh - list PRs needing review, grouped in tables.

# My GitHub login, used to skip PRs I have already reviewed.
ME=$(gh api user --jq .login)

# Column widths for the table layout.
W_TITLE=50
W_AUTHOR=20
W_CREATED=20
W_URL=70

# Column widths for the "my open PRs" table.
W_MTITLE=46
W_PRSTAT=20
W_JIRA=32

# Resolve the Jira site without hardcoding any value, in order of preference:
#   1) JIRA_SITE / ATLASSIAN_JIRA_SITE env var. Inject it however you like:
#        - Infisical users:  infisical run -- bash reviews.sh
#        - everyone else:    ATLASSIAN_JIRA_SITE=yourco.atlassian.net bash reviews.sh
#   2) the Site reported by an authenticated acli session (zero-config fallback)
resolve_jira_site() {
    [ -n "$JIRA_SITE" ]           && { echo "$JIRA_SITE"; return; }
    [ -n "$ATLASSIAN_JIRA_SITE" ] && { echo "$ATLASSIAN_JIRA_SITE"; return; }

    command -v acli >/dev/null 2>&1 \
        && acli jira auth status 2>/dev/null | awk -F'Site:' '/Site:/{gsub(/ /,"",$2); print $2; exit}'
}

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

# Print one of my open PRs with its PR status and linked Jira ticket status.
# Highlights "MERGE?" when the ticket is done so I don't forget to merge it.
print_my_pr_row() {
    local title url
    IFS=$'\t' read -r title url <<< "$1"

    # PR status: draft / review decision / merge conflict.
    local detail draft decision mergeable pr_state pr_status pr_color
    detail=$(gh pr view "$url" --json isDraft,reviewDecision,mergeable,state 2>/dev/null)
    draft=$(echo "$detail"     | jq -r '.isDraft // false')
    decision=$(echo "$detail"  | jq -r '.reviewDecision // "PENDING"')
    mergeable=$(echo "$detail" | jq -r '.mergeable // ""')
    pr_state=$(echo "$detail"  | jq -r '.state // ""')

    if [ "$draft" = "true" ]; then
        pr_status="DRAFT"; pr_color="90"
    elif [ "$decision" = "APPROVED" ]; then
        pr_status="APPROVED"; pr_color="32"
    elif [ "$decision" = "CHANGES_REQUESTED" ]; then
        pr_status="CHANGES_REQ"; pr_color="31"
    else
        pr_status="REVIEW_PENDING"; pr_color="33"
    fi
    [ "$mergeable" = "CONFLICTING" ] && { pr_status="$pr_status/CONFLICT"; pr_color="31"; }

    # Jira ticket status, derived from the KEY-123 token in the PR title.
    # On auth/lookup failures, degrade to secondary text and keep going.
    local key raw jira name cat jira_str jira_color jira_url action
    key=$(echo "$title" | grep -oE '[A-Z][A-Z0-9]+-[0-9]+' | head -1)
    # Browse link only when both the key and a resolved site are available.
    [ -n "$key" ] && [ -n "$JIRA_SITE" ] && jira_url="https://$JIRA_SITE/browse/$key"

    if [ -z "$key" ]; then
        jira_str="(no ticket)"; jira_color="90"
    elif [ "$JIRA_OK" != "true" ]; then
        jira_str="$key: jira n/a"; jira_color="90"
    else
        raw=$(acli jira workitem view "$key" --fields status --json 2>/dev/null)
        jira=$(echo "$raw" | jq -r '.fields.status | [.name, .statusCategory.key] | @tsv' 2>/dev/null)
        name=$(echo "$jira" | cut -f1)
        cat=$(echo "$jira"  | cut -f2)

        if [ -z "$name" ]; then
            jira_str="$key: lookup failed"; jira_color="90"
        else
            case "$cat" in
                done)          jira_color="32" ;;  # ticket closed -> ready to merge
                indeterminate) jira_color="33" ;;
                *)             jira_color="90" ;;
            esac
            jira_str="$key: $name"

            # Flag the PR if the ticket is closed but the PR is still open.
            if [ "$cat" = "done" ] && [ "$pr_state" = "OPEN" ] && [ "$draft" != "true" ]; then
                action="\033[1;32m  → MERGE?\033[0m"
            fi
        fi
    fi

    printf "%-${W_MTITLE}s  \033[%sm%-${W_PRSTAT}s\033[0m \033[%sm%-${W_JIRA}s\033[0m%b\n" \
        "$(echo "$title" | cut -c1-$((W_MTITLE - 2)))" \
        "$pr_color" "$pr_status" \
        "$jira_color" "$(echo "$jira_str" | cut -c1-$((W_JIRA - 2)))" \
        "$action"
    printf "  \033[36m%s\033[0m  \033[36m%s\033[0m\n" "$url" "$jira_url"
}

# Print the table of my own open PRs with PR + Jira ticket status.
print_my_prs() {
    local section="$1"

    printf "\n\033[1;33m%s\033[0m\n" "$section"

    # Check Jira auth once; on failure show PR status only and carry on.
    JIRA_OK=true
    if ! command -v acli >/dev/null 2>&1; then
        JIRA_OK=false
        printf "\033[90m  jira: acli not installed — showing PR status only\033[0m\n"
    elif ! acli jira auth status >/dev/null 2>&1; then
        JIRA_OK=false
        printf "\033[90m  jira: not authenticated (run 'acli jira auth login') — showing PR status only\033[0m\n"
    fi

    # Resolve the Jira site for browse links (env / Infisical / acli).
    JIRA_SITE=$(resolve_jira_site)
    [ -z "$JIRA_SITE" ] && \
        printf "\033[90m  jira: site not resolved (set JIRA_SITE or log into Infisical) — links hidden\033[0m\n"

    printf "\033[1;90m%-${W_MTITLE}s  %-${W_PRSTAT}s %-${W_JIRA}s\033[0m\n" \
        "TITLE" "PR STATUS" "JIRA STATUS"

    local rows
    rows=$(gh search prs --author "@me" --state open --limit 50 \
        --json title,url | jq -r '.[] | [.title, .url] | @tsv')

    if [ -z "$rows" ]; then
        printf "\033[90m  no open pull requests\033[0m\n"
        return
    fi

    while IFS= read -r line; do
        print_my_pr_row "$line"
    done <<< "$rows"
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

print_my_prs "MY OPEN PRs (PR + JIRA STATUS)"

# "Needing review": every open PR (not mine) not yet approved or changed, and
# that I have not already reviewed myself.
# review:required alone misses PRs with empty reviewDecision (the repo doesn't
# enforce required reviews), so filter on reviewDecision directly instead.
# -review-requested:@me drops PRs already shown in "WAITING FOR MY REVIEW".
print_pr_table "PR NEEDING REVIEW" "is:open is:pr -author:@me -review-requested:@me" \
    '.reviewDecision != "APPROVED" and .reviewDecision != "CHANGES_REQUESTED"
     and (any((.latestReviews // [])[]; .author.login == $me) | not)'
