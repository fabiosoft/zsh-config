# ~/.zsh/tools.zsh - Development tools initialization

# zoxide - smart cd command
# https://github.com/ajeetdsouza/zoxide
eval "$(zoxide init zsh)"

# mise - universal version manager (formerly rtx)
# https://mise.jdx.dev/
eval "$(/opt/homebrew/bin/mise activate zsh)"

# gh - get PR waiting for my review.
reviews() {
gh pr list \
    --search "review-requested:@me is:open" \
    --json title,url,createdAt,author \
  | jq -r '
      .[] |
      [
        .title,
        .author.login,
        .url,
        .createdAt
      ] | @tsv
    ' | while IFS=$'\t' read -r title author url created; do

      # time ago (mac + linux)
      ago=$(gdate -d "$created" +"%s" 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$created" +"%s")
      now=$(date +"%s")
      diff=$(( (now - ago) / 3600 ))

      if [ "$diff" -lt 24 ]; then
        created_str="about ${diff} hours ago"
      else
        created_str="about $((diff/24)) days ago"
      fi

      printf "%-50s  %-15s  \033[36m%-70s\033[0m  %s\n" \
        "$(echo "$title" | cut -c1-48)" \
        "$author" \
        "$(echo "$url" | cut -c1-68)" \
        "$created_str"

    done | {
      printf "\033[1;90m%-50s  %-15s  %-70s  %s\033[0m\n" \
        "TITLE" "AUTHOR" "URL" "CREATED AT"
      cat
    }
}
