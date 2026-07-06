class Todomodel {
  String id;
  String title;
  bool completed;
  String username;
 

  Todomodel({
    required this.id,
    required this.title,
    required this.completed,
    required this.username,
   
  });

  factory Todomodel.fromJson(Map<String, dynamic> json) {
    // MockAPI sometimes returns completed as a String ("true"/"false") instead of bool
    final raw = json['completed'];
    final completedBool = raw is bool ? raw : raw.toString().toLowerCase() == 'true';
    return Todomodel(
      id: json['id'].toString(),
      title: json['title'].toString(),
      completed: completedBool,
      username: json['username'].toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'completed': completed,
      'username':username,
    };
  }
}
