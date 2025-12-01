import 'package:flutter/material.dart';

void main() {
  runApp(const JobInternshipApp());
}

class JobInternshipApp extends StatelessWidget {
  const JobInternshipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jobs & Internships',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

/// -------------------------
/// LOGIN SCREEN (FAKE AUTH)
/// -------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';
  bool isLoading = false;

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      isLoading = true;
    });

    // 🔐 Here in a real app you would use Firebase Auth
    // This is just a fake delay + direct navigation
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(userEmail: email),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.work,
                        size: 64, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      'Job & Internship Finder',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to continue',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                      onSaved: (value) => email = value!.trim(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'At least 6 characters';
                        }
                        return null;
                      },
                      onSaved: (value) => password = value!.trim(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _login,
                        child: isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Login'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// -------------------------
/// DATA MODELS
/// -------------------------
class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String type; // "Job" or "Internship"
  final String description;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.description,
  });
}

class Application {
  final Job job;
  final DateTime appliedAt;
  String status; // e.g., "Applied", "Under Review"

  Application({
    required this.job,
    required this.appliedAt,
    this.status = 'Applied',
  });
}

/// -------------------------
/// HOME + BOTTOM NAV
/// -------------------------
class HomeScreen extends StatefulWidget {
  final String userEmail;

  const HomeScreen({super.key, required this.userEmail});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Dummy data for jobs & internships
  final List<Job> _jobs = [
    Job(
      id: '1',
      title: 'Flutter Developer',
      company: 'TechWave',
      location: 'Remote',
      type: 'Job',
      description:
          'Build and maintain mobile apps using Flutter for our global clients.',
    ),
    Job(
      id: '2',
      title: 'UI/UX Intern',
      company: 'Pixel Studio',
      location: 'Dubai, UAE',
      type: 'Internship',
      description:
          'Assist in designing mobile and web interfaces and run user tests.',
    ),
    Job(
      id: '3',
      title: 'Backend Engineer',
      company: 'CloudCore',
      location: 'Riyadh, KSA',
      type: 'Job',
      description:
          'Develop and maintain scalable APIs using Node.js and cloud services.',
    ),
    Job(
      id: '4',
      title: 'Data Science Intern',
      company: 'Insight Labs',
      location: 'Hybrid',
      type: 'Internship',
      description:
          'Work with real datasets and help train ML models for clients.',
    ),
  ];

  final List<Application> _applications = [];
  String? _resumeText;
  String _name = 'New Candidate';
  String _skills = '';

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _applyToJob(Job job) {
    final alreadyApplied = _applications.any((app) => app.job.id == job.id);

    if (alreadyApplied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already applied to this job.')),
      );
      return;
    }

    setState(() {
      _applications.add(
        Application(job: job, appliedAt: DateTime.now()),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Application submitted for "${job.title}".')),
    );
  }

  void _updateProfile({
    String? name,
    String? skills,
    String? resume,
  }) {
    setState(() {
      if (name != null) _name = name;
      if (skills != null) _skills = skills;
      if (resume != null) _resumeText = resume;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      JobsPage(jobs: _jobs, onApply: _applyToJob),
      ApplicationsPage(applications: _applications),
      ProfilePage(
        userEmail: widget.userEmail,
        name: _name,
        skills: _skills,
        resumeText: _resumeText,
        onUpdateProfile: _updateProfile,
      ),
    ];

    final titles = [
      'Jobs & Internships',
      'Applications',
      'Profile',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_turned_in),
            label: 'Applications',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// -------------------------
/// JOBS / INTERNSHIPS PAGE
/// -------------------------
class JobsPage extends StatelessWidget {
  final List<Job> jobs;
  final void Function(Job job) onApply;

  const JobsPage({
    super.key,
    required this.jobs,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return const Center(child: Text('No jobs available.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text(job.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${job.company} • ${job.location}'),
                const SizedBox(height: 4),
                Text(
                  job.type,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                        job.type == 'Internship' ? Colors.orange : Colors.green,
                  ),
                ),
              ],
            ),
            trailing: ElevatedButton(
              onPressed: () => _showJobDetail(context, job),
              child: const Text('View'),
            ),
          ),
        );
      },
    );
  }

  void _showJobDetail(BuildContext context, Job job) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${job.company} • ${job.location}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(job.type),
                ),
                const SizedBox(height: 16),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(job.description),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onApply(job);
                    },
                    icon: const Icon(Icons.send),
                    label: const Text('Apply Now'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// -------------------------
/// APPLICATIONS PAGE
/// -------------------------
class ApplicationsPage extends StatelessWidget {
  final List<Application> applications;

  const ApplicationsPage({super.key, required this.applications});

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return const Center(
        child: Text('No applications yet. Apply to a job to see it here.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: applications.length,
      itemBuilder: (context, index) {
        final app = applications[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.work_outline),
            title: Text(app.job.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.job.company),
                const SizedBox(height: 4),
                Text(
                  'Status: ${app.status}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Applied on: ${app.appliedAt.day}/${app.appliedAt.month}/${app.appliedAt.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// -------------------------
/// PROFILE + RESUME PAGE
/// -------------------------
class ProfilePage extends StatefulWidget {
  final String userEmail;
  final String name;
  final String skills;
  final String? resumeText;
  final void Function({String? name, String? skills, String? resume})
      onUpdateProfile;

  const ProfilePage({
    super.key,
    required this.userEmail,
    required this.name,
    required this.skills,
    required this.resumeText,
    required this.onUpdateProfile,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _skillsController;
  late TextEditingController _resumeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _skillsController = TextEditingController(text: widget.skills);
    _resumeController = TextEditingController(text: widget.resumeText ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skillsController.dispose();
    _resumeController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    widget.onUpdateProfile(
      name: _nameController.text.trim(),
      skills: _skillsController.text.trim(),
      resume: _resumeController.text.trim().isEmpty
          ? null
          : _resumeController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            child: Text(
              widget.name.isNotEmpty ? widget.name[0].toUpperCase() : 'U',
              style: const TextStyle(fontSize: 28),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.userEmail,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _skillsController,
            decoration: const InputDecoration(
              labelText: 'Skills (comma separated)',
              hintText: 'e.g. Flutter, UI Design, Python',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _resumeController,
            decoration: const InputDecoration(
              labelText: 'Resume Summary',
              hintText: 'Short summary of your experience',
              border: OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Save Profile & Resume'),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.resumeText != null && widget.resumeText!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Resume:',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Text(widget.resumeText!),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
