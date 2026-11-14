# SSH configuration

## Manage keys

Generate a new key:

```sh
ssh-keygen -t ed25519 -a 100 -f ~/.ssh/<key>
```

Add a key to the macOS Keychain:

```sh
ssh-add --apple-use-keychain ~/.ssh/<key>
ssh-add --apple-load-keychain ~/.ssh/<key>
```

View the fingerprint of a key:

```sh
ssh-keygen -l -f ~/.ssh/<key>
```
