from django.conf import settings
from django.http import JsonResponse
from django.shortcuts import redirect, render

from .models import Note

VERSION = "2.0"


def index(request):
    """Показує нотатки й додає нову."""
    if request.method == "POST":
        text = request.POST.get("text", "").strip()[:200]
        if text:
            Note.objects.create(text=text)
        return redirect("index")

    context = {"notes": Note.objects.all(), "version": VERSION, "stage": settings.STAGE}
    return render(request, "notes/index.html", context)


def health(request):
    """Адреса для перевірки після розгортання."""
    return JsonResponse({"status": "ok", "version": VERSION, "notes": Note.objects.count()})
