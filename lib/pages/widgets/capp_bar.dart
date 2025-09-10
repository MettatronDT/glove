import 'package:flutter/material.dart';

class CappBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool backButton;
  final BuildContext context;

  const CappBar({
    required this.title,
    required this.context,
    this.backButton = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.deepPurpleAccent,
            Colors.indigoAccent.shade700,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (backButton)
              IconButton(
                onPressed: () => Navigator.pop(this.context),
                icon: Icon(Icons.arrow_back, color: Colors.white),
              ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            if (backButton)
             SizedBox(width: 48)
            else
             SizedBox(width: 0),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(100);
}
