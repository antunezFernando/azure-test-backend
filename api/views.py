from django.http import JsonResponse
from django.contrib.auth.models import User


def hello(request):
    return JsonResponse({
        "message": "Hello from Django on Azure",
        "users_in_db": User.objects.count(),
    })
