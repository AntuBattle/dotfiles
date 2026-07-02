SPACESHIP_USER_SHOW=always
SPACESHIP_PROMPT_ADD_NEWLINE=false
SPACESHIP_CHAR_SYMBOL="λ"
SPACESHIP_CHAR_SUFFIX=" "
SPACESHIP_PROMPT_TRUNCATE=false
SPACESHIP_DIR_TRUNC=0
SPACESHIP_DIR_TRUNC_REPO=false
SPACESHIP_PROMPT_ASYNC=false

# Enable battery and time
SPACESHIP_BATTERY_SHOW=always
SPACESHIP_TIME_SHOW=true
SPACESHIP_BATTERY_PREFIX=🔋
SPACESHIP_TIME_FORMAT='%D{%H:%M}'
SPACESHIP_PROMPT_FIRST_PREFIX_SHOW=true

SPACESHIP_PROMPT_ORDER=(
  battery
  time
  user          # Username section
  dir           # Current directory section
  host          # Hostname section
  git           # Git section (git_branch + git_status)
  package       # Package version
  node          # Node.js section
  bun           # Bun section
  elixir        # Elixir section
  erlang        # Erlang section
  rust          # Rust section
  docker        # Docker section
  docker_compose # Docker Compose section
  terraform     # Terraform section
  exec_time     # Execution time
  line_sep      # Line break
  jobs          # Background jobs indicator
  exit_code     # Exit code section
  char          # Prompt character
)

SPACESHIP_RPROMPT_ORDER=()
