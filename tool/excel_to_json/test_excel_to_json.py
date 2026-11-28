import unittest

from excel_to_json import REQUIRED_COLUMNS, rows_to_content_bundle


class ExcelToJsonTests(unittest.TestCase):
    def test_converts_rows_into_sections_categories_and_questions(self):
        rows = [
            (
                "مصر والمصريين",
                "تاريخ مصر",
                "media/cat_egypt_history.png",
                "أسئلة تاريخ",
                200,
                "من وحد القطرين؟",
                "media/q_pyramids.png",
                "",
                None,
                "الملك مينا",
                "",
                "",
                "",
            ),
            (
                "مصر والمصريين",
                "تاريخ مصر",
                "",
                "",
                400,
                "من فك رموز حجر رشيد؟",
                None,
                None,
                None,
                "شامبليون",
                None,
                None,
                None,
            ),
            ("", "", "", "", "", "", "", "", "", "", "", "", ""),
        ]

        bundle = rows_to_content_bundle(REQUIRED_COLUMNS, rows)
        self.assertEqual(len(bundle["sections"]), 1)
        sec = bundle["sections"][0]
        self.assertEqual(sec["name"], "مصر والمصريين")
        self.assertEqual(len(sec["categories"]), 1)
        cat = sec["categories"][0]
        self.assertEqual(cat["image"], "media/cat_egypt_history.png")
        self.assertEqual(len(cat["questions"]), 2)
        self.assertEqual(cat["questions"][0]["points"], 200)
        self.assertEqual(cat["questions"][0]["question"]["image"], "media/q_pyramids.png")
        self.assertIsNone(cat["questions"][0]["question"]["video"])
        self.assertEqual(cat["questions"][1]["points"], 400)

    def test_rejects_missing_required_columns(self):
        with self.assertRaises(ValueError):
            rows_to_content_bundle(["section", "category"], [])

    def test_rejects_invalid_points(self):
        rows = [
            ("عام", "جغرافيا", "", "", 350, "سؤال", "", "", "", "إجابة", "", "", ""),
        ]
        with self.assertRaises(ValueError):
            rows_to_content_bundle(REQUIRED_COLUMNS, rows)


if __name__ == "__main__":
    unittest.main()
