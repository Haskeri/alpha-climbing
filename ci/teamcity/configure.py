"""Create independent TeamCity resources. Existing IDs are preserved on retries."""
from getpass import getpass
import json
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parent
API = "http://127.0.0.1:8111/app/rest/"
PROJECT = "AlphaLab4"
VCS = PROJECT + "_Git"
BUILD = PROJECT + "_Build"

def properties(values):
    return {"property": [{"name": k, "value": v} for k, v in values.items()]}

def plan():
    project = {"id": PROJECT, "name": "Alpha — ЛР4", "parentProject": {"locator": "id:_Root"}}
    root = {"id": VCS, "name": "Alpha GitHub", "vcsName": "jetbrains.git",
            "project": {"id": PROJECT}, "properties": properties({
                "url": "https://github.com/Haskeri/alpha-climbing.git",
                "branch": "refs/heads/main", "teamcity:branchSpec": "+:refs/heads/(*)",
                "authMethod": "ANONYMOUS"})}
    steps = []
    for filename, title in [("build.sh", "Build Alpha"), ("health.sh", "Check API health"),
                            ("publish.sh", "Publish dev or prod")]:
        steps.append({"name": title, "type": "simpleRunner", "properties": properties({
            "use.custom.script": "true", "script.content": (ROOT / filename).read_text(encoding="utf-8")})})
    build = {"id": BUILD, "project": {"id": PROJECT}, "name": "Build, health and publish",
             "vcs-root-entries": {"vcs-root-entry": [{"id": VCS, "vcs-root": {"id": VCS}}]},
             "parameters": properties({"env.GIT_REF": "%teamcity.build.vcs.branch." + VCS + "%",
                 "env.GIT_SHA": "%build.vcs.number%", "env.BUILD_ID": "%teamcity.build.id%"}),
             "steps": {"step": steps}, "triggers": {"trigger": [{"type": "vcsTrigger",
                 "properties": properties({"branchFilter": "+:*"})}]},
             "settings": properties({"maximumNumberOfBuilds": "1"})}
    return [("projects", project), ("vcs-roots", root), ("buildTypes", build)]

def configure():
    token = getpass("TeamCity administrator access token: ")
    headers = {"Authorization": "Bearer " + token, "Content-Type": "application/json",
               "Accept": "application/json"}
    for endpoint, obj in plan():
        address = API + endpoint
        try:
            with urlopen(Request(address + "/id:" + obj["id"], headers=headers), timeout=30):
                print("Existing:", obj["id"])
                continue
        except HTTPError as error:
            if error.code != 404:
                raise
        request = Request(address, data=json.dumps(obj).encode(), headers=headers)
        try:
            with urlopen(request, timeout=60):
                print("Created:", obj["id"])
        except HTTPError as error:
            raise SystemExit(str(error) + " " + error.read().decode()[:1500])

if __name__ == "__main__":
    configure()
