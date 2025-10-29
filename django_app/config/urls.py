from django.contrib import admin
from django.urls import path
from accounts.views import login_view, register_view, home_view, logout_view
urlpatterns = [
  path("admin/", admin.site.urls),
  path("", login_view, name="login"),
  path("register/", register_view, name="register"),
  path("home/", home_view, name="home"),
  path("logout/", logout_view, name="logout"),
]
