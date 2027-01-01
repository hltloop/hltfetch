# hltfetch

## Description

hltfetch is a minimal and simple fetch made in POSIX shell controlled by arguments.

Current supported distros: Alpine, Arch, Artix, Bedrock, CachyOS, Chimera, Crux, Debian, Devuan, Dragonfly, Endeavouros, Fedora, Freebsd, Garuda, Gentoo, Guix, Haiku, Kali Linux, Linux Mint, LITHIC, Manjaro, Mxlinux, Netbsd, NixOS, Openbsd, Opensuse, Raspbian, Rhell, Rocky, Slackware, Tumbleweed, Ubuntu, Void, ZorinOS logos. Every other distro is supported by a generic Tux logo.

## Dependencies

- POSIX compatible shell.
- Busybox or GNU Coreutils (prefer Busybox, some tools implementations might change when using GNU Coreutils).
- GNU awk.

## Installating

As root:

```sh
make install
```

## How It Works

hltfetch is made over a simple proposal: every system information is displayed only when it is passed as an argument.

**Examples**:

```sh
$ hltfetch --hostname --libc --init --hostname --arch
    .--.           hostname   : rikka
   |o_o |          libc       : musl
   |:_/ |          init       : runit
  //   \\ \\       hostname   : rikka
 (|     | )        arch       : x86_64
/'\\_   _/`\\      
\\___)=(___/      
$ 
```

The system information appears on the argument order:

```sh
$ hltfetch --arch --libc --init --hostname
    .--.           arch       : x86_64
   |o_o |          libc       : musl
   |:_/ |          init       : runit
  //   \\ \\       hostname   : rikka
 (|     | )        
/'\\_   _/`\\      
\\___)=(___/       
$ 
```

## License

This project is under GNU GPL v3. See [LICENSE](LICENSE).

## Credits
- Distro logos: [fastfetch](https://github.com/fastfetch-cli/fastfetch).
- Generic logo (tux): [cowsay](https://github.com/cowsay-org/cowsay).
Check [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES) for the complete text of each licenses.
