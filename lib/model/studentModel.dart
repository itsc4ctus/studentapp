class StudentModel {
  String id;
  String name;
  String email;
  int rollNo;
  String department;
  int semester;
  double cgpa;
  String image;
  String? username;
  StudentModel({
    required this.id,
    required this.name,
    required this.email,
    required this.rollNo,
    required this.department,
    required this.semester,
    required this.cgpa,
    required this.image,
    this.username,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'rollNo': rollNo,
    'department': department,
    'semester': semester,
    'cgpa': cgpa,
    'image': image,
    'username':username,
  };
  factory StudentModel.fromJson(Map<String, dynamic> json) => StudentModel(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    rollNo: json['rollNo'],
    department: json['department'],
    semester: json['semester'],
    cgpa: json['cgpa'],
    image: json['image'],
    username: json['username']??'admin',
  );
  
}


StudentModel dummy = StudentModel(
  id: '1',
  name: 'John Doe',
  email: 'email',
  rollNo: 1,
  department: 'department',
  semester: 1,
  cgpa: 3.5,
  image: '',
);
