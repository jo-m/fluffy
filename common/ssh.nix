{lib, ...}: {
  services.openssh = {
    enable = true;
    allowSFTP = true;
    ports = [4721];

    hostKeys = [
      {
        bits = 384;
        path = "/etc/ssh/ssh_host_ecdsa_key";
        type = "ecdsa";
      }
    ];

    # https://man7.org/linux/man-pages/man5/sshd_config.5.html
    settings = {
      PermitRootLogin = "yes";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;

      # Hybrid post-quantum KEX first (ML-KEM, then NTRU Prime), X25519 as classical fallback.
      KexAlgorithms = [
        "mlkem768x25519-sha256"
        "sntrup761x25519-sha512"
        "sntrup761x25519-sha512@openssh.com"
        "curve25519-sha256"
        "curve25519-sha256@libssh.org"
      ];
      # AEAD-only. The Macs list only applies if a non-AEAD cipher is ever added back.
      Ciphers = [
        "chacha20-poly1305@openssh.com"
        "aes256-gcm@openssh.com"
        "aes128-gcm@openssh.com"
      ];
      Macs = [
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
      ];
    };
    extraConfig = ''
      ClientAliveCountMax 0
      ClientAliveInterval 300

      MaxAuthTries 5
      MaxSessions 10
      TCPKeepAlive no

      PrintLastLog no
    '';
  };

  services.fail2ban = {
    enable = true;
    maxretry = 5;
    bantime-increment.enable = true;
  };

  # https://www.openwall.com/lists/oss-security/2025/12/28/4
  systemd.generators.systemd-ssh-generator = "/dev/null";
  systemd.sockets.sshd-unix-local.enable = lib.mkForce false;
  systemd.sockets.sshd-vsock.enable = lib.mkForce false;

  users.users.root.openssh.authorizedKeys.keys = [
    # https://github.com/jo-m.keys
    "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBORbgVbnLpiIbBoCKL84iVO7yYuNtMLTW7vQ/dGZhs/300iE3oNxCweCdVfE0IYeCvIKnlhUnb3+8TUZYAZ0mgdIvD2I6k3va/urvH0oetjauIMfqE1N2oRejtdIARjd3Q=="
  ];
}
