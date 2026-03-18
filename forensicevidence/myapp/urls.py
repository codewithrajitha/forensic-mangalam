"""
URL configuration for forensicevidence project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/5.2/topics/http/urls/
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

from myapp import views

urlpatterns = [

    #admin

    path('index_get/',views.index_get),
    path('login_get/',views.login_get),
    path('Add_court/',views.Add_court),
    path('Add_court_POST/',views.Add_court_POST),
    path('Update_get/<id>',views.Update_get),
    path('login_POST/',views.login_POST),
    path('View_court/',views.View_court),
    path('update_court_POST/',views.update_court_POST),
    path('delete_court/<id>',views.delete_court),
    path('View_registered_policestation/',views.View_registered_policestation),
    path('View_feedback/', views.View_feedback),
    path('Verify_forensic_staff/', views.Verify_forensic_staff),
    path('Accept_staff/<id>',views.Accept_staff),
    path('Reject_staff/<id>',views.Reject_staff),
    path('Approved_staff/', views.Approved_staff),
    path('View_case_details/', views.View_case_details),


    # courttttt

    path('court_index_get/', views.court_index_get),
    path('View_request_evidence_and_verify/', views.View_request_evidence),
    path('court_View_case/<id>', views.court_View_case),
    path('assign_case_to_staff/<id>', views.assign_case_to_staff),
    path('court_View_evidence/<id>', views.court_View_evidence),


    #staff

    path('ForensicStaff_index_get/', views.ForensicStaff_index_get),
    path('Register/', views.Register),
    path('Register_POST/', views.Register_POST),
    path('View_and_update_profile/', views.View_and_update_profile),
    path('Forensic_staff_edit_POST/', views.Forensic_staff_edit_POST),
    path('Forensic_staff_edit/<id>', views.Forensic_staff_edit),
    path('View_allocated_cases/', views.View_allocated_cases),
    path('Show_evidence/', views.Show_evidence),
    path('Add_evidence/<id>', views.Add_evidence),
    path('Add_evidence_POST/', views.Add_evidence_POST),
    path('View_evidence/<id>', views.View_evidence),
    path('staff_user_list/', views.staff_user_list),
    path('staff_police_list/', views.staff_police_list),
    path('staff_chat_with_user/<id>', views.staff_chat_with_user),




    #police

    path('Police_station_index_get/', views.Police_station_index_get),
    path('Police_register/', views.Police_register),
    path('Police_register_POST/', views.Police_register_POST),

    path('police_View_cases/', views.police_View_cases),
    path('police_View_evidence/<id>', views.police_View_evidence),
    path('assign_case_to_court/<id>', views.assign_case_to_court),
    path('police_chat_with_staff/<id>', views.police_chat_with_staff),
    path('View_anonymous_report/', views.View_anonymous_report),
    path('police_view_assigned_staff/<id>', views.police_view_assigned_staff),
    # path('View_verified_cases/', views.View_verified_cases),

    ##########################user-start#################################
    path('user_register_POST/', views.user_register_POST),
    path('login_user/', views.login_user),
    path('user_view_profile/', views.user_view_profile),
    path('user_edit_profile/', views.user_edit_profile),
    path('view_police_stations/', views.view_police_stations),
    path('user_add_case/', views.user_add_case),
    path('user_view_cases/', views.user_view_cases),
    path('user_edit_case/', views.user_edit_case),
    path('user_delete_case/', views.user_delete_case),
    path('user_add_feedback/', views.user_add_feedback),

path('user_add_case_details/', views.user_add_case_details),
path('user_view_case_details/', views.user_view_case_details),
path('user_delete_casedetails/', views.user_delete_casedetails),
path('user_edit_casedetails/', views.user_edit_casedetails),
path('user_add_anonymous_report/', views.add_anonymous_report),
path('user_view_anonymous_reports/', views.user_view_anonymous_reports),
path('user_edit_anonymous_report/', views.user_edit_anonymous_report),
path('user_delete_anonymous_report/', views.user_delete_anonymous_report),
path('user_View_evidence/', views.user_View_evidence),
path('user_send_chat_with_staff/', views.user_send_chat_with_staff),
path('user_view_chat_with_staff/', views.user_view_chat_with_staff),


path('forensic_chat_to_police/<id>', views.forensic_chat_to_police),
path('chat_send/<str:msg>', views.chat_send),
path('chat_view/', views.chat_view),
path('user_view_assigned_staff/', views.user_view_assigned_staff),
    path('case_forecast_view/', views.case_forecast_view),



]

