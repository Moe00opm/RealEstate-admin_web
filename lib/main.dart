import 'package:flutter/material.dart';
import 'api.dart';
import 'theme.dart';
import 'pages.dart';

void main() => runApp(const AdminApp());

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Real Estate Maven Admin',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Root(),
      );
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  @override
  Widget build(BuildContext context) => Api.token == null
      ? LoginPage(onDone: () => setState(() {}))
      : Shell(onLogout: () => setState(Api.logout));
}

class LoginPage extends StatefulWidget {
  final VoidCallback onDone;
  const LoginPage({super.key, required this.onDone});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _e = TextEditingController(), _p = TextEditingController();
  String? _err;
  bool _busy = false;

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await Api.login(_e.text.trim(), _p.text);
      widget.onDone();
    } catch (e) {
      setState(
          () => _err = e is ApiError ? e.message : 'Cannot reach the server');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF04101F), navy, Color(0xFF0B4A5C)])),
          child: Center(
            child: FadeSlideIn(
              child: Container(
                width: 420,
                padding: const EdgeInsets.fromLTRB(34, 34, 34, 28),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(70),
                          blurRadius: 46,
                          offset: const Offset(0, 18))
                    ]),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        gradient: brandGradient,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                              color: teal.withAlpha(70),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ]),
                    child: const Icon(Icons.apartment_rounded,
                        size: 32, color: Colors.white),
                  ),
                  const SizedBox(height: 18),
                  const Text('Real Estate Maven',
                      style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: ink,
                          letterSpacing: -.4)),
                  const SizedBox(height: 4),
                  const Text('Admin dashboard',
                      style: TextStyle(color: muted, fontSize: 13)),
                  const SizedBox(height: 16),
                  Container(
                      width: 44,
                      height: 3,
                      decoration: BoxDecoration(
                          color: gold, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 24),
                  TextField(
                      controller: _e,
                      decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline),
                          border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(
                      controller: _p,
                      obscureText: true,
                      onSubmitted: (_) => _go(),
                      decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline),
                          border: OutlineInputBorder())),
                  if (_err != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(_err!,
                            style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 20),
                  SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                          onPressed: _busy ? null : _go,
                          style: FilledButton.styleFrom(backgroundColor: navy),
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Sign in'))),
                  const SizedBox(height: 16),
                  const Text(
                      'Admins only. The session ends when you close the tab.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 11)),
                ]),
              ),
            ),
          ),
        ),
      );
}
