const completionShells = {'bash', 'zsh', 'fish', 'powershell'};

const _bash = r'''
_portfly() {
  local IFS=$'\n'
  COMPREPLY=($(portfly __complete "${COMP_WORDS[@]:1:COMP_CWORD-1}" "=${COMP_WORDS[COMP_CWORD]}" 2>/dev/null))
}
complete -F _portfly portfly
''';

const _zsh = r'''
#compdef portfly
_portfly() {
  local -a items
  items=("${(@f)$(portfly __complete "${(@)words[2,CURRENT-1]}" "=${words[CURRENT]}" 2>/dev/null)}")
  compadd -a items
}
if [ "$funcstack[1]" = "_portfly" ]; then
  _portfly "$@"
else
  compdef _portfly portfly
fi
''';

const _fish = r'''
complete -c portfly -f -a '(portfly __complete (commandline -opc)[2..-1] (string join "" = (commandline -ct)) 2>/dev/null)'
''';

const _powershell = r'''
Register-ArgumentCompleter -Native -CommandName portfly -ScriptBlock {
  param($wordToComplete, $commandAst, $cursorPosition)
  $words = @($commandAst.CommandElements | Select-Object -Skip 1 |
    Where-Object { $_.Extent.EndOffset -lt $cursorPosition } | ForEach-Object { $_.ToString() })
  portfly __complete @words "=$wordToComplete" 2>$null | ForEach-Object {
    [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
  }
}
''';

String completionScript(String shell) => switch (shell) {
  'bash' => _bash,
  'zsh' => _zsh,
  'fish' => _fish,
  _ => _powershell,
}.trim();
