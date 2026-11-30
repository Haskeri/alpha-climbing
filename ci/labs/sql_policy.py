"""Check all tracked SQL using the PostgreSQL parser. Print only paths and rule names."""
import sys
from pathlib import Path
from pglast import parse_sql
from pglast.visitors import Visitor


class Check(Visitor):
    def __init__(self):
        self.issues = []

    def visit_GrantStmt(self, ancestors, node):
        if node.is_grant and any(role.roletype.name == "ROLESPEC_PUBLIC" for role in node.grantees):
            self.issues.append("grant-to-public")

    def visit_CopyStmt(self, ancestors, node):
        if node.is_program:
            self.issues.append("server-side-program")

    def visit_DeleteStmt(self, ancestors, node):
        if node.whereClause is None:
            self.issues.append("unbounded-delete")

    def visit_UpdateStmt(self, ancestors, node):
        if node.whereClause is None:
            self.issues.append("unbounded-update")


def check(path):
    # pg_dump emits a matching pair of psql session guards in recent versions.
    sql = "\n".join(line for line in path.read_text(encoding="utf-8").splitlines()
                    if not line.startswith(("\\restrict ", "\\unrestrict ")))
    visitor = Check()
    visitor(parse_sql(sql))
    for issue in visitor.issues:
        print(path, issue)
    return bool(visitor.issues)


if __name__ == "__main__":
    paths = sorted(Path(".").rglob("*.sql"))
    if not paths:
        sys.exit("No SQL sources found")
    results = [check(path) for path in paths]
    print(f"SQL files checked: {len(paths)}")
    sys.exit(int(any(results)))
