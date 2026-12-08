const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
const urgencyLevels = ['normal', 'urgent', 'critical'];

class UserProfile {
  String name;
  String email;
  String phone;
  String? bloodGroup;
  String area;
  bool available;
  bool visible;
  UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
    this.bloodGroup,
    this.area = '',
    this.available = true,
    this.visible = true,
  });
}

class Donor {
  final String id;
  final String name;
  final String bloodGroup;
  final String area;
  final double distanceKm; // approximate only, never exact coordinates
  final bool available;
  final bool verified;
  const Donor(this.id, this.name, this.bloodGroup, this.area, this.distanceKm,
      this.available, this.verified);
}

class DonorResponse {
  final String donorName;
  final bool accepted;
  final DateTime time;
  DonorResponse(this.donorName, this.accepted) : time = DateTime.now();
}

class BloodRequest {
  final String id;
  final String requesterId; // 'me' or 'other'
  final String requesterName;
  final String bloodGroup;
  final int units;
  final String hospital;
  final String urgency;
  final DateTime neededBy;
  String status; // pending, fulfilled, cancelled
  bool? myResponse; // for requests made by others
  final List<DonorResponse> responses = [];
  BloodRequest({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.bloodGroup,
    required this.units,
    required this.hospital,
    required this.urgency,
    required this.neededBy,
    this.status = 'pending',
  });
  bool get mine => requesterId == 'me';
  bool get open => status == 'pending';
}

class AppNotification {
  final String title;
  final String body;
  final DateTime time = DateTime.now();
  AppNotification(this.title, this.body);
}
