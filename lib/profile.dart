import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'privacypolicy_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? user;
  bool isDarkMode = false;
  bool notificationsEnabled = true;
  double rating = 0;
  final TextEditingController feedbackController = TextEditingController();

  final List<String> languages = ['English', 'Urdu', 'French', 'Spanish'];
  String selectedLanguage = 'English';

  File? profileImage;
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    user = _auth.currentUser;
  }

  void _logout() async {
    await _auth.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: 500,
      maxHeight: 500,
      imageQuality: 70,
    );

    if (image != null) {
      File tempImage = File(image.path);
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Confirm Image"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: FileImage(tempImage),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Do you want to use this image as your profile picture?",
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      profileImage = tempImage;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Done"),
                ),
              ],
            ),
      );
    }
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: user?.displayName ?? "");
    final emailController = TextEditingController(text: user?.email ?? "");
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Edit Profile"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Name"),
                  ),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: "Email"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    decoration: const InputDecoration(
                      labelText: "New Password",
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Leave password empty if you don't want to change it.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    if (emailController.text.isNotEmpty &&
                        emailController.text != user?.email) {
                      await FirebaseAuth.instance.currentUser
                          ?.verifyBeforeUpdateEmail(emailController.text);
                    }
                    if (passwordController.text.isNotEmpty) {
                      await user?.updatePassword(passwordController.text);
                    }
                    if (nameController.text.isNotEmpty) {
                      await user?.updateDisplayName(nameController.text);
                    }
                    await user?.reload();
                    user = _auth.currentUser;
                    setState(() {});
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Profile updated successfully."),
                      ),
                    );
                  } catch (e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error: ${e.toString()}")),
                    );
                  }
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  void _showSettingsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text("Change Email/Password"),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.pop(context);
                      _showEditProfileDialog();
                    },
                  ),
                  ListTile(
                    title: const Text("App Language"),
                    subtitle: Text(selectedLanguage),
                    trailing: DropdownButton<String>(
                      value: selectedLanguage,
                      items:
                          languages.map((lang) {
                            return DropdownMenuItem(
                              value: lang,
                              child: Text(lang),
                            );
                          }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedLanguage = val);
                          setState(() => selectedLanguage = val);
                        }
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text("Units"),
                    subtitle: const Text("ft/inches (demo)"),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {},
                  ),
                  ListTile(
                    title: const Text("Notification Preferences"),
                    trailing: Switch(
                      value: notificationsEnabled,
                      onChanged: (val) {
                        setModalState(() => notificationsEnabled = val);
                        setState(() => notificationsEnabled = val);
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text("Privacy Policy / Terms"),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showFeedbackDialog() {
    showDialog(
      context: context,
      builder: (context) {
        double tempRating = rating;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Send Feedback"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Rate our app:"),
                  const SizedBox(height: 10),
                  StarRating(
                    initialRating: tempRating,
                    onRatingChanged:
                        (r) => setDialogState(() => tempRating = r),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: feedbackController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Write your comments here...",
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    feedbackController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tempRating == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please give a star rating"),
                        ),
                      );
                      return;
                    }
                    setState(() => rating = tempRating);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Thank you for your feedback!"),
                      ),
                    );
                    feedbackController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text("Submit"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildListTile(
    IconData icon,
    String title,
    Color iconColor,
    VoidCallback? onTap,
  ) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: iconColor),
          title: Text(title, style: TextStyle(color: iconColor)),
          trailing: Icon(Icons.arrow_forward_ios, size: 16, color: iconColor),
          onTap: onTap,
        ),
        Divider(color: iconColor.withOpacity(0.3)),
      ],
    );
  }

  void _showThemeSelectionDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.light_mode, color: Colors.green),
                title: const Text("Light Theme"),
                onTap: () {
                  setState(() => isDarkMode = false);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode, color: Colors.green),
                title: const Text("Dark Theme"),
                onTap: () {
                  setState(() => isDarkMode = true);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotificationsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => NotificationsScreen(
              enabled: notificationsEnabled,
              onToggle: (val) => setState(() => notificationsEnabled = val),
            ),
      ),
    );
  }

  void _showContactUsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactUsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        isDarkMode ? Colors.white : const Color(0xFF1B4332);
    final Color backgroundColor = isDarkMode ? Colors.black : Colors.white;
    final Color cardColor = isDarkMode ? Colors.white10 : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: primaryColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
              const SizedBox(height: 20),
              Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[300],
                    backgroundImage:
                        profileImage != null
                            ? FileImage(profileImage!)
                            : user?.photoURL != null
                            ? NetworkImage(user!.photoURL!) as ImageProvider
                            : null,
                    child:
                        (profileImage == null && user?.photoURL == null)
                            ? const Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.white,
                            )
                            : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder:
                              (_) => Wrap(
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.photo_library),
                                    title: const Text("Gallery"),
                                    onTap: () {
                                      pickImage(ImageSource.gallery);
                                      Navigator.pop(context);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.camera),
                                    title: const Text("Camera"),
                                    onTap: () {
                                      pickImage(ImageSource.camera);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                        );
                      },
                      child: const CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.green,
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                user?.displayName ?? "Guest User",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              Text(
                user?.email ?? "No email",
                style: TextStyle(
                  fontSize: 14,
                  color: primaryColor.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 30),

              _buildListTile(
                Icons.edit,
                'Edit Profile',
                primaryColor,
                _showEditProfileDialog,
              ),
              _buildListTile(
                Icons.settings,
                'Settings',
                primaryColor,
                _showSettingsDialog,
              ),
              _buildListTile(
                Icons.notifications_none,
                'Notifications',
                primaryColor,
                _showNotificationsScreen,
              ),
              _buildListTile(
                Icons.contact_mail_outlined,
                'Contact Us',
                primaryColor,
                _showContactUsScreen,
              ),
              _buildListTile(
                Icons.dark_mode_outlined,
                'Mode',
                primaryColor,
                _showThemeSelectionDialog,
              ),
              _buildListTile(
                Icons.feedback_outlined,
                'Feedback',
                primaryColor,
                _showFeedbackDialog,
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: Icon(Icons.logout, color: primaryColor),
                  label: Text(
                    'Log Out',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: cardColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const NotificationsScreen({
    super.key,
    required this.enabled,
    required this.onToggle,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    _enabled = widget.enabled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: ListTile(
        title: const Text("Enable Notifications"),
        trailing: Switch(
          value: _enabled,
          onChanged: (val) {
            setState(() => _enabled = val);
            widget.onToggle(val);
          },
        ),
      ),
    );
  }
}

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final TextEditingController messageController = TextEditingController();
  final String contactNumber = "+92 324 2201 997";

  void _sendMessage() {
    if (messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please write a message first.")),
      );
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Message sent!")));
    messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contact Us")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Contact Number: $contactNumber",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: messageController,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Write your message here...",
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(onPressed: _sendMessage, child: const Text("Send")),
          ],
        ),
      ),
    );
  }
}

class StarRating extends StatefulWidget {
  final double initialRating;
  final ValueChanged<double> onRatingChanged;

  const StarRating({
    super.key,
    this.initialRating = 0,
    required this.onRatingChanged,
  });

  @override
  State<StarRating> createState() => _StarRatingState();
}

class _StarRatingState extends State<StarRating> {
  late double rating;

  @override
  void initState() {
    super.initState();
    rating = widget.initialRating;
  }

  Widget buildStar(int index) {
    Icon icon;
    if (index >= rating) {
      icon = const Icon(Icons.star_border, color: Colors.amber, size: 32);
    } else if (index > rating - 1 && index < rating) {
      icon = const Icon(Icons.star_half, color: Colors.amber, size: 32);
    } else {
      icon = const Icon(Icons.star, color: Colors.amber, size: 32);
    }

    return GestureDetector(
      onTap: () {
        setState(() => rating = index + 1.0);
        widget.onRatingChanged(rating);
      },
      child: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) => buildStar(index)),
    );
  }
}
