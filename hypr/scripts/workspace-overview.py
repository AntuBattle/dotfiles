#!/usr/bin/env python3

from __future__ import annotations

import json
import shutil
import subprocess
import sys
from collections import defaultdict
from dataclasses import dataclass
from typing import Any


NORMAL_WORKSPACE_COUNT = 10


@dataclass(frozen=True)
class Entry:
    label: str
    workspace: str


def run_json(command: list[str]) -> Any:
    result = subprocess.run(command, check=True, capture_output=True, text=True)
    return json.loads(result.stdout)


def notify(message: str) -> None:
    if shutil.which("notify-send") is None:
        return

    subprocess.run(["notify-send", "Workspace overview", message], check=False)


def truncate(value: str, limit: int) -> str:
    value = " ".join(value.split())
    if len(value) <= limit:
        return value
    return value[: max(0, limit - 1)] + "..."


def window_label(client: dict[str, Any]) -> str:
    app = str(client.get("class") or client.get("initialClass") or "window")
    title = str(client.get("title") or "")
    if title:
        return f"{app}: {title}"
    return app


def workspace_key(workspace: dict[str, Any]) -> str:
    return str(workspace.get("id") or workspace.get("name"))


def normal_workspace_ids(workspaces: list[dict[str, Any]]) -> list[int]:
    numeric_ids = [
        int(workspace["id"])
        for workspace in workspaces
        if isinstance(workspace.get("id"), int) and workspace["id"] > 0
    ]
    max_id = max([NORMAL_WORKSPACE_COUNT, *numeric_ids], default=NORMAL_WORKSPACE_COUNT)
    return list(range(1, max_id + 1))


def active_workspace_ids(monitors: list[dict[str, Any]]) -> set[str]:
    active_ids: set[str] = set()
    for monitor in monitors:
        workspace = monitor.get("activeWorkspace") or {}
        workspace_id = workspace.get("id")
        if workspace_id is not None:
            active_ids.add(str(workspace_id))
    return active_ids


def build_entries(
    clients: list[dict[str, Any]],
    workspaces: list[dict[str, Any]],
    monitors: list[dict[str, Any]],
) -> list[Entry]:
    clients_by_workspace: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for client in clients:
        workspace = client.get("workspace") or {}
        workspace_id = workspace.get("id")
        if workspace_id is not None:
            clients_by_workspace[str(workspace_id)].append(client)

    workspaces_by_id = {workspace_key(workspace): workspace for workspace in workspaces}
    active_ids = active_workspace_ids(monitors)
    entries: list[Entry] = []

    for workspace_id in normal_workspace_ids(workspaces):
        key = str(workspace_id)
        workspace = workspaces_by_id.get(key, {})
        monitor = str(workspace.get("monitor") or "-")
        clients_for_workspace = clients_by_workspace.get(key, [])
        marker = "*" if key in active_ids else " "
        if clients_for_workspace:
            summary = " | ".join(
                truncate(window_label(client), 52)
                for client in sorted(clients_for_workspace, key=window_label)
            )
        else:
            summary = "empty"
        count = len(clients_for_workspace)
        label = f"{marker} WS {workspace_id:>2}  {monitor:<10}  {count:>2}  {summary}"
        entries.append(Entry(label=label, workspace=key))

    special_workspaces = [
        workspace
        for workspace in workspaces
        if isinstance(workspace.get("id"), int) and workspace["id"] < 0
    ]
    for workspace in sorted(special_workspaces, key=lambda item: str(item.get("name") or "")):
        key = workspace_key(workspace)
        name = str(workspace.get("name") or key)
        monitor = str(workspace.get("monitor") or "-")
        clients_for_workspace = clients_by_workspace.get(key, [])
        summary = " | ".join(
            truncate(window_label(client), 52)
            for client in sorted(clients_for_workspace, key=window_label)
        ) or "empty"
        count = len(clients_for_workspace)
        label = f"  {name:<6} {monitor:<10}  {count:>2}  {summary}"
        entries.append(Entry(label=label, workspace=name))

    return entries


def choose_workspace(entries: list[Entry]) -> str | None:
    if shutil.which("rofi") is None:
        notify("rofi is not installed")
        return None

    labels = "\n".join(entry.label for entry in entries)
    rofi = subprocess.run(
        [
            "rofi",
            "-dmenu",
            "-i",
            "-p",
            "Workspaces",
            "-matching",
            "fuzzy",
            "-theme-str",
            "window { width: 70%; } listview { lines: 12; }",
        ],
        input=labels,
        capture_output=True,
        text=True,
        check=False,
    )
    if rofi.returncode != 0:
        return None

    selected = rofi.stdout.rstrip("\n")
    for entry in entries:
        if entry.label == selected:
            return entry.workspace
    return None


def hyprland_string(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"')


def focus_workspace(workspace: str) -> None:
    expression = f'hl.dsp.focus({{ workspace = "{hyprland_string(workspace)}" }})'
    subprocess.run(["hyprctl", "dispatch", expression], check=False)


def main() -> int:
    try:
        clients = run_json(["hyprctl", "clients", "-j"])
        workspaces = run_json(["hyprctl", "workspaces", "-j"])
        monitors = run_json(["hyprctl", "monitors", "-j"])
    except (subprocess.CalledProcessError, json.JSONDecodeError) as error:
        notify(f"Could not read Hyprland state: {error}")
        return 1

    entries = build_entries(clients, workspaces, monitors)
    workspace = choose_workspace(entries)
    if workspace is None:
        return 0

    focus_workspace(workspace)
    return 0


if __name__ == "__main__":
    sys.exit(main())
