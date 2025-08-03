class Customer {
  final int? id;
  final String firstName;
  final String lastName;
  final String address;
  final String dateOfBirth;

  Customer({this.id, required this.firstName, required this.lastName, required this.address, required this.dateOfBirth});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'address': address,
      'dob': dateOfBirth,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      firstName: map['first_name'],
      lastName: map['last_name'],
      address: map['address'],
      dateOfBirth: map['dob'],
    );
  }
}
