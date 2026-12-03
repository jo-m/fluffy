{lib, ...}: {
  services.openssh = {
    enable = true;
    allowSFTP = true;
    ports = [4721];

    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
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
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN9enr+MiM3M3w6x3e/ZNgAaK9Bznb6kHmj8i6RBUzq8"
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAIE3KdA2UFMDlyfSHbfxvmEycwQlUHlzFva/LvXzV6/oPqpVw91A8pFLvt2m4Op6BLVIy/sn8rN/buIjOxzEq434JJxGQgzqBx3WWDsHU0V2/CJFWQIh/1z/wnnx/IIyD9ytD6cn/DBuLa8DwFiGORrvZ77Sy3BuYdloKb2uTkqk4zuFlEVL+YYT6Pv8L2TvWcBZSqPUnvEcuetIr4lWegBaLSLMUz5aBJ1JFyc5yCpqErP1IOz8p+/ulE5JaWsnHlOr5L3VtExM/pFhzcCsboEW5nYNDNAGWUstsJz8Gjho7se0MfiXVGMW5U8D8bth7sCo8DA2EOmgUTE8hqUFejYnf5RO1AEJp8S6bGqhsAUzJB0Ps9FB+6F2n3bO0oeT7CcWgG/3niFzA4l7NLhJMFvY4GSG65AdsoyRog3pdm5j2NQ+PqwZQFi4p+JIVd9o4VCQljR42rPjHlLBYcD99fXx1JIQhlW7zyE+pCfIhpohQ7UE7mG7qio/5lL2SwGd86tOTnPskhU53rzDB5kTPsdbDhO17l+VZJ01/d+dlhJv2qi4wNtwQkRhdiXF5iK56VZKD69PE4yKNN5ksTsP+hp585PLAYldiWwIjD4KlkfXjiXg5TI4cPX1xHGxCMheTwM9i9PjVPTiqfk31uxtfIXJNhsZo6nDXWM855UIk1Ka56lR5Iuhz0xuBLSnw/Fr9ny6T8tEfmJfOihxyFzzj76LWxB8pAsN7ORG4qqBbkrhWBlxxmRoWm/Se3pH1BdGI0PRjTYBvP3wbLdHZOeu5vn2dqV6g4j7dMmr8tLxvjQLLKkHXoicqsoBOibXMcL5sybUDjZlKt3Ih5GykVVcHvtNgLYRn6+Bp+A6c4dclg+SbzfjB46Lv7y4M32CJU9jwk9liwSPKNvLL7E9tWhUdMQDKNIPFSYhwoW8pc3DKQWjdMOCCAggED+MnsqrZ7LVRoHzGQzIflFMCEVozgDkoixy9Q/NU4ox6HCuc+v8KNSKienP6Ra6dRWbNJvJ6CkvtHCSwDx+oHC+2dlIt5Auum25sRsLSFJONQglE9eoZdjOQBqKNzQCgZanU8KTltTE6kTqJpBP64Rq/jvZ5p6VEOffYq4i1A96xQGgdOoXZUksw8XMbqLthHrh5S5bGDFdVBvwsNVmrRD6h72b+iZiQ8q1mC8I2K/F3EhATvJlApNXOXheVvnIrvaKZabI1PglqcFFAar01dZ4JzU3tmJMKv2V7Ph79bue6BMcEJE23qGmDR2RW9Qlmec+xmZUkQyA6DJ4Va5bpJtklqN6nENfpTAboOmM8I7PXg+JG17D4vJsjHgqWmQilGm+Xas3NLYveGaMBHI/ucN233D22BNKDa/QdDhiErA4HQEkuVA252DOx7tL0ZPH5bmHaG95uBK2vJR2LdGIegc+7bdoA4omssVWgKLqAlwbrctapHc2Gve0By01G8mGi6X9bTpPHvu82MNLdOLadCvKMBLebbZlhoe91Orfrs6Fp1YpeztxHBGOyYgds8tWSUq6aFWUoUDuY9fZR8Q2zhTz3spdvIBHpz3JwBHeAdCWbjCSlqx1RVs8qi5/WilYev07QNdhif+iuzsAbpKHRnfhbpQCsQH1TN6mIdSX7+eGKxcPJdXk8V14Wonsjhv1Emxv5KKbptYJbDgTNREyTzZbNEfjDLFxsV9DxP0tUcx6hPWoJT7e401bQcgKBDCk9u3pN+b2hXU/yYVuWqErhTKMa8jDOUqdnowL/+9H/agl7/AddmUNlHB2whebEOU6I8lGtmYdXTWfM"
  ];
}
