# Dotfiles

A collection of my dotfiles.

Probably nothing for you to see here... Move along :)

# VS Code workspace trust

VS Code has no `settings.json` key for trusted folders. It keeps the list in
`~/.vscode-shared/sharedStorage/state.vscdb` (SQLite, table `ItemTable`, key
`content.trust.model.key`). The same key in
`~/Library/Application Support/Code/User/globalStorage/state.vscdb` is not
read (checked on VS Code 1.149). A trusted folder trusts everything under it.

`vscode/set-workspace-trust.py` edits the list. Quit VS Code first: a running
instance holds its own copy.

```sh
vscode/set-workspace-trust.py --list
vscode/set-workspace-trust.py ~/p/github.com/me          # add
vscode/set-workspace-trust.py --remove ~/p/github.com/me # remove
```

In the UI it is Command Palette → **Workspaces: Manage Workspace Trust**.

# References

See

- https://dotfiles.github.io/
- https://github.com/mathiasbynens/dotfiles/blob/master/.osx
- https://medium.com/@webprolific/getting-started-with-dotfiles-43c3602fd789
- http://www.anishathalye.com/2014/08/03/managing-your-dotfiles/
