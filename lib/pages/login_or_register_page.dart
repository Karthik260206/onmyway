import 'package:flutter/material.dart';
import 'package:onmyway/pages/login_page.dart';
import 'package:onmyway/pages/register_page.dart';

class LoginOrRegisterPage extends StatefulWidget {
  final bool startWithLogin;
  const LoginOrRegisterPage({super.key, this.startWithLogin = true});

  @override
  State<LoginOrRegisterPage> createState() => _LoginOrRegisterPageState();
}

class _LoginOrRegisterPageState extends State<LoginOrRegisterPage> {
  late bool showLoginPage;

  @override
  void initState() {
    super.initState();
    showLoginPage = widget.startWithLogin;
  }

  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
    // Debug: shows in console when toggled
    // ignore: avoid_print
    print('LoginOrRegisterPage togglePages -> showLoginPage = $showLoginPage');
  }

  @override
  Widget build(BuildContext context) {
    return showLoginPage
        ? LoginPage(onTap: togglePages)
        : RegisterPage(onTap: togglePages);
  }
}
