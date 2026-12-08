import 'package:flutter/foundation.dart';
import 'models.dart';

/// In-memory store with synthetic data so the app runs with zero setup.
/// Replace the methods with Firebase Auth / Firestore / Cloud Functions calls
/// (see README) when you move beyond the demo.
class AppStore extends ChangeNotifier {
  AppStore._() {
    _seed();
  }
  static final AppStore I = AppStore._();

  UserProfile? user;
  final List<Donor> donors = [];
  final List<BloodRequest> requests = [];
  final List<AppNotification> notifications = [];
  int _counter = 1024;
  int _failedLoginAttempts = 0;
  DateTime? _loginLockedUntil;

  bool get loggedIn => user != null;

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  bool _validEmail(String email) {
    final normalized = _normalizeEmail(email);
    return normalized.length <= 254 &&
        RegExp(r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$")
            .hasMatch(normalized);
  }

  String? _passwordError(String password) {
    if (password.length < 10) return 'Password must be at least 10 characters';
    if (password.length > 128) {
      return 'Password must be 128 characters or fewer';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain an uppercase letter';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain a lowercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain a number';
    }
    return null;
  }

  void _seed() {
    donors.addAll(const [
      Donor('d1', 'Aarav S.', 'O+', 'Panvel', 2.4, true, true),
      Donor('d2', 'Priya K.', 'B+', 'Kharghar', 6.1, true, true),
      Donor('d3', 'Rohan M.', 'A+', 'Navi Mumbai', 11.8, false, false),
      Donor('d4', 'Sneha P.', 'O-', 'Panvel', 3.9, true, false),
      Donor('d5', 'Imran Q.', 'AB+', 'Kalamboli', 8.2, true, true),
      Donor('d6', 'Neha D.', 'B+', 'Panvel', 1.7, true, true),
      Donor('d7', 'Vikram T.', 'A-', 'Kharghar', 7.5, true, false),
      Donor('d8', 'Anita R.', 'O+', 'Kamothe', 4.6, true, true),
    ]);
    requests.addAll([
      BloodRequest(
        id: 'REQ1001',
        requesterId: 'other',
        requesterName: 'Meera J.',
        bloodGroup: 'B+',
        units: 2,
        hospital: 'City General Hospital',
        urgency: 'urgent',
        neededBy: DateTime.now().add(const Duration(days: 1)),
      ),
      BloodRequest(
        id: 'REQ1002',
        requesterId: 'other',
        requesterName: 'Sanjay L.',
        bloodGroup: 'O+',
        units: 1,
        hospital: 'Lifeline Blood Bank',
        urgency: 'normal',
        neededBy: DateTime.now().add(const Duration(days: 3)),
      ),
    ]);
    notifications.add(AppNotification('Welcome to BloodConnect',
        'Complete your donor profile to start receiving requests.'));
  }

  // ---------- auth (mock) ----------
  String? login(String email, String password) {
    if (_loginLockedUntil != null &&
        DateTime.now().isBefore(_loginLockedUntil!)) {
      final seconds =
          _loginLockedUntil!.difference(DateTime.now()).inSeconds + 1;
      return 'Too many attempts. Try again in ${seconds}s';
    }
    if (_loginLockedUntil != null &&
        !DateTime.now().isBefore(_loginLockedUntil!)) {
      _loginLockedUntil = null;
      _failedLoginAttempts = 0;
    }
    if (!_validEmail(email)) return 'Enter a valid email address';
    final passwordError = _passwordError(password);
    if (passwordError != null) {
      _recordFailedLogin();
      return passwordError;
    }
    final normalizedEmail = _normalizeEmail(email);
    user = UserProfile(
      name: normalizedEmail.split('@').first,
      email: normalizedEmail,
    );
    _failedLoginAttempts = 0;
    _loginLockedUntil = null;
    notifyListeners();
    return null;
  }

  String? register(String name, String email, String phone, String password) {
    final cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final cleanPhone = phone.trim();
    if (cleanName.length < 2 || cleanName.length > 80) {
      return 'Enter a valid name';
    }
    if (!RegExp(r"^[A-Za-z][A-Za-z .'’-]*$").hasMatch(cleanName)) {
      return 'Name contains unsupported characters';
    }
    final digits = cleanPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid phone number';
    }
    final err = login(email, password);
    if (err != null) return err;
    user!
      ..name = cleanName
      ..phone = cleanPhone;
    notifyListeners();
    return null;
  }

  void _recordFailedLogin() {
    _failedLoginAttempts++;
    if (_failedLoginAttempts >= 5) {
      _loginLockedUntil = DateTime.now().add(const Duration(seconds: 30));
    }
  }

  void logout() {
    user = null;
    _failedLoginAttempts = 0;
    _loginLockedUntil = null;
    notifyListeners();
  }

  void deleteAccount() {
    user = null;
    requests.removeWhere((r) => r.mine);
    notifyListeners();
  }

  // ---------- profile ----------
  void updateProfile(
      {String? bloodGroup, String? area, bool? available, bool? visible}) {
    final u = user!;
    if (bloodGroup != null) u.bloodGroup = bloodGroup;
    if (area != null) u.area = area;
    if (available != null) u.available = available;
    if (visible != null) u.visible = visible;
    notifyListeners();
  }

  // ---------- donor search ----------
  List<Donor> search(
      {String? group, bool onlyAvailable = false, bool onlyVerified = false}) {
    final list = donors.where((d) {
      if (group != null && d.bloodGroup != group) return false;
      if (onlyAvailable && !d.available) return false;
      if (onlyVerified && !d.verified) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  // ---------- requests ----------
  BloodRequest createRequest({
    required String bloodGroup,
    required int units,
    required String hospital,
    required String urgency,
    required DateTime neededBy,
  }) {
    if (user == null) throw StateError('Authentication required');
    if (!bloodGroups.contains(bloodGroup)) {
      throw ArgumentError.value(bloodGroup, 'bloodGroup');
    }
    if (units < 1 || units > 10) {
      throw ArgumentError.value(units, 'units');
    }
    final cleanHospital = hospital.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanHospital.length < 3 || cleanHospital.length > 120) {
      throw ArgumentError.value(hospital, 'hospital');
    }
    if (!urgencyLevels.contains(urgency)) {
      throw ArgumentError.value(urgency, 'urgency');
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final neededDay = DateTime(neededBy.year, neededBy.month, neededBy.day);
    if (neededDay.isBefore(today) ||
        neededBy.isAfter(now.add(const Duration(days: 60)))) {
      throw ArgumentError.value(neededBy, 'neededBy');
    }
    final r = BloodRequest(
      id: 'REQ${_counter++}',
      requesterId: 'me',
      requesterName: user!.name,
      bloodGroup: bloodGroup,
      units: units,
      hospital: cleanHospital,
      urgency: urgency,
      neededBy: neededBy,
    );
    requests.insert(0, r);
    final matches =
        donors.where((d) => d.bloodGroup == bloodGroup && d.available).toList();
    notifications.insert(
        0,
        AppNotification('Request ${r.id} created',
            '${matches.length} available donor(s) with $bloodGroup were notified.'));
    notifyListeners();
    // DEMO ONLY: simulate a donor replying so you can see the flow.
    if (matches.isNotEmpty) {
      Future.delayed(const Duration(seconds: 4), () {
        if (!r.open) return;
        r.responses.add(DonorResponse(matches.first.name, true));
        notifications.insert(
            0,
            AppNotification('New response on ${r.id}',
                '${matches.first.name} accepted (demo).'));
        notifyListeners();
      });
    }
    return r;
  }

  void respond(BloodRequest r, bool accept) {
    if (user == null) throw StateError('Authentication required');
    if (!r.open) throw StateError('This request is no longer open');
    if (r.mine) throw StateError('You cannot respond to your own request');
    if (r.myResponse != null) {
      throw StateError('A response was already submitted');
    }
    r.myResponse = accept;
    r.responses.add(DonorResponse(user!.name, accept));
    notifications.insert(
        0,
        AppNotification('Response sent',
            'You ${accept ? 'accepted' : 'declined'} request ${r.id}.'));
    notifyListeners();
  }

  void setStatus(BloodRequest r, String status) {
    if (user == null || !r.mine) {
      throw StateError('Only the requester can update this request');
    }
    if (!r.open) throw StateError('This request is no longer open');
    if (status != 'fulfilled' && status != 'cancelled') {
      throw ArgumentError.value(status, 'status');
    }
    r.status = status;
    notifications.insert(
        0, AppNotification('Request ${r.id} $status', 'Status updated.'));
    notifyListeners();
  }
}
