from django.test import TestCase

from .models import Note


class NotesTest(TestCase):
    def test_page_opens(self):
        self.assertContains(self.client.get("/"), "Мої нотатки")

    def test_note_is_saved(self):
        self.client.post("/", {"text": "Перша нотатка"})
        self.assertEqual(Note.objects.get().text, "Перша нотатка")
        self.assertContains(self.client.get("/"), "Перша нотатка")
