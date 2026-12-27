#! /usr/bin/env bash

# Records commands with stinkpot and binds its search to `ctrl+r`

export STINKPOT_SESSION="${$}-${EPOCHSECONDS}"

__stinkpot_record() {
  local ENTRY EXIT=${?}
  ENTRY=$(HISTTIMEFORMAT='%s ' history 1)
  # The history entry does not change when the prompt returns without a new command (e.g., on
  # an empty line). The first prompt only sees commands of previous sessions.
  if [[ -v __STINKPOT_LAST_ENTRY && ${ENTRY} != "${__STINKPOT_LAST_ENTRY}" ]] \
    && [[ ${ENTRY} =~ ^[[:space:]]*[0-9]+\*?[[:space:]]+[0-9]+[[:space:]]+(.+)$ ]]; then
    stinkpot add --exit "${EXIT}" -- "${BASH_REMATCH[1]}"
  fi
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
