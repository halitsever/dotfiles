---
title: "How to Set JAVA_HOME on a Mac in zsh"
titleTemplate: false
description: "Set JAVA_HOME on a Mac in zsh with /usr/libexec/java_home, pick a Java version, link Homebrew OpenJDK, and avoid the Intel path mistake in many .zshrc files."
headline: "JAVA_HOME on macOS: java_home, Homebrew and the right path"
date: "2026-11-28"
keyword: "set java_home"
faq: [{"q": "How do I set JAVA_HOME on a Mac?", "a": "Add export JAVA_HOME=$(/usr/libexec/java_home) to ~/.zshrc and open a new terminal. Add -v 21 or another version to pin a specific JDK."}, {"q": "Why does /usr/libexec/java_home say unable to locate a Java runtime?", "a": "It only finds JDKs registered in /Library/Java/JavaVirtualMachines. Homebrew's openjdk formula is not linked there; run the symlink command Homebrew prints after installing it."}, {"q": "What is the Homebrew OpenJDK path on Apple Silicon?", "a": "/opt/homebrew/opt/openjdk. On Intel Macs Homebrew uses /usr/local, so the path is /usr/local/opt/openjdk."}]
---

# JAVA_HOME on macOS: java_home, Homebrew and the right path

<p class="post-meta">By <a href="https://halit.org">Halit Sever</a> · <time datetime="2026-11-28">28 November 2026</time></p>

<p class="lead">Gradle, Maven, Android Studio's command line tools and many other programs read JAVA_HOME to find Java. On a Mac the clean way to set it is one line that asks macOS where the JDK is. This post shows that line, how it interacts with Homebrew's OpenJDK, and a mistake this repository's own .zshrc makes.</p>

## The one-line version

```sh
export JAVA_HOME=$(/usr/libexec/java_home)
```

`/usr/libexec/java_home` is a macOS tool that prints the home folder of an installed JDK. Put the line in `~/.zshrc`, open a new terminal, and check:

```sh
echo $JAVA_HOME
java -version
```

To pin a version when several JDKs are installed, pass `-v`:

```sh
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
/usr/libexec/java_home -V   # lists every JDK it can find
```

## What java_home can see

The tool looks at JDKs registered with the system, which live in `/Library/Java/JavaVirtualMachines`. Installers from Oracle, Adoptium and similar vendors put their JDK there. If nothing is there, it prints an error instead of a path, and `JAVA_HOME` ends up wrong or empty.

## Homebrew's OpenJDK is not registered by default

The Homebrew `openjdk` formula (27.0.1.1 on 28 November 2026) is keg-only. Homebrew's reason is that macOS already provides similar software, here the `/usr/bin/java` launcher. Keg-only means Homebrew does not link it into `/opt/homebrew/bin`, and it does not register it with macOS either. The formula's caveat says how:

```sh
sudo ln -sfn $HOMEBREW_PREFIX/opt/openjdk/libexec/openjdk.jdk \
  /Library/Java/JavaVirtualMachines/openjdk.jdk
```

After that, `/usr/libexec/java_home` finds it and the one-line version works. Versioned formulas such as `openjdk@21` print the same caveat with their own path.

## Or skip java_home and point at Homebrew directly

If you would rather not use `sudo`, set both variables from Homebrew's own path:

```sh
export JAVA_HOME="$(brew --prefix openjdk)/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"
```

`brew --prefix openjdk` prints `/opt/homebrew/opt/openjdk` on Apple Silicon and `/usr/local/opt/openjdk` on Intel, so the same line works on both. It calls `brew` once per shell start, which costs a little time; hard-code the path if that matters to you.

## The Java block in this repository's .zshrc

Earlier versions of the [Java block](/#java) read:

```sh
# java from brew openjdk
export PATH="/usr/local/opt/openjdk/bin:$PATH"
export JAVA_HOME=$(/usr/libexec/java_home)
```

That had two problems:

1. `/usr/local/opt/openjdk` is the Intel Homebrew prefix. The rest of the file assumes Apple Silicon (`/opt/homebrew/bin`), where that folder does not exist, so the `PATH` entry did nothing.
2. `java_home` only finds the Homebrew JDK after the `sudo ln` step above. Without it, the line printed an error at every shell start.

The block now asks `java_home` first and falls back to Homebrew's JDK under either prefix:

```sh
if jdk=$(/usr/libexec/java_home 2>/dev/null); then
  export JAVA_HOME="$jdk"
else
  for jdk in /opt/homebrew/opt/openjdk /usr/local/opt/openjdk; do
    if [ -d "$jdk/libexec/openjdk.jdk/Contents/Home" ]; then
      export JAVA_HOME="$jdk/libexec/openjdk.jdk/Contents/Home"
      break
    fi
  done
fi
unset jdk
```

It then puts `$JAVA_HOME/bin` on `PATH` once, so `java` and `JAVA_HOME` agree. It checks folders instead of calling `brew --prefix`, which keeps `brew` out of every shell start. The `sudo ln` step is still worth running, because tools that call `/usr/libexec/java_home` themselves only see a registered JDK.

We could not run the Mac branches for this post. The Linux run is below, and the Homebrew paths come from the formula and its documented prefixes, so check them with `ls` before relying on them.

## Linux and shared dotfiles

`/usr/libexec/java_home` exists only on macOS. When we loaded the old `.zshrc` in a Linux container, zsh printed `no such file or directory: /usr/libexec/java_home` before the prompt. The block above sends that error to `/dev/null` and leaves `JAVA_HOME` as it was when no JDK is found, so the same file loads quietly on Linux. For a single line, guard it:

```sh
[ -x /usr/libexec/java_home ] && export JAVA_HOME=$(/usr/libexec/java_home)
```

## Which file

Programs started from Finder or the Dock do not read `.zshrc`, only shells do. That is fine for builds you start in a terminal. For the order zsh reads its files, see [.zshrc vs .zprofile](/blog/zshrc-vs-zprofile). If `java` itself is not found, the steps in [command not found after a .zshrc change](/blog/zshrc-command-not-found) apply.

## FAQ

### How do I set JAVA_HOME on a Mac?

Add export JAVA_HOME=$(/usr/libexec/java_home) to ~/.zshrc and open a new terminal. Add -v 21 or another version to pin a specific JDK.

### Why does /usr/libexec/java_home say unable to locate a Java runtime?

It only finds JDKs registered in /Library/Java/JavaVirtualMachines. Homebrew's openjdk formula is not linked there; run the symlink command Homebrew prints after installing it.

### What is the Homebrew OpenJDK path on Apple Silicon?

/opt/homebrew/opt/openjdk. On Intel Macs Homebrew uses /usr/local, so the path is /usr/local/opt/openjdk.

## Related posts

- [zsh: command not found after a .zshrc change](/blog/zshrc-command-not-found)
- [adb is installed but zsh cannot find it: add platform-tools to PATH](/blog/zsh-command-not-found-adb)
- [Which zsh startup file to use: .zshrc, .zprofile or .zshenv](/blog/zshrc-vs-zprofile)
- [All posts](/blog/)
