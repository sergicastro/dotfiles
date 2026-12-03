#
# scastro zsh theme
#
# Enable or disable plugins by setting the following variables to "on" or "off":
# - OHMYZSH_GIT
# - KUBE_PS1_ENABLED
# - TCTL_PS1_ENABLED
# - ASDF_GOLANG

# Defaul pluings enabled
export OHMYZSH_GIT="on"
export ASDF_GOLANG="on"

LOG_FILE=/tmp/ohmyzsh-debug.log

function log(){
  if [[ "${OHMYZSH_DEBUG}" != "true" ]]; then
    return
  fi

  echo "$(date +%Y-%m-%d\ %H:%H:%S\ %s) $@" >> $LOG_FILE
}

log "START"

function my_git_prompt() {
  if [[ "on" != "${OHMYZSH_GIT}" ]]; then
    return
  fi

  start_time=$(date +%s%N)

  tester=$(git rev-parse --git-dir 2> /dev/null) || return
  
  INDEX=$(git status --porcelain 2> /dev/null)
  STATUS=""
  HAS_STAGED=false
  HAS_UNSTAGED=false

  # is branch ahead?
  if $(echo "$(git log origin/$(git_current_branch)..HEAD 2> /dev/null)" | grep '^commit' &> /dev/null); then
    STATUS="$STATUS$ZSH_THEME_GIT_PROMPT_AHEAD"
  fi

  # is anything staged?
  if $(echo "$INDEX" | grep -E -e '^(D[ M]|[MARC][ MD]) ' &> /dev/null); then
    STATUS="$STATUS$ZSH_THEME_GIT_PROMPT_STAGED";
    HAS_STAGED=true;
  fi

  # is anything unstaged?
  if $(echo "$INDEX" | grep -E -e '^[ MARC][MD] ' &> /dev/null); then
    STATUS="$STATUS$ZSH_THEME_GIT_PROMPT_UNSTAGED";
    HAS_UNSTAGED=true;
  fi

  # is anything untracked?
  if $(echo "$INDEX" | grep '^?? ' &> /dev/null); then
    STATUS="$STATUS$ZSH_THEME_GIT_PROMPT_UNTRACKED"
  fi

  # is anything unmerged?
  if $(echo "$INDEX" | grep -E -e '^(A[AU]|D[DU]|U[ADU]) ' &> /dev/null); then
    STATUS="$STATUS$ZSH_THEME_GIT_PROMPT_UNMERGED"
  fi
 
  # is anything renamed?
  if $(echo "$INDEX" | grep '^R' &> /dev/null); then
    STATUS="$STATUS$ZSH_THEME_GIT_PROMPT_RENAMED"
  fi

  # choose color dependen on clean branch
  if [[ -n $STATUS ]];
    then ZSH_GIT_CUST_BRANCH="%{$fg_bold[yellow]%}$(my_current_branch) ";
    else ZSH_GIT_CUST_BRANCH="%{$fg_bold[blue]%}$(my_current_branch) %{$fg_bold[green]%}✔";
  fi

  # show diff resume when only staged files exist, too
  CACHED_OPTION=""
  if $HAS_STAGED && ! $HAS_UNSTAGED ;
    then CACHED_OPTION="--cached";
  fi

  # add ahed and behind commits
  ZSH_THEME_GIT_COMMITS="$(git_commits)$ZSH_THEME_PROMPT_DEFAULT"

  ZSH_THEME_GIT_DIFF_RESUME=$(diff_resume)

  echo "$ZSH_THEME_GIT_PROMPT_PREFIX$ZSH_THEME_GIT_COMMITS$ZSH_THEME_GIT_DIFF_RESUME$ZSH_GIT_CUST_BRANCH$STATUS$ZSH_THEME_GIT_PROMPT_SUFFIX"

  end_time=$(date +%s%N)
  execution_time=$(( (end_time - start_time) / 1000000 ))
  log "my_git_prompt took\t${execution_time}ms"
}

# Shows how many commits differs from origin remote
function git_commits() {
  start_time=$(date +%s%N)
  for remote in origin sergicastro; do
    remote_start=$(date +%s%N)
    cs="$cs$(git_commits_from_remote $remote)"
    remote_end=$(date +%s%N)
    remote_exec_time=$(( (remote_end - remote_start) / 1000000 ))
    log "remote $remote took\t${remote_exec_time}ms"
  done
  echo "$cs"
  end_time=$(date +%s%N)
  execution_time=$(( (end_time - start_time) / 1000000 ))
  log "git_commits took\t${execution_time}ms"
}

function git_commits_from_remote() {
  local remote="$1"
  local branch=$(git_current_branch)
  if [[ -n $branch ]]; then
    eval 'git branch | grep " $branch\$" > /dev/null'
    local is_branch=$?
    if [[ 0 -eq $is_branch ]]; then
        eval 'git branch --remote | grep $branch > /dev/null'
        local exist_remote=$?
        if [[ ! 0 -eq $exist_remote ]]; then
            commits=$(echo "$ZSH_THEME_GIT_PROMPT_NO_REMOTE")
        else
            ahead=$(git rev-list remotes/$remote/$branch..HEAD 2>/dev/null | wc -l | tr -d " ")
            behind=$(git rev-list HEAD..remotes/$remote/$branch 2>/dev/null | wc -l | tr -d " ")
            if [[ ! 0 -eq $ahead ]]; then
                commits=$(echo "$ZSH_THEME_GIT_PROMPT_AHEAD" | ssed "s/ahead/$ahead/g" )
            fi
            if [[ ! 0 -eq $behind ]]; then
                commits=$(echo "$commits$ZSH_THEME_GIT_PROMPT_BEHIND" | ssed "s/behind/$behind/g" )
            fi
        fi
    fi
    if [ ! -z $commits ]; then
        remote=$(echo "$ZSH_THEME_GIT_PROMPT_REMOTE" | ssed "s/remote/$remote/g")
        echo "$remote$commits"
    fi
  fi
}

function ssed() {
    if [[ "linux-gnu" == "$OSTYPE" ]]; then
        sed -r $1
    else
        sed -E $1
    fi
}

function diff_resume() {
    stats="$(git diff --shortstat $CACHED_OPTION 2> /dev/null)"
    if [ -n "$stats" ]; then
        files=$(echo "$stats" | grep "[[:digit:]]* file" -o | cut -d" " -f1)
        files=$(echo "$files""f")

        insertions=$(echo "$stats" | grep -e "[[:digit:]]* insertion" -o | cut -d" " -f1)
        if [ -z "$insertions" ];
            then insertions="0";
        fi

        deletions=$(echo "$stats" | grep -e "[[:digit:]]* deletion" -o | cut -d" " -f1)
        if [ -z "$deletions" ];
            then deletions="0";
        fi

        echo "[%B$files %{$fg[green]%}$insertions+ %{$fg[red]%}$deletions-%b] "
    fi
}

function my_current_branch() {
  # check first for tag names
  # local tag=$(git describe --tags 2> /dev/null)
  # if [[ ! -z $tag ]]; then
  #   echo "($tag)"
  # else
    echo $(git_current_branch || echo "(no branch)")
  # fi
}

function ssh_connection() {
  if [[ -n $SSH_CONNECTION ]]; then
    echo "%{$fg[green]%}%B[SSH $SSH_TTY] %b"
  fi
}

# local ret_status="%(?:%{$fg_bold[cyan]%}:%{$fg_bold[red]%})%?%{$reset_color%}"
local ret_status="%(?::%{$fg_bold[cyan]%}%? )%{$reset_color%}"

# jenv version
# rbenv version
function env_version()
{
    $(which $1 > /dev/null)
    if [[ $? != 0 ]]; then
      return
    fi
    tmp=$($1 local 2> /dev/null)
    # same directory as local defined version
    if [[ $? == 0 ]]; then
        echo $($1 version-name)
    else
        # check if decend directory of local defined version
        origin=$($1 version-origin)
        if [[ $? == 0 ]]; then
            origin=${origin%.*-version}
            actual=$(pwd)
            postfix=${actual##$origin}
            actual=${actual%$postfix}
            if [[ ${#origin} == ${#actual} ]]; then
                echo $($1 version-name)
            fi
        fi
    fi
}

# kube ps1
function my_kube_ps1(){
    start_time=$(date +%s%N)
    if [[ "on" == "$KUBE_PS1_ENABLED" ]]; then
        message="$(kube_ps1)"
        if [[ "on" == "$TCTL_PS1_ENABLED" ]]; then
            tctl_profile="$(tctl config profiles get-current)"
            if [[ "$?" == "0" ]]; then
              message+="[$tctl_profile]"
            fi
            end_time=$(date +%s%N)
            execution_time=$(( (end_time - start_time) / 1000000 ))
            log "tctl_profile took\t${execution_time}ms"
            tctl_version="$(tctl version --local-only | grep -e 'v[[:digit:]].*$' -o)"
            if [[ "$?" == "0" ]]; then
              message+=" $tctl_version"
            fi
            end_time=$(date +%s%N)
            execution_time=$(( (end_time - start_time) / 1000000 ))
            log "tctl_version took\t${execution_time}ms"
        fi

        echo "$message"
        echo '└ '
    fi
    end_time=$(date +%s%N)
    execution_time=$(( (end_time - start_time) / 1000000 ))
    log "my_kube_ps1 took\t${execution_time}ms"
}

# asdf
function asdf_current(){
  local plugin=$1
  out="$(asdf current $plugin 2>/dev/null)"
  if [[ $? != 0 ]]; then
    return
  fi
  echo $out | awk '{ print $2 }'
}

function asdf_golang(){
  if [[ "on" != "$ASDF_GOLANG" ]]; then
    return
  fi

  start_time=$(date +%s%N)
  root=$(git rev-parse --show-toplevel 2>/dev/null)
  if [[ $? != 0 ]]; then
    return
  fi
  if [[ -f "$root/go.mod" ]]; then
    echo "go@$(asdf_current golang)"
  fi
  end_time=$(date +%s%N)
  execution_time=$(( (end_time - start_time) / 1000000 ))
  log "asdf_golang took\t${execution_time}ms"
}

# git theming
ZSH_THEME_PROMPT_DEFAULT="%{$fg[white]%}"
ZSH_THEME_PROMPT_RETURNCODE_PREFIX="%{$fg_bold[red]%}"
ZSH_THEME_GIT_PROMPT_AHEAD="%{$fg_bold[magenta]%}ahead↑ "
ZSH_THEME_GIT_PROMPT_BEHIND="%{$fg_bold[cyan]%}behind↓ "
ZSH_THEME_GIT_PROMPT_STAGED="%{$fg_bold[green]%}•"
ZSH_THEME_GIT_PROMPT_REMOTE="%{$fg_bold[white]%}remote: "
ZSH_THEME_GIT_PROMPT_UNSTAGED="%{$fg_bold[red]%}•"
ZSH_THEME_GIT_PROMPT_UNTRACKED="%{$fg_bold[white]%}•"
ZSH_THEME_GIT_PROMPT_RENAMED="%{$fg[blue]%}➜"
ZSH_THEME_GIT_PROMPT_UNMERGED="%{$fg_bold[red]%}✕"
ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg_bold[gray]%}< "
ZSH_THEME_GIT_PROMPT_SUFFIX=" %b%{$fg_bold[gray]%}>%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_NO_REMOTE="%{$fg[red]%}⍉ "

# features:
# path is autoshortened to ~30 characters
# displays git status (if applicable in current folder)
# turns username green if superuser, otherwise it is white

# if superuser make the username green
if [ $UID -eq 0 ]; then NCOLOR="green"; else NCOLOR="red"; fi
if [[ -n $SSH_CONNECTION ]]; then NCOLOR="cyan"; fi


KUBE_PS1_CTX_COLOR='yellow'
 
# prompt
# PROMPT='%B$(my_kube_ps1)%b$(ssh_connection)$ret_status%{$fg[green]%}%*%{$reset_color%}·%{$fg[$NCOLOR]%}%n%B@%b%{$fg[$NCOLOR]%}%m%{$reset_color%}:%{$fg[white]%}%30<...<%~%<<%{$reset_color%} %B>>%b '
PROMPT='%B$(my_kube_ps1)$ret_status%{$fg[green]%}%*%{$reset_color%}·%{$fg[$NCOLOR]%}%n%B@%b%{$fg[$NCOLOR]%}%m%{$reset_color%}:%{$fg[white]%}%30<...<%~%<<%{$reset_color%} %B>>%b '
RPROMPT='$(asdf_golang) $(my_git_prompt)'

# LS colors, made with http://geoff.greer.fm/lscolors/
export LSCOLORS="Gxfxcxdxbxegedabagacad"
export LS_COLORS='no=00:fi=00:di=01;34:ln=00;36:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=41;33;01:ex=00;32:*.cmd=00;32:*.exe=01;32:*.com=01;32:*.bat=01;32:*.btm=01;32:*.dll=01;32:*.tar=00;31:*.tbz=00;31:*.tgz=00;31:*.rpm=00;31:*.deb=00;31:*.arj=00;31:*.taz=00;31:*.lzh=00;31:*.lzma=00;31:*.zip=00;31:*.zoo=00;31:*.z=00;31:*.Z=00;31:*.gz=00;31:*.bz2=00;31:*.tb2=00;31:*.tz2=00;31:*.tbz2=00;31:*.avi=01;35:*.bmp=01;35:*.fli=01;35:*.gif=01;35:*.jpg=01;35:*.jpeg=01;35:*.mng=01;35:*.mov=01;35:*.mpg=01;35:*.pcx=01;35:*.pbm=01;35:*.pgm=01;35:*.png=01;35:*.ppm=01;35:*.tga=01;35:*.tif=01;35:*.xbm=01;35:*.xpm=01;35:*.dl=01;35:*.gl=01;35:*.wmv=01;35:*.aiff=00;32:*.au=00;32:*.mid=00;32:*.mp3=00;32:*.ogg=00;32:*.voc=00;32:*.wav=00;32:'
