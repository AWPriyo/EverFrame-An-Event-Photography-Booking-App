import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'assistant.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const EverFrame());

  try {
    final doc = await FirebaseFirestore.instance
        .collection('ai_knowledge')
        .doc('booking')
        .get(const GetOptions(source: Source.server));

    debugPrint('Firestore connection: ${doc.exists}');
  } catch (e) {
    debugPrint('Firestore error: $e');
  }
}

class EverFrame extends StatefulWidget {
  const EverFrame({super.key});
  @override
  State<EverFrame> createState() => _EverFrameState();
}

class _EverFrameState extends State<EverFrame> {
  bool dark = false,
      admin = false,
      phone = false,
      notifications = true;
  String page = 'Splash',
      selected = 'Essential',
      event = 'Wedding',
      bookingStatus = 'Pending';
  bool paid = false;
  final login = TextEditingController(),
      password = TextEditingController(),
      adminId = TextEditingController(),
      adminPassword = TextEditingController();
  final name = TextEditingController(),
      email = TextEditingController(),
      mobile = TextEditingController();
  final registrationPassword = TextEditingController(),
      confirmPassword = TextEditingController();
  final venue = TextEditingController(),
      notes = TextEditingController(),
      date = TextEditingController();
  final otp = List.generate(6, (_) => TextEditingController());
  final packages = <String, int>{
    'Essential': 8000,
    'Premium': 15000,
    'Signature': 25000
  };
  final categories = [
    'Wedding',
    'Nikah',
    'Walima',
    'Birthday',
    'Engagement',
    'Anniversary',
    'Corporate',
    'Other Events'
  ];
  final offers = <String, int>{
    'Wedding Special': 7000,
    'Premium Moments': 13000
  };
  final history = <String>[];
  final stack = <String>[];
  int get price => packages[selected] ?? offers[selected] ?? 8000;
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  final auth = FirebaseAuth.instance;
  bool authBusy = false;
  String phonePurpose = 'login', targetPhone = '', verificationOrigin = 'Login';
  String? verificationId;
  ConfirmationResult? webConfirmation;
  int? resendToken;

  bool get signedIn => auth.currentUser != null && ![
    'Splash', 'Get Started', 'Login', 'Create Account', 'Email Verification',
    'Phone OTP', 'Forgot Password', 'Reset Password', 'Admin Login',
    'Account Created', 'Password Reset Successful', 'Link Email',
  ].contains(page);

  void go(String next) => setState(() {
    stack.add(page);
    page = next;
  });
  void back() {
    if (authBusy) return;
    setState(() {
      if (stack.isNotEmpty) page = stack.removeLast();
    });
  }

  void authPage(String next) {
    if (!mounted) return;
    setState(() {
      stack.clear();
      page = next;
    });
  }

  void notifyAuth(String message) {
    if (mounted) messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(message)));
  }

  String authError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Invalid email, password or verification code.';
        case 'email-already-in-use':
          return 'This email is already registered. Please sign in.';
        case 'credential-already-in-use':
          return 'This contact is already linked to another account.';
        case 'invalid-verification-code':
          return 'Incorrect verification code. Please try again.';
        case 'session-expired':
          return 'The code has expired. Request a new code.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled in Firebase.';
        case 'quota-exceeded':
        case 'too-many-requests':
          return 'Verification limit reached. Please try again later.';
        case 'requires-recent-login':
          return 'Please sign in again before making this change.';
        case 'weak-password':
          return 'Choose a stronger password (at least 6 characters).';
        case 'network-request-failed':
          return 'Network error. Check your connection and try again.';
        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }
    return error is FormatException ? error.message.toString()
        : 'Something went wrong. Please try again.';
  }

  Future<void> authAction(Future<void> Function() action) async {
    if (!mounted || authBusy) return;
    setState(() => authBusy = true);
    try {
      await action();
    } catch (e) {
      notifyAuth(authError(e));
    } finally {
      if (mounted) setState(() => authBusy = false);
    }
  }

  String emailAddress(String input) {
    final value = input.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)) {
      throw const FormatException('Enter a valid email address.');
    }
    return value;
  }

  String phoneNumber(String input) {
    var value = input.trim().replaceAll(RegExp(r'[\s()-]'), '');
    if (RegExp(r'^01\d{9}$').hasMatch(value)) value = '+88$value';
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(value)) {
      throw const FormatException('Enter a valid number, e.g. +8801XXXXXXXXX.');
    }
    return value;
  }

  String strongPassword(String first, String second) {
    if (first.length < 6) {
      throw const FormatException('Use at least 6 password characters.');
    }
    if (first != second) {
      throw const FormatException('Passwords do not match.');
    }
    return first;
  }

  Future<bool> isAdministrator(User user) async {
    final claims = (await user.getIdTokenResult(true)).claims;
    return claims?['admin'] == true;
  }

  void clearSessionData() {
    admin = false;
    phone = false;
    history.clear();
    bookingStatus = 'Pending';
    paid = false;
    selected = 'Essential';
    event = 'Wedding';
    for (final controller in [
      login, password, adminId, adminPassword, name, email, mobile,
      registrationPassword, confirmPassword, venue, notes, date, ...otp
    ]) {
      controller.clear();
    }
    verificationId = null;
    webConfirmation = null;
    resendToken = null;
  }

  Future<void> logout() => authAction(() async {
    await auth.signOut();
    if (!mounted) return;
    clearSessionData();
    authPage('Login');
  });

  void fillAccount(User user) {
    name.text = user.displayName ?? '';
    email.text = user.email ?? '';
    mobile.text = user.phoneNumber ?? '';
  }

  Future<void> enterCustomer(User user) async {
    if (await isAdministrator(user)) {
      await auth.signOut();
      authPage('Admin Login');
      notifyAuth('Please use the separate administrator login.');
      return;
    }
    if (!mounted) return;
    fillAccount(user);
    admin = false;
    password.clear();
    registrationPassword.clear();
    confirmPassword.clear();
    authPage('Home');
  }

  Future<void> loginEmail() => authAction(() async {
    final address = emailAddress(login.text);
    if (password.text.isEmpty) {
      throw const FormatException('Enter your password.');
    }
    final result = await auth.signInWithEmailAndPassword(
        email: address, password: password.text);
    final user = result.user!;
    if (await isAdministrator(user)) {
      await auth.signOut();
      authPage('Admin Login');
      notifyAuth('Please use the separate administrator login.');
      return;
    }
    if (!user.emailVerified) {
      authPage('Email Verification');
      return;
    }
    await enterCustomer(user);
  });

  Future<void> registerEmail() => authAction(() async {
    final fullName = name.text.trim();
    if (fullName.isEmpty) throw const FormatException('Enter your full name.');
    final address = emailAddress(email.text);
    if (mobile.text.trim().isNotEmpty) phoneNumber(mobile.text);
    final pass = strongPassword(registrationPassword.text, confirmPassword.text);
    if (auth.currentUser != null) await auth.signOut();
    final result = await auth.createUserWithEmailAndPassword(
        email: address, password: pass);
    await result.user!.updateDisplayName(fullName);
    authPage('Email Verification');
    await result.user!.sendEmailVerification();
    notifyAuth('Verification link sent. Check your email inbox and spam.');
  });

  Future<void> checkEmailVerification() => authAction(() async {
    final current = auth.currentUser;
    if (current == null) {
      authPage('Login');
      return;
    }
    await current.reload();
    final refreshed = auth.currentUser!;
    if (!refreshed.emailVerified) {
      notifyAuth('Email is not verified yet. Open the link in your inbox.');
      return;
    }
    await enterCustomer(refreshed);
  });

  Future<void> resendEmailVerification() => authAction(() async {
    final current = auth.currentUser;
    if (current == null) {
      authPage('Login');
      return;
    }
    await current.sendEmailVerification();
    notifyAuth('Verification email sent.');
  });

  Future<void> resetByEmail() => authAction(() async {
    final address = emailAddress(login.text);
    await auth.sendPasswordResetEmail(email: address);
    notifyAuth('If an account exists, check your inbox for the reset link.');
    if (auth.currentUser == null) authPage('Login');
  });

  void requestPhone(String input, String purpose, String origin) {
    authAction(() async {
      final number = phoneNumber(input);
      if (purpose == 'register' && name.text.trim().isEmpty) {
        throw const FormatException('Enter your full name.');
      }
      if (purpose == 'link' && auth.currentUser == null) {
        throw const FormatException('Sign in before linking your phone.');
      }
      phonePurpose = purpose;
      verificationOrigin = origin;
      targetPhone = number;
      resendToken = null;
      await sendPhoneCode();
    });
  }

  Future<void> sendPhoneCode() async {
    verificationId = null;
    webConfirmation = null;
    for (final input in otp) { input.clear(); }
    if (kIsWeb) {
      webConfirmation = phonePurpose == 'link'
          ? await auth.currentUser!.linkWithPhoneNumber(targetPhone)
          : await auth.signInWithPhoneNumber(targetPhone);
      authPage('Phone OTP');
      return;
    }
    final done = Completer<void>();
    var completing = false;
    await Future.wait<void>([done.future, auth.verifyPhoneNumber(
      phoneNumber: targetPhone,
      forceResendingToken: resendToken,
      verificationCompleted: (credential) async {
        if (done.isCompleted || completing) return;
        completing = true;
        // Let a later user-triggered confirmation handle the code when
        // codeSent already won the race.
        try {
          final result = await applyPhoneCredential(credential);
          await finishPhone(result);
          if (!done.isCompleted) done.complete();
        } catch (e, st) {
          if (!done.isCompleted) done.completeError(e, st);
        }
      },
      verificationFailed: (error) {
        if (!done.isCompleted && !completing) done.completeError(error);
      },
      codeSent: (id, token) {
        if (done.isCompleted || completing) return;
        verificationId = id;
        resendToken = token;
        authPage('Phone OTP');
        done.complete();
      },
      codeAutoRetrievalTimeout: (id) {
        if (!done.isCompleted && !completing) {
          verificationId = id;
          authPage('Phone OTP');
          done.complete();
        }
      },
    )]);
  }

  Future<UserCredential> applyPhoneCredential(PhoneAuthCredential credential) {
    if (phonePurpose == 'link') {
      final user = auth.currentUser;
      if (user == null) throw const FormatException('Sign in again first.');
      return user.linkWithCredential(credential);
    }
    return auth.signInWithCredential(credential);
  }

  Future<void> finishPhone(UserCredential result) async {
    final user = result.user!;
    if (await isAdministrator(user)) {
      await auth.signOut();
      authPage('Admin Login');
      notifyAuth('Administrator login requires email and password.');
      return;
    }
    if (phonePurpose == 'register' && result.additionalUserInfo?.isNewUser == true) {
      await user.updateDisplayName(name.text.trim());
    }
    if (phonePurpose == 'reset') {
      if (result.additionalUserInfo?.isNewUser == true ||
          !user.providerData.any((p) => p.providerId == 'password')) {
        await enterCustomer(user);
        notifyAuth('Phone-only accounts sign in using SMS, without a password.');
        return;
      }
      password.clear();
      confirmPassword.clear();
      authPage('Reset Password');
      return;
    }
    await enterCustomer(user);
    if (phonePurpose == 'link') {
      authPage('Profile');
      notifyAuth('Phone number linked to your account.');
    }
  }

  Future<void> confirmPhone() => authAction(() async {
    final code = otp.map((controller) => controller.text).join();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw const FormatException('Enter all 6 digits of your SMS code.');
    }
    final UserCredential result;
    if (kIsWeb && webConfirmation != null) {
      result = await webConfirmation!.confirm(code);
    } else if (!kIsWeb && verificationId != null) {
      result = await applyPhoneCredential(PhoneAuthProvider.credential(
        verificationId: verificationId!, smsCode: code,
      ));
    } else {
      throw const FormatException('Please request a new verification code.');
    }
    await finishPhone(result);
    webConfirmation = null;
    verificationId = null;
  });

  Future<void> resetByPhone() => authAction(() async {
    final current = auth.currentUser;
    if (current == null || phonePurpose != 'reset') {
      throw const FormatException('Verify your phone first.');
    }
    final pass = strongPassword(password.text, confirmPassword.text);
    await current.updatePassword(pass);
    await auth.signOut();
    clearSessionData();
    authPage('Password Reset Successful');
  });

  Future<void> loginAdmin() => authAction(() async {
    final address = emailAddress(adminId.text);
    if (adminPassword.text.isEmpty) {
      throw const FormatException('Enter your administrator password.');
    }
    final result = await auth.signInWithEmailAndPassword(
        email: address, password: adminPassword.text);
    if (!await isAdministrator(result.user!)) {
      await auth.signOut();
      notifyAuth('This account is not an authorized administrator.');
      return;
    }
    if (!mounted) return;
    fillAccount(result.user!);
    adminPassword.clear();
    admin = true;
    authPage('Admin Dashboard');
  });

  Future<void> saveProfile() => authAction(() async {
    final current = auth.currentUser;
    if (current == null) throw const FormatException('Please sign in.');
    if (name.text.trim().isEmpty) throw const FormatException('Enter your name.');
    await current.updateDisplayName(name.text.trim());
    notifyAuth('Profile name saved.');
  });

  Future<void> linkEmail() => authAction(() async {
    final current = auth.currentUser;
    if (current == null) throw const FormatException('Please sign in.');
    final address = emailAddress(email.text);
    final pass = strongPassword(registrationPassword.text, confirmPassword.text);
    final result = await current.linkWithCredential(
        EmailAuthProvider.credential(email: address, password: pass));
    authPage('Email Verification');
    await result.user!.sendEmailVerification();
    notifyAuth('Email linked. Check your inbox to verify it.');
  });

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted || page != 'Splash') return;
      // Start with an explicit login, rather than inheriting a demo session.
      try {
        await auth.signOut();
        if (mounted) authPage('Get Started');
      } catch (e) {
        if (mounted) authPage('Login');
        notifyAuth(authError(e));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        scaffoldMessengerKey: messengerKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: const ColorScheme.light(
                primary: Colors.black,
                secondary: Colors.black,
                surface: Colors.white)),
        darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: const ColorScheme.dark(
                primary: Colors.white,
                secondary: Colors.white,
                surface: Color(0xff151515))),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: Builder(
            builder: (ctx) => Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: screen(ctx)))));
  }

  Widget brand() => Row(children: [
    Image.asset('assets/logo.png',
        width: 46,
        height: 46,
        color: dark ? Colors.white : Colors.black,
        colorBlendMode: BlendMode.srcIn),
    const SizedBox(width: 10),
    const Text('EverFrame',
        style: TextStyle(
            fontFamily: 'serif',
            fontStyle: FontStyle.italic,
            fontSize: 30,
            fontWeight: FontWeight.bold))
  ]);
  Widget title(String text, [String? sub]) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        if (sub != null) ...[
          const SizedBox(height: 8),
          Text(sub, style: const TextStyle(fontSize: 15))
        ],
        const SizedBox(height: 24)
      ]);
  Widget btn(String text, VoidCallback action) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: dark ? Colors.white : Colors.black,
                  foregroundColor: dark ? Colors.black : Colors.white),
              onPressed: authBusy ? null : action,
              child: Text(text,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)))));
  Widget link(String text, VoidCallback action) =>
      TextButton(onPressed: authBusy ? null : action, child: Text(text));
  Widget field(String label,
      {TextEditingController? controller,
        bool secret = false,
        TextInputType? keyboard}) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextField(
              controller: controller,
              enabled: !authBusy,
              obscureText: secret,
              keyboardType: keyboard,
              decoration: InputDecoration(
                  labelText: label,
                  prefixIcon: Icon(label.toLowerCase().contains('password')
                      ? Icons.lock_outline
                      : label.toLowerCase().contains('email')
                      ? Icons.mail_outline
                      : label.toLowerCase().contains('phone')
                      ? Icons.phone_outlined
                      : label.toLowerCase().contains('name')
                      ? Icons.person_outline
                      : Icons.edit_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)))));
  Widget choice() => SegmentedButton<bool>(
    showSelectedIcon: false,
    segments: const [
      ButtonSegment<bool>(value: false, label: Text('Email')),
      ButtonSegment<bool>(value: true, label: Text('Phone Number')),
    ],
    selected: {phone},
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        final selected = states.contains(WidgetState.selected);
        if (selected) return dark ? Colors.white : Colors.black;
        return dark ? const Color(0xff151515) : Colors.white;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        final selected = states.contains(WidgetState.selected);
        if (selected) return dark ? Colors.black : Colors.white;
        return dark ? Colors.white : Colors.black;
      }),
    ),
    onSelectionChanged: authBusy ? null : (value) => setState(() {
      phone = value.first;
      login.clear();
    }),
  );
  Widget tile(String label, String sub, VoidCallback action) => Card(
      child: ListTile(
          title:
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_right),
          onTap: action));
  String? photoPath(String category) {
    const files = {
      'Wedding': 'wedding',
      'Nikah': 'nikah',
      'Walima': 'walima',
      'Engagement': 'engagement',
      'Anniversary': 'anniversary',
      'Birthday': 'birthday',
      'Corporate': 'corporate',
      'Other Events': 'other_events',
      'Signature': 'signature'
    };
    final file = files[category];
    return file == null ? null : 'assets/images/$file.jpg';
  }

  Widget photo({String? category, double height = 150}) {
    final path = photoPath(category ?? event);
    return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: path == null
              ? ColoredBox(
              color: dark ? Colors.white12 : Colors.black12,
              child:
              const Center(child: Icon(Icons.photo_outlined, size: 36)))
              : Image.asset(path,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Center(child: Icon(Icons.broken_image_outlined))),
        ));
  }

  void showPhoto(BuildContext context, String category) {
    final path = photoPath(category);
    if (path == null) return;
    showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
                title: Text(category),
                trailing: IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close))),
            Flexible(
                child: InteractiveViewer(
                    child: Image.asset(path, fit: BoxFit.contain))),
            const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Sample event photography')),
          ]),
        ));
  }

  Widget heroBanner() => ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(children: [
        Image.asset('assets/images/signature.jpg',
            width: double.infinity, height: 195, fit: BoxFit.cover),
        Positioned.fill(
            child: DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.black87, Colors.black26])))),
        Positioned(
            left: 18,
            right: 18,
            top: 18,
            child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Every moment.\nBeautifully framed.',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Explore photography packages',
                  style: TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black),
                  onPressed: () => go('Event Categories'),
                  child: const Text('Explore now →'))
            ]))
      ]));

  void toast(BuildContext c, String s) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));
  void showChat(BuildContext c) => showModalBottomSheet(
      context: c,
      isScrollControlled: true,
      builder: (_) => const PhotographyAssistant());
  Widget screen(BuildContext c) {
    final tabs = admin
        ? [
      'Admin Dashboard',
      'Manage Packages',
      'AI Agent',
      'Manage Bookings',
      'Manage Categories'
    ]
        : ['Home', 'Portfolio', 'AI Agent', 'My Bookings', 'Profile'];
    final labels = admin
        ? ['Admin', 'Packages', 'AI Agent', 'Requests', 'Categories']
        : ['Home', 'Portfolio', 'AI Agent', 'Bookings', 'Profile'];
    final icons = admin
        ? [
      Icons.dashboard_outlined,
      Icons.inventory_2_outlined,
      Icons.auto_awesome,
      Icons.assignment_outlined,
      Icons.category_outlined
    ]
        : [
      Icons.home_outlined,
      Icons.photo_library_outlined,
      Icons.auto_awesome,
      Icons.assignment_outlined,
      Icons.person_outline
    ];
    return Scaffold(
        body: SafeArea(
            child: page == 'Splash'
                ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset('assets/logo.png',
                      width: 140,
                      height: 140,
                      color: dark ? Colors.white : Colors.black),
                  const Text('EverFrame',
                      style: TextStyle(
                          fontFamily: 'serif',
                          fontStyle: FontStyle.italic,
                          fontSize: 48)),
                  const SizedBox(height: 55),
                  const SizedBox(width: 160, child: LinearProgressIndicator())
                ]))
                : ListView(padding: const EdgeInsets.all(24), children: [
              brand(),
              const SizedBox(height: 22),
              if (stack.isNotEmpty &&
                  page != 'Home' &&
                  page != 'Login' &&
                  page != 'Admin Dashboard')
                Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                        onPressed: back,
                        icon: const Icon(Icons.arrow_back))),
              if (authBusy) const LinearProgressIndicator(),
              ...content(c)
            ])),
        bottomNavigationBar: signedIn
            ? SafeArea(
            child: Container(
                decoration: BoxDecoration(
                    border: Border(
                        top: BorderSide(
                            color:
                            dark ? Colors.white24 : Colors.black12))),
                height: 70,
                child: Row(
                    children: List.generate(
                        5,
                            (i) => Expanded(
                            child: InkWell(
                                onTap: authBusy ? null : () =>
                                i == 2 ? showChat(c) : go(tabs[i]),
                                child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [
                                      Icon(icons[i]),
                                      const SizedBox(height: 5),
                                      Text(labels[i],
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight:
                                              i == 2 || page == tabs[i]
                                                  ? FontWeight.bold
                                                  : FontWeight.normal))
                                    ])))))))
            : null);
  }

  Widget categoryGrid(int count) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
    childAspectRatio: 1.25,
    children: categories
        .take(count)
        .map((category) => Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          event = category;
          go('Packages');
        },
        child: Column(children: [
          Expanded(
              child: photo(
                  category: category, height: double.infinity)),
          Padding(
              padding: const EdgeInsets.all(8),
              child: Text(category,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 12))),
        ]),
      ),
    ))
        .toList(),
  );
  List<Widget> content(BuildContext c) {
    switch (page) {
      case 'Get Started':
        return [
          const SizedBox(height: 50),
          photo(category: 'Wedding', height: 250),
          const SizedBox(height: 40),
          title('Capture, Organize & Relive',
              'Professional photography services for every occasion.'),
          btn('Get Started →', () => go('Login'))
        ];
      case 'Login':
        return [
          title('Welcome Back', 'Log in to your EverFrame account'),
          choice(),
          const SizedBox(height: 18),
          field(phone ? 'Phone Number' : 'Email',
              controller: login,
              keyboard: phone ? TextInputType.phone : TextInputType.emailAddress),
          if (!phone) field('Password', controller: password, secret: true),
          if (phone) const Text('A verification code will be sent by SMS. Standard SMS rates may apply.'),
          link('Forgot Password?', () {
            login.clear();
            go('Forgot Password');
          }),
          btn(phone ? 'Send SMS Code' : 'Login', () {
            if (phone) {
              requestPhone(login.text, 'login', 'Login');
            } else {
              loginEmail();
            }
          }),
          link('Create Account', () => go('Create Account')),
          link('Admin Login', () => go('Admin Login')),
        ];
      case 'Create Account':
        return [
          title('Create Account'),
          field('Full Name', controller: name),
          choice(),
          const SizedBox(height: 14),
          field('Phone Number', controller: mobile, keyboard: TextInputType.phone),
          field('Email', controller: email, keyboard: TextInputType.emailAddress),
          if (!phone) ...[
            field('Password', controller: registrationPassword, secret: true),
            field('Confirm Password', controller: confirmPassword, secret: true),
          ],
          Text(phone
              ? 'Verify your phone by SMS. You can link email and a password later from Profile.'
              : 'Verify your email using a link. You can link your phone later from Profile.'),
          btn(phone ? 'Send SMS Code' : 'Create Account', () {
            if (phone) {
              requestPhone(mobile.text, 'register', 'Create Account');
            } else {
              registerEmail();
            }
          }),
          link('Back to Login', () => authPage('Login')),
        ];
      case 'Email Verification':
        return [
          const Icon(Icons.mark_email_unread_outlined, size: 82),
          title('Verify your email', 'Open the verification link sent to your inbox.'),
          Text(auth.currentUser?.email ?? ''),
          btn('I have verified my email', checkEmailVerification),
          link('Send verification email', resendEmailVerification),
          link('Back to Login', logout),
        ];
      case 'Forgot Password':
        return [
          title('Forgot Password?', 'Use your email or linked phone number.'),
          choice(),
          const SizedBox(height: 18),
          field(phone ? 'Phone Number' : 'Email',
              controller: login,
              keyboard: phone ? TextInputType.phone : TextInputType.emailAddress),
          btn(phone ? 'Send SMS Code' : 'Send Reset Link', () {
            if (phone) {
              requestPhone(login.text, 'reset', 'Forgot Password');
            } else {
              resetByEmail();
            }
          }),
          link('Back to Login', logout),
        ];
      case 'Phone OTP':
        return [
          title('Enter OTP', 'Enter the 6-digit SMS code sent to $targetPhone.'),
          Row(
            children: otp.map((o) => Expanded(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: TextField(
                  controller: o,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty && o != otp.last) {
                      FocusScope.of(c).nextFocus();
                    }
                  },
                  decoration: const InputDecoration(
                    counterText: '', border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            )).toList(),
          ),
          btn('Verify OTP', confirmPhone),
          link('Resend SMS Code', () => authAction(sendPhoneCode)),
          link('Cancel', () {
            verificationId = null;
            webConfirmation = null;
            authPage(verificationOrigin);
          }),
        ];
      case 'Reset Password':
        return [
          title('Reset Password'),
          field('New Password', controller: password, secret: true),
          field('Confirm Password', controller: confirmPassword, secret: true),
          btn('Reset Password', resetByPhone),
          link('Cancel', logout),
        ];
      case 'Account Created':
      case 'Password Reset Successful':
        return [
          const SizedBox(height: 50),
          const Icon(Icons.check_circle_outline, size: 130),
          const SizedBox(height: 25),
          title(page == 'Account Created' ? 'Account Created!' : 'Password Reset Successful',
              'Return to login to continue.'),
          btn('Back to Login', logout),
        ];
      case 'Admin Login':
        return [
          const Icon(Icons.admin_panel_settings_outlined, size: 72),
          title('Admin Login', 'Authorized administrators only'),
          field('Admin Email', controller: adminId, keyboard: TextInputType.emailAddress),
          field('Password', controller: adminPassword, secret: true),
          btn('Admin Login', loginAdmin),
          link('Back to Customer Login', logout),
        ];
      case 'Link Email':
        return [
          title('Link Email', 'Add email and password to your phone account.'),
          field('Email', controller: email, keyboard: TextInputType.emailAddress),
          field('Password', controller: registrationPassword, secret: true),
          field('Confirm Password', controller: confirmPassword, secret: true),
          btn('Link Email', linkEmail),
          link('Cancel', () => authPage('Profile')),
        ];
      case 'Home':
        return [
          title('Hello, welcome!', 'Find the perfect photography service.'),
          heroBanner(),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(
                child: Text('Event Categories',
                    style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            link('View all', () => go('Event Categories'))
          ]),
          categoryGrid(categories.length),
          const SizedBox(height: 14),
          tile('Featured Packages', 'View photography packages',
                  () => go('Packages')),
          tile('Special Offers', 'Explore available deals', () => go('Offers')),
          tile('Notifications', 'Booking updates', () => go('Notifications'))
        ];
      case 'Event Categories':
        return [
          title('Event Categories', 'Choose your special occasion.'),
          categoryGrid(categories.length)
        ];
      case 'Portfolio':
        return [
          title('Our Portfolio', 'Explore our photography styles'),
          GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.9,
              children: categories
                  .map((s) => Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(children: [
                    Expanded(
                        child: InkWell(
                            onTap: () => showPhoto(c, s),
                            child: photo(
                                category: s, height: double.infinity))),
                    Padding(
                        padding: const EdgeInsets.all(10), child: Text(s))
                  ])))
                  .toList()),
          btn('Explore Packages', () => go('Packages'))
        ];
      case 'Packages':
        return [
          title('Photography Packages', event),
          ...packages.entries.map((e) => Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        photo(
                            category: event == 'Wedding'
                                ? (e.key == 'Essential'
                                ? 'Wedding'
                                : e.key == 'Premium'
                                ? 'Walima'
                                : 'Nikah')
                                : event,
                            height: 125),
                        const SizedBox(height: 10),
                        Text(e.key,
                            style: const TextStyle(
                                fontSize: 21, fontWeight: FontWeight.bold)),
                        Text('৳ ${e.value}',
                            style: const TextStyle(
                                fontSize: 25, fontWeight: FontWeight.bold)),
                        Text(e.key == 'Essential'
                            ? '4 hours • 1 photographer'
                            : e.key == 'Premium'
                            ? '6 hours • 2 photographers'
                            : '10 hours • 3 photographers'),
                        btn('View Package', () {
                          selected = e.key;
                          go('Package Details');
                        })
                      ])))),
          btn('Compare Packages', () => go('Package Comparison')),
          link('Special Offers', () => go('Offers'))
        ];
      case 'Package Details':
      case 'Offer Details':
        return [
          title(selected, '৳ $price'),
          photo(
              category: page == 'Offer Details'
                  ? (selected == 'Wedding Special' ? 'Wedding' : 'Signature')
                  : (event == 'Wedding'
                  ? (selected == 'Premium'
                  ? 'Walima'
                  : selected == 'Signature'
                  ? 'Nikah'
                  : 'Wedding')
                  : event),
              height: 190),
          const SizedBox(height: 16),
          const Text(
              'Professional photography • Edited photographs • Event coverage'),
          btn('Book Now (COD)', () => go('Event Booking'))
        ];
      case 'Package Comparison':
        return [
          title('Compare Packages'),
          ...packages.entries
              .map((e) => tile(e.key, '৳ ${e.value} • Sample pricing', () {
            selected = e.key;
            go('Package Details');
          }))
        ];
      case 'Offers':
        return [
          title('Special Offers'),
          ...offers.entries.map((e) => Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                photo(
                    category:
                    e.key == 'Wedding Special' ? 'Wedding' : 'Signature'),
                ListTile(
                    title: Text(e.key),
                    subtitle: Text('৳ ${e.value}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      selected = e.key;
                      go('Offer Details');
                    })
              ])))
        ];
      case 'Event Booking':
        return [
          title('Book Your Event'),
          DropdownButtonFormField<String>(
              initialValue: event,
              items: categories
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (s) => setState(() => event = s!),
              decoration: const InputDecoration(labelText: 'Event category')),
          const SizedBox(height: 12),
          field('Event date', controller: date),
          field('Event location', controller: venue),
          field('Contact information'),
          field('Additional requirements', controller: notes),
          btn('Review Booking', () => go('COD Booking Review'))
        ];
      case 'COD Booking Review':
        return [
          title('Review Your Booking'),
          Text('$event • $selected'),
          Text('Date: ${date.text}'),
          Text('Venue: ${venue.text}'),
          Text('Total: ৳ $price'),
          const ListTile(
              leading: Icon(Icons.payments_outlined),
              title: Text('Cash on Delivery (COD)'),
              subtitle: Text('Pay when service is delivered.')),
          const Text('Subject to administrator confirmation.'),
          btn('Confirm Booking Request', () {
            history.add('$event • $selected');
            bookingStatus = 'Pending';
            paid = false;
            go('Booking Submitted');
          })
        ];
      case 'Booking Submitted':
        return [
          const Icon(Icons.check_circle_outline, size: 120),
          title('Booking Submitted!',
              'Your request is pending administrator review.'),
          btn('My Bookings', () => go('My Bookings'))
        ];
      case 'My Bookings':
      case 'Customer Dashboard':
        return [
          title(page),
          if (history.isEmpty) const Text('No bookings yet.'),
          ...history
              .map((s) => tile(s, bookingStatus, () => go('Booking Details'))),
          link('Customer Dashboard', () => go('Customer Dashboard'))
        ];
      case 'Booking Details':
        return [
          title('Booking Details'),
          Text('$event • $selected'),
          Text('Booking: $bookingStatus'),
          Text('Payment: ${paid ? 'Paid' : 'Unpaid'}'),
          const Text('Cash on Delivery')
        ];
      case 'Profile':
        final current = auth.currentUser;
        return [
          title('My Profile'),
          const Icon(Icons.account_circle_outlined, size: 90),
          field('Full Name', controller: name),
          ListTile(title: Text(current?.email ?? 'No email linked'),
              subtitle: Text(current?.emailVerified == true ? 'Verified email' : 'Email')),
          if (current?.email == null)
            link('Link Email & Password', () {
              email.clear();
              registrationPassword.clear();
              confirmPassword.clear();
              go('Link Email');
            }),
          if (current?.phoneNumber == null) ...[
            field('Phone Number', controller: mobile, keyboard: TextInputType.phone),
            btn('Verify & Link Phone', () => requestPhone(mobile.text, 'link', 'Profile')),
          ] else
            ListTile(title: Text(current!.phoneNumber!), subtitle: const Text('Verified phone')),
          btn('Save Changes', saveProfile),
          tile('Settings', 'Account and display', () => go('Settings')),
          link('Logout', logout)
        ];
      case 'Settings':
        return [
          title('Settings'),
          tile(
              'Account information',
              admin ? 'Administrator account' : 'Edit your profile',
                  () => admin
                  ? toast(c, 'Default administrator account')
                  : go('Profile')),
          tile('Change password', 'Password recovery',
                  () => go('Forgot Password')),
          SwitchListTile(
              title: const Text('Notifications'),
              value: notifications,
              onChanged: (v) => setState(() => notifications = v)),
          SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: Text(dark ? 'Dark Mode' : 'Light Mode'),
              value: dark,
              onChanged: (v) => setState(() => dark = v)),
          tile('Help & Support', 'Contact assistant', () => showChat(c)),
          tile('About EverFrame', 'Photography booking prototype',
                  () => toast(c, 'EverFrame • CSE489')),
          btn('Log out', logout)
        ];
      case 'Notifications':
        return [
          title('Notifications'),
          const Text('Booking status updates will appear here.')
        ];
      case 'Admin Dashboard':
        return [
          title('Admin Dashboard', 'Manage photography operations'),
          ...[
            'Manage Packages',
            'Custom Package Builder',
            'Manage Bookings',
            'Manage Categories',
            'Manage Offers',
            'Settings'
          ].map((s) => tile(s, 'Admin management', () => go(s))),
          link('Log out', logout)
        ];
      case 'Manage Packages':
      case 'Manage Offers':
        final data = page == 'Manage Offers' ? offers : packages;
        final offer = page == 'Manage Offers';
        return [
          title(page),
          ...data.entries.map((e) => tile(e.key, '৳ ${e.value}', () {
            selected = e.key;
            go(offer ? 'Add / Edit Offer' : 'Add / Edit Package');
          })),
          btn(offer ? 'Add Offer' : 'Add Package',
                  () => go(offer ? 'Add / Edit Offer' : 'Add / Edit Package')),
          if (!offer)
            link('Custom Package Builder', () => go('Custom Package Builder'))
        ];
      case 'Add / Edit Package':
      case 'Custom Package Builder':
      case 'Add / Edit Offer':
        return [
          title(page, 'Administrator only'),
          field('Name'),
          field('Price (BDT)', keyboard: TextInputType.number),
          field('Coverage duration'),
          field('Photographers'),
          field('Description'),
          btn(
              'Save (UI Demo)',
                  () => go(page == 'Add / Edit Offer'
                  ? 'Manage Offers'
                  : 'Manage Packages'))
        ];
      case 'Manage Bookings':
        return [
          title('Manage Bookings'),
          if (history.isEmpty) const Text('No requests yet.'),
          ...history.map(
                  (s) => tile(s, bookingStatus, () => go('Admin Booking Details')))
        ];
      case 'Admin Booking Details':
        return [
          title('Review Booking'),
          Text('$event • $selected'),
          Text('৳ $price • COD'),
          Text('Status: $bookingStatus'),
          btn('Confirm Request',
                  () => setState(() => bookingStatus = 'Confirmed')),
          btn('Cancel Request',
                  () => setState(() => bookingStatus = 'Cancelled')),
          btn('Mark Cash Received', () => setState(() => paid = true))
        ];
      case 'Manage Categories':
        return [
          title('Manage Categories'),
          ...categories.map((s) => tile(s, 'Event category',
                  () => toast(c, 'Category editing is a UI placeholder.'))),
          field('Category name'),
          btn('Add Category (UI Demo)',
                  () => toast(c, 'Not connected to database.'))
        ];
      default:
        return [title(page)];
    }
  }

  @override
  void dispose() {
    for (final x in [
      login,
      password,
      adminId,
      adminPassword,
      name,
      email,
      mobile,
      venue,
      notes,
      date,
      registrationPassword,
      confirmPassword,
      ...otp
    ]) {
      x.dispose();
    }
    super.dispose();
  }
}
