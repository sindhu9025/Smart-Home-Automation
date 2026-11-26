
import 'dart:async';
import 'package:flutter/material.dart';

const Color accent = Color(0xFFF04B18);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartHomeApp());
}

// ============================================================
// DEMO BACKEND - SHARED DEVICE STATE
// ============================================================

class SmartDevice {
  final String id;
  final String name;
  final String room;
  final IconData icon;
  bool isOn;
  double brightness;
  int speed;
  int temperature;
  String mode;

  SmartDevice({
    required this.id,
    required this.name,
    required this.room,
    required this.icon,
    this.isOn = false,
    this.brightness = 70,
    this.speed = 2,
    this.temperature = 20,
    this.mode = 'Cool',
  });
}

class DemoBackend extends ChangeNotifier {
  bool securityEnabled = true;
  bool scheduleEnabled = true;
  bool motionDetected = false;

  final List<SmartDevice> devices = [
    SmartDevice(
      id: 'light1',
      name: 'Living Room Light',
      room: 'Living Room',
      icon: Icons.lightbulb_outline,
      isOn: true,
    ),
    SmartDevice(
      id: 'ac1',
      name: 'Air Conditioner',
      room: 'Living Room',
      icon: Icons.ac_unit,
    ),
    SmartDevice(
      id: 'purifier1',
      name: 'Air Purifier',
      room: 'Living Room',
      icon: Icons.air,
    ),
    SmartDevice(
      id: 'light2',
      name: 'Bedroom Light',
      room: 'Bedroom',
      icon: Icons.lightbulb_outline,
      isOn: true,
    ),
    SmartDevice(
      id: 'fan1',
      name: 'Smart Fan',
      room: 'Bedroom',
      icon: Icons.air,
    ),
    SmartDevice(
      id: 'light3',
      name: 'Kitchen Light',
      room: 'Kitchen',
      icon: Icons.lightbulb_outline,
    ),
    SmartDevice(
      id: 'lock1',
      name: 'Main Door Lock',
      room: 'Security',
      icon: Icons.lock_outline,
      isOn: true,
    ),
    SmartDevice(
      id: 'sensor1',
      name: 'Motion Sensor',
      room: 'Security',
      icon: Icons.sensors,
    ),
  ];

  int get activeCount => devices.where((d) => d.isOn).length;

  SmartDevice getDevice(String id) =>
      devices.firstWhere((d) => d.id == id);

  void toggleDevice(String id) {
    getDevice(id).isOn = !getDevice(id).isOn;
    notifyListeners();
  }

  void setPower(String id, bool value) {
    getDevice(id).isOn = value;
    notifyListeners();
  }

  void setBrightness(String id, double value) {
    getDevice(id).brightness = value;
    notifyListeners();
  }

  void setSpeed(String id, int value) {
    getDevice(id).speed = value;
    notifyListeners();
  }

  void setTemperature(String id, int value) {
    getDevice(id).temperature = value;
    notifyListeners();
  }

  void setMode(String id, String value) {
    getDevice(id).mode = value;
    notifyListeners();
  }

  void runScene(String scene) {
    if (scene == 'Good Morning') {
      for (final d in devices) {
        if (d.name.toLowerCase().contains('light')) {
          d.isOn = true;
        }
      }
      getDevice('fan1').isOn = true;
      getDevice('lock1').isOn = false;
    } else if (scene == 'Night Mode') {
      for (final d in devices) {
        if (d.name.toLowerCase().contains('light')) {
          d.isOn = false;
        }
      }
      getDevice('ac1').isOn = true;
      getDevice('lock1').isOn = true;
    } else if (scene == 'Relax') {
      getDevice('light1').isOn = true;
      getDevice('fan1').isOn = true;
      getDevice('ac1').isOn = false;
    } else if (scene == 'Away Mode') {
      for (final d in devices) {
        d.isOn = false;
      }
      getDevice('lock1').isOn = true;
      securityEnabled = true;
    }

    notifyListeners();
  }

  String executeCommand(String command) {
    final text = command.toLowerCase().trim();

    if (text.contains('all off') || text.contains('everything off')) {
      for (final d in devices) {
        d.isOn = false;
      }
      notifyListeners();
      return 'All demo devices switched OFF.';
    }

    if (text.contains('all on')) {
      for (final d in devices) {
        d.isOn = true;
      }
      notifyListeners();
      return 'All demo devices switched ON.';
    }

    if (text.contains('light') && text.contains('on')) {
      for (final d in devices) {
        if (d.name.toLowerCase().contains('light')) {
          d.isOn = true;
        }
      }
      notifyListeners();
      return 'All lights switched ON.';
    }

    if (text.contains('light') && text.contains('off')) {
      for (final d in devices) {
        if (d.name.toLowerCase().contains('light')) {
          d.isOn = false;
        }
      }
      notifyListeners();
      return 'All lights switched OFF.';
    }

    if (text.contains('fan')) {
      getDevice('fan1').isOn = text.contains('on');
      notifyListeners();
      return 'Fan command executed.';
    }

    if (text.contains('air conditioner') || text == 'ac on' ||
        text == 'ac off' || text.contains('turn on ac') ||
        text.contains('turn off ac')) {
      getDevice('ac1').isOn = text.contains('on');
      notifyListeners();
      return 'Air conditioner command executed.';
    }

    if (text.contains('door') || text.contains('lock')) {
      getDevice('lock1').isOn =
          text.contains('lock') && !text.contains('unlock');
      notifyListeners();
      return 'Door lock command executed.';
    }

    if (text.contains('good morning')) {
      runScene('Good Morning');
      return 'Good Morning scene activated.';
    }

    if (text.contains('night mode')) {
      runScene('Night Mode');
      return 'Night Mode activated.';
    }

    return 'Command not recognised. Try "Turn on lights".';
  }
}

// ============================================================
// APP ROOT + ANIMATED SPLASH + LOGIN
// ============================================================

class SmartHomeApp extends StatefulWidget {
  const SmartHomeApp({super.key});

  @override
  State<SmartHomeApp> createState() => _SmartHomeAppState();
}

class _SmartHomeAppState extends State<SmartHomeApp> {
  final DemoBackend backend = DemoBackend();

  ThemeMode themeMode = ThemeMode.light;
  bool showSplash = true;
  bool loggedIn = false;
  String username = 'Alex';

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2800), () {
      if (mounted) {
        setState(() => showSplash = false);
      }
    });
  }

  void changeTheme() {
    setState(() {
      themeMode = themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  void dispose() {
    backend.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
      ),
      home: showSplash
          ? const SplashScreen()
          : loggedIn
              ? HomeShell(
                  backend: backend,
                  username: username,
                  isDark: themeMode == ThemeMode.dark,
                  onTheme: changeTheme,
                  onLogout: () {
                    setState(() => loggedIn = false);
                  },
                )
              : LoginScreen(
                  isDark: themeMode == ThemeMode.dark,
                  onTheme: changeTheme,
                  onLogin: (name) {
                    setState(() {
                      username = name;
                      loggedIn = true;
                    });
                  },
                ),
    );
  }
}

// ============================================================
// ANIMATED SPLASH SCREEN
// ============================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> scale;
  late Animation<double> fade;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    scale = CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    );

    fade = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F5),
      body: Center(
        child: FadeTransition(
          opacity: fade,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: scale,
                child: Container(
                  height: 125,
                  width: 125,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(38),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.30),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.home_rounded,
                    color: Colors.white,
                    size: 76,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'SMART HOME',
                style: TextStyle(
                  color: accent,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Your Home. Your Control.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 35),
              const SizedBox(
                height: 25,
                width: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// LOGIN + SIGNUP
// ============================================================

class LoginScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onTheme;
  final Function(String) onLogin;

  const LoginScreen({
    super.key,
    required this.isDark,
    required this.onTheme,
    required this.onLogin,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool signup = false;
  bool hidePassword = true;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (!email.text.contains('@') ||
        password.text.length < 6 ||
        (signup && name.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid login details.'),
        ),
      );
      return;
    }

    widget.onLogin(
      signup ? name.text.trim() : email.text.split('@').first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=1200',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) {
              return Container(color: const Color(0xFFEDE8E2));
            },
          ),
          Container(
            color: Colors.black.withValues(alpha: 0.43),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton.filledTonal(
                        onPressed: widget.onTheme,
                        icon: Icon(
                          widget.isDark
                              ? Icons.light_mode
                              : Icons.dark_mode,
                        ),
                      ),
                    ),
                    const SizedBox(height: 35),
                    const Icon(
                      Icons.home_rounded,
                      color: Colors.white,
                      size: 55,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'SMART HOME',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .cardColor
                            .withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            signup ? 'Create Account' : 'Welcome Home',
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Your home. Your comfort. Your control.',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 25),
                          if (signup)
                            _input(
                              name,
                              'Full Name',
                              Icons.person_outline,
                            ),
                          _input(
                            email,
                            'Email Address',
                            Icons.email_outlined,
                          ),
                          TextField(
                            controller: password,
                            obscureText: hidePassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(
                                    () => hidePassword = !hidePassword,
                                  );
                                },
                                icon: Icon(
                                  hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                              ),
                              onPressed: submit,
                              child: Text(
                                signup ? 'CREATE ACCOUNT' : 'LOGIN',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                setState(() => signup = !signup);
                              },
                              child: Text(
                                signup
                                    ? 'Already registered? Login'
                                    : 'Create a new account',
                              ),
                            ),
                          ),
                          const Center(
                            child: Text(
                              'DEMO AUTHENTICATION',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Center(
                      child: Text(
                        'SMART LIVING • SIMPLE CONTROL',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MAIN NAVIGATION
// ============================================================

class HomeShell extends StatefulWidget {
  final DemoBackend backend;
  final String username;
  final bool isDark;
  final VoidCallback onTheme;
  final VoidCallback onLogout;

  const HomeShell({
    super.key,
    required this.backend,
    required this.username,
    required this.isDark,
    required this.onTheme,
    required this.onLogout,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        backend: widget.backend,
        username: widget.username,
      ),
      RoomsPage(backend: widget.backend),
      VoicePage(backend: widget.backend),
      InsightsPage(backend: widget.backend),
      SettingsPage(
        username: widget.username,
        backend: widget.backend,
        isDark: widget.isDark,
        onTheme: widget.onTheme,
        onLogout: widget.onLogout,
      ),
    ];

    return AnimatedBuilder(
      animation: widget.backend,
      builder: (context, child) {
        return Scaffold(
          
body: Stack(
  fit: StackFit.expand,
  children: [
    // Same realistic home background on every screen
    Image.network(
      'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=1200',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) {
        return Container(
          color: Theme.of(context).scaffoldBackgroundColor,
        );
      },
    ),

    // Theme overlay
    Container(
      color: widget.isDark
          ? Colors.black.withValues(alpha: 0.78)
          : Colors.white.withValues(alpha: 0.78),
    ),

    SafeArea(
      child: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
    ),
  ],
),

          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() => selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: accent),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.meeting_room_outlined),
                label: 'Rooms',
              ),
              NavigationDestination(
                icon: Icon(Icons.mic_none),
                selectedIcon: Icon(Icons.mic, color: accent),
                label: 'Voice',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// HOME OVERVIEW
// ============================================================

class HomePage extends StatefulWidget {
  final DemoBackend backend;
  final String username;

  const HomePage({
    super.key,
    required this.backend,
    required this.username,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedRoom = 'All';

  @override
  Widget build(BuildContext context) {
    final backend = widget.backend;

    final filtered = backend.devices.where((d) {
      return selectedRoom == 'All' || d.room == selectedRoom;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
      children: [
        Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFFFE4DA),
              child: Icon(Icons.person, color: accent),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hi, ${widget.username}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Good evening',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Your Smart\nHome Overview',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.bold,
            height: 1.18,
          ),
        ),
        const SizedBox(height: 17),
        Wrap(
          spacing: 7,
          children: [
            for (final room in [
              'All',
              'Living Room',
              'Kitchen',
              'Bedroom',
              'Security',
            ])
              ChoiceChip(
                label: Text(
                  room,
                  style: const TextStyle(fontSize: 11),
                ),
                selected: selectedRoom == room,
                selectedColor: accent,
                labelStyle: TextStyle(
                  color: selectedRoom == room ? Colors.white : null,
                ),
                showCheckmark: false,
                onSelected: (_) => setState(() => selectedRoom = room),
              ),
          ],
        ),
        const SizedBox(height: 15),
        _featuredLight(backend),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'My Devices',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${backend.activeCount}/${backend.devices.length} Active',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 13),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            return DeviceTile(
              device: filtered[index],
              backend: backend,
            );
          },
        ),
        const SizedBox(height: 22),
        const Text(
          'Manage your device',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SceneButton(
                title: 'Morning',
                icon: Icons.wb_sunny_outlined,
                onTap: () => _scene('Good Morning'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SceneButton(
                title: 'Night Mode',
                icon: Icons.nightlight_round,
                onTap: () => _scene('Night Mode'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SceneButton(
                title: 'Relax',
                icon: Icons.spa_outlined,
                onTap: () => _scene('Relax'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SceneButton(
                title: 'Away',
                icon: Icons.exit_to_app,
                onTap: () => _scene('Away Mode'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const DemoBanner(),
      ],
    );
  }

  Widget _featuredLight(DemoBackend backend) {
    final light = backend.getDevice('light1');

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 10, 4),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Living Room Light',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Connected to Living Room',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: light.isOn,
                  activeThumbColor: Colors.white,
                  activeTrackColor: accent,
                  onChanged: (_) => backend.toggleDevice('light1'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 145,
            width: double.infinity,
            child: Image.network(
              'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=700',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) {
                return Icon(
                  Icons.light,
                  size: 110,
                  color: light.isOn ? accent : Colors.grey,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: SceneButton(
                    title: 'Morning',
                    icon: Icons.wb_sunny_outlined,
                    onTap: () => backend.runScene('Good Morning'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SceneButton(
                    title: 'Night Mode',
                    icon: Icons.nightlight_round,
                    onTap: () => backend.runScene('Night Mode'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SceneButton(
                    title: 'Relax',
                    icon: Icons.spa_outlined,
                    onTap: () => backend.runScene('Relax'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _scene(String scene) {
    widget.backend.runScene(scene);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$scene activated')),
    );
  }
}

// ============================================================
// DEVICE TILE
// ============================================================

class DeviceTile extends StatelessWidget {
  final SmartDevice device;
  final DemoBackend backend;

  const DeviceTile({
    super.key,
    required this.device,
    required this.backend,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DeviceDetailPage(
              backend: backend,
              deviceId: device.id,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: accent.withValues(alpha: 0.10),
                  child: Icon(device.icon, color: accent, size: 19),
                ),
                const Spacer(),
                Switch(
                  value: device.isOn,
                  activeThumbColor: Colors.white,
                  activeTrackColor: accent,
                  onChanged: (_) => backend.toggleDevice(device.id),
                ),
              ],
            ),
            const Spacer(),
            Text(
              device.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              device.room,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                const Icon(Icons.circle, color: Colors.green, size: 8),
                const SizedBox(width: 5),
                const Expanded(
                  child: Text(
                    'Demo connected',
                    style: TextStyle(color: Colors.green, fontSize: 10),
                  ),
                ),
                Text(
                  device.isOn ? 'ON' : 'OFF',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DEVICE DETAILS
// ============================================================

class DeviceDetailPage extends StatelessWidget {
  final DemoBackend backend;
  final String deviceId;

  const DeviceDetailPage({
    super.key,
    required this.backend,
    required this.deviceId,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: backend,
      builder: (context, child) {
        final device = backend.getDevice(deviceId);

        return Scaffold(
          appBar: AppBar(
            title: Text(device.name),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (device.id == 'ac1')
                _acControl(context, device)
              else if (device.id == 'fan1')
                _fanControl(context, device)
              else if (device.name.toLowerCase().contains('light'))
                _lightControl(context, device)
              else if (device.id == 'lock1')
                _lockControl(context, device)
              else
                _genericControl(context, device),
              const SizedBox(height: 20),
              const DemoBanner(),
            ],
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: child,
    );
  }

  Widget _acControl(BuildContext context, SmartDevice d) {
    return Column(
      children: [
        Row(
          children: [
            for (final mode in ['Cool', 'Dry', 'Fan'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Center(child: Text(mode)),
                    selected: d.mode == mode,
                    selectedColor: accent,
                    labelStyle: TextStyle(
                      color: d.mode == mode ? Colors.white : null,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => backend.setMode(d.id, mode),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 15),
        _card(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Air Conditioner',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Smart Climate Control • Demo',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 30),
              Center(
                child: Text(
                  '${d.temperature}°C',
                  style: const TextStyle(
                    fontSize: 43,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Center(
                child: Text(
                  'Temperature',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              Slider(
                value: d.temperature.toDouble(),
                min: 16,
                max: 32,
                divisions: 16,
                activeColor: accent,
                onChanged: (v) =>
                    backend.setTemperature(d.id, v.round()),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('16°C'),
                  Text('Adjust temperature'),
                  Text('32°C'),
                ],
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(d.isOn ? 'Turn Off' : 'Turn On'),
                value: d.isOn,
                activeTrackColor: accent,
                onChanged: (_) => backend.toggleDevice(d.id),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _card(
          context,
          Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Schedule',
                  style: TextStyle(fontSize: 20),
                ),
                value: backend.scheduleEnabled,
                activeTrackColor: accent,
                onChanged: (v) {
                  backend.scheduleEnabled = v;
                  backend.notifyListeners();
                },
              ),
              const Text(
                'Demo schedule: 11:00 PM – 07:00 AM',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fanControl(BuildContext context, SmartDevice d) {
    return _card(
      context,
      Column(
        children: [
          const Icon(Icons.air, color: accent, size: 80),
          const Text(
            'Fan Speed',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: d.speed.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            activeColor: accent,
            onChanged: (v) => backend.setSpeed(d.id, v.round()),
          ),
          Text('Speed Level: ${d.speed}/5'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Fan Power'),
            value: d.isOn,
            activeTrackColor: accent,
            onChanged: (_) => backend.toggleDevice(d.id),
          ),
        ],
      ),
    );
  }

  Widget _lightControl(BuildContext context, SmartDevice d) {
    return _card(
      context,
      Column(
        children: [
          Icon(
            Icons.lightbulb,
            color: d.isOn ? accent : Colors.grey,
            size: 100,
          ),
          const SizedBox(height: 20),
          const Text(
            'Brightness Control',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: d.brightness,
            min: 0,
            max: 100,
            activeColor: accent,
            onChanged: (v) => backend.setBrightness(d.id, v),
          ),
          Text('Brightness: ${d.brightness.round()}%'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Light Power'),
            value: d.isOn,
            activeTrackColor: accent,
            onChanged: (_) => backend.toggleDevice(d.id),
          ),
        ],
      ),
    );
  }

  Widget _lockControl(BuildContext context, SmartDevice d) {
    return _card(
      context,
      Column(
        children: [
          Icon(
            d.isOn ? Icons.lock : Icons.lock_open,
            size: 100,
            color: accent,
          ),
          const SizedBox(height: 15),
          Text(
            d.isOn ? 'Door Locked' : 'Door Unlocked',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: accent),
            onPressed: () => backend.toggleDevice(d.id),
            icon: Icon(d.isOn ? Icons.lock_open : Icons.lock),
            label: Text(d.isOn ? 'Unlock Door' : 'Lock Door'),
          ),
        ],
      ),
    );
  }

  Widget _genericControl(BuildContext context, SmartDevice d) {
    return _card(
      context,
      Column(
        children: [
          Icon(d.icon, size: 85, color: accent),
          const SizedBox(height: 15),
          Text(
            d.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SwitchListTile(
            title: const Text('Power'),
            value: d.isOn,
            activeTrackColor: accent,
            onChanged: (_) => backend.toggleDevice(d.id),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ROOMS WITH REALISTIC BACKGROUND IMAGES
// ============================================================

class RoomsPage extends StatelessWidget {
  final DemoBackend backend;

  const RoomsPage({super.key, required this.backend});

  @override
  Widget build(BuildContext context) {
    const rooms = [
      'Living Room',
      'Bedroom',
      'Kitchen',
      'Security',
    ];

    return AnimatedBuilder(
      animation: backend,
      builder: (context, child) {
        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Your Rooms',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            const Text(
              'Control every corner of your smart home.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            for (final room in rooms) _room(context, room),
            const DemoBanner(),
          ],
        );
      },
    );
  }

  Widget _room(BuildContext context, String room) {
    final items = backend.devices.where((d) => d.room == room).toList();

    final images = {
      'Living Room':
          'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=900',
      'Bedroom':
          'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?w=900',
      'Kitchen':
          'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=900',
      'Security':
          'https://images.unsplash.com/photo-1558002038-1055907df827?w=900',
    };

    final icons = {
      'Living Room': Icons.weekend,
      'Bedroom': Icons.bed,
      'Kitchen': Icons.kitchen,
      'Security': Icons.security,
    };

    final active = items.where((d) => d.isOn).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 165,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  images[room]!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) {
                    return Container(
                      color: accent.withValues(alpha: 0.15),
                      child: Icon(
                        icons[room],
                        size: 65,
                        color: accent,
                      ),
                    );
                  },
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.75),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  bottom: 17,
                  right: 18,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${items.length} Devices • $active Active',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: Colors.greenAccent,
                        size: 25,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                for (final device in items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: accent.withValues(alpha: 0.12),
                      child: Icon(device.icon, color: accent),
                    ),
                    title: Text(
                      device.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Row(
                      children: [
                        Icon(Icons.circle, color: Colors.green, size: 8),
                        SizedBox(width: 5),
                        Text(
                          'Connected • Demo',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    trailing: Switch(
                      value: device.isOn,
                      activeTrackColor: accent,
                      onChanged: (_) => backend.toggleDevice(device.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// VOICE COMMAND DEMO
// ============================================================

class VoicePage extends StatefulWidget {
  final DemoBackend backend;

  const VoicePage({super.key, required this.backend});

  @override
  State<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> {
  final command = TextEditingController();
  String result = 'Try a command below.';

  @override
  void dispose() {
    command.dispose();
    super.dispose();
  }

  void runCommand(String value) {
    if (value.trim().isEmpty) return;

    setState(() {
      result = widget.backend.executeCommand(value);
    });

    command.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            height: 125,
            width: 125,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mic, color: accent, size: 70),
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Voice Assistant',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Type a command to control your demo devices.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(height: 25),
        TextField(
          controller: command,
          onSubmitted: runCommand,
          decoration: InputDecoration(
            hintText: 'Example: Turn on lights',
            suffixIcon: IconButton(
              onPressed: () => runCommand(command.text),
              icon: const Icon(Icons.send, color: accent),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            result,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Quick Commands',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        for (final text in [
          'Turn on lights',
          'Turn off lights',
          'Turn on fan',
          'Turn on AC',
          'Lock door',
          'Turn all off',
          'Good Morning',
          'Night Mode',
        ])
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(
                Icons.play_circle_outline,
                color: accent,
              ),
              title: Text(text),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => runCommand(text),
            ),
          ),
        const SizedBox(height: 12),
        const DemoBanner(),
      ],
    );
  }
}

// ============================================================
// SECURITY + ENERGY INSIGHTS
// ============================================================

class InsightsPage extends StatelessWidget {
  final DemoBackend backend;

  const InsightsPage({super.key, required this.backend});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: backend,
      builder: (context, child) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Home Insights',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Security and energy overview.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 23),
            const Text(
              'Security System',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              child: SwitchListTile(
                secondary: const Icon(Icons.security, color: accent),
                title: const Text('Security Monitoring'),
                subtitle: const Text('Simulated security status'),
                value: backend.securityEnabled,
                activeTrackColor: accent,
                onChanged: (v) {
                  backend.securityEnabled = v;
                  backend.notifyListeners();
                },
              ),
            ),
            Card(
              elevation: 0,
              child: ListTile(
                leading: Icon(
                  backend.motionDetected
                      ? Icons.warning
                      : Icons.verified_user,
                  color: backend.motionDetected ? Colors.red : Colors.green,
                ),
                title: Text(
                  backend.motionDetected
                      ? 'Motion detected!'
                      : 'No motion detected',
                ),
                subtitle: const Text(
                  'Demo sensor — no physical sensor connected',
                ),
                trailing: TextButton(
                  onPressed: () {
                    backend.motionDetected = !backend.motionDetected;
                    backend.notifyListeners();
                  },
                  child: const Text('Simulate'),
                ),
              ),
            ),
            const SizedBox(height: 23),
            const Text(
              'Energy Monitoring',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _energyCard(
              Icons.bolt,
              'Energy Consumption',
              '2.4 kWh',
              'Sample demo data',
            ),
            _energyCard(
              Icons.currency_rupee,
              'Estimated Cost',
              '₹18.50',
              'Illustrative value only',
            ),
            const SizedBox(height: 15),
            const DemoBanner(),
          ],
        );
      },
    );
  }

  Widget _energyCard(
    IconData icon,
    String title,
    String value,
    String subtitle,
  ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.12),
          child: Icon(icon, color: accent),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Text(
          value,
          style: const TextStyle(
            color: accent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SETTINGS
// ============================================================

class SettingsPage extends StatelessWidget {
  final String username;
  final DemoBackend backend;
  final bool isDark;
  final VoidCallback onTheme;
  final VoidCallback onLogout;

  const SettingsPage({
    super.key,
    required this.username,
    required this.backend,
    required this.isDark,
    required this.onTheme,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profile & Settings',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),
        const Center(
          child: CircleAvatar(
            radius: 45,
            backgroundColor: Color(0xFFFFE4DA),
            child: Icon(Icons.person, size: 50, color: accent),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            username,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 25),
        Card(
          elevation: 0,
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Theme'),
            value: isDark,
            activeTrackColor: accent,
            onChanged: (_) => onTheme(),
          ),
        ),
        Card(
          elevation: 0,
          child: const ListTile(
            leading: Icon(Icons.wifi, color: accent),
            title: Text('Demo Backend'),
            subtitle: Text('Local in-app state connected'),
            trailing: Icon(Icons.check_circle, color: Colors.green),
          ),
        ),
        Card(
          elevation: 0,
          child: const ListTile(
            leading: Icon(Icons.info_outline, color: accent),
            title: Text('About Smart Home'),
            subtitle: Text('Smart Home Automation • Version 1.0.0'),
          ),
        ),
        const SizedBox(height: 25),
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, color: accent),
            label: const Text('Logout'),
          ),
        ),
        const SizedBox(height: 20),
        const DemoBanner(),
      ],
    );
  }
}

// ============================================================
// COMMON SCENE BUTTON
// ============================================================

class SceneButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const SceneButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 3),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          children: [
            Icon(icon, color: accent, size: 23),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DEMO CONNECTION BANNER
// ============================================================

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_done_outlined, color: accent),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'DEMO CONNECTED • Local simulated backend. No ESP32 or cloud server is connected.',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
