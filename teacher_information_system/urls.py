"""
URL configuration for teacher_information_system project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.1/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.contrib import admin
from django.urls import path, include
from django.views.generic import TemplateView
from teacher_information_system.migration_endpoint import repair_teacher_migrations

urlpatterns = [
    path('admin/', admin.site.urls),
    path('_internal/migrate/', repair_teacher_migrations, name='internal_migrate'),
    path('', TemplateView.as_view(template_name='teachers/landing.html'), name='portal_home'),
    path('students/', include('students.urls')),
    path('teachers/', include('teachers.urls')),
]
