{ self, ... }: {
  system = {
    # Automatic/Unattended upgrades in general are one of the dumbest things you can set up
    # on virtually any Linux distribution. While NixOS would logically mitigate some of its
    # side effects, you are still risking a system that breaks without you knowing. If the
    # bootloader also breaks during the upgrade, you may not be able to roll back at all.
    # tl;dr: upgrade manually, review changelogs.
    autoUpgrade.enable = false;

    # Record the flake revision in the system profile. Nix sets shortRev on a
    # clean tree and dirtyShortRev ("<rev>-dirty") on a dirty one, so the
    # recorded revision always states its own cleanliness (code review P1.10).
    configurationRevision = self.shortRev or self.dirtyShortRev;
  };

  # NOTE: environment.etc."nyx".source = self was removed (code review
  # P1.10): it copied the entire flake worktree — including uncommitted
  # changes — into the nix store and /etc on every rebuild, and nothing in
  # the repo consumed it. For manual rollbacks, rebuild from any checkout of
  # the repo instead.
}
