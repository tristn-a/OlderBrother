import 'package:flutter/material.dart';
import 'signup.dart';

class LogIn extends StatefulWidget {
  const LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 30.0,
          right: 30.0,
          top: 30.0,
          bottom: 110.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children : [
              const Text("Welcome!", 
                  style: TextStyle(
                    color: Color.fromARGB(255, 0, 0, 0), 
                    fontSize: 34.0, 
                    fontWeight: FontWeight.w500
                    ),
                  ),
                  const SizedBox(height:10),
                  const Text("Login", 
                    style: TextStyle(
                      color: Color.fromARGB(255, 0, 0, 0), 
                      fontSize: 45.0, 
                      fontWeight: FontWeight.bold
                      ),
                    ),
                  // Email input
                  const SizedBox(height: 30.0,),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // ADD GOOGLE SIGN IN LOGIC HERE
                          },
                          icon: const Icon(
                            Icons.g_mobiledata,
                            size: 32,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'Google',
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // ADD FACEBOOK SIGN IN LOGIC
                          },
                          icon: const Icon(
                            Icons.facebook,
                            size: 24,
                            color: Color(0xFF1877F2),
                          ),
                          label: const Text(
                            "Facebook",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24.0),
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: Text(
                          "or continue with email",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  ),

                  const SizedBox(height: 24.0),
                  const Text("Email or Username", 
                    style: TextStyle(
                      color: Color.fromARGB(157, 0, 0, 0), 
                      fontSize: 21.0, 
                      fontWeight: FontWeight.w400)
                    ),
                    TextField(
                      controller: _loginController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: "Enter Email or Username", 
                        hintStyle: TextStyle(color: Color.fromARGB(96, 0, 0, 0)),
                        suffixIcon: Icon(Icons.person_outline, color: Color.fromARGB(141, 0, 0, 0)),
                      ),
                    ),

                    //Password input
                    const SizedBox(height: 25.0,),
                    const Text("Password", 
                    style: TextStyle(
                      color: Color.fromARGB(157, 0, 0, 0), 
                      fontSize: 21.0, 
                      fontWeight: FontWeight.w400)
                    ),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: "Enter Password", 
                        hintStyle: TextStyle(color: Color.fromARGB(96, 0, 0, 0)),
                        suffixIcon: Icon(Icons.password, color: Color.fromARGB(141, 0, 0, 0)),       
                      ),
                    ),

                    //Forgot Password
                    SizedBox(height: 16.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // ADD FORGOT PASSWORD NAV/LOGIC
                          },
                       child: const Text("Forgot Password?", 
                        style: TextStyle(
                          color: Color(0xff6b63ff), 
                          fontSize: 18.0, 
                          fontWeight: FontWeight.w500)
                          ),
                        ),
                      ],
                    ),

                    // Login button
                    const SizedBox(height: 30.0,),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () {
                          final input = _loginController.text.trim();
                          final password = _passwordController.text.trim();

                          if (input.isEmpty || password.isEmpty) return;

                          final bool isEmail = input.contains('@');

                          if (isEmail) {
                            // Log in directly with email and password
                          } else {
                            // look up the users email from the username and then log in with email and password
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff6b63ff),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Log In',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    //Sign up button
                    const SizedBox(height: 16.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account? " ,
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                fullscreenDialog: true,
                                builder: (context) => const SignUpPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                              color: Color(0xff6b63ff),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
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