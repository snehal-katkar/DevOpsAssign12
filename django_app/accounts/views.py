from django.shortcuts import render, redirect
from django.db import connection

def _auth_user(username, password):
    with connection.cursor() as cur:
        cur.execute("SELECT 1 FROM login WHERE username=%s AND password=%s", [username, password])
        return cur.fetchone() is not None

def _register_user(username, password):
    with connection.cursor() as cur:
        cur.execute("INSERT INTO login(username, password) VALUES (%s, %s) ON CONFLICT (username) DO NOTHING", [username, password])

def login_view(request):
    error = None
    if request.method == "POST":
        username = request.POST.get("username", "").strip()
        password = request.POST.get("password", "").strip()
        if _auth_user(username, password):
            request.session["username"] = username
            return redirect("home")
        error = "Invalid credentials"
    return render(request, "login.html", {"error": error})

def register_view(request):
    if request.method == "POST":
        username = request.POST.get("username", "").strip()
        password = request.POST.get("password", "").strip()
        if username and password:
            _register_user(username, password)
            return redirect("login")
    return render(request, "register.html")

def home_view(request):
    username = request.session.get("username")
    if not username:
        return redirect("login")
    greeting = f"Hello {username} How are you"
    return render(request, "home.html", {"greeting": greeting})

def logout_view(request):
    request.session.flush()
    return redirect("login")
