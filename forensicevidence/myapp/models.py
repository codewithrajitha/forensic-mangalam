from django.db import models
from django.contrib.auth.models import User




class User_table(models.Model):
    Name=models.CharField(max_length=100)
    Email=models.CharField(max_length=100)
    Phone=models.CharField(max_length=100)
    Gender=models.CharField(max_length=100)
    Dob=models.CharField(max_length=100)
    Place=models.CharField(max_length=100)
    Pin=models.CharField(max_length=100)
    District=models.CharField(max_length=100)
    State=models.CharField(max_length=100)
    Image=models.FileField()
    LOGIN=models.OneToOneField(User,on_delete=models.CASCADE)


class Staff(models.Model):
    Name=models.CharField(max_length=100)
    Email=models.CharField(max_length=100)
    Phone=models.CharField(max_length=100)
    Gender=models.CharField(max_length=100)
    Dob=models.CharField(max_length=100)
    Place=models.CharField(max_length=100)
    Pin=models.CharField(max_length=100)
    District=models.CharField(max_length=100)
    State=models.CharField(max_length=100)
    Status=models.CharField(max_length=100)
    Image=models.FileField()
    LOGIN=models.OneToOneField(User,on_delete=models.CASCADE)

class Police(models.Model):
    Station_name=models.CharField(max_length=100)
    Post=models.CharField(max_length=100)
    Pin=models.CharField(max_length=100)
    Place=models.CharField(max_length=100)
    Email=models.CharField(max_length=100)
    Phone=models.CharField(max_length=100)
    LOGIN = models.OneToOneField(User, on_delete=models.CASCADE)




class Crime(models.Model):
    POLICE=models.ForeignKey(Police,on_delete=models.CASCADE)
    USER=models.ForeignKey(User_table,on_delete=models.CASCADE)
    Title=models.CharField(max_length=100)
    Description=models.CharField(max_length=500)
    Status=models.CharField(max_length=100)

class Case_allocation(models.Model):
    CRIME=models.ForeignKey(Crime,on_delete=models.CASCADE)
    STAFF=models.ForeignKey(Staff,on_delete=models.CASCADE)
    Allocation_type=models.CharField(max_length=100)
    Allocation_date=models.CharField(max_length=100)



class Court(models.Model):
    Court_name=models.CharField(max_length=100)
    Place=models.CharField(max_length=100)
    Pin=models.CharField(max_length=100)
    Post=models.CharField(max_length=100)
    Phone=models.CharField(max_length=100)
    Type_of_court=models.CharField(max_length=100)
    Email=models.CharField(max_length=100)
    LOGIN = models.OneToOneField(User, on_delete=models.CASCADE)

class Court_request(models.Model):
    COURT=models.ForeignKey(Court,on_delete=models.CASCADE)
    CRIME=models.ForeignKey(Crime,on_delete=models.CASCADE)
    Request_date=models.CharField(max_length=100)
    Status=models.CharField(max_length=100)
    Response_date=models.CharField(max_length=100)

class Attendances(models.Model):
    STAFF=models.ForeignKey(Staff,on_delete=models.CASCADE)
    CRIME=models.ForeignKey(Crime,on_delete=models.CASCADE)
    Date=models.CharField(max_length=100)
    Status=models.CharField(max_length=100)

class Case_details(models.Model):
    Location=models.CharField(max_length=100)
    Detail_of_incident=models.CharField(max_length=100)
    Detail_of_individual=models.CharField(max_length=100)
    Witness=models.CharField(max_length=100)
    # Date_reported_for_number=models.CharField(max_length=100)
    Date_reported_for_number=models.DateField()
    CRIME=models.ForeignKey(Crime,on_delete=models.CASCADE)
    Image=models.FileField()

class Assign_model(models.Model):
    STAFF=models.ForeignKey(Staff,on_delete=models.CASCADE)
    CRIME=models.ForeignKey(Crime,on_delete=models.CASCADE)
    Type=models.CharField(max_length=100)
    Date=models.CharField(max_length=100)


class feedback(models.Model) :
    USER = models.ForeignKey(User_table, on_delete=models.CASCADE)
    Feedback=models.CharField(max_length=100)
    Rating=models.CharField(max_length=100)
    Date=models.DateField()
class Evidence(models.Model):
    CRIME = models.ForeignKey(Crime, on_delete=models.CASCADE)
    USER = models.ForeignKey(Staff, on_delete=models.CASCADE)
    Description = models.CharField(max_length=500)
    Collected_date = models.DateField()
    Verified = models.CharField(max_length=100)
    Report_file = models.FileField(upload_to="evidence_reports/")
    File_hash = models.CharField(max_length=64)
    IPFS_CID = models.CharField(max_length=255, blank=True, null=True)



class AnonymousReport(models.Model):
    Title=models.CharField(max_length=100)
    Description=models.CharField(max_length=500)
    Status=models.CharField(max_length=100)
    Date = models.DateField()


class Chat(models.Model):
    FROM = models.ForeignKey(User, on_delete=models.CASCADE,related_name='from_id')
    To = models.ForeignKey(User, on_delete=models.CASCADE,related_name='to_id')
    message = models.CharField(max_length=500)
    date = models.DateField(max_length=100)
