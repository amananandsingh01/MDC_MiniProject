import 'package:material_ui/material_ui.dart';
import 'models.dart';
import 'store.dart';

final store = AppStore.I;

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

// ============================ AUTH ============================
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool obscurePassword = true;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final pass = TextEditingController();

  void submit() {
    if (!formKey.currentState!.validate()) return;
    final err = register
        ? store.register(name.text, email.text.trim(), phone.text, pass.text)
        : store.login(email.text.trim(), pass.text);
    if (err != null) snack(context, err);
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: formKey,
                    child: Column(children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: red.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child:
                            Icon(Icons.bloodtype_rounded, size: 38, color: red),
                      ),
                      const SizedBox(height: 12),
                      Text('BloodConnect',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                  fontWeight: FontWeight.w800, color: red)),
                      const SizedBox(height: 4),
                      Text(
                          register
                              ? 'Join the donor community'
                              : 'Welcome back',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: Colors.grey.shade700)),
                      const SizedBox(height: 24),
                      if (register) ...[
                        TextFormField(
                          controller: name,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter your name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: phone,
                          keyboardType: TextInputType.phone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => (v == null ||
                                  v.replaceAll(RegExp(r'\D'), '').length < 10)
                              ? 'Enter a valid phone number'
                              : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Enter a valid email address'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: pass,
                        obscureText: obscurePassword,
                        enableSuggestions: false,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.password],
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                                () => obscurePassword = !obscurePassword),
                            icon: Icon(obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 10)
                            ? 'Use at least 10 characters'
                            : null,
                        onFieldSubmitted: (_) => submit(),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          register
                              ? 'Include 10+ characters, uppercase, lowercase, and a number.'
                              : 'Demo credentials: use any valid email and a compliant password.',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade600),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                          onPressed: submit,
                          child: Text(register ? 'Create account' : 'Log in')),
                      TextButton(
                          onPressed: () => setState(() => register = !register),
                          child: Text(register
                              ? 'Have an account? Log in'
                              : 'New here? Register')),
                      const SizedBox(height: 4),
                      const Text(
                        'Coordination tool only. Verify eligibility and compatibility with authorized medical professionals.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================ SHELL ============================
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(goTo: (i) => setState(() => index = i)),
      const SearchPage(),
      const RequestsPage(),
      const NotificationsPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('BloodConnect'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListenableBuilder(
          listenable: store,
          builder: (_, __) => IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Find Donors'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Requests'),
          NavigationDestination(
              icon: Icon(Icons.notifications_outlined), label: 'Alerts'),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

// ============================ DASHBOARD ============================
class DashboardPage extends StatelessWidget {
  final void Function(int) goTo;
  const DashboardPage({super.key, required this.goTo});

  @override
  Widget build(BuildContext context) {
    final u = store.user!;
    final open = store.requests.where((r) => r.open && !r.mine).length;
    final scheme = Theme.of(context).colorScheme;

    Widget actionCard({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: scheme.primary),
                ),
                const Spacer(),
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        height: 1.25)),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Hello, ${u.name}',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.primary.withValues(alpha: 0.82)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('DONOR STATUS',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Text(
                    u.bloodGroup == null
                        ? 'Complete your profile'
                        : '${u.available ? 'Available' : 'Unavailable'}  •  ${u.bloodGroup}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    u.bloodGroup == null
                        ? 'Set your blood group to become searchable.'
                        : u.available
                            ? 'You may receive matching requests.'
                            : 'Turn availability on when you can donate.',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 30),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            actionCard(
              icon: Icons.search_rounded,
              title: 'Find donors',
              subtitle: 'Filter by blood group',
              onTap: () => goTo(1),
            ),
            actionCard(
              icon: Icons.add_circle_outline_rounded,
              title: 'Request blood',
              subtitle: 'Create a verified request',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateRequestPage())),
            ),
            actionCard(
              icon: Icons.volunteer_activism_outlined,
              title: 'Help others',
              subtitle: '$open open request(s)',
              onTap: () => goTo(2),
            ),
            actionCard(
              icon: Icons.person_outline_rounded,
              title: 'My profile',
              subtitle: 'Update donor status',
              onTap: () => goTo(4),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.health_and_safety_outlined,
                  color: scheme.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Emergency requests do not guarantee availability. Coordinate through an authorized hospital or blood bank.',
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade700, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================ SEARCH ============================
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String? group;
  bool onlyAvailable = true;
  bool onlyVerified = false;

  @override
  Widget build(BuildContext context) {
    final results = store.search(
        group: group, onlyAvailable: onlyAvailable, onlyVerified: onlyVerified);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          DropdownButtonFormField<String?>(
            initialValue: group,
            decoration: const InputDecoration(labelText: 'Blood group'),
            items: [
              const DropdownMenuItem<String?>(value: null, child: Text('Any')),
              ...bloodGroups.map(
                  (g) => DropdownMenuItem<String?>(value: g, child: Text(g))),
            ],
            onChanged: (v) => setState(() => group = v),
          ),
          Row(children: [
            Expanded(
                child: CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Available'),
                    value: onlyAvailable,
                    onChanged: (v) =>
                        setState(() => onlyAvailable = v ?? false))),
            Expanded(
                child: CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Verified'),
                    value: onlyVerified,
                    onChanged: (v) =>
                        setState(() => onlyVerified = v ?? false))),
          ]),
        ]),
      ),
      Expanded(
        child: results.isEmpty
            ? const Center(child: Text('No donors match these filters.'))
            : ListView.builder(
                itemCount: results.length,
                itemBuilder: (_, i) {
                  final d = results[i];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          child: Text(d.bloodGroup,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12))),
                      title: Row(children: [
                        Text(d.name),
                        if (d.verified)
                          const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(Icons.verified,
                                  size: 16, color: Colors.blue)),
                      ]),
                      subtitle: Text(
                          '${d.area} • ~${d.distanceKm.toStringAsFixed(0)} km away • '
                          '${d.available ? 'Available' : 'Unavailable'}'),
                      trailing: TextButton(
                        onPressed: d.available
                            ? () => snack(context,
                                'Contact request sent to ${d.name}. Details are shared only if they consent.')
                            : null,
                        child: const Text('Request'),
                      ),
                    ),
                  );
                },
              ),
      ),
    ]);
  }
}

// ============================ REQUESTS ============================
class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mine = store.requests.where((r) => r.mine).toList();
    final others = store.requests.where((r) => !r.mine).toList();

    Widget card(BloodRequest r) => Card(
          child: ListTile(
            leading: CircleAvatar(
                backgroundColor: r.urgency == 'normal'
                    ? Colors.grey
                    : Theme.of(context).colorScheme.primary,
                child: Text(r.bloodGroup,
                    style: const TextStyle(color: Colors.white, fontSize: 12))),
            title: Text('${r.units} unit(s) • ${r.hospital}'),
            subtitle: Text(
                '${r.id} • ${r.urgency} • needed by ${fmtDate(r.neededBy)}\n'
                'Status: ${r.status}'
                '${r.mine ? ' • ${r.responses.where((x) => x.accepted).length} accepted' : ''}'),
            isThreeLine: true,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => RequestDetailPage(request: r))),
          ),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const CreateRequestPage())),
        icon: const Icon(Icons.add),
        label: const Text('New request'),
      ),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          children: [
            Text('My requests', style: Theme.of(context).textTheme.titleMedium),
            if (mine.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text('You have not created any requests.')),
            ...mine.map(card),
            const SizedBox(height: 16),
            Text('Requests you can help with',
                style: Theme.of(context).textTheme.titleMedium),
            ...others.map(card),
          ]),
    );
  }
}

class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({super.key});
  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {
  final formKey = GlobalKey<FormState>();
  String? group;
  String urgency = 'normal';
  int units = 1;
  final hospital = TextEditingController();
  DateTime needed = DateTime.now().add(const Duration(days: 1));

  Future<void> pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: needed,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 60)));
    if (d != null) setState(() => needed = d);
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    try {
      final r = store.createRequest(
          bloodGroup: group!,
          units: units,
          hospital: hospital.text.trim(),
          urgency: urgency,
          neededBy: needed);
      Navigator.pop(context);
      snack(context, 'Request ${r.id} created');
    } on ArgumentError catch (error) {
      snack(context, error.message.toString());
    } catch (_) {
      snack(context, 'Unable to create request');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create blood request')),
      body: Form(
        key: formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          DropdownButtonFormField<String>(
            initialValue: group,
            decoration: const InputDecoration(labelText: 'Blood group needed'),
            items: bloodGroups
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) => setState(() => group = v),
            validator: (v) => v == null ? 'Select a blood group' : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            const Text('Units:'),
            IconButton(
                onPressed: units > 1 ? () => setState(() => units--) : null,
                icon: const Icon(Icons.remove_circle_outline)),
            Text('$units', style: const TextStyle(fontSize: 18)),
            IconButton(
                onPressed: units < 10 ? () => setState(() => units++) : null,
                icon: const Icon(Icons.add_circle_outline)),
          ]),
          const SizedBox(height: 12),
          TextFormField(
            controller: hospital,
            decoration:
                const InputDecoration(labelText: 'Hospital / blood bank'),
            maxLength: 120,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter the hospital name'
                : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: urgency,
            decoration: const InputDecoration(labelText: 'Urgency'),
            items: urgencyLevels
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) => setState(() => urgency = v ?? 'normal'),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Needed by: ${fmtDate(needed)}'),
            trailing: const Icon(Icons.calendar_today),
            onTap: pickDate,
          ),
          const Text(
              'Only share necessary information. Do not enter patient medical details.',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 16),
          FilledButton(onPressed: submit, child: const Text('Submit request')),
        ]),
      ),
    );
  }
}

class RequestDetailPage extends StatelessWidget {
  final BloodRequest request;
  const RequestDetailPage({super.key, required this.request});

  Future<void> accept(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Accept request?'),
        content: const Text(
            'Your contact details will be shared with the requester only because you accepted. '
            'The hospital will confirm your eligibility.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('I consent')),
        ],
      ),
    );
    if (ok == true) store.respond(request, true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final r = request;
        return Scaffold(
          appBar: AppBar(title: Text(r.id)),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Text('${r.bloodGroup} • ${r.units} unit(s)',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Hospital: ${r.hospital}'),
            Text('Urgency: ${r.urgency}'),
            Text('Needed by: ${fmtDate(r.neededBy)}'),
            Text('Requested by: ${r.requesterName}'),
            Text('Status: ${r.status}'),
            const Divider(height: 32),
            if (r.mine) ...[
              Text('Donor responses',
                  style: Theme.of(context).textTheme.titleMedium),
              if (r.responses.isEmpty) const Text('No responses yet.'),
              ...r.responses.map((x) => ListTile(
                    leading: Icon(
                        x.accepted ? Icons.check_circle : Icons.cancel,
                        color: x.accepted ? Colors.green : Colors.grey),
                    title: Text(x.donorName),
                    subtitle: Text(x.accepted ? 'Accepted' : 'Declined'),
                  )),
              const SizedBox(height: 16),
              if (r.open)
                Row(children: [
                  Expanded(
                      child: FilledButton(
                          onPressed: () => store.setStatus(r, 'fulfilled'),
                          child: const Text('Mark fulfilled'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () => store.setStatus(r, 'cancelled'),
                          child: const Text('Cancel request'))),
                ]),
            ] else if (r.open) ...[
              if (r.myResponse == null)
                Row(children: [
                  Expanded(
                      child: FilledButton(
                          onPressed: () => accept(context),
                          child: const Text('Accept'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () => store.respond(r, false),
                          child: const Text('Decline'))),
                ])
              else
                Text(
                    'You ${r.myResponse! ? 'accepted' : 'declined'} this request.'),
            ],
          ]),
        );
      },
    );
  }
}

// ============================ NOTIFICATIONS ============================
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final n = store.notifications;
    if (n.isEmpty) return const Center(child: Text('No notifications'));
    return ListView.separated(
      itemCount: n.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) => ListTile(
        leading: const Icon(Icons.notifications),
        title: Text(n[i].title),
        subtitle: Text(n[i].body),
      ),
    );
  }
}

// ============================ PROFILE ============================
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = store.user;
    if (u == null) return const SizedBox();
    return ListView(padding: const EdgeInsets.all(16), children: [
      ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(u.name),
        subtitle: Text('${u.email}${u.phone.isEmpty ? '' : '\n${u.phone}'}'),
      ),
      const Divider(),
      DropdownButtonFormField<String>(
        initialValue: u.bloodGroup,
        decoration:
            const InputDecoration(labelText: 'Blood group (self-reported)'),
        items: bloodGroups
            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
            .toList(),
        onChanged: (v) => store.updateProfile(bloodGroup: v),
      ),
      const SizedBox(height: 12),
      TextFormField(
        initialValue: u.area,
        decoration: const InputDecoration(labelText: 'City / area'),
        onChanged: (v) => store.updateProfile(area: v),
      ),
      SwitchListTile(
        title: const Text('Available to donate'),
        value: u.available,
        onChanged: (v) => store.updateProfile(available: v),
      ),
      SwitchListTile(
        title: const Text('Visible in donor search'),
        subtitle: const Text('Only approximate distance is ever shown'),
        value: u.visible,
        onChanged: (v) => store.updateProfile(visible: v),
      ),
      const Text(
          'A self-reported blood group is not proof of compatibility or eligibility. '
          'Clinical screening is done by qualified professionals.',
          style: TextStyle(fontSize: 12, color: Colors.black54)),
      const Divider(height: 32),
      OutlinedButton.icon(
          onPressed: store.logout,
          icon: const Icon(Icons.logout),
          label: const Text('Log out')),
      TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: Colors.red),
        icon: const Icon(Icons.delete_forever),
        label: const Text('Delete account'),
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Delete account?'),
              content: const Text('Your profile and requests will be removed.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Delete')),
              ],
            ),
          );
          if (ok == true) store.deleteAccount();
        },
      ),
    ]);
  }
}
