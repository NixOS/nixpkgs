<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
import copy
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
import copy
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
import unittest
from nixos_render_docs_redirects import (
    add_content,
    move_content,
    rename_identifier,
    remove_and_redirect,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    update_locations,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    update_locations,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    IdentifierExists,
    IdentifierNotFound,
)


class RedirectsTestCase(unittest.TestCase):
    def test_add_content(self):
        initial_redirects = {
            "bar": ["path/to/bar.html#bar"],
            "foo": ["path/to/foo.html#foo"],
        }
        final_redirects = {
            "bar": ["path/to/bar.html#bar"],
            "baz": ["path/to/baz.html#baz"],
            "foo": ["path/to/foo.html#foo"],
        }

        result = add_content(initial_redirects, "baz", "path/to/baz.html")
        self.assertEqual(list(result.items()), list(final_redirects.items()))

        with self.assertRaises(IdentifierExists):
            add_content(result, "foo", "another/path.html")


<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    def test_update_locations(self):
        initial_redirects = {
            "back-to-previous-page": [
                "b.html#back-to-previous-page",
                "a.html#back-to-previous-page",
            ],
            "moved-to-other-page": [
                "a.html#moved-to-other-page",
            ],
            "removed-from-source": [
                "a.html#removed-from-source",
            ],
            "unchanged": [
                "a.html#unchanged",
            ],
        }
        locations = {
            "back-to-previous-page": "a.html#back-to-previous-page",
            "moved-to-other-page": "b.html#moved-to-other-page",
            "new": "b.html#new",
            "unchanged": "a.html#unchanged",
        }
        final_redirects = {
            "back-to-previous-page": [
                "a.html#back-to-previous-page",
                "b.html#back-to-previous-page",
            ],
            "moved-to-other-page": [
                "b.html#moved-to-other-page",
                "a.html#moved-to-other-page",
            ],
            "new": [
                "b.html#new",
            ],
            "removed-from-source": [
                "a.html#removed-from-source",
            ],
            "unchanged": [
                "a.html#unchanged",
            ],
        }

        result = update_locations(initial_redirects, locations)
        self.assertEqual(list(result.items()), list(final_redirects.items()))

    def test_update_locations_after_rename(self):
        initial_redirects = {
            "old-name": [
                "page.html#old-name",
                "previous-page.html#old-name",
            ],
        }
        locations = {
            "new-name": "page.html#new-name",
        }

        updated = update_locations(copy.deepcopy(initial_redirects), locations)
        repaired = remove_and_redirect(updated, "old-name", "new-name")
        renamed = rename_identifier(copy.deepcopy(initial_redirects), "old-name", "new-name")
        self.assertEqual(list(repaired.items()), list(renamed.items()))

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    def test_move_content(self):
        initial_redirects = {
            "foo": ["path/to/foo.html#foo"],
            "bar": ["path/to/bar.html#bar"],
        }
        final_redirects = {
            "foo": ["new/path.html#foo", "path/to/foo.html#foo"],
            "bar": ["path/to/bar.html#bar"],
        }

        result = move_content(initial_redirects, "foo", "new/path.html")
        self.assertEqual(list(result.items()), list(final_redirects.items()))

        with self.assertRaises(IdentifierNotFound):
            move_content(result, "baz", "path.html")


    def test_rename_identifier(self):
        initial_redirects = {
            "foo": ["path/to/foo.html#foo"],
            "bar": ["path/to/bar.html#bar"],
            "baz": ["path/to/baz.html#baz"],
        }
        final_redirects = {
            "foo": ["path/to/foo.html#foo"],
            "boo": ["path/to/bar.html#boo", "path/to/bar.html#bar"],
            "baz": ["path/to/baz.html#baz"],
        }

        result = rename_identifier(initial_redirects, "bar", "boo")
        self.assertEqual(list(result.items()), list(final_redirects.items()))

        with self.assertRaises(IdentifierNotFound):
            rename_identifier(result, "bar", "boo")
        with self.assertRaises(IdentifierExists):
            rename_identifier(result, "boo", "boo")


    def test_remove_and_redirect(self):
        initial_redirects = {
            "foo": ["new/path.html#foo", "path/to/foo.html#foo"],
            "bar": ["path/to/bar.html#bar"],
            "baz": ["path/to/baz.html#baz"],
        }
        final_redirects = {
            "bar": ["path/to/bar.html#bar", "new/path.html#foo", "path/to/foo.html#foo"],
            "baz": ["path/to/baz.html#baz"],
        }

        result = remove_and_redirect(initial_redirects, "foo", "bar")
        self.assertEqual(list(result.items()), list(final_redirects.items()))

        with self.assertRaises(IdentifierNotFound):
            remove_and_redirect(result, "foo", "bar")
        with self.assertRaises(IdentifierNotFound):
            remove_and_redirect(initial_redirects, "foo", "baz")
