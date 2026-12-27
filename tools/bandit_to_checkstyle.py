import json
import sys
import xml.etree.ElementTree as ET
from collections import defaultdict


def build_checkstyle(report):
    root = ET.Element("checkstyle", version="4.3")
    files = defaultdict(list)

    for finding in report.get("results", []):
        files[finding.get("filename", "unknown")].append(finding)

    for filename, findings in files.items():
        file_element = ET.SubElement(root, "file", name=filename)
        for finding in findings:
            severity = finding.get("issue_severity", "MEDIUM").lower()
            severity = {"high": "error", "medium": "warning", "low": "info"}.get(
                severity, "warning"
            )
            ET.SubElement(
                file_element,
                "error",
                line=str(finding.get("line_number", 1)),
                column="1",
                severity=severity,
                message=finding.get("issue_text", "Bandit finding"),
                source=finding.get("test_id", "Bandit"),
            )

    return root


def main():
    with open(sys.argv[1], encoding="utf-8") as report_file:
        report = json.load(report_file)

    tree = ET.ElementTree(build_checkstyle(report))
    ET.indent(tree, space="  ")
    tree.write(sys.argv[2], encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    main()