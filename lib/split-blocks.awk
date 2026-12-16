# Split a shell rc file into blocks for migration.
#
#   awk -v outdir=DIR -f split-blocks.awk ~/.zshrc
#
# - A block ends at a blank line, but never inside a function, if/fi, loop or case,
#   so multi-line constructs stay together.
# - Top-level lines that the dotfiles repo already provides (Homebrew shellenv,
#   compinit, oh-my-zsh, prompt, starship/zoxide init...) are written to
#   DIR/covered instead of a block, so they don't override the repo config.
# - Blocks are written to DIR/0001, DIR/0002, ...
# Portable awk only (macOS ships BSD awk).

function covered(l) {
  return l ~ /^[[:space:]]*eval[[:space:]]+"?\$\([^)]*brew[[:space:]]+shellenv/ ||
         l ~ /^[[:space:]]*autoload[[:space:]]+-[A-Za-z+ ]*[[:space:]]compinit([[:space:];&]|$)/ ||
         l ~ /^[[:space:]]*compinit([[:space:];&]|$)/ ||
         l ~ /^[[:space:]]*(export[[:space:]]+)?ZSH=/ ||
         l ~ /^[[:space:]]*ZSH_THEME=/ ||
         l ~ /^[[:space:]]*plugins=\(/ ||
         l ~ /^[[:space:]]*(source|\.)[[:space:]]+"?\$ZSH\/oh-my-zsh\.sh/ ||
         l ~ /^[[:space:]]*(export[[:space:]]+)?(PS1|PROMPT|RPROMPT|PROMPT_COMMAND)=/ ||
         l ~ /^[[:space:]]*setopt[[:space:]]+(PROMPT_SUBST|prompt_subst|promptsubst)[[:space:]]*$/ ||
         l ~ /^[[:space:]]*eval[[:space:]]+"?\$\((starship|zoxide|atuin)[[:space:]]+init/ ||
         l ~ /^[[:space:]]*\[[[:space:]]+-f[[:space:]]+~\/\.fzf\.zsh[[:space:]]+\]/
}

function opens(c,   n) {
  n = 0
  if (c ~ /\(\)[[:space:]]*\{/ || c ~ /\{[[:space:]]*$/) n++
  if (c ~ /(^|[;[:space:]])then([[:space:]]|$)/) n++
  if (c ~ /(^|[;[:space:]])do([[:space:]]|$)/) n++
  if (c ~ /^[[:space:]]*case[[:space:]].*[[:space:]]in[[:space:]]*$/) n++
  if (c ~ /^[[:space:]]*elif[[:space:]]/) n--
  return n
}

function closes(c,   n) {
  n = 0
  if (c ~ /(^[[:space:]]*|;[[:space:]]*)\}/) n++
  if (c ~ /(^|[;[:space:]])fi([;[:space:]]|$)/) n++
  if (c ~ /(^|[;[:space:]])done([;[:space:]]|$)/) n++
  if (c ~ /(^|[;[:space:]])esac([;[:space:]]|$)/) n++
  return n
}

function next_block() { n++; file = sprintf("%s/%04d", outdir, n); has = 0 }

BEGIN { depth = 0; n = 0; skip_paren = 0; skip_cont = 0; coveredfile = outdir "/covered"; next_block() }

{
  line = $0

  # Continuation of a covered line we are dropping.
  if (skip_cont) { print line > coveredfile; skip_cont = (line ~ /\\$/); next }
  if (skip_paren) { print line > coveredfile; if (line ~ /\)/) skip_paren = 0; next }

  if (depth == 0 && line ~ /^[[:space:]]*$/) {
    if (has) { close(file); next_block() }
    next
  }

  is_comment = (line ~ /^[[:space:]]*#/)

  if (depth == 0 && !is_comment && covered(line)) {
    print line > coveredfile
    if (line ~ /=\([^)]*$/) skip_paren = 1
    if (line ~ /\\$/) skip_cont = 1
    next
  }

  print line > file
  has = 1

  if (!is_comment) {
    code = line
    if (code !~ /["']/) sub(/[[:space:]]+#.*$/, "", code)
    depth += opens(code) - closes(code)
    if (depth < 0) depth = 0
  }
}

END { if (has) close(file); printf "" >> coveredfile; close(coveredfile) }
