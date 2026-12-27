oh-my-posh init powershell --config "$HOME\omp.json" | Invoke-Expression
fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
