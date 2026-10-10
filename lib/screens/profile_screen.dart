import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'avatar_selection_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  String _kinderLevel = 'Kinder 1';

  final List<String> _levels = const [
    'Kinder 1', 'Kinder 2', 'Prep',
    'Grade 1', 'Grade 2', 'Grade 3', 'Grade 4', 'Grade 5', 'Grade 6'
  ];

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _ageController = TextEditingController(text: user?.age.toString() ?? '');
    _kinderLevel = user?.kinderLevel ?? _kinderLevel;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final age = int.tryParse(_ageController.text.trim());
    if (age == null || age < 3 || age > 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Age must be between 3 and 12')),
      );
      return;
    }
    _auth.updateUser(
      name: _nameController.text.trim(),
      age: age,
      kinderLevel: _kinderLevel,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated!')),
    );
    Navigator.pop(context);
  }

  Future<void> _changeAvatar() async {
    final current = _auth.currentUser;
    final name = current?.name ?? _nameController.text.trim();
    final ageStr = (current?.age ?? int.tryParse(_ageController.text.trim()) ?? 6).toString();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AvatarSelectionScreen(name: name, age: ageStr),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF185a9d),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF43cea2), Color(0xFF185a9d)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (user != null)
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 3),
                    ),
                    child: Center(child: Text(user.avatar, style: const TextStyle(fontSize: 64))),
                  ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _changeAvatar,
                  icon: const Icon(Icons.emoji_emotions),
                  label: const Text('Change Avatar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 6))
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            prefixIcon: Text('🧒 ', style: TextStyle(fontSize: 20)),
                            prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a name' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Age (3-12)',
                            prefixIcon: Text('🎂 ', style: TextStyle(fontSize: 20)),
                            prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final val = int.tryParse(v ?? '');
                            if (val == null || val < 3 || val > 12) return 'Age must be 3-12';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Kinder Level',
                            border: OutlineInputBorder(),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _kinderLevel,
                              items: _levels.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                              onChanged: (val) => setState(() => _kinderLevel = val ?? _kinderLevel),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save),
                            label: const Text('Save Changes'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF58CC02),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
