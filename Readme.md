<p align="center" class="logo-section">
<img src="/icon.svg" height="80" width="80" alt="Dotfiles icon"/>
</br>
<img src="https://halitsever-api.vercel.app/api/repo-title?title=Dotfiles">

<p align="center">
Personal macOS dotfiles: an Oh My Zsh .zshrc with Homebrew, pnpm, Android SDK, Java, pyenv and gvm setup plus git aliases.<br>
<br/>
<br/>
<img src="https://img.shields.io/github/sponsors/halitsever" alt="GitHub Sponsors"/>
</p>
<p align="center">
<a align="center" href="https://projects.halit.org/dotfiles/">Documentation</a>
  </p>
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/details"/>
</p>

### What the .zshrc sets up

- **Oh My Zsh** with the `agnoster` theme and the `git` plugin
- PATH setup for Homebrew (`/opt/homebrew`), Cargo, `~/.local/bin`, pnpm and Android SDK platform tools, plus `JAVA_HOME` from `/usr/libexec/java_home` or Homebrew's OpenJDK on Apple Silicon and Intel
- pyenv, gvm and fastfetch load only when they are installed
- Git aliases (`gs`, `ga`, `gc`, `gp`) and shell shortcuts (`cls`, `zshconfig`, `reload`)
- Shared zsh history (Oh My Zsh's sizes, consecutive duplicates skipped). Completion comes from Oh My Zsh's own `compinit`
- CI checks `.zshrc` syntax with `zsh -n` on every push and pull request

<p align="center" >
<img src="https://halitsever-api.vercel.app/api/installation"/>
</p>

### Install the zshrc on macOS

Install zsh and [Oh My Zsh](https://ohmyz.sh/) first. The paths in `.zshrc` assume macOS (Homebrew in `/opt/homebrew`, SDKs under `~/Library`).

```sh
git clone https://github.com/halitsever/dotfiles.git ~/dotfiles
cp ~/.zshrc ~/.zshrc.backup
ln -sf ~/dotfiles/.zshrc ~/.zshrc
source ~/.zshrc
```

Homebrew's `openjdk` is keg-only. The `.zshrc` finds it without help, but `/usr/libexec/java_home` and the system `java` launcher only see it after the symlink step from `brew info openjdk`:

```sh
sudo ln -sfn "$(brew --prefix)/opt/openjdk/libexec/openjdk.jdk" /Library/Java/JavaVirtualMachines/openjdk.jdk
```

<p align="center" href="https://github.com/halitsever/dotfiles/issues">
<img src="https://halitsever-api.vercel.app/api/issue"/>
</p>

<p align="center">
Found a bug or have an idea? Open an <a href="https://github.com/halitsever/dotfiles/issues">issue</a>.<br/>
Read the <a href=".github/CONTRIBUTING.md">contributing guide</a> before sending a pull request.
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/sponsor"/>
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/license"/>
</p>

<p align="center">
  MIT LICENSE
</p>
