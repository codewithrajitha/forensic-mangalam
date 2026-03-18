import os

from datetime import datetime
from django.contrib import messages
from django.contrib.auth import authenticate, login
from django.contrib.auth.decorators import login_required
from django.contrib.auth.hashers import make_password
from django.core.files.storage import FileSystemStorage
from django.http import JsonResponse
from django.shortcuts import render, redirect
from django.contrib.auth.models import User ,Group


from myapp.models import *


def login_POST(request):
    username=request.POST["username"]
    p= request.POST["password"]
    user = authenticate(request,username=username, password=p)
    if user is not None:
        if user.groups.filter(name="Admin").exists():
            login(request,user)
            return redirect('/myapp/index_get/')

        elif user.groups.filter(name="forensic_staff").exists():
            s=Staff.objects.get(LOGIN=user)
            if s.Status == 'approved':
                login(request,user)
                return redirect('/myapp/ForensicStaff_index_get/')
            else:
                messages.error(request,'you are not verified.....')
                return redirect('/myapp/login_get/')

        elif user.groups.filter(name="court").exists():
            login(request,user)
            return redirect('/myapp/court_index_get/')
        elif user.groups.filter(name="police_station").exists():
            login(request,user)
            return redirect('/myapp/Police_station_index_get/')

        else:
            messages.warning(request,"Invalid user")
            return redirect('/myapp/login_page/')

    else:
        messages.warning(request,"Invalid user")
        return redirect('/myapp/login_get/')


# adminnn

@login_required(login_url='/myapp/login_get/')
def index_get(request):
    return render(request, 'Admin/adminhome.html')

def login_get(request):
    return render(request,'Login.html')
@login_required(login_url='/myapp/login_get/')

def Add_court(request):
    return render(request,'Admin/Add_court.html')

def Add_court_POST(request):
    courtname =request.POST['CourtName']
    place =request.POST['Place']
    pin =request.POST['Pin']
    post =request.POST['Post']
    phone =request.POST['Phone']
    typeofcourt =request.POST['Typeofcourt']
    email =request.POST['Email']
    uname =request.POST['username']
    password =request.POST['password']

    if User.objects.filter(username=uname).exists():
        messages.warning(request,'username already existed...')
        return redirect('/myapp/Add_court/')
    if Court.objects.filter(Email=email).exists():
            messages.warning(request,'email already existed...')
            return redirect('/myapp/Add_court/')

    user = User.objects.create(
        username=uname,
        password=make_password(password),
        first_name=courtname,
        email=email,
    )

    user_group = Group.objects.get(name='Court')
    user.groups.add(user_group)

    var=Court()
    var.Court_name=courtname
    var.Place=place
    var.Pin=pin
    var.Post=post
    var.Phone=phone
    var.Type_of_court=typeofcourt
    var.Email=email
    var.LOGIN=user
    var.save()
    return redirect('/myapp/Add_court/')

def Update_get(request,id):
    v=Court.objects.get(id=id)
    return render(request,'Admin/Update_court.html',{'a':v})

def update_court_POST(request):
    courtname =request.POST['Name']
    place =request.POST['Place']
    pin =request.POST['Pin']
    post =request.POST['Post']
    phone =request.POST['Phone']
    typeofcourt =request.POST['Typeofcourt']
    email =request.POST['Email']
    cid = request.POST['id']

    var=Court.objects.get(id=cid)
    user=var.LOGIN
    user.email=email
    user.first_name=courtname
    user.save()
    var.Court_name=courtname
    var.Place=place
    var.Pin=pin
    var.Post=post
    var.Phone=phone
    var.Type_of_court=typeofcourt
    var.Email=email
    var.save()
    return redirect('/myapp/View_court/#about')
@login_required(login_url='/myapp/login_get/')

def View_court(request):
    c=Court.objects.all()
    return render(request,'Admin/View_court.html',{'a':c})

def delete_court(request,id):
    c=Court.objects.get(id=id)
    c.delete()
    return redirect('/myapp/View_court/',{'foo':c})

def View_registered_policestation(request):
    r= Police.objects.all()
    return render(request,'Admin/View_registered_policestation.html',{'data':r})
@login_required(login_url='/myapp/login_get/')

def View_feedback(request):
    var=feedback.objects.all()
    return render(request,'Admin/View_feedback.html',{'data':var})
@login_required(login_url='/myapp/login_get/')

def Verify_forensic_staff(request):
    var=Staff.objects.all()
    return render(request,'Admin/Verify_forensic_staff.html',{'data':var})

def Accept_staff(request,id):
    a=Staff.objects.filter(id=id).update(Status="approved")
    return redirect("/myapp/Verify_forensic_staff#about")

def Reject_staff(request, id):
    a = Staff.objects.filter(id=id).update(Status="rejected")
    return redirect("/myapp/Verify_forensic_staff#about")

def Approved_staff(request):
    a=Staff.objects.filter(Status="approved")
    return render(request,"Admin/Approved_staff.html",{'data':a})
@login_required(login_url='/myapp/login_get/')

def View_case_details(request):
    case_details_list = Case_details.objects.all()
    return render(request, 'Admin/View_case_details.html', {'data': case_details_list})


# courttt

@login_required(login_url='/myapp/login_get/')

def court_index_get(request):
    return render(request, 'Court/index.html')
@login_required(login_url='/myapp/login_get/')

def View_request_evidence(request):
    cid=Court.objects.get(LOGIN=request.user)
    court_requests = Court_request.objects.filter(COURT=cid)
    return render(request, 'Court/View_request_evidence_and_verify.html', {'data': court_requests})



@login_required(login_url='/myapp/login_get/')

def court_View_case(request, id):
    case = Crime.objects.filter(id=id).first()

    case_details = Case_details.objects.filter(CRIME=case)
    staff_list = Staff.objects.filter(Status='approved')
    return render(request, 'Court/View_case.html', {
        'crime': case,
        'case_details': case_details,
        'staff_list': staff_list
    })

from django.utils import timezone

def assign_case_to_staff(request, id):
    if request.method == "POST":
        staff_id = request.POST.get("staff_id")
        type_of_assignment = request.POST.get("type")

        crime = Crime.objects.get(id=id)
        staff = Staff.objects.get(id=staff_id)

        v=Assign_model.objects.filter(STAFF_id=staff_id)

        Assign_model.objects.create(
            CRIME=crime,
            STAFF=staff,
            Type=type_of_assignment,
            Date=timezone.now().date()
        )

        crime.Status = "Assigned to Staff"
        crime.save()

        cid = Court.objects.get(LOGIN=request.user)
        req=Court_request.objects.get(CRIME=crime)
        req.Status = 'Assigned to Staff'
        req.save()
        # FIXED HERE
        c = Court_request.objects.filter(COURT=cid).order_by('-id').first()

        if c:
            c.Response_date = timezone.now().date()
            c.Status='Assigned'
            c.save()

        return redirect(f'/myapp/court_View_case/{id}')
@login_required(login_url='/myapp/login_get/')





@login_required(login_url='/myapp/login_get/')
def court_View_evidence(request, id):

    evidences = Evidence.objects.filter(CRIME_id=id)

    data = []

    for e in evidences:

        # Only show IPFS-based records
        if e.Report_file and str(e.Report_file).startswith("Qm"):

            ipfs_url = f"http://127.0.0.1:8080/ipfs/{e.Report_file}"

            # If public access:
            # ipfs_url = f"https://ipfs.io/ipfs/{e.Report_file}"

            data.append({
                "staffName": e.USER.Name,
                "description": e.Description,
                "collectedDate": e.Collected_date,
                "verified": e.Verified,
                "reportFile": ipfs_url,
            })

    return render(
        request,
        "Court/View_evidence.html",
        {"evidences": data}
    )


#staff
@login_required(login_url='/myapp/login_get/')

def ForensicStaff_index_get(request):
    return render(request, 'ForensicStaff/index.html')

def Register(request):
    return render(request, 'ForensicStaff/Register.html')

def Register_POST(request):
    Name =request.POST['name']
    Email =request.POST['email']
    Phone =request.POST['phone']
    Gender =request.POST['gender']
    Dob =request.POST['Dob']
    Place =request.POST['place']
    Pin =request.POST['pin']
    District =request.POST['district']
    State =request.POST['state']
    username =request.POST['uname']
    password =request.POST['password']
    Image =request.FILES['Image']
    fs=FileSystemStorage()
    img=fs.save(Image.name,Image)

    if User.objects.filter(username=username).exists():
        messages.warning(request,'username already existed...')
        return redirect('/myapp/Register/')

    if Staff.objects.filter(Email=Email).exists():
        messages.warning(request,'email already existed...')
        return redirect('/myapp/Register/')

    user = User.objects.create(
        username=username,
        password=make_password(password),
        first_name=Name,
        email=Email,
    )

    user_group = Group.objects.get(name='forensic_staff')
    user.groups.add(user_group)

    var = Staff()
    var.Name=Name
    var.Email=Email
    var.Phone=Phone
    var.Gender=Gender
    var.Dob=Dob
    var.Place=Place
    var.Pin=Pin
    var.District=District
    var.State=State
    var.Image=img
    var.Status='pending'
    var.LOGIN=user
    var.save()
    return redirect('/myapp/login_get/')
@login_required(login_url='/myapp/login_get/')

def View_and_update_profile(request):
    dataa=Staff.objects.filter(LOGIN=request.user)
    return render(request, 'ForensicStaff/View_and_update_profile.html', {'data':dataa})
@login_required(login_url='/myapp/login_get/')

def Forensic_staff_edit(request,id):
    f=Staff.objects.get(id=id)
    return render(request, 'ForensicStaff/Forensic_staff_edit.html',{'b':f})


def Forensic_staff_edit_POST(request):
    fid = request.POST['id']

    staff = Staff.objects.get(id=fid)

    staff.Name = request.POST['name']
    staff.Email = request.POST['email']
    staff.Phone = request.POST['phone']
    staff.Gender = request.POST['gender']
    staff.Dob = request.POST['Dob']
    staff.Place = request.POST['place']
    staff.Pin = request.POST['pin']
    staff.District = request.POST['district']
    staff.State = request.POST['state']

    if 'Image' in request.FILES:
        staff.Image = request.FILES['Image']

    staff.save()



    return redirect('/myapp/View_and_update_profile/#about')

@login_required(login_url='/myapp/login_get/')


def View_allocated_cases(request):
    user = request.user
    staff = Staff.objects.get(LOGIN=user)
    assigned_cases = Assign_model.objects.filter(STAFF=staff)
    return render(
        request,
        'ForensicStaff/View_allocated_cases.html',
        {
            'assigned_cases': assigned_cases
        }
    )

@login_required(login_url='/myapp/login_get/')

def Show_evidence(request):
    return render(request, 'ForensicStaff/Show_evidence.html')
@login_required(login_url='/myapp/login_get/')

def Add_evidence(request,id):
    request.session['id']=id
    return render(request, 'ForensicStaff/Add_evidence.html')

#
# def Add_evidence_POST(request):
#     Description = request.POST['description']
#     crime_id = request.session['id']
#     Report_file = request.FILES['report_file']
#
#     fs = FileSystemStorage()
#     report = fs.save(Report_file.name, Report_file)
#
#     user = request.user
#     staff = Staff.objects.get(LOGIN=user)
#     crime = Crime.objects.get(id=crime_id)
#
#     var = Evidence()
#     var.CRIME = crime
#     var.USER = staff
#     var.Description = Description
#     var.Collected_date = datetime.now().date()
#     var.Verified = "Pending"
#     var.Report_file = report
#     var.save()
#
#     return redirect('/myapp/View_allocated_cases/')



from datetime import datetime
from django.shortcuts import redirect
from django.core.files.storage import FileSystemStorage
from .blockchain import safe_contract_transact, upload_to_ipfs, safe_contract_call
from .models import Staff, Crime, Evidence


def Add_evidence_POST(request):
    if request.method == "POST":

        description = request.POST.get('description')
        crime_id = request.session.get('id')
        report_file = request.FILES.get('report_file')

        if not description or not crime_id or not report_file:
            return redirect('/myapp/View_allocated_cases/')

        # Optional: Save locally (backup)
        fs = FileSystemStorage()
        report_name = fs.save(report_file.name, report_file)
        local_file_path = fs.path(report_name)

        user = request.user
        staff = Staff.objects.get(LOGIN=user)
        crime = Crime.objects.get(id=crime_id)

        collected_date = datetime.now().date()
        verified_status = "Pending"

        try:
            # 🔥 Upload to IPFS
            ipfs_hash = upload_to_ipfs(local_file_path)

            # 🔥 Store CID in Blockchain
            receipt = safe_contract_transact(
                "addEvidence",
                int(crime.id),
                int(staff.id),
                str(staff.Name),
                str(description),
                str(collected_date),
                str(verified_status),
                str(ipfs_hash)   # store CID instead of filename
            )

            print("Blockchain transaction successful:", receipt)

        except Exception as e:
            print("Blockchain transaction failed:", e)
            return redirect('/myapp/View_allocated_cases/')

        # Save to DB (store CID instead of file name)
        Evidence.objects.create(
            CRIME=crime,
            USER=staff,
            Description=description,
            Collected_date=collected_date,
            Verified=verified_status,
            Report_file=ipfs_hash   # store CID
        )

        crime.Status = "Evidence uploaded"
        crime.save()


    return redirect('/myapp/View_allocated_cases/')


@login_required(login_url='/myapp/login_get/')
def View_evidence(request, id):

    evidences = Evidence.objects.filter(CRIME_id=id)

    data = []

    for e in evidences:

        # Safe check for IPFS hash
        if e.Report_file and str(e.Report_file).startswith("Qm"):

            ipfs_url = f"http://127.0.0.1:8080/ipfs/{e.Report_file}"

            data.append({
                "staffid": e.USER.id,
                "staffName": e.USER.Name,
                "description": e.Description,
                "collectedDate": e.Collected_date,
                "verified": e.Verified,
                "reportFile": ipfs_url,
            })

    return render(
        request,
        "ForensicStaff/View_evidence.html",
        {"evidences": data}
    )








@login_required(login_url='/myapp/login_get/')

def staff_user_list(request):
    staff = request.user

    user_login_ids = (
        Chat.objects
        .filter(To=staff)
        .values_list('FROM_id', flat=True)
        .distinct()
    )

    users = User.objects.filter(
        id__in=user_login_ids,
        groups__name='Users'
    )

    return render(
        request,
        "ForensicStaff/view_users_to_chat.html",
        {"users": users}
    )


@login_required(login_url='/myapp/login_get/')

def staff_chat_with_user(request, id):
    staff = request.user
    try:
        chat_user = User.objects.get(id=id)
    except User.DoesNotExist:
        return JsonResponse({"status": "error", "message": "User not found"})

    if request.method == "POST":
        message = request.POST.get("message")
        if message:
            Chat.objects.create(FROM=staff, To=chat_user, message=message, date=datetime.now())
            return JsonResponse({"status": "success"})

    messages = Chat.objects.filter(
        FROM=staff, To=chat_user
    ) | Chat.objects.filter(FROM=chat_user, To=staff)
    messages = messages.order_by('date')

    msg_list = []
    for m in messages:
        msg_list.append({
            "sender": "staff" if m.FROM == staff else "user",
            "message": m.message,
            "date": m.date.strftime("%Y-%m-%d %H:%M"),
        })

    return render(request, "ForensicStaff/chat_with_user.html", {
        "chat_user": chat_user,
        "messages": msg_list
    })


@login_required(login_url='/myapp/login_get/')

def staff_chat_with_police(request, id):
    staff = request.user
    try:
        chat_user = User.objects.get(id=id)
    except User.DoesNotExist:
        return JsonResponse({"status": "error", "message": "User not found"})

    if request.method == "POST":
        message = request.POST.get("message")
        if message:
            Chat.objects.create(FROM=staff, To=chat_user, message=message, date=datetime.now())
            return JsonResponse({"status": "success"})

    messages = Chat.objects.filter(
        FROM=staff, To=chat_user
    ) | Chat.objects.filter(FROM=chat_user, To=staff)
    messages = messages.order_by('date')

    msg_list = []
    for m in messages:
        msg_list.append({
            "sender": "staff" if m.FROM == staff else "user",
            "message": m.message,
            "date": m.date.strftime("%Y-%m-%d %H:%M"),
        })

    return render(request, "ForensicStaff/chat_with_police.html", {
        "chat_user": chat_user,
        "messages": msg_list
    })
@login_required(login_url='/myapp/login_get/')


def staff_police_list(request):
    var=Assign_model.objects.filter(STAFF__LOGIN_id=request.user.id)

    return render(
        request,
        "ForensicStaff/view_police_list.html",
        {"users": var}
    )








#police
@login_required(login_url='/myapp/login_get/')

def Police_station_index_get(request):
    return render(request, 'Police_station/index.html')

def Police_register(request):
    return render(request, 'Police_station/Police_register.html')

def Police_register_POST(request):
    Stationname = request.POST['StationName']
    Post = request.POST['post']
    Pin = request.POST['pin']
    Place = request.POST['place']
    Email = request.POST['email']
    Phone = request.POST['phone']
    username = request.POST['u_name']
    password = request.POST['pass']

    if User.objects.filter(username=username).exists():
        messages.warning(request, 'username already existed...')
        return redirect('/myapp/Police_register/')

    if Police.objects.filter(Email=Email).exists():
        messages.warning(request, 'email already existed...')
        return redirect('/myapp/Police_register/')

    user = User.objects.create(
        username=username,
        password=make_password(password),
        first_name=Stationname,
        email=Email,
    )

    user_group = Group.objects.get(name='police_station')
    user.groups.add(user_group)
    var = Police()
    var.Station_name=Stationname
    var.Post=Post
    var.Pin=Pin
    var.Place=Place
    var.Email=Email
    var.Phone=Phone
    var.LOGIN = user
    var.save()
    return redirect('/myapp/login_get/')



@login_required(login_url='/myapp/login_get/')

def Add_police_evidence(request):
    return render(request, 'Police_station/Add_police_evidence.html')


@login_required(login_url='/myapp/login_get/')


def View_police_evidence(request):
    evidence = Evidence.objects.all()
    return render(
        request,
        'Police_station/View_police_evidence.html',
        {'evidence': evidence}
    )

def Edit_police_evidence(request):
    return render(request, 'Police_station/Edit_police_evidence.html')
@login_required(login_url='/myapp/login_get/')

def police_View_cases(request):
    p = Police.objects.get(LOGIN=request.user)

    crimes = Crime.objects.filter(POLICE=p)   # Multiple crimes

    case_details_list = Case_details.objects.filter(CRIME__in=crimes)

    courts = Court.objects.all()

    return render(request, 'Police_station/View_cases.html', {
        'data': case_details_list,
        'courts': courts
    })


@login_required(login_url='/myapp/login_get/')
def police_View_evidence(request, id):

    evidences = Evidence.objects.filter(CRIME_id=id)

    data = []

    for e in evidences:

        # Show only IPFS records
        if e.Report_file and str(e.Report_file).startswith("Qm"):

            ipfs_url = f"http://127.0.0.1:8080/ipfs/{e.Report_file}"

            # If you want public access:
            # ipfs_url = f"https://ipfs.io/ipfs/{e.Report_file}"

            data.append({
                "staffId": e.USER.id,
                "staffName": e.USER.Name,
                "description": e.Description,
                "collectedDate": e.Collected_date,
                "verified": e.Verified,
                "reportFile": ipfs_url,
            })

    return render(
        request,
        "Police_station/View_evidence.html",
        {"evidences": data}
    )







def assign_case_to_court(request, id):
    court_id = request.POST['court_id']

    crime = Crime.objects.get(id=id)
    court = Court.objects.get(id=court_id)

    Court_request.objects.create(
        COURT=court,
        CRIME=crime,
        Request_date=datetime.now().date(),
        Status="Pending",
        Response_date="Pending"
    )
    crime.Status='Assigned to Court'
    crime.save()
    return redirect('/myapp/police_View_cases/')



def police_chat_with_staff(request, id):
    police = request.user

    staff=User.objects.get(id=id)
    if request.method == "POST":
        message = request.POST.get("message")
        if message:
            Chat.objects.create(
                FROM=police,
                To=staff,
                message=message,
                date=datetime.now()
            )
            return JsonResponse({"status": "success"})

    messages = Chat.objects.filter(
        FROM=police, To=staff
    ) | Chat.objects.filter(
        FROM=staff, To=police
    )

    messages = messages.order_by("date")

    msg_list = []
    for m in messages:
        msg_list.append({
            "sender": "police" if m.FROM == police else "staff",
            "message": m.message,
            "date": m.date.strftime("%Y-%m-%d %H:%M"),
        })

    return render(request, "Police_station/chat_with_staff.html", {
        "staff": staff,
        "messages": msg_list
    })

@login_required(login_url='/myapp/login_get/')

def View_anonymous_report(request):
    a=AnonymousReport.objects.all()
    return render(request,'Police_station/View_anonymous_report.html',{'data':a})



#######################user-start########################################


from django.shortcuts import redirect
from django.contrib.auth.models import User, Group
from django.contrib.auth.hashers import make_password
from .models import User_table

def user_register_POST(request):
    Name = request.POST['name']
    Email = request.POST['email']
    Phone = request.POST['phone']
    Gender = request.POST['gender']
    Dob = request.POST['dob']
    Place = request.POST['place']
    Pin = request.POST['pin']
    District = request.POST['district']
    State = request.POST['state']
    Image = request.FILES['image']

    username = request.POST['username']
    password = request.POST['password']

    if User.objects.filter(username=username).exists():
        return JsonResponse({"status": "error", "message": "Username already exists"})

    if User_table.objects.filter(Email=Email).exists():
        return JsonResponse({"status": "error", "message": "Email already exists"})

    user = User.objects.create(
        username=username,
        password=make_password(password),

    )

    user_group = Group.objects.get(name='Users')
    user.groups.add(user_group)

    usr = User_table()
    usr.Name = Name
    usr.Email = Email
    usr.Phone = Phone
    usr.Gender = Gender
    usr.Dob = Dob
    usr.Place = Place
    usr.Pin = Pin
    usr.District = District
    usr.State = State
    usr.Image = Image
    usr.LOGIN = user
    usr.save()

    return JsonResponse({
        "status": "success",
        "message": "User registered successfully"
    })




def login_user(request):
    username = request.POST['uname']
    password = request.POST['pswd']
    user = authenticate(request, username=username, password=password)
    if user is not None:
        login(request, user)

        if user.groups.filter(name="Users").exists():
           return JsonResponse({'status':'ok', 'message': 'User loggedin successfully','login_id':user.id})

        else:
           return JsonResponse({'success': False, 'message': "User profile not found."})
    else:
        return JsonResponse({'success': False, 'message': "Invalid username or password."})





def user_view_profile(request):
    uid = request.POST["uid"]

    user = User_table.objects.get(LOGIN_id=uid)

    return JsonResponse({
        "status": "success",
        "data": {
            "name": user.Name,
            "email": user.Email,
            "phone": user.Phone,
            "gender": user.Gender,
            "dob": user.Dob,
            "place": user.Place,
            "pin": user.Pin,
            "district": user.District,
            "state": user.State,
            "image": user.Image.url
        }
    })



def user_edit_profile(request):
    uid = request.POST.get("uid")

    user = User.objects.get(id=uid)
    profile = User_table.objects.get(LOGIN=user)

    profile.Name = request.POST.get("name")
    profile.Email = request.POST.get("email")
    profile.Phone = request.POST.get("phone")
    profile.Gender = request.POST.get("gender")
    profile.Dob = request.POST.get("dob")
    profile.Place = request.POST.get("place")
    profile.Pin = request.POST.get("pin")
    profile.District = request.POST.get("district")
    profile.State = request.POST.get("state")

    user.email = profile.Email
    user.first_name = profile.Name
    user.save()

    if "image" in request.FILES:
        if profile.Image:
            if os.path.isfile(profile.Image.path):
                os.remove(profile.Image.path)

        profile.Image = request.FILES["image"]

    profile.save()

    return JsonResponse({
        "status": "success",
        "message": "Profile updated successfully"
    })





def view_police_stations(request):
    police_list = []

    for police in Police.objects.all():
        police_list.append({
            "id": police.id,
            "Station_name": police.Station_name,
            "Post": police.Post,
            "Pin": police.Pin,
            "Place": police.Place,
            "Email": police.Email,
            "Phone": police.Phone,
        })

    return JsonResponse({
        "status": "success",
        "data": police_list
    })



def user_add_case(request):
    police_id = request.POST["police"]
    user_id = request.POST["user"]
    title = request.POST["title"]
    description = request.POST["description"]

    police = Police.objects.get(id=police_id)
    user = User_table.objects.get(LOGIN=user_id)

    case = Crime.objects.create(
        POLICE=police,
        USER=user,
        Title=title,
        Description=description,
        Status="Pending"
    )

    return JsonResponse({
        "success": True,
        "message": "Case added successfully",
        "case_id": case.id
    })




def user_view_cases(request):
    user_id = request.POST['user']
    u=User_table.objects.get(LOGIN=user_id)
    cases = Crime.objects.filter(USER=u)
    case_list = []
    for c in cases:
        case_list.append({
            "id": c.id,
            "police_station": c.POLICE.Station_name,
            "title": c.Title,
            "description": c.Description,
            "status": c.Status,
        })
    return JsonResponse({"status": "success", "data": case_list})



def user_edit_case(request):
    case_id = request.POST['case_id']
    title = request.POST['title']
    description = request.POST['description']

    case = Crime.objects.get(id=case_id)
    case.Title = title
    case.Description = description
    case.save()

    return JsonResponse({"success": True, "message": "Case updated successfully"})




def user_delete_case(request):
    case_id = request.POST['case_id']
    case = Crime.objects.get(id=case_id)
    case.delete()
    return JsonResponse({"success": True, "message": "Case deleted successfully"})


def user_add_feedback(request):
    user_id = request.POST['user']
    user = User_table.objects.get(LOGIN=user_id)
    feedback_text = request.POST['feedback']
    rating = request.POST['rating']

    fb = feedback()
    fb.USER=user
    fb.Feedback=feedback_text
    fb.Rating=rating
    fb.Date=datetime.now().date()
    fb.save()


    return JsonResponse({"success": True, "message": "Feedback submitted successfully"})




def user_add_case_details(request):
    crime = Crime.objects.get(id=request.POST['case_id'])

    Case_details.objects.create(
        CRIME=crime,
        Location=request.POST['location'],
        Detail_of_incident=request.POST['incident'],
        Detail_of_individual=request.POST['individual'],
        Witness=request.POST['witness'],
        Date_reported_for_number=datetime.now().date(),
        Image=request.FILES['image'] if 'image' in request.FILES else None
    )

    return JsonResponse({"status": "success"})

def user_view_case_details(request):
    case_id = request.POST['case_id']

    details = Case_details.objects.filter(CRIME_id=case_id)

    data = []
    for d in details:
        data.append({
            "id": d.id,
            "location": d.Location,
            "incident": d.Detail_of_incident,
            "individual": d.Detail_of_individual,
            "witness": d.Witness,
            "date": d.Date_reported_for_number,
            "image": request.build_absolute_uri(d.Image.url) if d.Image else ""
        })

    return JsonResponse({"status": "success", "data": data})



def user_delete_casedetails(request):
    case_id = request.POST['case_id']

    case = Case_details.objects.get(id=case_id)

    case.delete()
    return JsonResponse({'success': True})

def user_edit_casedetails(request):
    case_id = request.POST['case_id']
    location = request.POST['location']
    incident = request.POST['incident']
    individual = request.POST['individual']
    witness = request.POST['witness']
    c=Case_details.objects.get(CRIME=case_id)
    c.Location=location
    c.Incident=incident
    c.Individual=individual
    c.Witness=witness
    c.save()

    return JsonResponse({'status': 'success'})




def add_anonymous_report(request):
    title = request.POST['Title']
    description = request.POST['Description']
    date = datetime.now().date()

    report = AnonymousReport.objects.create(
        Title=title,
        Description=description,
        Status='pending',
        Date=date
    )

    return JsonResponse({'success': True, 'message': 'Successfully Added'})


def user_view_anonymous_reports(request):
    reports = AnonymousReport.objects.all()
    report_list = []

    for r in reports:
        report_list.append({
            "id": r.id,
            "Title": r.Title,
            "Description": r.Description,
            "Status": r.Status,
            "Date": r.Date.strftime("%Y-%m-%d")
        })

    return JsonResponse({"status": "success", "data": report_list})

def user_edit_anonymous_report(request):
    report_id = request.POST["report_id"]
    title = request.POST["Title"]
    description = request.POST["Description"]


    date = datetime.now().date()

    report = AnonymousReport.objects.get(id=report_id)
    report.Title = title
    report.Description = description
    report.Date = date
    report.save()

    return JsonResponse({
        "success": True,
        "message": "Anonymous report updated successfully"
    })


def user_delete_anonymous_report(request):
    report_id = request.POST["report_id"]
    report = AnonymousReport.objects.get(id=report_id)
    report.delete()

    return JsonResponse({
        "success": True,
        "message": "Anonymous report deleted successfully"
    })

from django.http import JsonResponse
from .models import Evidence


def user_View_evidence(request):
    cid = request.POST.get("cid")

    if not cid:
        return JsonResponse({
            "status": "error",
            "message": "Case ID not provided"
        })

    evidences = Evidence.objects.filter(CRIME_id=cid)

    data = []

    for e in evidences:

        # Ensure file exists
        if e.Report_file:

            file_cid = str(e.Report_file).strip()

            # Basic CID validation (supports Qm and CIDv1)
            if file_cid.startswith("Qm") or file_cid.startswith("bafy"):

                data.append({
                    "staffId": e.USER.id,
                    "staffName": e.USER.Name,
                    "description": e.Description,
                    "collectedDate": str(e.Collected_date),
                    "verified": e.Verified,
                    "reportFile": file_cid,
                })

    return JsonResponse({
        "status": "success",
        "evidences": data
    })



def user_view_chat_with_staff(request):
    user_id = request.POST.get("userid")
    staff_id = request.POST.get('staff_id')

    if not user_id or not staff_id:
        return JsonResponse({"status": "error", "message": "Missing parameters"})

    user = User.objects.get(id=int(user_id))
    staff_user = User.objects.get(id=int(staff_id))

    messages = Chat.objects.filter(FROM=user, To=staff_user) | Chat.objects.filter(FROM=staff_user, To=user)
    messages = messages.order_by('date', 'id')

    msg_list = []
    for m in messages:
        msg_list.append({
            "sender": "user" if m.FROM.id == user.id else "staff",
            "message": m.message,
            "date": m.date.strftime("%Y-%m-%d %H:%M") if hasattr(m.date, 'strftime') else str(m.date)
        })

    return JsonResponse({"status": "success", "messages": msg_list})



from datetime import datetime
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt, csrf_exempt, csrf_exempt, csrf_exempt, csrf_exempt, csrf_exempt
from .models import User_table, User, Chat

@csrf_exempt
def user_send_chat_with_staff(request):

    userid = request.POST.get("userid")
    staff_id = request.POST.get("staff_id")
    message = request.POST.get("message")

    # get user objects
    user_profile = User_table.objects.get(LOGIN__id=userid)
    user_login = user_profile.LOGIN              # User object
    staff_login = User.objects.get(id=staff_id)  # User object

    today = datetime.now().date()

    # save message
    if message:
        Chat.objects.create(
            FROM=user_login,
            To=staff_login,
            message=message,
            date=today
        )

    # fetch chat (both directions)
    chats = Chat.objects.filter(
        FROM=user_login, To=staff_login
    ) | Chat.objects.filter(
        FROM=staff_login, To=user_login
    )

    chats = chats.order_by("id")

    messages = []
    for c in chats:
        messages.append({
            "message": c.message,
            "date": c.date.strftime("%Y-%m-%d"),
            "sender": "user" if c.FROM == user_login else "staff",
        })

    return JsonResponse({
        "status": "success",
        "messages": messages
    })




def ins_and_userviewchat(request):
    lid = request.POST['from_id']

    d=request.POST['toid']
    a=[]
    msg=chat.objects.filter(Q(FROMID_id=lid, TOID_id=d) | Q(FROMID_id=d, TOID_id=lid)).order_by('id')
    for i in msg:
        a.append({"id":i.id,"message":i.message,"from":i.FROMID_id.id,"to":i.TOID_id.id,"date":i.date})
    return JsonResponse({'status': 'ok',"data":a})

def ins_and_userinschat(request):
    lid = request.POST['from_id']


    message=request.POST["message"]
    d = request.POST['toid']
    msg=chat()
    msg.message=message
    msg.FROMID_id_id=lid
    msg.TOID_id_id=d
    from datetime import datetime
    date = datetime.now().strftime("%Y-%m-%d")
    msg.date = date
    time=datetime.now().strftime("%H:%M:%S")
    msg.time=time
    msg.save()

    return JsonResponse({'status': 'ok'})



def chat_view(request, toid):
    """Show chat between logged-in user and another user"""

    from_user_id = request.user  # logged in user id
    to_user = User.objects.get(id=toid)
    uname = Users.objects.get(LOGIN_id=toid)
    name = uname.Name
    # fetch chat messages both ways
    msgs = chat.objects.filter(
        FROMID_id__in=[from_user_id, to_user.id],
        TOID_id__in=[from_user_id, to_user.id]
    ).order_by("id")
    print("ddddddddddddddddd",msgs.values())
    if request.method == "POST":
        msg_text = request.POST.get("message")
        if msg_text:
            chat.objects.create(
                message=msg_text,
                FROMID_id=from_user_id,
                TOID_id=to_user,
                date=datetime.now()
            )
        return redirect("chat_view", toid=to_user.id)

    return render(request, "Doctor/Chat.html", {
        "messages": msgs,
        "to_user": to_user,
        "toid": to_user.id,
        "name":name
    })




def forensic_chat_to_police(request, id):
    request.session["userid"] = id
    cid = str(request.session["userid"])
    request.session["new"] = cid
    qry = Police.objects.get(LOGIN=cid)
    print(qry.LOGIN.id,'login----------')

    return render(request, "ForensicStaff/Chat.html", { 'name': qry.Station_name, 'toid': cid})


def chat_view(request):
    fromid = request.user.id
    toid = request.session["userid"]
    qry = Police.objects.get(LOGIN_id=request.session["userid"])
    from django.db.models import Q

    res = Chat.objects.filter(Q(FROM_id=fromid, To_id=toid) | Q(FROM_id=toid, To_id=fromid)).order_by('id')
    l = []
    print(qry.Station_name,'userssssssssss')

    for i in res:
        l.append({"id": i.id, "message": i.message, "to": i.To_id, "date": i.date, "from": i.FROM_id})

    # return JsonResponse({'photo': qry.image, "data": l, 'name': qry.name, 'toid': request.session["userid"]})
    return JsonResponse({ "data": l, 'name': qry.Station_name, 'toid': request.session["userid"]})


def chat_send(request, msg):
    lid = request.user.id
    toid = request.session["userid"]
    message = msg

    import datetime
    d = datetime.datetime.now().date()
    chatobt = Chat()
    chatobt.message = message
    chatobt.To_id = toid
    chatobt.FROM_id = lid
    chatobt.date = d
    chatobt.save()

    return JsonResponse({"status": "ok"})




def police_view_assigned_staff(request, id):
    assignments = Assign_model.objects.filter(CRIME__id=id)

    return render(
        request,
        "Police_station/view_assigned_staff.html",
        {"assignments": assignments}
    )


def user_view_assigned_staff(request):
    crime_id = request.POST.get("crime_id")

    assigned = Assign_model.objects.filter(CRIME_id=crime_id)

    data = []
    for a in assigned:
        staff = a.STAFF
        data.append({
            "staff_id": staff.LOGIN.id,
            "name": staff.Name,
            "email": staff.Email,
            "phone": staff.Phone,
            "gender": staff.Gender,
            "district": staff.District,
            "type": a.Type,
            "date": a.Date,
            "image": staff.Image.url if staff.Image else ""
        })

    return JsonResponse({
        "status": "success",
        "data": data
    })


import pandas as pd
from prophet import Prophet
from django.shortcuts import render
from .models import Case_details


def case_forecast_view(request):
    data = Case_details.objects.all().values('Date_reported_for_number')

    df = pd.DataFrame(data)
    df['Date_reported_for_number'] = pd.to_datetime(df['Date_reported_for_number'])

    df = df.groupby('Date_reported_for_number').size().reset_index(name='y')
    df.columns = ['ds', 'y']

    model = Prophet()
    model.fit(df)

    future = model.make_future_dataframe(periods=30)
    forecast = model.predict(future)

    labels = forecast['ds'].dt.strftime('%Y-%m-%d').tolist()
    values = forecast['yhat'].round().tolist()

    context = {
        'labels': labels,
        'values': values,
        'historical_count': len(df)
    }

    return render(request, 'forecast.html', context)