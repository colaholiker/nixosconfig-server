{ ... }:

# Passwörter liegen NICHT im Repo, sondern nur auf dem Server unter /etc/secrets/.
# Jede Datei enthält genau das Passwort (ohne Zeilenumbruch), Rechte 0600.
#
#   /etc/secrets/backup-gpg.pass                         root:root          (timer/backup.nix)
#   /etc/secrets/imapsync/sduring83-gmail.pass           colaholiker:users  (audio + cola + elkw)
#   /etc/secrets/imapsync/audio-gulde.pass               colaholiker:users
#   /etc/secrets/imapsync/waskurzes-colaholiker.pass     colaholiker:users
#   /etc/secrets/imapsync/waskurzes-elkwholiker.pass     colaholiker:users  (deaktiviert)
#   /etc/secrets/imapsync/svw.pass                       colaholiker:users
#   /etc/secrets/imapsync/svbalingen-gmail.pass          colaholiker:users
#
# Anlegen z.B. mit:
#   sudo install -m 600 -o colaholiker -g users /dev/null /etc/secrets/imapsync/svw.pass
#   sudo -u colaholiker sh -c 'read -rs p; printf %s "$p" > /etc/secrets/imapsync/svw.pass'

{
  systemd.tmpfiles.rules = [
    "d /etc/secrets          0755 root        root  -"
    "d /etc/secrets/imapsync 0700 colaholiker users -"
  ];
}
