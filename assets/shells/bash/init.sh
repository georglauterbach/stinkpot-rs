#! /usr/bin/env bash

# Records commands with stinkpot and binds its search to `ctrl+r`

export STINKPOT_SESSION="${$}-${EPOCHSECONDS}"

__stinkpot_record() {
  local ENTRY NUMBER='\#' EXIT=${?}
  ENTRY=$(HISTTIMEFORMAT='%s ' history 1)
  # Bash increases the command number for every command, but not for an empty line. The first
  # prompt only sees commands of previous sessions.
  NUMBER=${NUMBER@P}
  # If the history entry did not change either, Bash dropped the command: `*dups` drops a
  # repeated command, which we record; `ignorespace` drops a hidden command, which we skip.
  # shortcut: with `ignoreboth`, both look the same, so a hidden command counts as a re-run of
  # the previous one; upgrade when Bash exposes the last command line
  if [[ -v __STINKPOT_LAST_NUMBER && ${NUMBER} != "${__STINKPOT_LAST_NUMBER}" ]] \
    && [[ ${ENTRY} != "${__STINKPOT_LAST_ENTRY}" || ${HISTCONTROL} == *@(dups|ignoreboth)* ]] \
    && [[ ${ENTRY} =~ ^[[:space:]]*[0-9]+\*?[[:space:]]+[0-9]+[[:space:]]+(.+)$ ]]; then
    stinkpot add --exit "${EXIT}" -- "${BASH_REMATCH[1]}"
  fi
  __STINKPOT_LAST_NUMBER=${NUMBER}
  __STINKPOT_LAST_ENTRY=${ENTRY}
  # Preserve the user command's status for later PROMPT_COMMAND entries (e.g. Starship)
  return "${EXIT}"
}

__stinkpot_search() {
  local OUT
  OUT=$(stinkpot search -- "${READLINE_LINE}") || return
  [[ -n ${OUT} ]] && {
    READLINE_LINE=${OUT}
    READLINE_POINT=${#READLINE_LINE}
  }
}

if [[ ${PROMPT_COMMAND} != *__stinkpot_record* ]]; then
  PROMPT_COMMAND="__stinkpot_record${PROMPT_COMMAND+; ${PROMPT_COMMAND}}"
fi

bind -x '"\C-r": __stinkpot_search'
