"""Install three TeamCity configurations alongside the original LR4 configuration."""
import copy
import importlib.util
import json
from getpass import getpass
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("lr4", HERE.parent / "teamcity/configure.py")
lr4 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lr4)


def configurations():
    project, vcs, template = (obj for _, obj in lr4.plan())
    yield "projects", project
    yield "vcs-roots", vcs
    for suffix, name, branches in [
        ("Feature", "Alpha / feature checks", "+:*\n-:dev\n-:prod"),
        ("Stage", "Alpha / DEV to STAGE", "+:dev"),
        ("Prod", "Alpha / PROD delivery", "+:prod"),
    ]:
        build = copy.deepcopy(template)
        build.update(id="AlphaLabs_" + suffix, name=name)
        build["triggers"]["trigger"][0]["properties"] = lr4.properties({"branchFilter": branches})
        build["settings"] = lr4.properties({"maximumNumberOfBuilds":"1", "branchFilter":branches,
                                           "artifactRules":"evidence => evidence"})
        def step(title, script):
            return {"name":title,"type":"simpleRunner","properties":lr4.properties({
                "use.custom.script":"true","script.content":"#!/bin/sh\nset -eu\n" + script})}
        checks = 'sudo -n docker run --rm "alpha-checks:$BUILD_ID" '
        steps = [step("Build API", "sh ci/teamcity/build.sh"),
                 step("Prepare analyzers", 'sudo -n docker build -f ci/labs/checks.Dockerfile -t "alpha-checks:$BUILD_ID" .'),
                 step("Python quality gate", checks + "ruff check --select E9,F63,F7,F82 server"),
                 step("Secrets gate", checks + "gitleaks dir --redact --no-banner ."),
                 step("SQL policy", checks + "python ci/labs/sql_policy.py"),
                 step("Unit and integration tests", checks + "python -m unittest discover -v -s server/tests"),
                 step("API health", "sh ci/teamcity/health.sh")]
        if suffix != "Feature":
            steps += [step("Publish revision", "sh ci/teamcity/publish.sh"),
                      step("Compare, migrate and deploy", "bash ci/labs/release.sh")]
        build["steps"] = {"step":steps}
        yield "buildTypes", build


def main():
    token = getpass("TeamCity access token: ")
    for route, obj in configurations():
        endpoint = lr4.API + route
        headers = {"Authorization":"Bearer " + token, "Content-Type":"application/json","Accept":"application/json"}
        try:
            with urlopen(Request(endpoint + "/id:" + obj["id"], headers=headers),timeout=30):
                print("Already present:", obj["id"])
                continue
        except HTTPError as exc:
            if exc.code != 404:
                raise
        with urlopen(Request(endpoint, headers=headers, data=json.dumps(obj).encode()), timeout=60):
            print("Created:", obj["id"])


if __name__ == "__main__":
    main()
