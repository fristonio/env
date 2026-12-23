# Nushell base configuration
#
# To get detailed list of all available settings:
# config nu --doc | nu-highlight | less -R
$env.config.history.file_format = "sqlite"
$env.config.history.max_size = 1_000_000

# Keep history when doing reverse search to only the current
# terminal tab.
$env.config.history.isolation = true

$env.config.show_banner = "none"

$env.config.edit_mode = "vi"
$env.config.buffer_editor = $env.EDITOR
$env.config.cursor_shape.vi_normal = "block"
$env.config.cursor_shape.vi_insert = "line"

$env.config.completions.algorithm = "fuzzy"
$env.config.completions.sort = "smart"
$env.config.completions.case_sensitive = false
$env.config.completions.use_ls_colors = false

$env.config.footer_mode = "auto"
$env.config.ls.use_ls_colors = false

$env.config.keybindings = ($env.config.keybindings | append [
  ## Configure Vim insert mode keybindings. Match with regular terminal line edit keybinds.

  # Ctrl-e is used to select the ghost text completion.
  # {
  #   name: vi_move_to_line_end
  #   modifier: control
  #   keycode: char_e
  #   mode: [vi_insert, vi_normal]
  #   event: { edit: movetolineend }
  # }
  {
    name: vi_move_left
    modifier: control
    keycode: char_b
    mode: vi_insert
    event: { edit: moveleft }
  }
  {
    name: vi_move_right
    modifier: control
    keycode: char_f
    mode: vi_insert
    event: { edit: moveright }
  }
  {
    name: vi_move_word_left
    modifier: alt
    keycode: char_b
    mode: vi_insert
    event: { edit: movewordleft }
  }
  {
    name: vi_move_word_right
    modifier: alt
    keycode: char_f
    mode: vi_insert
    event: { edit: movewordright }
  }
  {
    name: vi_kill_line
    modifier: control
    keycode: char_k
    mode: vi_insert
    event: { edit: cuttolineend }
  }
  {
    name: vi_unix_line_discard
    modifier: control
    keycode: char_u
    mode: vi_insert
    event: { edit: cutfromlinestart }
  }
  {
    name: vi_backward_kill_word
    modifier: control
    keycode: char_w
    mode: vi_insert
    event: { edit: backspaceword }
  }
  {
    name: emacs_yank
    modifier: control
    keycode: char_y
    mode: vi_insert
    event: { edit: pastecutbufferafter }
  }
])

$env.SHELL_OS_ICON = match (uname | get operating-system) {
    $s if ($s | str contains "Linux") => ""
    $s if ($s | str contains "Darwin") => ""
    _ => ""
}

# Create the prompt
def create_left_prompt [] {
    let where = $env.WHERE_AM_I? | default (whoami)
    let main_prompt = $"(ansi blue)[(ansi cyan)($where) (ansi magenta)($env.SHELL_OS_ICON)(ansi reset)(ansi blue)](ansi reset)"

    mut cmd_indicator = $"(ansi blue)$(ansi reset)"
    if $env.LAST_EXIT_CODE != 0 {
        $cmd_indicator = $"(ansi red)$(ansi reset)"
    }

    let cwd = $"(ansi yellow)($env.PWD | str replace $env.HOME '~')(ansi reset)"

    mut branch_indicator = (git branch --show-current | complete).stdout | str trim
    if ($branch_indicator | is-not-empty) {
        $branch_indicator = $"(ansi blue)\( ($branch_indicator)\)(ansi reset)"
    }

    mut mod_indicator = ""
    if (mod-active) {
        $mod_indicator = $"(ansi yellow)($env.MOD_PROMPT_INDICATOR)(ansi reset) "
    }

    $"($mod_indicator)($main_prompt) ($cmd_indicator) ($cwd) ($branch_indicator)\n"
}

def create_right_prompt [] {
    mut indicator = ""
    if ($env.SSH_TTY? | is-not-empty) {
        $indicator = $"(ansi yellow)󱘖 (ansi reset)"
    }

    if not $nu.history-enabled {
        $indicator ++= $"(ansi magenta)󱚔 (ansi reset)"
    }

    let time = (
        date now
        | format date $"(ansi cyan)%d/%m(ansi reset) (ansi green)%H:%M:%S(ansi reset)"
    )
    return $"($indicator) (ansi blue)[(ansi reset)($time)(ansi blue)](ansi reset)"
}

$env.PROMPT_COMMAND = {|| create_left_prompt }
$env.PROMPT_COMMAND_RIGHT = {||

}

# FIXME: Terminal resize bug in prompt when using right prompt.
# $env.PROMPT_COMMAND_RIGHT = {|| create_right_prompt }

$env.PROMPT_INDICATOR = $"(ansi cyan)ᗆ (ansi reset)"
$env.PROMPT_INDICATOR_VI_INSERT = $"(ansi cyan)ᗆ (ansi reset)"
$env.PROMPT_INDICATOR_VI_NORMAL = ": "
$env.PROMPT_MULTILINE_INDICATOR = "::: "
