class Todomodel {
  String id;
  String title;
  bool completed;
 

  Todomodel({
    required this.id,
    required this.title,
    required this.completed,
   
  });

  factory Todomodel.fromJson(Map<String, dynamic> json) {
    return Todomodel(
      id: json['id'],
      title: json['title'],
      completed: json['completed'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'completed': completed,
    };
  }
}
