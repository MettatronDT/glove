import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration(milliseconds: 500), () {
      setState(() => _opacity = 1.0);
    });

    Future.delayed(Duration(milliseconds: 4000), () {
      setState(() => _opacity = 0.0);
    });

    Future.delayed(Duration(milliseconds: 5000), () {
      Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.deepPurpleAccent[700],
      body: AnimatedOpacity(
        opacity: _opacity,
        duration: Duration(milliseconds: 1000),
        curve: Curves.easeInOut,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.indigoAccent[200],
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: width / 3,
                        backgroundColor: Colors.blue,
                        backgroundImage: AssetImage("assets/images/splash.png"),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Text(
                  'Desenvolvido por MettatronDT',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}