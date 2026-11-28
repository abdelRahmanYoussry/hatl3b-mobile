#!/usr/bin/env python3
"""Convert a Hatl3ab questions Excel workbook (.xlsx) into content.json.

Expected header columns (row 1):
    section, category, category_image, category_description, points,
    question_text, question_image, question_video, question_audio,
    answer_text, answer_image, answer_video, answer_audio

Optional ID columns:
    section_id, category_id, question_id

Usage:
    python tool/excel_to_json/excel_to_json.py input.xlsx -o assets/content/content.json
    python tool/excel_to_json/excel_to_json.py --template questions_template.xlsx
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Iterable

REQUIRED_COLUMNS: tuple[str, ...] = (
    "section",
    "category",
    "category_image",
    "category_description",
    "points",
    "question_text",
    "question_image",
    "question_video",
    "question_audio",
    "answer_text",
    "answer_image",
    "answer_video",
    "answer_audio",
)

DEFAULT_VALID_POINTS = (200, 400, 600)


def _clean_str(value: Any) -> str:
    if value is None:
        return ""
    return str(value).strip()


def _nullable_str(value: Any) -> str | None:
    s = _clean_str(value)
    if not s or s.lower() == "null":
        return None
    return s


def _make_id(prefix: str, label: str, index: int) -> str:
    ascii_slug = re.sub(r"[^a-z0-9]+", "_", label.lower()).strip("_")
    if ascii_slug:
        return ascii_slug
    return f"{prefix}_{index:02d}"


def rows_to_content_bundle(
    headers: Iterable[Any],
    rows: Iterable[Iterable[Any]],
    *,
    valid_points: tuple[int, ...] = DEFAULT_VALID_POINTS,
) -> dict[str, Any]:
    """Convert raw header + data rows into the Hatl3ab content.json dict."""
    header_list = [_clean_str(h) for h in headers]
    col_index = {name: idx for idx, name in enumerate(header_list) if name}

    missing = [col for col in REQUIRED_COLUMNS if col not in col_index]
    if missing:
        raise ValueError(f"Missing required columns: {', '.join(missing)}")

    def cell(row_tuple: tuple[Any, ...], name: str) -> Any:
        idx = col_index.get(name)
        if idx is None or idx >= len(row_tuple):
            return None
        return row_tuple[idx]

    sections_by_key: dict[str, dict[str, Any]] = {}
    categories_by_key: dict[tuple[str, str], dict[str, Any]] = {}
    question_counters: dict[str, int] = {}

    for row_num, raw_row in enumerate(rows, start=2):
        row = tuple(raw_row)
        if all(_clean_str(v) == "" for v in row):
            continue

        section_name = _clean_str(cell(row, "section"))
        category_name = _clean_str(cell(row, "category"))
        question_text = _clean_str(cell(row, "question_text"))
        answer_text = _clean_str(cell(row, "answer_text"))
        points_raw = _clean_str(cell(row, "points"))

        if not section_name:
            raise ValueError(f"Row {row_num}: 'section' is required")
        if not category_name:
            raise ValueError(f"Row {row_num}: 'category' is required")
        if not question_text:
            raise ValueError(f"Row {row_num}: 'question_text' is required")
        if not answer_text:
            raise ValueError(f"Row {row_num}: 'answer_text' is required")

        try:
            points = int(float(points_raw))
        except ValueError as exc:
            raise ValueError(f"Row {row_num}: invalid 'points' value '{points_raw}'") from exc

        if valid_points and points not in valid_points:
            raise ValueError(
                f"Row {row_num}: 'points' ({points}) must be one of {list(valid_points)}"
            )

        section_id = _clean_str(cell(row, "section_id"))
        if section_name not in sections_by_key:
            resolved_section_id = section_id or _make_id(
                "sec", section_name, len(sections_by_key) + 1
            )
            sections_by_key[section_name] = {
                "id": resolved_section_id,
                "name": section_name,
                "categories": [],
            }
        section_obj = sections_by_key[section_name]

        cat_key = (section_name, category_name)
        if cat_key not in categories_by_key:
            category_id = _clean_str(cell(row, "category_id")) or _make_id(
                "cat", category_name, len(categories_by_key) + 1
            )
            cat_obj = {
                "id": category_id,
                "name": category_name,
                "image": _clean_str(cell(row, "category_image")),
                "description": _clean_str(cell(row, "category_description")),
                "questions": [],
            }
            categories_by_key[cat_key] = cat_obj
            section_obj["categories"].append(cat_obj)
        else:
            cat_obj = categories_by_key[cat_key]
            if not cat_obj["image"]:
                cat_obj["image"] = _clean_str(cell(row, "category_image"))
            if not cat_obj["description"]:
                cat_obj["description"] = _clean_str(cell(row, "category_description"))

        cat_id = cat_obj["id"]
        question_counters[cat_id] = question_counters.get(cat_id, 0) + 1
        q_id = _clean_str(cell(row, "question_id")) or f"{cat_id}_{question_counters[cat_id]:03d}"

        cat_obj["questions"].append(
            {
                "id": q_id,
                "points": points,
                "question": {
                    "text": question_text,
                    "image": _nullable_str(cell(row, "question_image")),
                    "video": _nullable_str(cell(row, "question_video")),
                    "audio": _nullable_str(cell(row, "question_audio")),
                },
                "answer": {
                    "text": answer_text,
                    "image": _nullable_str(cell(row, "answer_image")),
                    "video": _nullable_str(cell(row, "answer_video")),
                    "audio": _nullable_str(cell(row, "answer_audio")),
                },
            }
        )

    return {"sections": list(sections_by_key.values())}


def validate_media_paths(bundle: dict[str, Any], content_root: Path) -> list[str]:
    """Return a list of missing media paths referenced by [bundle]."""
    missing: list[str] = []

    def check(rel: str | None) -> None:
        if not rel:
            return
        full = content_root / rel
        if not full.exists():
            missing.append(str(full))

    for section in bundle.get("sections", []):
        for cat in section.get("categories", []):
            check(cat.get("image") or None)
            for q in cat.get("questions", []):
                for side in ("question", "answer"):
                    media = q.get(side, {})
                    check(media.get("image"))
                    check(media.get("video"))
                    check(media.get("audio"))

    return missing


def write_template(output_path: Path) -> None:
    """Create a starter .xlsx template with all required columns and one sample row."""
    import openpyxl

    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "Questions"
    ws.append(list(REQUIRED_COLUMNS))
    ws.append(
        [
            "مصر والمصريين",
            "تاريخ مصر",
            "media/cat_egypt_history.png",
            "أسئلة عن التاريخ المصري القديم والحديث.",
            200,
            "في أي محافظة تقع أهرامات الجيزة؟",
            "media/q_pyramids.png",
            "",
            "",
            "محافظة الجيزة",
            "",
            "",
            "",
        ]
    )
    output_path.parent.mkdir(parents=True, exist_ok=True)
    wb.save(output_path)


def convert_xlsx(
    input_path: Path,
    output_path: Path,
    *,
    sheet_name: str | None = None,
    check_media_root: Path | None = None,
) -> dict[str, Any]:
    """Read [input_path] (.xlsx) and write Hatl3ab content JSON to [output_path]."""
    import openpyxl

    wb = openpyxl.load_workbook(input_path, read_only=True, data_only=True)
    try:
        ws = wb[sheet_name] if sheet_name else wb.active
        row_iter = ws.iter_rows(values_only=True)
        try:
            headers = next(row_iter)
        except StopIteration as exc:
            raise ValueError("Workbook sheet is empty") from exc

        bundle = rows_to_content_bundle(headers, row_iter)
    finally:
        wb.close()

    if check_media_root is not None:
        missing = validate_media_paths(bundle, check_media_root)
        if missing:
            raise FileNotFoundError(
                "Missing referenced media files:\n  - " + "\n  - ".join(missing)
            )

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(
        json.dumps(bundle, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return bundle


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Convert a Hatl3ab Excel workbook (.xlsx) to content.json."
    )
    parser.add_argument("input", nargs="?", type=Path, help="Path to input .xlsx file")
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=Path("assets/content/content.json"),
        help="Path to output JSON file (default: assets/content/content.json)",
    )
    parser.add_argument("--sheet", default=None, help="Worksheet name (defaults to active sheet)")
    parser.add_argument(
        "--check-media",
        type=Path,
        default=None,
        help="Optional content root (e.g. assets/content) to verify referenced media files exist",
    )
    parser.add_argument(
        "--template",
        type=Path,
        default=None,
        help="Generate an example .xlsx template at the given path and exit",
    )

    args = parser.parse_args(argv)

    if args.template is not None:
        write_template(args.template)
        print(f"Wrote template workbook to {args.template}")
        return 0

    if args.input is None:
        parser.error("input .xlsx path is required unless --template is provided")

    bundle = convert_xlsx(
        args.input,
        args.output,
        sheet_name=args.sheet,
        check_media_root=args.check_media,
    )
    section_count = len(bundle["sections"])
    cat_count = sum(len(s["categories"]) for s in bundle["sections"])
    q_count = sum(len(c["questions"]) for s in bundle["sections"] for c in s["categories"])
    print(
        f"Wrote {args.output} ({section_count} sections, {cat_count} categories, {q_count} questions)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
