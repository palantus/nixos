#HACK: this is all hard-coded to ghost until KDL and nix interplay nicely or I adopt a
#something some sort of wrapper.... another rabbit hole
# as of 26.01.24 the `power-off-monitor` actions listed by `niri msg action`
# haven't actually been implemented in the src:
# `https://github.com/YaLTeR/niri/blob/d7184a04b904e07113f4623610775ae78d32394c/niri-ipc/src/lib.rs#L202`

{
  pkgs,
  ...
}:
let

  #
  # ========== Toggle All Monitors ==========
  #
  # Toggle on/off all monitors. Toggle on all monitors if _any_ monitor is off.

  # TODO(niri):requisite niri actions not yet available

  #
  # ========== Toggle Gaming Mode ==========
  #
  # Toggle on/off all non-primary monitors (gaming mode)

  # TODO(niri):requisite niri actions not yet available

  #
  # ========== Toggle Zen Mode ==========
  #
  # Toggle workspaces on all non-primary monitors between default and empty
  toggleMonitorZen = pkgs.writeShellApplication {
    name = "toggleMonitorZen";
    text = ''
      #!/bin/bash
      niri msg action focus-monitor "DP-2" &&
      niri msg action focus-workspace 2 &&
      niri msg action focus-monitor "DP-3" &&
      niri msg action focus-workspace 2 &&
      niri msg action focus-monitor "HDMI-A-1" &&
      niri msg action focus-workspace 2 &&
      niri msg action focus-monitor "DP-1"
    '';
  };

  bitwardenFloat = pkgs.writeShellApplication {
    name = "niri-bitwarden-float";
    runtimeInputs = [ pkgs.python3 ];
    text = ''
      exec python3 - <<'PY'
      import json
      import os
      import re
      import socket
      import time

      title_re = re.compile(r"Extension:.*Bitwarden Password Manager", re.IGNORECASE)
      app_id_re = re.compile(r"^firefox$", re.IGNORECASE)

      def send_action(action):
          with socket.socket(socket.AF_UNIX) as connection:
              connection.connect(os.environ["NIRI_SOCKET"])
              connection.sendall(json.dumps({"Action": action}).encode())
              connection.shutdown(socket.SHUT_WR)
              while connection.recv(4096):
                  pass

      def matches(window):
          return bool(
              app_id_re.search(window.get("app_id", ""))
              and title_re.search(window.get("title", ""))
          )

      def act_on(window):
          window_id = window["id"]
          send_action({"MoveWindowToFloating": {"id": window_id}})
          send_action({"SetWindowWidth": {"id": window_id, "change": {"SetFixed": 600}}})
          send_action({"SetWindowHeight": {"id": window_id, "change": {"SetFixed": 400}}})
          print(f"Floated Bitwarden window {window_id} at 600x400", flush=True)

      windows = {}
      while True:
          try:
              with socket.socket(socket.AF_UNIX) as event_socket:
                  event_socket.connect(os.environ["NIRI_SOCKET"])
                  event_socket.sendall(b'"EventStream"')
                  event_socket.shutdown(socket.SHUT_WR)
                  stream = event_socket.makefile("r", encoding="utf-8")
                  for line in stream:
                      event = json.loads(line)
                      if "WindowsChanged" in event:
                          current = {}
                          for window in event["WindowsChanged"]["windows"]:
                              matched = matches(window)
                              if matched and not windows.get(window["id"], False):
                                  act_on(window)
                              current[window["id"]] = matched
                          windows = current
                      elif "WindowOpenedOrChanged" in event:
                          window = event["WindowOpenedOrChanged"]["window"]
                          matched = matches(window)
                          if matched and not windows.get(window["id"], False):
                              act_on(window)
                          windows[window["id"]] = matched
                      elif "WindowClosed" in event:
                          windows.pop(event["WindowClosed"]["id"], None)
          except KeyboardInterrupt:
              break
          except (OSError, KeyError, json.JSONDecodeError) as error:
              print(f"Niri event stream failed: {error}; retrying in 2s", flush=True)
              time.sleep(2)
      PY
    '';
  };
in
{
  home.packages = [
    toggleMonitorZen
    bitwardenFloat
  ];
}
