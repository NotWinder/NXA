{ lib, ... }:
let
  inherit (lib.strings) concatStringsSep;

  pagerArgs = [
    "--RAW-CONTROL-CHARS" # Only allow colors.
    "--wheel-lines=5"
    "--LONG-PROMPT"
    "--no-vbell"
    " --wordwrap" # Wrap lines at spaces.
  ];
in
{
  # Variables that I want to set globally on all systems
  environment.variables = {
    # editors
    EDITOR = "nvim";
    VISUAL = "nvim";
    SUDO_EDITOR = "nvim";

    # pager stuff
    MANPAGER = "nvim -c 'set ft=man bt=nowrite noswapfile nobk shada=\\\"NONE\\\" ro noma' +Man! -o -";
    SYSTEMD_PAGERSECURE = "true";
    PAGER = "less -FR";
    LESS = concatStringsSep " " pagerArgs;
    SYSTEMD_LESS = concatStringsSep " " (pagerArgs
      ++ [
      "--quit-if-one-screen"
      "--chop-long-lines"
      "--no-init" # Keep content after quit.
    ]);
  };

  # SSH_AUTH_SOCK used to live in environment.variables, but those values are
  # shell-quoted on output, so "${UID}" was emitted literally and never
  # expanded (code review P1.4). A profile.d snippet is sourced by login
  # shells and expands $UID at runtime; it only points at the socket when one
  # actually exists, so ssh falls back to its normal identity files otherwise.
  # Note: fish does not read /etc/profile; add an equivalent snippet there if
  # fish sessions need it.
  environment.etc."profile.d/ssh-auth-sock.sh".text = ''
    if [ -S "/run/user/$(id -u)/keyring/ssh" ]; then
      export SSH_AUTH_SOCK="/run/user/$(id -u)/keyring/ssh"
    fi
  '';
}
