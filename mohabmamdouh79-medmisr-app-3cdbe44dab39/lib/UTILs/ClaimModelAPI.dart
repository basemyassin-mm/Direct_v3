class ClaimModelAPI {
  final List<User>? user;

  ClaimModelAPI({this.user});

  factory ClaimModelAPI.fromJson(Map<String, dynamic> parsedJson) {
    var list = parsedJson['claims'] as List?;
    List<User> userList =
        list?.map((i) => User.fromJson(i)).toList() ?? [];
    return ClaimModelAPI(user: userList);
  }
}

class User {
  final int? id;
  final String? status;
  final String? created_at;

  User({this.id, this.status, this.created_at});

  factory User.fromJson(Map<String, dynamic> parsedJson) {
    return User(
      id: parsedJson['id'],
      status: parsedJson['status'],
      created_at: parsedJson['created_at'],
    );
  }
}