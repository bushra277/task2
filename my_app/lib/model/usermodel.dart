class UserModel {
  String? email;
  String? password;
  String? fullname;
  String? phonenumber;
  String? address;

  UserModel({this.email , this.password , this.fullname , this.phonenumber , this.address});

  UserModel.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    password = json['password'];
    fullname = json['fullname'];
    phonenumber = json['phonenumber'];
    address = json['address'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['email'] = this.email;
    data['password'] = this.password;
    data['fullname'] = this.fullname;
    data['phonenumber'] = this.phonenumber;
    data['address'] = this.address;
    return data;
  }
}